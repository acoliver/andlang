// The Rust twin of tests/maturity/json_parse: the same strict JSON parser
// into a value tree, the same statistics and the same output.
use std::fs;
use std::process;

const DATA: &str = "tests/maturity/json_parse/data/";
const VALID: [&str; 2] = ["small.json", "records.json"];
const INVALID: [&str; 8] = [
    "trailing.json",
    "unterminated.json",
    "bad_escape.json",
    "leading_zero.json",
    "fraction.json",
    "surrogate.json",
    "deep.json",
    "missing_colon.json",
];
const ROUNDS: usize = 40;
const MAX_DEPTH: usize = 256;

enum Json {
    Null,
    Bool(#[allow(dead_code)] bool),
    Num(i64),
    Str(String),
    Arr(Vec<Json>),
    Obj(Vec<(String, Json)>),
}

struct Parser<'a> {
    text: &'a [u8],
    pos: usize,
    depth: usize,
}

type R<T> = Result<T, String>;

impl Parser<'_> {
    fn peek(&self) -> u8 {
        if self.pos < self.text.len() { self.text[self.pos] } else { 0 }
    }

    fn at_end(&self) -> bool {
        self.pos >= self.text.len()
    }

    fn skip_space(&mut self) {
        while !self.at_end() {
            let b = self.peek();
            if b != b' ' && b != b'\n' && b != b'\t' && b != b'\r' {
                return;
            }
            self.pos += 1;
        }
    }

    fn fail<T>(&self, what: &str) -> R<T> {
        Err(format!("{what} at byte {}", self.pos))
    }

    fn expect(&mut self, b: u8, what: &str) -> R<()> {
        self.skip_space();
        if self.at_end() || self.peek() != b {
            return self.fail(what);
        }
        self.pos += 1;
        Ok(())
    }

    fn word(&mut self, w: &str, v: Json) -> R<Json> {
        let w = w.as_bytes();
        if self.pos + w.len() <= self.text.len() && &self.text[self.pos..self.pos + w.len()] == w {
            self.pos += w.len();
            return Ok(v);
        }
        self.fail("unknown literal")
    }

    fn hex4(&mut self) -> R<u32> {
        let mut v = 0u32;
        for _ in 0..4 {
            let b = self.peek();
            let d = match b {
                b'0'..=b'9' => b - b'0',
                b'a'..=b'f' => b - b'a' + 10,
                b'A'..=b'F' => b - b'A' + 10,
                _ => return self.fail("bad unicode escape"),
            };
            v = v * 16 + d as u32;
            self.pos += 1;
        }
        Ok(v)
    }

    fn unicode(&mut self) -> R<char> {
        let hi = self.hex4()?;
        if (0xDC00..=0xDFFF).contains(&hi) {
            return self.fail("unpaired surrogate");
        }
        if !(0xD800..=0xDBFF).contains(&hi) {
            return Ok(char::from_u32(hi).unwrap());
        }
        if self.peek() != b'\\' || self.pos + 1 >= self.text.len() || self.text[self.pos + 1] != b'u' {
            return self.fail("unpaired surrogate");
        }
        self.pos += 2;
        let lo = self.hex4()?;
        if !(0xDC00..=0xDFFF).contains(&lo) {
            return self.fail("unpaired surrogate");
        }
        Ok(char::from_u32(0x10000 + ((hi - 0xD800) << 10) + (lo - 0xDC00)).unwrap())
    }

    fn escape(&mut self, out: &mut String) -> R<()> {
        let e = self.peek();
        self.pos += 1;
        let c = match e {
            b'"' => '"',
            b'\\' => '\\',
            b'/' => '/',
            b'b' => '\u{8}',
            b'f' => '\u{c}',
            b'n' => '\n',
            b'r' => '\r',
            b't' => '\t',
            b'u' => self.unicode()?,
            _ => {
                self.pos -= 1;
                return self.fail("bad escape");
            }
        };
        out.push(c);
        Ok(())
    }

    fn string(&mut self) -> R<String> {
        self.pos += 1;
        let mut out = String::new();
        let mut run = self.pos;
        loop {
            if self.at_end() {
                return self.fail("unterminated string");
            }
            let b = self.peek();
            if b == b'"' || b == b'\\' {
                // Runs end at ASCII bytes, so they are whole UTF-8 sequences.
                out.push_str(std::str::from_utf8(&self.text[run..self.pos]).unwrap());
                self.pos += 1;
                if b == b'"' {
                    return Ok(out);
                }
                self.escape(&mut out)?;
                run = self.pos;
            } else if b < 0x20 {
                return self.fail("control character in string");
            } else {
                self.pos += 1;
            }
        }
    }

    fn number(&mut self) -> R<Json> {
        let mut neg = false;
        if self.peek() == b'-' {
            neg = true;
            self.pos += 1;
        }
        if !self.peek().is_ascii_digit() {
            return self.fail("expected a digit");
        }
        if self.peek() == b'0' && self.pos + 1 < self.text.len() && self.text[self.pos + 1].is_ascii_digit() {
            return self.fail("leading zero");
        }
        let mut n: i64 = 0;
        while self.peek().is_ascii_digit() {
            let d = (self.peek() - b'0') as i64;
            if n > (i64::MAX - d) / 10 {
                return self.fail("number out of range");
            }
            n = n * 10 + d;
            self.pos += 1;
        }
        if matches!(self.peek(), b'.' | b'e' | b'E') {
            return self.fail("fractions and exponents are not supported");
        }
        Ok(Json::Num(if neg { -n } else { n }))
    }

    fn enter(&mut self) -> R<()> {
        if self.depth == MAX_DEPTH {
            return self.fail("nesting too deep");
        }
        self.depth += 1;
        self.pos += 1;
        Ok(())
    }

    fn array(&mut self) -> R<Json> {
        self.enter()?;
        let mut items = Vec::new();
        self.skip_space();
        if self.peek() == b']' {
            self.pos += 1;
            self.depth -= 1;
            return Ok(Json::Arr(items));
        }
        loop {
            items.push(self.value()?);
            self.skip_space();
            if self.peek() == b',' {
                self.pos += 1;
                continue;
            }
            self.expect(b']', "expected `,` or `]`")?;
            self.depth -= 1;
            return Ok(Json::Arr(items));
        }
    }

    fn object(&mut self) -> R<Json> {
        self.enter()?;
        let mut members = Vec::new();
        self.skip_space();
        if self.peek() == b'}' {
            self.pos += 1;
            self.depth -= 1;
            return Ok(Json::Obj(members));
        }
        loop {
            self.skip_space();
            if self.at_end() || self.peek() != b'"' {
                return self.fail("expected a key");
            }
            let key = self.string()?;
            self.expect(b':', "expected `:`")?;
            let value = self.value()?;
            members.push((key, value));
            self.skip_space();
            if self.peek() == b',' {
                self.pos += 1;
                continue;
            }
            self.expect(b'}', "expected `,` or `}`")?;
            self.depth -= 1;
            return Ok(Json::Obj(members));
        }
    }

    fn value(&mut self) -> R<Json> {
        self.skip_space();
        if self.at_end() {
            return self.fail("unexpected end of input");
        }
        match self.peek() {
            b'n' => self.word("null", Json::Null),
            b't' => self.word("true", Json::Bool(true)),
            b'f' => self.word("false", Json::Bool(false)),
            b'"' => Ok(Json::Str(self.string()?)),
            b'[' => self.array(),
            b'{' => self.object(),
            b'-' | b'0'..=b'9' => self.number(),
            _ => self.fail("unexpected character"),
        }
    }
}

fn parse(text: &str) -> R<Json> {
    let mut p = Parser { text: text.as_bytes(), pos: 0, depth: 0 };
    let v = p.value()?;
    p.skip_space();
    if !p.at_end() {
        return p.fail("trailing characters");
    }
    Ok(v)
}

#[derive(Default)]
struct Stats {
    values: usize,
    objects: usize,
    arrays: usize,
    strings: usize,
    string_bytes: usize,
    numbers: usize,
    sum: i64,
    bools: usize,
    nulls: usize,
    depth: usize,
}

fn walk(v: &Json, depth: usize, s: &mut Stats) {
    s.values += 1;
    s.depth = s.depth.max(depth);
    match v {
        Json::Null => s.nulls += 1,
        Json::Bool(_) => s.bools += 1,
        Json::Num(n) => {
            s.numbers += 1;
            s.sum = s.sum.wrapping_add(*n);
        }
        Json::Str(text) => {
            s.strings += 1;
            s.string_bytes += text.len();
        }
        Json::Arr(items) => {
            s.arrays += 1;
            for item in items {
                walk(item, depth + 1, s);
            }
        }
        Json::Obj(members) => {
            s.objects += 1;
            for (key, value) in members {
                s.strings += 1;
                s.string_bytes += key.len();
                walk(value, depth + 1, s);
            }
        }
    }
}

fn read(name: &str) -> String {
    let path = format!("{DATA}{name}");
    fs::read_to_string(&path).unwrap_or_else(|e| {
        eprintln!("json_parse: {path}: {e}");
        process::exit(2)
    })
}

fn report(name: &str, s: &Stats) {
    println!("{name}: {} values, depth {}", s.values, s.depth);
    println!("  {} objects, {} arrays, {} nulls, {} bools", s.objects, s.arrays, s.nulls, s.bools);
    println!("  {} strings ({} bytes), {} numbers (sum {})", s.strings, s.string_bytes, s.numbers, s.sum);
}

fn main() {
    for name in VALID {
        let text = read(name);
        let mut s = Stats::default();
        match parse(&text) {
            Ok(v) => walk(&v, 1, &mut s),
            Err(message) => println!("{name}: error: {message}"),
        }
        report(name, &s);
    }
    for name in INVALID {
        let text = read(name);
        match parse(&text) {
            Ok(_) => println!("{name}: unexpectedly valid"),
            Err(message) => println!("{name}: error: {message}"),
        }
    }
    let text = read("records.json");
    let mut check = 0;
    for _ in 0..ROUNDS {
        let mut s = Stats::default();
        if let Ok(v) = parse(&text) {
            walk(&v, 1, &mut s);
        }
        check += s.values + s.string_bytes;
    }
    println!("{ROUNDS} rounds: checksum {check}");
}
