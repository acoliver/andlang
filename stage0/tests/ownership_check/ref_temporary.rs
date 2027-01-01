//! A `ref` bound to a temporary owns nothing to move (#373). `check`
//! reports the moves without `take` in its flow phase, which `oc-check`
//! does not run, so the candidate refuses them itself (oc_whole).
use super::check;

const TYPES: &str = "struct Name { text: String }\nimpl Name { fn into_text(take self) -> String { take self.text } }\nfn make() -> Name { Name { text: \"a\".to_string() } }\nfn eat(take n: Name) { println(n.text) }\n";

#[test]
fn a_move_out_of_a_ref_temporary_is_refused() {
    for (name, rest) in [
        ("ref_temp_bound_bad", "fn main() {\n    ref r = make()\n    const x = r\n    println(x.text)\n}\n"),
        (
            "ref_temp_exclusive_bad",
            "fn main() {\n    mut ref r = make()\n    const x = r\n    println(x.text)\n}\n",
        ),
        ("ref_temp_part_bad", "fn main() {\n    ref r = make()\n    const x = r.text\n    println(x)\n}\n"),
        (
            "ref_temp_receiver_bad",
            "fn main() {\n    ref r = make()\n    const x = r.into_text()\n    println(x)\n}\n",
        ),
        (
            "ref_temp_stored_bad",
            "fn main() {\n    ref r = make()\n    const x = [r]\n    println(x[0].text)\n}\n",
        ),
        (
            "ref_temp_returned_bad",
            "fn get() -> Name {\n    ref r = make()\n    r\n}\nfn main() { println(get().text) }\n",
        ),
    ] {
        let (_, text) = check(name, &format!("{TYPES}{rest}"));
        let last = text.trim_end().lines().last().unwrap_or_default();
        assert!(last.starts_with("GATE3\trefused\toc: a move out of a `ref` binding"), "{name}: {text}");
    }
}

#[test]
fn a_ref_temporary_may_be_read_lent_and_written() {
    for (name, rest) in [
        ("ref_temp_read_good", "fn main() {\n    ref r = make()\n    println(r.text)\n}\n"),
        ("ref_temp_copy_good", "fn main() {\n    ref r = 1\n    const x = r\n    println(\"{x}\")\n}\n"),
        (
            "ref_temp_write_good",
            "fn main() {\n    mut ref r = make()\n    r.text = \"b\".to_string()\n    println(r.text)\n}\n",
        ),
        ("ref_temp_owned_good", "fn main() {\n    const r = make()\n    eat(take r)\n}\n"),
    ] {
        let (status, text) = check(name, &format!("{TYPES}{rest}"));
        assert_eq!(status, Some(0), "{name}: {text}");
    }
}
