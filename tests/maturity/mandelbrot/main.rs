// Rust twin of main.and: same algorithm, same operation order.
use std::io::Write;

const SIZE: i32 = 480;
const MAX_ITER: i32 = 1000;

fn inside(cr: f64, ci: f64) -> bool {
    let mut zr = 0.0;
    let mut zi = 0.0;
    for _ in 0..MAX_ITER {
        let tr = zr * zr - zi * zi + cr;
        let ti = 2.0 * zr * zi + ci;
        zr = tr;
        zi = ti;
        if zr * zr + zi * zi > 4.0 {
            return false;
        }
    }
    true
}

fn main() {
    let out = std::io::stdout();
    let mut out = std::io::BufWriter::new(out.lock());
    writeln!(out, "P1").unwrap();
    writeln!(out, "{} {}", SIZE, SIZE).unwrap();
    let n = SIZE as f64;
    let mut black = 0;
    for y in 0..SIZE {
        let mut row = String::with_capacity(SIZE as usize);
        let ci = 2.0 * (y as f64) / n - 1.0;
        for x in 0..SIZE {
            let cr = 2.0 * (x as f64) / n - 1.5;
            if inside(cr, ci) {
                row.push('1');
                black += 1;
            } else {
                row.push('0');
            }
        }
        writeln!(out, "{}", row).unwrap();
    }
    out.flush().unwrap();
    eprintln!("black pixels: {}", black);
}
