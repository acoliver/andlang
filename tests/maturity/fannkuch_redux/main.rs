// Rust twin of main.and: same algorithm, same operation order.
const N: usize = 10;

fn main() {
    let mut perm1 = [0i32; N];
    for i in 0..N {
        perm1[i] = i as i32;
    }
    let mut perm;
    let mut count = [0i32; N];
    let mut checksum: i64 = 0;
    let mut max_flips = 0;
    let mut perm_count: i64 = 0;
    let mut r = N;
    loop {
        while r != 1 {
            count[r - 1] = r as i32;
            r -= 1;
        }
        perm = perm1;
        let mut flips = 0;
        let mut k = perm[0];
        while k != 0 {
            perm[..k as usize + 1].reverse();
            flips += 1;
            k = perm[0];
        }
        if flips > max_flips {
            max_flips = flips;
        }
        if perm_count % 2 == 0 {
            checksum += flips as i64;
        } else {
            checksum -= flips as i64;
        }
        loop {
            if r == N {
                println!("{}", checksum);
                println!("Pfannkuchen({}) = {}", N, max_flips);
                return;
            }
            let first = perm1[0];
            for i in 0..r {
                perm1[i] = perm1[i + 1];
            }
            perm1[r] = first;
            count[r] -= 1;
            if count[r] > 0 {
                break;
            }
            r += 1;
        }
        perm_count += 1;
    }
}
