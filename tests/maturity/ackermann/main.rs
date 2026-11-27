// Rust twin of main.and (same algorithm and types) for the performance suite.
fn ack(m: u64, n: u64) -> u64 {
    if m == 0 {
        return n + 1;
    }
    if n == 0 {
        return ack(m - 1, 1);
    }
    ack(m - 1, ack(m, n - 1))
}

fn main() {
    for m in 0..=3u64 {
        for n in 0..=4u64 {
            print!("{} ", ack(m, n));
        }
        println!();
    }
    println!("ack(3, 10) = {}", ack(3, 10));
}
