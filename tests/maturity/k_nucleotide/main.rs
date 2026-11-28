// Rust twin of main.and: same generator and counting, with a HashMap using
// the same 64-bit FNV-1a hash over the key's eight bytes.
use std::collections::HashMap;
use std::hash::{BuildHasherDefault, Hasher};

const LENGTH: usize = 2500000;
const IM: u32 = 139968;
const IA: u32 = 3877;
const IC: u32 = 29573;

#[derive(Default)]
struct Fnv(u64);

impl Hasher for Fnv {
    fn finish(&self) -> u64 {
        self.0
    }
    fn write(&mut self, bytes: &[u8]) {
        for &b in bytes {
            self.0 = (self.0 ^ b as u64).wrapping_mul(1099511628211);
        }
    }
    fn write_u64(&mut self, v: u64) {
        let mut h = 14695981039346656037u64;
        let mut x = v;
        for _ in 0..8 {
            h = (h ^ (x & 255)).wrapping_mul(1099511628211);
            x >>= 8;
        }
        self.0 = h;
    }
}

type Counts = HashMap<u64, i64, BuildHasherDefault<Fnv>>;

struct Random {
    last: u32,
}

impl Random {
    fn next(&mut self, max: f64) -> f64 {
        self.last = (self.last * IA + IC) % IM;
        max * (self.last as f64) / (IM as f64)
    }
}

fn generate(n: usize) -> Vec<u8> {
    let probs = [0.3029549426680, 0.1979883004921, 0.1975473066391, 0.3015094502008];
    let mut cumulative = [0.0; 4];
    let mut acc = 0.0;
    for (i, p) in probs.iter().enumerate() {
        acc += p;
        cumulative[i] = acc;
    }
    let mut rng = Random { last: 42 };
    let mut seq = Vec::with_capacity(n);
    for _ in 0..n {
        let r = rng.next(1.0);
        let mut code = 3u8;
        for (i, c) in cumulative.iter().enumerate() {
            if r < *c {
                code = i as u8;
                break;
            }
        }
        seq.push(code);
    }
    seq
}

fn count(seq: &[u8], k: usize) -> Counts {
    let mut counts = Counts::default();
    let mask: u64 = (1u64 << (2 * k as u64)) - 1;
    let mut key: u64 = 0;
    for i in 0..seq.len() {
        key = ((key << 2) | seq[i] as u64) & mask;
        if i + 1 >= k {
            *counts.entry(key).or_insert(0) += 1;
        }
    }
    counts
}

fn decode(key: u64, k: usize) -> String {
    let letters = b"ACGT";
    (0..k).map(|i| letters[((key >> (2 * (k - 1 - i) as u64)) & 3) as usize] as char).collect()
}

fn encode(s: &str) -> u64 {
    s.bytes().fold(0, |key, b| {
        (key << 2)
            | match b {
                b'A' => 0,
                b'C' => 1,
                b'G' => 2,
                _ => 3,
            }
    })
}

fn frequencies(seq: &[u8], k: usize) {
    let counts = count(seq, k);
    let mut entries: Vec<(String, i64)> = counts.iter().map(|(&key, &n)| (decode(key, k), n)).collect();
    entries.sort_by(|a, b| if a.1 != b.1 { b.1.cmp(&a.1) } else { a.0.cmp(&b.0) });
    let total = (seq.len() + 1 - k) as f64;
    for e in &entries {
        println!("{} {:.3}", e.0, 100.0 * (e.1 as f64) / total);
    }
    println!();
}

fn main() {
    let seq = generate(LENGTH);
    frequencies(&seq, 1);
    frequencies(&seq, 2);
    for s in ["GGT", "GGTA", "GGTATT", "GGTATTTTAATT", "GGTATTTTAATTTATAGT"] {
        let counts = count(&seq, s.len());
        let n = counts.get(&encode(s)).copied().unwrap_or(0);
        println!("{}\t{}", n, s);
    }
}
