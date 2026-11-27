// Rust twin of main.and (same algorithm and types) for the performance suite.
const LIMIT: u64 = 1000000;

fn is_prime(n: u64) -> bool {
    if n < 2 {
        return false;
    }
    let mut d: u64 = 2;
    while d * d <= n {
        if n % d == 0 {
            return false;
        }
        d += 1;
    }
    true
}

fn main() {
    let mut count: u64 = 0;
    let mut last: u64 = 0;
    for n in 0..LIMIT {
        if is_prime(n) {
            count += 1;
            last = n;
        }
    }
    println!("primes below {}: {}", LIMIT, count);
    println!("largest: {}", last);
}
