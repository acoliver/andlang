import Std
/- Translate a restricted subset of the Rocq exporters' grammar. There is
   no fallback for unknown constructors, missing records or proof holes. -/

def ensure (b : Bool) (msg : String) : IO Unit :=
  if b then pure () else throw (IO.userError msg)

def stripComments (src : String) : IO String := do
  let pieces := src.splitOn "(*"
  let mut out := pieces.head!
  for p in pieces.drop 1 do
    match p.splitOn "*)" with
    | [_, tail] => out := out ++ " " ++ tail
    | _ => throw (IO.userError "nested or unclosed comment")
  return out

def digits (s : String) := !s.isEmpty && s.toList.all Char.isDigit

def codeWords := ["Code", "Block", "Load", "GetSrc", "Store", "Len", "ByteAt",
  "Gt","Ge","Lt","Eq","Ne","Not","ContractsOn","CallEnsures","CallTextEnsures",
  "Le","AddUsize","SubUsize","ConstUsize","ConstBool","CallLinked","CallSelf",
  "Goto","Branch","Ret","ContractFail","RequiresFail","true","false"]

def symbols (s : String) (allowed : List String) : IO String := do
  let mut out := ""
  let mut word := ""
  for c in (s ++ " ").toList do
    if c.isAlphanum || c == '_' then word := word.push c
    else
      ensure (c.isWhitespace || "();[]".toList.contains c) s!"unknown punctuation {c}"
      if !word.isEmpty then
        ensure (digits word || allowed.contains word) s!"unsupported token {word}"
        out := out ++ (match word with
          | "Code" => "Code.mk"
          | "Block" => "Block.mk"
          | "true" | "false" => word
          | _ => if codeWords.contains word then "." ++ word else word)
        word := ""
      out := out.push (if c == ';' then ',' else c)
  return out

def names := ["byte_is", "byte_is_ensures_0", "same_bytes", "bytes_at", "bytes_at_ensures_0"]

def emitCode (dir : String) : IO String := do
  let mut out := "import Pilot.Machine\nnamespace Pilot\n"
  let mut seen := #[]
  for file in ["ByteIsCore", "SameBytesCore", "BytesAtCore"] do
    let src ← stripComments (← IO.FS.readFile (dir ++ "/" ++ file ++ ".v"))
    for decl in (src.splitOn "Definition ").drop 1 do
      match decl.splitOn " : code :=" with
      | [name, body] =>
        ensure (names.contains name) s!"unexpected declaration {name}"
        match body.splitOn "." with
        | [term, rest] =>
          ensure rest.trim.isEmpty s!"trailing material after {name}"
          let code ← symbols term codeWords
          out := out ++ s!"def {name} : Code := {code}\n"
          seen := seen.push name
        | _ => throw (IO.userError s!"bad end of {name}")
      | _ => ensure (decl.contains ':' && (decl.splitOn " : Prop :=").length == 2) "unknown declaration type"
  ensure (seen.toList == names) "code inventory changed"
  return out ++ "end Pilot\n"

def runs := ["body_run","predicate_run","bytes_at_run","bytes_at_predicate_run"]

def emitObserved (dir : String) : IO String := do
  let text ← stripComments (← IO.FS.readFile (dir ++ "/ObservedCalls.v"))
  let mut out := "import Pilot.Generated\nnamespace Pilot\nset_option maxRecDepth 8192\nset_option maxHeartbeats 4000000\n"
  let mut tally := [0,0,0,0]
  for exampleText in (text.splitOn "Example ").drop 1 do
    let id := (exampleText.splitOn " :").head!.trim
    if id.endsWith "_entries" then continue
    ensure (id.toList.all fun c => c.isAlphanum || c == '_') "bad example name"
    let claim := ((exampleText.splitOn ".").head!.splitOn ":").getLast!.trim
    match claim.splitOn " = Returned " with
    | [term,b] =>
      let runner := (term.splitOn " ").head!
      ensure (runs.contains runner && ["true","false"].contains b) s!"unsupported observation {id}"
      let goal ← symbols term (names ++ runs ++ ["true","false"])
      tally := (tally.zip runs).map fun (n,r) => if r == runner then n+1 else n
      out := out ++ s!"theorem {id} : {goal} = .returned {b} := by rfl\n"
    | _ => throw (IO.userError s!"unknown observation {id}")
  ensure (tally == [10,20,10,20]) s!"observation inventory changed: {tally}"
  return out ++ "end Pilot\n"

-- A syntax-directed rewrite for the small first-order part of Syntax.v.
-- Preserve constructor names, recursion and the order of the conflict tests.
def emitLoans (file : String) : IO String := do
  let src ← stripComments (← IO.FS.readFile file)
  let mut out := "import Std\nnamespace Pilot.Ownership\n"
  let mut seen := #[]
  let expected := ["field","path","place","path_overlap","overlaps","mode","loans",
    "access","intent","clear_of","select_loan","may_use","resolve","borrow_intent"]
  for raw in src.splitOn ".\n" do
    let s := raw.trim
    let words := s.splitOn " "
    if !["Inductive","Fixpoint","Definition"].contains words.head! then continue
    let name := words[1]!
    if !expected.contains name then continue
    seen := seen.push name
    let mut t := s
    for (a,b) in [
      ("Inductive ", "inductive "), ("Fixpoint ", "def "), ("Definition ", "def "),
      ("(nat * path)%type", "Nat × path"), ("list ", "List "), (" * ", " × "),
      (": nat", ": Nat"), ("option ", "Option "), (": bool", ": Bool"),
      ("Nat.eqb (fst p) (fst q)", "(p.1 == q.1)"), ("(snd p)", "p.2"), ("(snd q)", "q.2"),
      ("forallb (fun '(m, q) =>", "L.all fun (m, q) =>"), ("end) L", ""),
      ("negb (overlaps p q)", "!(overlaps p q)"), ("| O,", "| 0,"),
      ("| S n',", "| n'+1,"), ("Some ", "some "), ("None", "none"),
      (" in\n          if", "\n          if"), (" end", "")] do
      t := t.replace a b
    if ["path", "place", "loans"].contains name then t := t.replace "def " "abbrev "
    t := (t.replace "with Change," "with | Change,").replace "with Shared" "with | Shared"
    if words.head! == "Inductive" then
      t := (t.replace " := " " where\n  | ") ++ "\n  deriving DecidableEq, Repr\nopen " ++ name
    out := out ++ t.trim ++ "\n\n"
  ensure (seen.toList == expected) "Syntax.v declaration inventory changed"
  return out ++ "end Pilot.Ownership\n"

def main (args : List String) : IO Unit := do
  let dir := args.headD "../pilot"
  let code ← emitCode dir
  let observations ← emitObserved dir
  let loans ← emitLoans "../theories/Syntax.v"
  -- The declaration inventory needs this module even before the first build.
  ensure ((← IO.FS.readFile "Pilot/Loans.lean") == loans) "stale Pilot/Loans.lean"
  IO.FS.writeFile "Pilot/Generated.lean" code
  IO.FS.writeFile "Pilot/Observed.lean" observations
