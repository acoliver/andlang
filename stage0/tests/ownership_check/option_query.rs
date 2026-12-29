//! A resolved borrowed tag query must consume just the discriminant.
use super::{check, decide};

const READ: &str = r#"fn read(x: String) -> str? { println("effect"); Some(x.as_str()) }
fn main() {
    var x = String.from("a")
    const yes = read(x).is_some()
    x = String.from("b")
    println("{yes}")
}
"#;

#[test]
fn scoped_receiver_is_called_once_and_the_boolean_has_the_right_polarity() {
    for (method, yes, no) in [("is_some", 1, 0), ("is_none", 0, 1)] {
        let src = READ.replace("is_some", method);
        let name = format!("tag_{method}");
        assert_eq!(check(&name, &src).0, Some(0));
        let (status, graph) = decide("oc", &name, &src);
        assert_eq!(status, Some(0), "{graph}");
        let body = graph.split_once("(fun pc => List.nth_error [").unwrap().1.split_once("] pc)").unwrap().0;
        let nodes: Vec<_> = body.trim().lines().collect();
        assert_eq!(body.matches("Core2.Call 0 ").count(), 1, "{body}");
        assert!(nodes[9].contains("Record Syntax.carrier (@Syntax.Int Syntax.carrier (1)%Z)"));
        assert!(nodes[9].contains("CallGraph.Hand"));
        for (pc, edge) in [
            (20, "Open Exit.Block 21"),
            (22, "Open Exit.Block 23"),
            (23, "FallTo 24"),
            (25, "FallTo 28"),
            (27, "FallTo 28"),
            (29, "FallTo 30"),
        ] {
            assert!(nodes[pc].contains(edge), "{body}");
        }
        assert!(nodes[19].contains("Core2.Call 0 [(Core2.Lend (Syntax.Owner (0, [])))]) (CallGraph.BindScoped (CallGraph.Store (Syntax.Owner (3, [])) 20)"),"{body}");
        assert!(
            nodes[21].contains("CopyInt (Syntax.Owner (3, [Syntax.Fst])))) (CallGraph.Test 22 26)"),
            "{body}"
        );
        for (pc, val) in [(24, yes), (26, no)] {
            assert!(
                nodes[pc].contains(&format!(
                    "Int Syntax.carrier ({val})%Z))) (CallGraph.Store (Syntax.Owner (2, []))"
                )),
                "{method}: {body}"
            );
        }
        assert!(nodes[28].contains("EndChild 29"), "{body}");
        assert!(nodes[30].contains("Move (2, []))) (CallGraph.Store (Syntax.Owner (1, []))"), "{body}");
        assert!(nodes[33].contains("Store (Syntax.Owner (0, []))"), "{body}");
    }
}

#[test]
fn query_ends_only_its_own_loan() {
    let src = READ.replace("    const yes", "    const alias = x.as_str()\n    const yes");
    let live = src.replace("    println(\"{yes}\")", "    println(alias)\n    println(\"{yes}\")");
    let last = src.replace("    x = String", "    println(alias)\n    x = String");
    let (code, msg) = check("query_live", &live);
    assert_eq!(code, Some(1), "{msg}");
    assert!(msg.trim().ends_with("occ_query_live.and:6:9\tE0603"), "{msg}");
    assert_eq!(check("query_last", &last).0, Some(0));
}

#[test]
fn a_user_method_with_the_same_name_is_a_call() {
    let src = r#"struct Flag { n: i64 }
impl Flag { fn is_none(self) -> bool { println("method"); self.n == 1 } }
fn main() { const flag = Flag { n: 1 }; const b = flag.is_none(); println("{b}") }
"#;
    assert_eq!(check("query_user", src).0, Some(0));
    let (code, mir) = decide("oc-mir", "query_user", src);
    assert_eq!(code, Some(0), "{mir}");
    assert_eq!(mir.matches("call f1(lend s0)").count(), 1, "{mir}");
}
