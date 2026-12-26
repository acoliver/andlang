import Pilot.BackfillGraphIndex

set_option autoImplicit false
namespace Core0.GraphIndex.Controls
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphJobs GraphNames GraphNested
open GraphView.Controls (graph pick view init)
open GraphLoop.Controls (loop it A B)
open CallCases (run never)

private def d := mainD intTy
private def x : place := (0,[])
private def shared := sbind no_names 4 (.loc x) [.Snd]
private def writer := swriters no_names [⟨4,x,[.Snd]⟩]
private def row (q : Nat) (nm : snm) (ls : List LJ := []) : Row8 := (((q,init),ls),nm)
private def yes : Kont := fun _ _ => true
private def no : Kont := fun _ _ => false
private def single (a : Node) : Program := ⟨[], fun _ => some a, fun _ => none⟩
private def check (a : Node) (rows : List Row8) (r : Row8) := node8Ok (single a) d rows yes r
private def lit (z : Int) := Core2.Expression.atom (.lit (.int z))

theorem exactRow :
    let js : List LJ := [(it,[.hook 2,.touch 4])]
    let rows := [row 0 no_names,row 1 shared js]
    present8 rows 1 init js shared = true ∧ present8 rows 2 init js shared = false ∧
    present8 rows 1 [.record (.int true) (.int false)] js shared = false ∧
    present8 rows 1 init [(it,[.touch 4,.hook 2])] shared = false ∧
    present8 rows 1 init [(.lHidden,[.hook 2,.touch 4])] shared = false ∧
    present8 rows 1 init js ((sact shared,[]),[]) = false ∧
    present8 rows 1 init js writer = false ∧
    present8 [row 1 writer] 1 init [] (swriters no_names [⟨4,x,[.Fst]⟩]) = false :=
  ⟨rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl⟩

theorem unsupportedJob :
    let js : List LJ := [(it,[.watchMut 4 x [.Snd]])]
    row 1 shared js ∈ [row 1 shared js] ∧ present8 [row 1 shared js] 1 init js shared = false :=
  ⟨List.Mem.head _,rfl⟩

theorem selection :
    let start := row 0 no_names
    let s := Node.eval (lit 1) (.indexInto 4 x 1)
    let w := Node.eval (lit 1) (.indexMut 4 x 1)
    check s [row 1 shared] start = true ∧ check s [row 1 writer] start = false ∧
    check w [row 1 writer] start = true ∧ check w [row 1 shared] start = false ∧
    check s [] start = false ∧ check w [] start = false ∧
    check s [row 1 shared] (row 0 writer) = false ∧ check w [row 1 writer] (row 0 shared) = false ∧
    check w [row 1 writer] (((0,[.record (.int false) (.int true)]),[]),no_names) = false :=
  ⟨rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl⟩

theorem indexBoundary :
    let s := Sink.indexInto 4 x 1
    let w := Sink.indexMut 4 x 1
    let r := row 0 no_names
    check (.eval (lit 2) s) [] r = true ∧ check (.eval (lit 100) w) [] r = true ∧
    check (.eval (lit 2) w) [] (row 0 shared) = false ∧
    check (.eval (lit 2) s) [] (row 0 writer) = false ∧
    check (.eval (lit 2) s) [] (((0,[]),[]),no_names) = false ∧
    check (.eval (lit 2) s) [] (((0,[.int false]),[]),no_names) = true ∧
    check (.eval (lit (-1)) s) [row 1 (sbind no_names 4 (.loc x) [.Fst])] r = false ∧
    check (.eval (lit (-1)) w) [] r = false ∧
    check (.eval (.atom (.lit (.unit ()))) s) [] r = false ∧
    check (.eval (.atom (.copyInt (.Owner (0,[.Snd])))) w) [row 1 writer] r = false ∧
    check (.eval (.call 0 []) s) [] r = false := ⟨rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl⟩

private def indexed (z : Int) (mutb : Bool) : Program :=
  let k := if mutb then Sink.indexMut 4 x 1 else .indexInto 4 x 1
  let read := if mutb then Node.readMut 4 .give else .readNamed 4 .give
  ⟨[],[Node.eval (lit z) k,read].get?,fun _ => none⟩

theorem outcomes :
    let M := [occupied (.record (.int 3) (.int 7))]
    run (indexed 1 false) never M = some (.done (.int 7) M []) ∧
    run (indexed 0 true) never M = some (.done (.int 3) M []) ∧
    run (indexed 2 false) never M = some (.aborted (.badIndex 2 2) M []) ∧
    run (indexed 9 true) never M = some (.aborted (.badIndex 9 2) M []) ∧
    run (indexed (-1) false) never M = some .wrong ∧ run (indexed (-1) true) never M = some .wrong ∧
    run (indexed 2 true) never [] = some .wrong ∧
    run (indexed 1 false) never [emptyCells intTy] = some (.aborted (.badIndex 1 1) [emptyCells intTy] []) ∧
    run (indexed 0 false) never [emptyCells intTy] = some .wrong :=
  ⟨rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl⟩

theorem reads :
    let blocked := swriters writer [⟨4,x,[.Snd]⟩,⟨5,x,[.Fst]⟩]
    check (.readNamed 4 .give) [] (row 0 shared) = true ∧
    check (.readNamed 4 .give) [] (row 0 writer) = false ∧
    check (.readMut 4 (.ignore 1)) [row 1 writer] (row 0 writer) = true ∧
    check (.readMut 4 (.ignore 1)) [row 1 no_names] (row 0 writer) = false ∧
    check (.readMut 4 .give) [] (row 0 shared) = false ∧
    check (.readMut 4 .give) [] (row 0 blocked) = false ∧
    check (.readMut 4 (.store (.Owner (0,[.Fst])) 1)) [row 1 writer] (row 0 writer) = false ∧
    check (.eval (.atom (.copyInt (.Owner (0,[.Snd])))) .give) [] (row 0 writer) = false :=
  ⟨rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl⟩

theorem branches :
    let a := Node.eval (lit 0) (.test 1 2)
    let r := row 0 shared
    let rows := [row 1 shared,row 2 shared]
    check a rows r = true ∧ check a [row 1 shared] r = false ∧ check a [row 2 shared] r = false ∧
    check (.eval (.atom (.lit (.unit ()))) (.test 1 2)) rows r = false ∧
    check (.eval (lit 1) (.store (.Owner (0,[.Fst])) 1)) rows r = false ∧
    check (.eval (lit 1) .hand) rows r = false ∧ check (.eval (lit 1) (.bindView 1)) rows r = false ∧
    check (.eval (lit 1) (.carry 0 0 .give)) rows r = false ∧
    check (.applyCallback [] .give) rows r = false ∧ node8Ok graph d [] yes (row 99 no_names) = false :=
  ⟨rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl⟩

theorem unwinding :
    let rows : List Row8 := [(((7,B),[]),no_names),(((1,A),[]),no_names)]
    let go := unw8 loop d rows no
    let lock := sbind no_names 3 (.loc (1,[])) []
    go [(it,[])] no_names A .wAgain = true ∧
    go [(.lHidden,[]),(it,[])] no_names A (.wBreak intTy) = true ∧
    go [(it,[])] lock A (.wBreak intTy) = false ∧
    go [(it,[.last 3])] lock A (.wBreak intTy) = true ∧
    go [(.lOpen (.iter 1 9),[])] no_names A (.wBreak intTy) = false ∧
    go [(it,[])] no_names A (.wBreak (.unit ())) = false ∧
    go [(it,[.raise])] lock A (.wReturn intTy) = true ∧
    go [(it,[.assert false,.last 9])] lock A (.wFall 8) = true ∧
    go [(it,[.lastMut 9,.raise])] lock A (.wFall 8) = false ∧
    go [] no_names A .wAgain = false ∧ go [] no_names A (.wReturn intTy) = false ∧
    go [(it,[.last 3])] lock A (.wFall 1) = true := ⟨rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl⟩

theorem regions :
    let child := GraphLoop.Controls.kid
    let r := row 0 no_names
    let rows := [row 1 no_names [(child,[])]]
    let endRows := [row 1 no_names [(.lHidden,[])]]
    check (.borrow .Exclusive (.Owner x) 1) rows r = true ∧
    check (.borrow .Exclusive (.Owner x) 1) [row 1 shared [(child,[])]] (row 0 shared) = false ∧
    check (.endChild 1) endRows (row 0 no_names [(child,[])]) = true ∧
    check (.endChild 1) endRows (row 0 no_names [(child,[.hook 0])]) = false ∧
    check (.openRegion (.iter 1 8) 1) [row 1 shared [(it,[])]] (row 0 shared) = true ∧
    check (.perform (.watch 4 x [.Snd]) 1) [row 1 shared] r = true ∧
    check (.perform (.retireLocal 0) 1) [] r = false ∧
    check (.defer [.hook 2] 1) [row 1 shared [(it,[.hook 2,.hook 3])]] (row 0 shared [(it,[.hook 3])]) = true ∧
    check (.declare 0 1) [row 1 shared [(it,[.hook 3,.retireLocal 0])]] (row 0 shared [(it,[.hook 3])]) = true ∧
    check (.declare 0 1) [] r = false ∧ check (.defer [] 1) [] r = false :=
  ⟨rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl⟩

theorem views :
    let l := row 2 no_names [(view .Fst,[])]
    let r := row 2 no_names [(view .Snd,[])]
    let a := row 1 no_names
    let both := [l,r]
    node8Ok graph d both no a = true ∧ node8Ok graph d [l] no a = false ∧
    node8Ok graph d [r] no a = false ∧
    node8Ok graph d [row 2 shared [(view .Fst,[])],row 2 shared [(view .Snd,[])]] no (row 1 shared) = false ∧
    node8Ok graph pick [] no (row 5 no_names) = true ∧ node8Ok graph d [] no (row 5 no_names) = false ∧
    node8Ok graph pick [] no (row 5 no_names [(it,[.inspect (.lit (.int 0))])]) = false ∧
    viewCall8 graph d both [] no_names init 0 [] 2 = false ∧
    viewCall8 graph d both [] no_names init 1 [.lend (.Owner x)] 2 = false ∧
    viewCont8 both [] no_names pick [] init 2 = false ∧ viewCont8 both [] no_names d [] init 2 = false :=
  ⟨rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl⟩

theorem jobFailures :
    let go := unw8 loop d [] no
    go [(it,[.last 9,.raise])] no_names A (.wFall 8) = true ∧
    go [(it,[.alias 1 9,.raise])] no_names A (.wFall 8) = false ∧
    go [(it,[.raise,.lastMut 9])] no_names A (.wFall 8) = true ∧
    go [(it,[.hook 1])] no_names A (.wFall 8) = false ∧
    run (single (.perform .raise 1)) never [] = some (.aborted .explicit [] []) ∧
    run (single (.perform (.assert false) 1)) never [] = some (.aborted .assertion [] []) ∧
    run (single (.perform (.lastMut 9) 1)) never [] = some .wrong := ⟨rfl,rfl,rfl,rfl,rfl,rfl,rfl⟩

theorem layers :
    let read := Core2.Expression.atom (.move (0,[.Snd]))
    let take := CallCases.descriptor [(.byTake,intTy)] (.owned intTy)
    let g : Program := ⟨[(take,1)],fun _ => none,fun _ => none⟩
    let call := Core2.Expression.call 0 [.takeMove (0,[.Snd])]
    eval8 g d [] [] [] init (.atom (.copyInt (.Owner (0,[.Snd])))) yes = true ∧
    eval8 g d [] [] [[]] init (.atom (.copyInt (.Owner (0,[.Snd])))) yes = false ∧
    eval8 g d [] [] [[]] init read yes = true ∧
    eval8 g d [] (nl writer) [[]] init read yes = false ∧
    eval8 g d [] [] [nl writer] init read yes = false ∧
    eval8 g d [] [] [] init call yes = true ∧ eval8 g d [] (nl writer) [] init call yes = false ∧
    eval8 g d [] [] [] init call no = false ∧
    check (.perform .raise 1) [] (row 0 no_names [(.lChild .Shared (.param 2 [])
      ⟨[],.param 2 []⟩ [],[])]) = false ∧
    check (.eval (lit 2) (.indexInto 4 x 1)) [] (row 0 no_names [(GraphLoop.Controls.kid,[])]) = false :=
  by
    simp only [eval8,GraphRegion.eval5Atom,GraphRegion.eval5Call]
    exact ⟨rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl⟩

end Core0.GraphIndex.Controls
