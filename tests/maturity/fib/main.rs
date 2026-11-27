// Rust twin of main.and (same algorithm and types) for the performance suite.
fn fib(n: u64) -> u64 {
    if n < 2 { n } else { fib(n - 1) + fib(n - 2) }
}

fn main() {
    for n in 0..15 {
        print!("{} ", fib(n));
    }
    println!();
    println!("fib(35) = {}", fib(35));
}
