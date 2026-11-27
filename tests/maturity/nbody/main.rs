// Rust twin of main.and: same algorithm, same operation order.
const PI: f64 = 3.141592653589793;
const SOLAR_MASS: f64 = 4.0 * PI * PI;
const DAYS_PER_YEAR: f64 = 365.24;
const STEPS: i64 = 50_000_000;

#[derive(Clone, Copy)]
struct Vec3 { x: f64, y: f64, z: f64 }

#[derive(Clone, Copy)]
struct Body { pos: Vec3, vel: Vec3, mass: f64 }

struct System { sun: Body, jupiter: Body, saturn: Body, uranus: Body, neptune: Body }

fn v(x: f64, y: f64, z: f64) -> Vec3 { Vec3 { x, y, z } }

impl Body {
    fn new(pos: Vec3, vel: Vec3, mass: f64) -> Body {
        Body { pos, vel: v(vel.x * DAYS_PER_YEAR, vel.y * DAYS_PER_YEAR, vel.z * DAYS_PER_YEAR), mass: mass * SOLAR_MASS }
    }
    fn kinetic(&self) -> f64 {
        0.5 * self.mass * (self.vel.x * self.vel.x + self.vel.y * self.vel.y + self.vel.z * self.vel.z)
    }
    fn potential(&self, o: &Body) -> f64 {
        let (dx, dy, dz) = (self.pos.x - o.pos.x, self.pos.y - o.pos.y, self.pos.z - o.pos.z);
        self.mass * o.mass / (dx * dx + dy * dy + dz * dz).sqrt()
    }
    fn drift(&mut self, dt: f64) {
        self.pos.x += dt * self.vel.x;
        self.pos.y += dt * self.vel.y;
        self.pos.z += dt * self.vel.z;
    }
}

fn interact(a: &mut Body, b: &mut Body, dt: f64) {
    let (dx, dy, dz) = (a.pos.x - b.pos.x, a.pos.y - b.pos.y, a.pos.z - b.pos.z);
    let distance = (dx * dx + dy * dy + dz * dz).sqrt();
    let mag = dt / (distance * distance * distance);
    a.vel.x -= dx * b.mass * mag;
    a.vel.y -= dy * b.mass * mag;
    a.vel.z -= dz * b.mass * mag;
    b.vel.x += dx * a.mass * mag;
    b.vel.y += dy * a.mass * mag;
    b.vel.z += dz * a.mass * mag;
}

impl System {
    fn advance(&mut self, dt: f64) {
        interact(&mut self.sun, &mut self.jupiter, dt);
        interact(&mut self.sun, &mut self.saturn, dt);
        interact(&mut self.sun, &mut self.uranus, dt);
        interact(&mut self.sun, &mut self.neptune, dt);
        interact(&mut self.jupiter, &mut self.saturn, dt);
        interact(&mut self.jupiter, &mut self.uranus, dt);
        interact(&mut self.jupiter, &mut self.neptune, dt);
        interact(&mut self.saturn, &mut self.uranus, dt);
        interact(&mut self.saturn, &mut self.neptune, dt);
        interact(&mut self.uranus, &mut self.neptune, dt);
        self.sun.drift(dt);
        self.jupiter.drift(dt);
        self.saturn.drift(dt);
        self.uranus.drift(dt);
        self.neptune.drift(dt);
    }
    fn energy(&self) -> f64 {
        let mut e = 0.0;
        e += self.sun.kinetic();
        e -= self.sun.potential(&self.jupiter);
        e -= self.sun.potential(&self.saturn);
        e -= self.sun.potential(&self.uranus);
        e -= self.sun.potential(&self.neptune);
        e += self.jupiter.kinetic();
        e -= self.jupiter.potential(&self.saturn);
        e -= self.jupiter.potential(&self.uranus);
        e -= self.jupiter.potential(&self.neptune);
        e += self.saturn.kinetic();
        e -= self.saturn.potential(&self.uranus);
        e -= self.saturn.potential(&self.neptune);
        e += self.uranus.kinetic();
        e -= self.uranus.potential(&self.neptune);
        e += self.neptune.kinetic();
        e
    }
    fn offset_momentum(&mut self) {
        let (mut px, mut py, mut pz) = (0.0f64, 0.0f64, 0.0f64);
        for b in [&self.sun, &self.jupiter, &self.saturn, &self.uranus, &self.neptune] {
            px += b.vel.x * b.mass;
            py += b.vel.y * b.mass;
            pz += b.vel.z * b.mass;
        }
        self.sun.vel = v(-px / SOLAR_MASS, -py / SOLAR_MASS, -pz / SOLAR_MASS);
    }
}

fn nano(e: f64) -> i64 { (e * 1e9) as i64 }

fn main() {
    let mut s = System {
        sun: Body::new(v(0.0, 0.0, 0.0), v(0.0, 0.0, 0.0), 1.0),
        jupiter: Body::new(
            v(4.84143144246472090e+00, -1.16032004402742839e+00, -1.03622044471123109e-01),
            v(1.66007664274403694e-03, 7.69901118419740425e-03, -6.90460016972063023e-05),
            9.54791938424326609e-04),
        saturn: Body::new(
            v(8.34336671824457987e+00, 4.12479856412430479e+00, -4.03523417114321381e-01),
            v(-2.76742510726862411e-03, 4.99852801234917238e-03, 2.30417297573763929e-05),
            2.85885980666130812e-04),
        uranus: Body::new(
            v(1.28943695621391310e+01, -1.51111514016986312e+01, -2.23307578892655734e-01),
            v(2.96460137564761618e-03, 2.37847173959480950e-03, -2.96589568540237556e-05),
            4.36624404335156298e-05),
        neptune: Body::new(
            v(1.53796971148509165e+01, -2.59193146099879641e+01, 1.79258772950371181e-01),
            v(2.68067772490389322e-03, 1.62824170038242295e-03, -9.51592254519715870e-05),
            5.15138902046611451e-05),
    };
    s.offset_momentum();
    println!("{}", nano(s.energy()));
    for _ in 0..1000 { s.advance(0.01); }
    println!("{}", nano(s.energy()));
    for _ in 1000..STEPS { s.advance(0.01); }
    println!("{}", nano(s.energy()));
}
