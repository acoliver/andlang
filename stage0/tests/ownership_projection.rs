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
        let decision = String::from_utf8(out.stdout).map_err(|e| e.to_string())?;
        if !out.stderr.is_empty() {
            return Err(String::from_utf8_lossy(&out.stderr).into_owned());
        }
        let decided = self.decision(out.status.code(), &decision, file)?;
        let graph = run("oc");
        let text = String::from_utf8(graph.stdout).map_err(|e| e.to_string())?;
        if !decided {
            if graph.status.code() == Some(3)
                && text.is_empty()
                && one_line(&graph.stderr).is_some_and(|s| s.starts_with("not yet ported: "))
            {
                return Ok(false);
            }
            return Err("refusal must emit no graph".into());
        }
        let want = if self.expected().is_none() { "true." } else { "false." };
        validate_export(graph.status.code(), &text, &graph.stderr, want, &decision)
    }
}

fn one_line(bytes: &[u8]) -> Option<&str> {
    let s = std::str::from_utf8(bytes).ok()?;
    (s.ends_with('\n') && s.lines().count() == 1).then(|| &s[..s.len() - 1])
}

fn rejection_pc(decision: &str) -> Option<&str> {
    decision.lines().last()?.split('\t').nth(2)?.strip_prefix("PC ")?.split_once(" in ").map(|(pc, _)| pc)
}

// Only the straight-line projection fixtures have this layout. A block
// with a branch or an early exit can legitimately skip PCs.
fn covers_frames(defs: &str, nodes: usize, rows: &str, rejection: Option<(usize, usize)>) -> Option<()> {
    let mut entries: Vec<usize> = defs
        .strip_prefix("((Core2.Def ")?
        .split("; ((Core2.Def ")
        .map(|def| def.strip_suffix(')')?.rsplit_once(", ")?.1.parse().ok())
        .collect::<Option<_>>()?;
    let tables = rows.split("];\n  [");
    if entries[0] != 1
        || tables.clone().count() != entries.len()
        || rejection.is_some_and(|(f, _)| f >= entries.len())
    {
        return None;
    }
    entries.push(nodes);
    for (i, (table, range)) in tables.zip(entries.windows(2)).enumerate() {
        let (start, end) = (range[0], range[1]);
        if start >= end || end > nodes {
            return None;
        }
        let stop = match rejection {
            Some((frame, pc)) if frame == i => {
                if !(start..end).contains(&pc) {
                    return None;
                }
                pc + 1
            }
            _ => end,
        };
        // A returned reference can give the same PC different origin facts.
        let mut seen = std::collections::HashSet::new();
        let mut pcs = Vec::new();
        for row in table.strip_prefix('\n')?.split(";\n") {
            if !seen.insert(row) {
                return None;
            }
            let (pc, _) = row.strip_prefix("    (")?.split_once(", ")?;
            pcs.push(pc.parse::<usize>().ok()?);
        }
        pcs.dedup();
        if pcs.into_iter().ne(start..stop) {
            return None;
        }
    }
    Some(())
}

// Check the export structure, leaving the proof to Rocq.
fn export_tables(text: &str, want: &str, rejection: Option<(usize, usize)>) -> Option<()> {
    let mut sections = text.split("\nDefinition ");
    let header = sections.next()?;
    if !header.starts_with("(* Generated by the Andlang compiler (og_rocq). *)\n")
        || !header.ends_with("Import ListNotations.\n")
        || text.matches("main_rows result after = ").count() != 1
    {
        return None;
    }
    let graph = sections.next()?.strip_prefix("g : CallGraph.program :=\n  (CallGraph.Program [")?;
    let (defs, code) = graph.split_once("]\n  (fun pc => List.nth_error [\n    (CallGraph.")?;
    let (nodes, receive) = code.split_once("] pc)\n  (fun pc => match List.nth_error [")?;
    receive.strip_suffix("] pc with Some r => r | None => None end)).")?;
    sections.next()?.strip_prefix("ifc : GraphCallback.iface := fun pc =>\n  ")?.strip_suffix("None.")?;
    sections.next()?.strip_prefix("own (pc : nat) : option (nat * nat) :=\n  ")?.strip_suffix("None.")?;
    sections.next()?.strip_prefix("ph : list (Core2.definition * nat) := [")?.strip_suffix("].")?;
    let rows = sections
        .next()?
        .strip_prefix("evidence : list (list GraphIndex.row8) := [\n  [")?
        .strip_suffix("]].")?;
    covers_frames(defs, nodes.lines().count(), rows, rejection)?;
    let footer = format!("main_rows : list GraphIndex.row8 := [\n    (0, [], [], ([], [], []))].\n\
        Definition start : Syntax.facts := [].\n\
        Definition result : Syntax.ty := (@Syntax.Unit Syntax.erased tt).\n\
        Definition after : Syntax.facts := [].\n\n\
        Example verdict :\n  GraphHandoff.validate11 g ifc own ph evidence 0 start main_rows result after = {want}\n\
        Proof. vm_compute. reflexivity. Qed.\n");
    text.strip_suffix(&footer)?;
    (sections.count() == 4).then_some(())
}

fn validate_export(
    status: Option<i32>,
    text: &str,
    stderr: &[u8],
    want: &str,
    decision: &str,
) -> Result<bool, String> {
    if status != Some(0) {
        return Err(format!("export failed: {status:?}"));
    }
    let rejection = if want == "true." {
        if !stderr.is_empty() {
            return Err("acceptance has stderr".into());
        }
        None
    } else {
        let pc = rejection_pc(decision).ok_or("missing rejection PC")?;
        let report = one_line(stderr).ok_or("rejection report must be one line")?;
        let prefix = format!("ownership: rejected at PC {pc} (function ");
        let frame = report
            .strip_prefix(&prefix)
            .and_then(|s| s.strip_suffix(')'))
            .and_then(|s| s.parse().ok())
            .ok_or("inconsistent rejection report")?;
        Some((frame, pc.parse().map_err(|_| "invalid PC")?))
    };
    export_tables(text, want, rejection).ok_or("incomplete or ambiguous ownership export")?;
    Ok(true)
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
        (
            "fn main() {\n    var data = Data { left: [1, 2], right: [3, 4] }\n    const source: ref Data = data",
            "",
            2,
        )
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
            family(&format!("#326 depth {n}, bound={bound}"), slices(n, bound), true);
        }
    }
    family("#217 returned closure slice", closure(), true);
    std::fs::remove_file(file).unwrap();
    eprintln!("projection checks: {checked} matched, {pending} pending, {} failures", failures.len());
    assert!(failures.is_empty(), "{}", failures.join("\n"));
}

#[cfg(test)]
#[test]
fn export_protocol_rejects_mutated_real_output() {
    let exe = fixtures::build_stage1("andlang-protocol-fixture");
    let scratch = Path::new(env!("CARGO_TARGET_TMPDIR"));
    let file = scratch.join("protocol_fixture.and");
    std::fs::write(&file, "fn main() {\n    var s = \"a\".to_string()\n    const r = s.as_str()\n    s.clear()\n    println(r)\n}\n").unwrap();
    let run = |command: &str| {
        Command::new(&exe).current_dir(fixtures::root()).arg(command).arg(&file).output().unwrap()
    };
    let checked = run("oc-check");
    let decision = String::from_utf8(checked.stdout).unwrap();
    let exported = run("oc");
    let text = String::from_utf8(exported.stdout).unwrap();
    validate_export(exported.status.code(), &text, &exported.stderr, "false.", &decision)
        .unwrap_or_else(|error| panic!("{error}"));
    let pc = rejection_pc(&decision).unwrap();
    for changed in [
        "main_rows result after = false.".to_owned(),
        text[..text.len() / 2].to_owned(),
        text.replace("(CallGraph.Program", "(missing"),
        text.replace("GraphHandoff.validate11", "absent"),
        text.replace("(0, [], [], ([], [], []))", ""),
        format!("{text}{text}"),
        text.replace("Definition evidence :", "Definition omitted :"),
        text.replace("result after = false.", "result after = true."),
    ] {
        assert!(validate_export(Some(0), &changed, &exported.stderr, "false.", &decision).is_err());
    }
    let report = String::from_utf8_lossy(&exported.stderr);
    let wrong = report.replacen(pc, "999", 1);
    assert!(validate_export(Some(0), &text, wrong.as_bytes(), "false.", &decision).is_err());
    let frame = format!("ownership: rejected at PC {pc} (function 999)\n");
    assert!(validate_export(Some(0), &text, frame.as_bytes(), "false.", &decision).is_err());
    let contradictory = format!("{report}contradiction\n");
    assert!(validate_export(Some(0), &text, contradictory.as_bytes(), "false.", &decision).is_err());
    std::fs::write(&file, "fn main() {}\n").unwrap();
    let accepted = run("oc");
    let accepted_text = String::from_utf8(accepted.stdout).unwrap();
    assert!(
        validate_export(accepted.status.code(), &accepted_text, &accepted.stderr, "true.", &decision).is_ok()
    );
    assert!(validate_export(accepted.status.code(), &accepted_text, b"contradiction\n", "true.", &decision)
        .is_err());
}

#[test]
fn straight_line_exports_need_every_reached_pc() {
    let exe = fixtures::build_stage1("andlang-row-fixture");
    let file = Path::new(env!("CARGO_TARGET_TMPDIR")).join(format!("rows_{}.and", std::process::id()));
    std::fs::write(&file, &slices(1, true)[0].text).unwrap();
    let output = Command::new(exe).current_dir(fixtures::root()).arg("oc").arg(&file).output().unwrap();
    let text = String::from_utf8(output.stdout).unwrap();
    validate_export(output.status.code(), &text, &output.stderr, "true.", "").unwrap();
    let (_, evidence) = text.split_once("Definition evidence :").unwrap();
    for pc in [1, 2] {
        let prefix = format!("    ({pc}, ");
        let row = evidence.lines().find(|line| line.starts_with(&prefix)).unwrap();
        let removed = text.replacen(&format!("{row}\n"), "", 1);
        let changed = text.replacen(&prefix, "    (999, ", 1);
        for bad in [removed, changed] {
            assert_ne!(bad, text);
            assert!(validate_export(Some(0), &bad, b"", "true.", "").is_err(), "PC {pc}");
        }
    }
}
