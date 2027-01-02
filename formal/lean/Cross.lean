import Pilot.Move
open Pilot.Ownership
/- A projection of the compiler's constructor-only row dump. Decode the
   complete Fact tree per slot, without using the expected graph verdict. -/
def parseTree (s : String) : IO Fact := do
  let words := (((s.replace "(" "").replace ")" "").replace " Syntax.bit" "").splitOn " "
  let mut bits : List Bool := []
  let mut stack : List Fact := []
  for tok in words.reverse do
    match tok with
    | "true" | "false" => bits := (tok == "true") :: bits
    | "@Syntax.Int" | "@Syntax.Unit" =>
      let b::bs := bits | throw (IO.userError "missing bit")
      bits := bs
      stack := (if tok == "@Syntax.Int" then Fact.int b else Fact.unit b) :: stack
    | "@Syntax.Record" =>
      let l::r::xs := stack | throw (IO.userError "malformed record")
      stack := Fact.pair l r :: xs
    | _ => throw (IO.userError s!"unexpected node: {tok}")
  let [t] := stack | throw (IO.userError "not one tree")
  if !bits.isEmpty then throw (IO.userError "unused bits")
  return t

def main (files : List String) : IO Unit := do
  if files.isEmpty then throw (IO.userError "empty projection")
  let mut n := 0
  let mut k := 0
  for file in files do
    let mut results : Array String := #[]
    let src ← IO.FS.readFile file
    let [_,table] := src.splitOn "Definition evidence :" | throw (IO.userError file)
    for line in table.splitOn "\n" do
      let s := line.trim
      if !s.startsWith "(" then continue
      let (pc::tail) := (s.drop 1).splitOn ", [" | throw (IO.userError s)
      if pc.toNat?.isNone || tail.isEmpty then throw (IO.userError s)
      let cells := (tail.head!.splitOn "]").head!
      let mut row := #[]
      if !cells.isEmpty then
        for cell in cells.splitOn "; " do
          let t ← parseTree cell
          row := row.push (toString t.ready)
          k := k+1
      results := results.push ("(" ++ pc ++ ", [" ++ String.intercalate "; " row.toList ++ "])")
      n := n+1
    if results.isEmpty then throw (IO.userError s!"no rows for {file}")
    IO.println ("[" ++ String.intercalate "; " results.toList ++ "]")
  IO.eprintln s!"{files.length} graphs, {n} rows, {k} slot readiness checks"
