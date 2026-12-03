const CASES: usize = 256;
const TAPE_CELLS: usize = 4;
const PROGRAM: &[u8] = b",>,<[>[->+>+<<]>>[-<<+>>]<<<-]>>.";

fn build_jumps(jumps: &mut [usize], stack: &mut [usize]) {
    let mut depth = 0;
    for (ip, instruction) in PROGRAM.iter().enumerate() {
        if *instruction == b'[' {
            stack[depth] = ip;
            depth += 1;
        } else if *instruction == b']' {
            depth -= 1;
            let open = stack[depth];
            jumps[ip] = open;
            jumps[open] = ip;
        }
    }
}

fn interpret(jumps: &[usize], input: [u8; 2]) -> u8 {
    let mut tape = [0u8; TAPE_CELLS];
    let mut pointer = 0;
    let mut input_index = 0;
    let mut output = 0;
    let mut ip = 0;
    while ip < PROGRAM.len() {
        match PROGRAM[ip] {
            b'>' => pointer += 1,
            b'<' => pointer -= 1,
            b'+' => tape[pointer] = tape[pointer].wrapping_add(1),
            b'-' => tape[pointer] = tape[pointer].wrapping_sub(1),
            b'.' => output = tape[pointer],
            b',' => {
                tape[pointer] = input[input_index];
                input_index += 1;
            }
            b'[' if tape[pointer] == 0 => ip = jumps[ip],
            b']' if tape[pointer] != 0 => ip = jumps[ip],
            _ => {}
        }
        ip += 1;
    }
    output
}

fn main() {
    let mut jumps = [0usize; PROGRAM.len()];
    let mut stack = [0usize; PROGRAM.len()];
    build_jumps(&mut jumps, &mut stack);

    let mut checksum = 0u64;
    let mut weighted = 0u64;
    let mut first = 0u8;
    let mut last = 0u8;
    for case_index in 0..CASES {
        let input = [
            ((case_index * 17 + 3) % 29 + 1) as u8,
            ((case_index * 11 + 5) % 31 + 1) as u8,
        ];
        let result = interpret(&jumps, input);
        if case_index == 0 {
            first = result;
        }
        last = result;
        checksum += result as u64;
        weighted += (case_index as u64 + 1) * result as u64;
    }
    println!(
        "cases={CASES} checksum={checksum} weighted={weighted} first={first} last={last}"
    );
}
