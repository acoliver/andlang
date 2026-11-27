/* C twin of main.and: same algorithm, same operation order. */
#include <math.h>
#include <stdint.h>
#include <stdio.h>

#define PI 3.141592653589793
#define SOLAR_MASS (4.0 * PI * PI)
#define DAYS_PER_YEAR 365.24
#define STEPS 50000000

typedef struct { double x, y, z; } Vec3;
typedef struct { Vec3 pos, vel; double mass; } Body;
typedef struct { Body sun, jupiter, saturn, uranus, neptune; } System;

static Body body(Vec3 pos, Vec3 vel, double mass) {
    Body b = { pos, { vel.x * DAYS_PER_YEAR, vel.y * DAYS_PER_YEAR, vel.z * DAYS_PER_YEAR }, mass * SOLAR_MASS };
    return b;
}

static double kinetic(const Body *b) {
    return 0.5 * b->mass * (b->vel.x * b->vel.x + b->vel.y * b->vel.y + b->vel.z * b->vel.z);
}

static double potential(const Body *a, const Body *o) {
    double dx = a->pos.x - o->pos.x, dy = a->pos.y - o->pos.y, dz = a->pos.z - o->pos.z;
    return a->mass * o->mass / sqrt(dx * dx + dy * dy + dz * dz);
}

static void drift(Body *b, double dt) {
    b->pos.x += dt * b->vel.x;
    b->pos.y += dt * b->vel.y;
    b->pos.z += dt * b->vel.z;
}

static void interact(Body *a, Body *b, double dt) {
    double dx = a->pos.x - b->pos.x, dy = a->pos.y - b->pos.y, dz = a->pos.z - b->pos.z;
    double distance = sqrt(dx * dx + dy * dy + dz * dz);
    double mag = dt / (distance * distance * distance);
    a->vel.x -= dx * b->mass * mag;
    a->vel.y -= dy * b->mass * mag;
    a->vel.z -= dz * b->mass * mag;
    b->vel.x += dx * a->mass * mag;
    b->vel.y += dy * a->mass * mag;
    b->vel.z += dz * a->mass * mag;
}

static void advance(System *s, double dt) {
    interact(&s->sun, &s->jupiter, dt);
    interact(&s->sun, &s->saturn, dt);
    interact(&s->sun, &s->uranus, dt);
    interact(&s->sun, &s->neptune, dt);
    interact(&s->jupiter, &s->saturn, dt);
    interact(&s->jupiter, &s->uranus, dt);
    interact(&s->jupiter, &s->neptune, dt);
    interact(&s->saturn, &s->uranus, dt);
    interact(&s->saturn, &s->neptune, dt);
    interact(&s->uranus, &s->neptune, dt);
    drift(&s->sun, dt);
    drift(&s->jupiter, dt);
    drift(&s->saturn, dt);
    drift(&s->uranus, dt);
    drift(&s->neptune, dt);
}

static double energy(const System *s) {
    double e = 0.0;
    e += kinetic(&s->sun);
    e -= potential(&s->sun, &s->jupiter);
    e -= potential(&s->sun, &s->saturn);
    e -= potential(&s->sun, &s->uranus);
    e -= potential(&s->sun, &s->neptune);
    e += kinetic(&s->jupiter);
    e -= potential(&s->jupiter, &s->saturn);
    e -= potential(&s->jupiter, &s->uranus);
    e -= potential(&s->jupiter, &s->neptune);
    e += kinetic(&s->saturn);
    e -= potential(&s->saturn, &s->uranus);
    e -= potential(&s->saturn, &s->neptune);
    e += kinetic(&s->uranus);
    e -= potential(&s->uranus, &s->neptune);
    e += kinetic(&s->neptune);
    return e;
}

static void offset_momentum(System *s) {
    double px = 0.0, py = 0.0, pz = 0.0;
    const Body *bs[5] = { &s->sun, &s->jupiter, &s->saturn, &s->uranus, &s->neptune };
    for (int i = 0; i < 5; i++) {
        px += bs[i]->vel.x * bs[i]->mass;
        py += bs[i]->vel.y * bs[i]->mass;
        pz += bs[i]->vel.z * bs[i]->mass;
    }
    s->sun.vel.x = -px / SOLAR_MASS;
    s->sun.vel.y = -py / SOLAR_MASS;
    s->sun.vel.z = -pz / SOLAR_MASS;
}

static int64_t nano(double e) { return (int64_t)(e * 1e9); }

int main(void) {
    System s = {
        body((Vec3){0, 0, 0}, (Vec3){0, 0, 0}, 1.0),
        body((Vec3){4.84143144246472090e+00, -1.16032004402742839e+00, -1.03622044471123109e-01},
             (Vec3){1.66007664274403694e-03, 7.69901118419740425e-03, -6.90460016972063023e-05},
             9.54791938424326609e-04),
        body((Vec3){8.34336671824457987e+00, 4.12479856412430479e+00, -4.03523417114321381e-01},
             (Vec3){-2.76742510726862411e-03, 4.99852801234917238e-03, 2.30417297573763929e-05},
             2.85885980666130812e-04),
        body((Vec3){1.28943695621391310e+01, -1.51111514016986312e+01, -2.23307578892655734e-01},
             (Vec3){2.96460137564761618e-03, 2.37847173959480950e-03, -2.96589568540237556e-05},
             4.36624404335156298e-05),
        body((Vec3){1.53796971148509165e+01, -2.59193146099879641e+01, 1.79258772950371181e-01},
             (Vec3){2.68067772490389322e-03, 1.62824170038242295e-03, -9.51592254519715870e-05},
             5.15138902046611451e-05),
    };
    offset_momentum(&s);
    printf("%lld\n", (long long)nano(energy(&s)));
    for (int i = 0; i < 1000; i++) advance(&s, 0.01);
    printf("%lld\n", (long long)nano(energy(&s)));
    for (int i = 1000; i < STEPS; i++) advance(&s, 0.01);
    printf("%lld\n", (long long)nano(energy(&s)));
    return 0;
}
