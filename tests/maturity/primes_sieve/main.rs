// Rust twin of main.and: same algorithm, same operation order.
const N: usize = 2_000_000;
const ROUNDS: usize = 20;

fn sieve(s: &mut [bool]) -> usize {
    s.fill(true);
    s[0] = false;
    s[1] = false;
    let mut i = 2;
    while i * i < s.len() {
        if s[i] {
            let mut j = i * i;
            while j < s.len() {
                s[j] = false;
                j += i;
            }
        }
        i += 1;
    }
    let mut count = 0;
    for &p in s.iter() {
        if p {
            count += 1;
        }
    }
    count
}

fn main() {
    let mut flags = vec![false; N];
    let mut total = 0;
    for _ in 0..ROUNDS {
        total += sieve(&mut flags[..]);
    }
    println!("primes below {}: {}", N, total / ROUNDS);
    print!("largest:");
    let mut k = N - 1;
    let mut shown = 0;
    while shown < 5 {
        if flags[k] {
            print!(" {}", k);
            shown += 1;
        }
        k -= 1;
    }
    println!();
    print!("first:");
    for (i, &p) in flags[..30].iter().enumerate() {
        if p {
            print!(" {}", i);
        }
    }
    println!();
}
