"""Check rendered ownership MIR operands and assemble a separate Lean control module."""
import hashlib
import json
from pathlib import Path
import re

HERE = Path(__file__).resolve().parent
TRANSFER = HERE / "transfer"
CASES = json.loads((TRANSFER / "ownership_mir_cases.json").read_bytes())["cases"]
TEMPLATE = (TRANSFER / "ElementLocation.lean.inc").read_text()
FOCUS = ("trail_bad", "trail_good", "pt_or_borrow_bad", "f_or_moved_eaten_twice",
         "defer_jump_move_cont_bad", "s5k_pin_scoped_s5b_f_owned_part_used_after_move")


def check_render(case: str, text: str) -> None:
    """Check every location argument against this invocation, including both wrong PCs."""
    entry = CASES[case]
    if entry["want"] != "false":
        raise ValueError(f"{case}: expected a rejection")
    call, = re.findall(r"^  \(r_validate11 ([^\n]+)\)$", text, re.M)
    g, ifc, own, ph, rows, start, facts, main, result, after = call.split()
    for name, operand in zip(("g", "ifc", "own", "ph", "evidence", "start", "main_rows", "result", "after"),
                             (g, ifc, own, ph, rows, facts, main, result, after)):
        if not re.fullmatch(f"r_{name}[0-9]*", operand):
            raise ValueError(f"{case}: wrong {name}")
    if start != "0" or f"def r_runOgOc_{case} (_ : Unit) : Bool :=\n  (r_validate11 {call})" not in text:
        raise ValueError(f"{case}: wrong invocation")
    current = TEMPLATE.replace("r_node9_ok", "r_node11_ok")
    if current.count("r_node11_ok") != 2 or text.count(current) != 1 or "r_node9_ok" in text:
        raise ValueError(f"{case}: wrong location mode")
    fn, pc = entry["location"]
    args = f"{g} {own} {ph} {rows} {fn}"
    single = f"onlyAt {args}"
    if "second_pc" in entry:
        q = entry["second_pc"]
        pair = f"onlyAt2 {args}"
        checks = [("location", f"{pair} {pc} {q}"), ("wrongPC", f"{pair} {pc+1} {q}"),
                  ("wrongPC2", f"{pair} {pc} {q+1}"), ("singlePC1", f"{single} {pc}"),
                  ("singlePC2", f"{single} {q}")]
    else:
        checks = [("location", f"{single} {pc}"), ("wrongPC", f"{single} {pc+1}")]
    expected = [f"theorem {name} : {term} = {'true' if name == 'location' else 'false'} := by rfl"
                for name, term in checks]
    actual = [line for line in text.splitlines() if line.startswith("theorem ")
              and not line.startswith("theorem verdict :")]
    if actual != expected:
        raise ValueError(f"{case}: wrong location operands or controls")


def verify_focus(directory: Path) -> None:
    pins = (HERE / "Mode11.tsv").read_text().splitlines()[1:]
    if tuple(row.split("\t")[0] for row in pins) != FOCUS:
        raise ValueError("wrong ownership MIR selection")
    for row in pins:
        case, *expected = row.split("\t")
        mod = "OgOc_" + case
        source = (directory / (mod + ".and")).read_bytes()
        graph = (directory / (mod + ".v")).read_bytes()
        text = (directory / ("run" + mod + ".lean")).read_bytes()
        want = CASES[case]["want"]
        verdict = f"theorem verdict : r_run{mod} () = {want} := by rfl\n"
        rendered = text.removesuffix(verdict.encode())
        if [hashlib.sha256(b).hexdigest() for b in (source, graph, rendered)] != expected:
            raise ValueError(f"{case}: fixture bytes changed")
        if want == "false":
            check_render(case, rendered.decode())


def controls(directory: Path) -> str:
    """Use the stock rendering for FOCUS, before adding verdicts or after isolated replay."""
    verify_focus(directory)
    parts = ["import Engine\nopen Validator\nnamespace Legacy\n", TEMPLATE, "end Legacy\n"]
    for case, ns in zip(FOCUS[:3], ("Bad", "Good", "Pair")):
        text = (directory / f"runOgOc_{case}.lean").read_text()
        if not text.startswith("import Engine\n"):
            raise ValueError(f"{case}: missing Engine")
        parts.extend((f"namespace {ns}\n", text.removeprefix("import Engine\n"), f"end {ns}\n"))
    parts.extend(("open Bad\n", (HERE / "Mode11.lean.inc").read_text()))
    return "".join(parts)
