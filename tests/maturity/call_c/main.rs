// The Rust twin of tests/maturity/call_c: the same calls into libm and libc
// through `extern "C"`, with the same comparators and output.
use std::ffi::c_void;

#[repr(C)]
#[derive(Clone, Copy)]
struct DivT {
    quot: i32,
    rem: i32,
}

#[repr(C)]
#[derive(Clone, Copy)]
struct City {
    id: i32,
    population: i64,
    latitude: f64,
}

type Compare = extern "C" fn(*const c_void, *const c_void) -> i32;

extern "C" {
    fn sqrt(x: f64) -> f64;
    fn cbrt(x: f64) -> f64;
    fn hypot(x: f64, y: f64) -> f64;
    fn floor(x: f64) -> f64;
    fn fmod(x: f64, y: f64) -> f64;
    fn atan2(y: f64, x: f64) -> f64;
    fn qsort(base: *mut c_void, count: usize, size: usize, compare: Compare);
    fn bsearch(key: *const c_void, base: *const c_void, count: usize, size: usize, compare: Compare)
        -> *const c_void;
    fn div(numer: i32, denom: i32) -> DivT;
    fn labs(x: i64) -> i64;
}

extern "C" fn ascending(a: *const c_void, b: *const c_void) -> i32 {
    let (x, y) = unsafe { (*(a as *const i64), *(b as *const i64)) };
    if x < y { -1 } else if x > y { 1 } else { 0 }
}

extern "C" fn by_magnitude(a: *const c_void, b: *const c_void) -> i32 {
    let (x, y) = unsafe { (*(a as *const i64), *(b as *const i64)) };
    let (ax, ay) = unsafe { (labs(x), labs(y)) };
    if ax != ay {
        return if ax < ay { -1 } else { 1 };
    }
    ascending(a, b)
}

extern "C" fn by_population_desc(a: *const c_void, b: *const c_void) -> i32 {
    let (x, y) = unsafe { (*(a as *const City), *(b as *const City)) };
    if x.population > y.population {
        -1
    } else if x.population < y.population {
        1
    } else {
        x.id - y.id
    }
}

fn sort_i64(xs: &mut [i64], compare: Compare) {
    unsafe { qsort(xs.as_mut_ptr() as *mut c_void, xs.len(), std::mem::size_of::<i64>(), compare) }
}

fn show(xs: &[i64]) -> String {
    xs.iter().map(|x| x.to_string()).collect::<Vec<_>>().join(" ")
}

fn numbers(n: usize, seed: i64) -> Vec<i64> {
    let mut state = seed;
    let mut out = Vec::with_capacity(n);
    for _ in 0..n {
        state = state.wrapping_mul(6364136223846793005).wrapping_add(1442695040888963407);
        out.push((state >> 33) % 2001 - 1000);
    }
    out
}

fn find(xs: &[i64], key: i64) -> Option<usize> {
    let base = xs.as_ptr() as *const c_void;
    let at = unsafe {
        bsearch(&key as *const i64 as *const c_void, base, xs.len(), std::mem::size_of::<i64>(), ascending)
    };
    if at.is_null() {
        return None;
    }
    Some((at as usize - base as usize) / std::mem::size_of::<i64>())
}

fn math() {
    unsafe {
        println!("sqrt(2) = {:.6}", sqrt(2.0));
        println!("cbrt(-27) = {:.4}", cbrt(-27.0));
        println!("hypot(5, 12) = {}", hypot(5.0, 12.0));
        println!("floor(-2.5) = {}, fmod(7.5, 2) = {}", floor(-2.5), fmod(7.5, 2.0));
        println!("atan2(1, 1) * 4 = {:.10}", atan2(1.0, 1.0) * 4.0);
        let d = div(-17, 5);
        println!("div(-17, 5) = {} rem {}", d.quot, d.rem);
    }
}

fn sorting() {
    let mut xs: [i64; 10] = [31, -4, 15, 9, -26, 5, 3, -5, 8, 0];
    sort_i64(&mut xs, ascending);
    println!("ascending: {}", show(&xs));
    sort_i64(&mut xs, by_magnitude);
    println!("by magnitude: {}", show(&xs));
    sort_i64(&mut xs, ascending);
    for key in [15, 16, -26] {
        match find(&xs, key) {
            Some(i) => println!("bsearch {key}: index {i}"),
            None => println!("bsearch {key}: absent"),
        }
    }
}

fn cities() {
    let mut cs = [
        City { id: 1, population: 2148000, latitude: 48.8566 },
        City { id: 2, population: 8982000, latitude: 51.5074 },
        City { id: 3, population: 3645000, latitude: 52.52 },
        City { id: 4, population: 8982000, latitude: 40.7128 },
    ];
    unsafe {
        qsort(cs.as_mut_ptr() as *mut c_void, cs.len(), std::mem::size_of::<City>(), by_population_desc)
    };
    for c in cs {
        println!("city {}: {} at {}", c.id, c.population, c.latitude);
    }
    println!("City is {} bytes", std::mem::size_of::<City>());
}

fn bench() {
    let mut total: i64 = 0;
    for round in 0..20 {
        let mut xs = numbers(20000, round as i64 + 1);
        sort_i64(&mut xs, ascending);
        if xs.windows(2).any(|w| w[0] > w[1]) {
            println!("round {round}: not sorted");
        }
        let n = xs.len();
        total = total.wrapping_add(xs[0] * 3 + xs[n / 2] * 5 + xs[n - 1] * 7);
    }
    println!("bench checksum {total}");
}

fn main() {
    math();
    sorting();
    cities();
    bench();
}
