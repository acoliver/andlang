//! Check the source obligation independently of the compiler's choice of
//! syntax path. Also builds with rustc alone so CI can run the base copy
//! against the candidate without importing any candidate test helpers.
#[cfg(test)]
mod fixtures;

use std::path::Path;
use std::process::Command;

#[cfg(test)]
#[test]
fn projections_preserve_the_original_loan() {
    let exe = fixtures::build_stage1("andlang-projections");
    verify(&exe, &fixtures::root(), Path::new(env!("CARGO_TARGET_TMPDIR")));
}

#[cfg(not(test))]
fn main() {
    let compiler = std::env::var_os("ANDLANG_TEST_STAGE1").unwrap();
    let scratch = std::env::var_os("RUNNER_TEMP").unwrap();
    verify(Path::new(&compiler), Path::new("."), Path::new(&scratch));
}

struct Probe {
    // A single @ immediately before the conflicting operation marks its
    // source coordinate. The marker never reaches either compiler command.
    text: String,
    functions: usize,
    code: &'static str,
}

impl Probe {
    fn expected(&self) -> Option<String> {
        let (before, _) = self.text.split_once('@')?;
        let line = before.bytes().filter(|&c| c == b'\n').count() + 1;
        let column = before.rsplit('\n').next().unwrap().len() + 1;
        Some(format!(":{line}:{column}\t{}", self.code))
    }

    // A front-end diagnostic, budget exhaustion, a second verdict, an
    // incorrect site and a refusal are all distinct from catching a conflict.
    fn decision(&self, status: Option<i32>, output: &str, file: &Path) -> Result<bool, String> {
        let lines: Vec<_> = output.lines().collect();
        let Some((last, premises)) = lines.split_last() else {
            return Err("missing decision".into());
        };
        let fields: Vec<_> = last.split('\t').collect();
        match (status, fields.as_slice(), self.expected()) {
            (Some(0), ["GATE3", "accept", size], None)
                if premises.iter().all(|s| s.starts_with("PREMISE\t"))
                    && **size == format!("{} functions and the call of main", self.functions) =>
            {
                Ok(true)
            }
            (Some(1), ["GATE3", "reject", pc, site, code], Some(suffix))
                if premises.is_empty()
                    && pc
                        .strip_prefix("PC ")
                        .and_then(|v| v.split_once(" in "))
                        .is_some_and(|(n, frame)| n.parse::<usize>().is_ok() && !frame.is_empty())
                    && format!("{site}\t{code}") == format!("{}{suffix}", file.display()) =>
            {
                Ok(true)
            }
            (Some(3), ["GATE3", "refused", why], _) if premises.is_empty() && !why.is_empty() => Ok(false),
            _ => Err(format!("expected {:?}, got {status:?} {output}", self.expected())),
        }
    }

    fn check(&self, exe: &Path, root: &Path, file: &Path) -> Result<bool, String> {
        std::fs::write(file, self.text.replace('@', "")).unwrap();
        let run = |cmd| Command::new(exe).current_dir(root).arg(cmd).arg(file).output().unwrap();
        let out = run("oc-check");
        if !out.stderr.is_empty() {
            return Err(String::from_utf8_lossy(&out.stderr).into_owned());
        }
        let decision = String::from_utf8(out.stdout).unwrap();
        let decided = self.decision(out.status.code(), &decision, file)?;
        // Check the separate export path too. An exit of zero just means
        // export succeeded. Its actual validator verdict is inside the file.
        let graph = run("oc");
        let text = String::from_utf8(graph.stdout).unwrap();
        if !decided {
            if graph.status.code() == Some(3)
                && text.is_empty()
                && graph.stderr.starts_with(b"not yet ported: ")
            {
                return Ok(false);
            }
            return Err("refusal must emit no graph".into());
        }
        let verdicts: Vec<_> =
            text.lines().filter_map(|l| l.split_once("main_rows result after = ")).collect();
        let want = if self.expected().is_none() { "true." } else { "false." };
        if !graph.status.success() || verdicts.len() != 1 || verdicts[0].1 != want {
            return Err(format!("expected one graph with verdict {want}"));
        }
        if want == "false." {
            let pc = decision.split_whitespace().nth(3).unwrap();
            let report = String::from_utf8_lossy(&graph.stderr);
            if !report.starts_with(&format!("ownership: rejected at PC {pc} (")) {
                return Err(format!("PC {pc} disagrees with graph export: {report}"));
            }
        }
        Ok(true)
    }
}

// Every position can be the first write. Both spellings must accept an
// unrelated write in every index, then a write to the origin after the copy.
fn returned(rank: usize, named: bool, suffix: &str, owner: &str, other: &str) -> Vec<Probe> {
    let mut ty = "i64".to_owned();
    let mut value = "7".to_owned();
    for _ in 0..rank {
        ty = format!("[{ty}; 2]");
        value = format!("[{value}, {value}]");
    }
    let call = format!("inner({owner})");
    let view = if named { format!("    const r = {call}\n") } else { String::new() };
    let root = if named { "r" } else { &call };
    let mut group = Vec::new();
    for write in 0..=rank {
        let mut path = String::new();
        for k in 0..rank {
            let (mark, target) = if k == write { ("@", owner) } else { ("", other) };
            path.push_str(&format!("[{mark}change{suffix}(mut {target}.b)]"));
        }
        let text = format!(
            r#"struct Pair {{ a: i64, b: {ty} }}
fn inner(p: Pair) -> ref {ty} {{ p.b }}
fn change{suffix}(mut xs: {ty}) -> usize {{ xs = {value}; 0 }}
fn main() {{
    var p = Pair {{ a: 1, b: {value} }}
    var q = Pair {{ a: 2, b: {value} }}
{view}    const result = {root}{path}
    p.b = {value}
    q.b = {value}
    println("{{result}}")
}}
"#
        );
        group.push(Probe { text, functions: 3, code: "E0601" });
    }
    group
}

// #326: the parent is required across a mut-parameter alias's final
// index, and across the first computed bound of a typed reference.
fn slices(depth: usize, bound: bool) -> Vec<Probe> {
    let (setup, end, functions) = if bound {
        ("fn main() {\n    var data = Data { left: [1, 2], right: [3, 4] }\n    const source: ref Data = data", "", 2)
    } else {
        (
            "fn test(mut data: Data) {\n    ref source = data",
            "\nfn main() { var data = Data { left: [1, 2], right: [3, 4] }; test(mut data) }",
            3,
        )
    };
    let mut group = Vec::new();
    for call in ["reset(mut spare)", "@reset(mut data.right)"] {
        let rest = "[..]".repeat(depth - 1);
        let path = if bound { format!("[{call}..]{rest}[0]") } else { format!("[..]{rest}[{call}]") };
        let text = format!(
            r#"struct Data {{ left: [i64; 2], right: [i64; 2] }}
fn reset(mut xs: [i64; 2]) -> usize {{ xs = [5, 6]; 0 }}
{setup}
    var spare = [7, 8]
    println("{{source.left{path}}}")
}}{end}
"#
        );
        group.push(Probe { text, functions, code: "E0601" });
    }
    group
}

// #217: keep the same two operations and swap their order.
fn closure() -> Vec<Probe> {
    let read = r#"println("{t[0].len()}")"#;
    let mut group = Vec::new();
    for body in [format!("{read}\n    consume(take w.a)"), format!("@consume(take w.a)\n    {read}")] {
        let text = format!(
            r#"struct Wrap {{ a: [String; 2] }}
fn consume(take xs: [String; 2]) {{}}
fn main() {{
    const w = Wrap {{ a: ["abc".to_string(), "a longer string for the second element".to_string()] }}
    const tail = (x: Wrap) => x.a[1..]
    const t = tail(w)
    {body}
}}
"#
        );
        group.push(Probe { text, functions: 2, code: "E0603" });
    }
    group
}

fn verify(exe: &Path, root: &Path, scratch: &Path) {
    let file = scratch.join(format!("projection_{}.and", std::process::id()));
    let sha = std::env::var("GITHUB_SHA").unwrap_or_default();
    let suffix: String = sha.chars().filter(char::is_ascii_hexdigit).take(8).collect();
    let mut failures = Vec::new();
    let mut checked = 0;
    let mut pending = 0;
    let mut family = |name: &str, group: Vec<Probe>, required: bool| {
        let mut refused = 0;
        for probe in &group {
            match probe.check(exe, root, &file) {
                Ok(true) => checked += 1,
                Ok(false) => refused += 1,
                Err(error) => failures.push(format!("{name}: {error}\n{}", probe.text)),
            }
        }
        if refused > 0 {
            pending += refused;
            if required || refused != group.len() {
                failures.push(format!("{name}: {refused}/{} undecided", group.len()));
            } else {
                eprintln!("pending {name}: both inputs refused");
            }
        }
    };
    for n in 1..=4 {
        for named in [false, true] {
            for (owner, other) in [("p", "q"), ("q", "p")] {
                let name = format!("rank {n}, named={named}, origin={owner}");
                family(&name, returned(n, named, &suffix, owner, other), true);
            }
        }
        for bound in [false, true] {
            family(&format!("#326 depth {n}, bound={bound}"), slices(n, bound), false);
        }
    }
    family("#217 returned closure slice", closure(), false);
    std::fs::remove_file(file).unwrap();
    eprintln!("projection checks: {checked} matched, {pending} pending, {} failures", failures.len());
    assert!(failures.is_empty(), "{}", failures.join("\n"));
}
