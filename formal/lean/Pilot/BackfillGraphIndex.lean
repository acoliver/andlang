import Pilot.BackfillGraphLoopMain
import Pilot.BackfillGraphNamesTop

set_option autoImplicit false
namespace Core0.GraphIndex
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNested GraphScope GraphRegion GraphView GraphJobs GraphNames
open Core1 (originIndices subplace)
open Core2 (Definition Expression Argument)

abbrev Row8 := GraphJobs.Row7 × snm

def present8 (rows : List Row8) (q : Nat) (G : Facts) (ls : List LJ) (nm : snm) : Bool :=
  rows.any fun r => r.1.1.1 == q && factsEqB r.1.1.2 G && listEqb ljEqb r.1.2 ls && snm_eqb r.2 nm

theorem present8In (rows : List Row8) (q : Nat) (G : Facts) (ls : List LJ) (nm : snm)
    (h : present8 rows q G ls nm = true) : (((q,G),ls),nm) ∈ rows := by
  obtain ⟨⟨⟨⟨pc,F⟩,levels⟩,names⟩,mem,eq⟩ := List.any_eq_true.mp h
  simp only [Bool.and_eq_true,beq_iff_eq] at eq
  rw [eq.1.1.1,factsEqBSpec _ _ eq.1.1.2,listEqbSpec _ ljEqbSpec _ _ eq.1.2,
    snm_eqb_spec _ _ eq.2] at mem
  exact mem

-- Nested arguments inherit the name locks outside all reservation layers.
def eval8 (g : Program) (d0 : Definition) (ls : List Level) (N : List (mode × Source))
    (Ss : Layers) (G : Facts) (e : Expression) (K : Kont) : Bool :=
  match Ss, e with
  | [], .atom a => match top_atom d0 ls N G a with
    | some (t,H) => K t H
    | none => false
  | _, _ => eval5 g d0 ls (Ss ++ [N]) G e K

def unw8 (g : Program) (d0 : Definition) (rows : List Row8) (give : Kont) (ls : List LJ)
    (nm : snm) (G : Facts) (w : SWhy) : Bool :=
  match ls with
  | [] => match w with
    | .wReturn t => give t G
    | .wView n fs => viewOk d0 n fs
    | _ => false
  | (l,js) :: r => jobs8 d0 (ls.map Prod.fst) (isView w) js nm G fun nm' H =>
    match w, bnd l with
    | .wFall q, _ => present8 rows q H r nm'
    | .wAgain, .iter h _ => present8 rows h H r nm'
    | .wBreak t, .iter _ dest => match g.receive dest with
      | some (a,q) => match top_write d0 (r.map Prod.fst) (nl nm') H a t with
        | some F => present8 rows q F r nm'
        | none => false
      | none => false
    | _, _ => unw8 g d0 rows give r nm' H w

def sink8 (g : Program) (d0 : Definition) (rows : List Row8) (give : Kont) (ls : List LJ)
    (nm : snm) (k : Sink) (t : Ty) (G : Facts) : Bool :=
  match k with
  | .ignore q => present8 rows q G ls nm
  | .store a q => match top_write d0 (ls.map Prod.fst) (nl nm) G a t with
    | some H => present8 rows q H ls nm
    | none => false
  | .test y n => shapeEq t intTy && present8 rows y G ls nm && present8 rows n G ls nm
  | .give => unw8 g d0 rows give ls nm G (.wReturn t)
  | .leave => unw8 g d0 rows give ls nm G (.wBreak t)
  | _ => false

-- An out-of-bounds selection terminates in BadIndex, with no successor row.
def selCheck (d0 : Definition) (rows : List Row8) (ls : List LJ) (nm : snm) (G : Facts)
    (mutb : Bool) (n : Nat) (p : place) (q zN : Nat) (t : Ty) : Bool :=
  if zN < (elements t).length then
    match (elements t)[zN]? with
    | some fs => jobs8 d0 (ls.map Prod.fst) false
        [if mutb then .watchMut n p fs else .watch n p fs] nm G
        (fun names H => present8 rows q H ls names)
    | none => false
  else true

def idxCheck (d0 : Definition) (rows : List Row8) (ls : List LJ) (nm : snm) (G : Facts)
    (mutb : Bool) (n : Nat) (p : place) (q : Nat) (z : Int) : Bool :=
  let m : mode := if mutb then .Exclusive else .Shared
  decide (0 ≤ z) && match sauth d0 (ls.map Prod.fst) m (.Owner p) with
  | some _ => nclear m (.loc p) (nl nm) && match get G p with
    | some x => selCheck d0 rows ls nm G mutb n p q z.toNat (shape x)
    | none => false
  | none => false

def viewCont8 (rows : List Row8) (ls : List LJ) (nm : snm) (d : Definition)
    (gsym : List (Option GraphScope.Plan)) (G : Facts) (q : Nat) : Bool :=
  match d.returns with
  | .view m t o =>
    let ns := originIndices d.parameters o
    match viewFootprint gsym m ns with
    | some fp => ns.all fun n =>
      match d.parameters[n]?, gsym[n]? with
      | some (_,input), some (some ((_,sn),chn)) =>
        (pathsOf input).all fun fs =>
          !(selectorB d.parameters m t o n fs) ||
            present8 rows q G ((.lChild m (sext sn fs) chn fp,[]) :: ls) nm
      | _, _ => false
    | none => false
  | .owned _ | .scopedTree _ _ => false

def finV8 (d0 : Definition) (rows : List Row8) (ls : List LJ) (nm : snm) (d : Definition)
    (gsym : List (Option GraphScope.Plan)) (q : Nat) (G : Facts) : Bool :=
  ready5 d0 (ls.map Prod.fst) [nl nm] d gsym G && viewCont8 rows ls nm d gsym G q

def viewCall8 (g : Program) (d0 : Definition) (rows : List Row8) (ls : List LJ) (nm : snm)
    (G : Facts) (fn : Nat) (args : List Argument) (q : Nat) : Bool :=
  let levels := ls.map Prod.fst
  match g.functions[fn]? with
  | some (d,_) => match d.returns with
    | .view .. => validOriginB d.parameters d.returns &&
      match symReserve3 d0 levels true [] d.parameters (args.map plain) with
      | some (L,gsym) => ready5 d0 levels [nl nm] d gsym G &&
        args5 (eval5 g d0 levels [L,nl nm]) d0 levels [L,nl nm] d.parameters args G
          (finV8 d0 rows ls nm d gsym q)
      | none => false
    | _ => false
  | none => false

def node8Ok (g : Program) (d0 : Definition) (rows : List Row8) (give : Kont) (r : Row8) : Bool :=
  let (((pc,G),ls),nm) := r
  let levels := ls.map Prod.fst
  let N := nl nm
  wflb d0 levels && match g.code pc with
  | some (.eval e k) => match k with
    | .bindView q => match e with
      | .call fn args => viewCall8 g d0 rows ls nm G fn args q
      | .atom _ => false
    | .indexInto n p q => match e with
      | .atom (.lit (.int z)) => idxCheck d0 rows ls nm G false n p q z
      | _ => false
    | .indexMut n p q => match e with
      | .atom (.lit (.int z)) => idxCheck d0 rows ls nm G true n p q z
      | _ => false
    | _ => publicSink k && eval8 g d0 levels N [] G e (sink8 g d0 rows give ls nm k)
  | some (.readNamed n k) => match snamed nm n with
    | some e => publicSink k && eval8 g d0 levels N [] G (.atom e) (sink8 g d0 rows give ls nm k)
    | none => false
  | some (.readMut n k) => match Live.extract n (sws nm) with
    | some (w,others) => publicSink k &&
      match top_atom d0 levels (nlocks (sact nm) others) G (.copyInt (.Owner (subplace w.root w.fields))) with
      | some (t,H) => sink8 g d0 rows give ls nm k t H
      | none => false
    | none => false
  | some (.openRegion b q) => present8 rows q G ((.lOpen b,[]) :: ls) nm
  | some (.borrow m a q) => match sauth d0 levels m a with
    | some (s,ch) => nclear m s N && srcReady d0 G s &&
        present8 rows q G ((.lChild m s ch [(m,s)],[]) :: ls) nm
    | none => false
  | some (.endChild q) => match ls with
    | (.lChild ..,[]) :: tail => present8 rows q G ((.lHidden,[]) :: tail) nm
    | _ => false
  | some (.declare slot q) => match ls with
    | (l,js) :: tail => present8 rows q G ((l,declare slot js) :: tail) nm
    | [] => false
  | some (.defer body q) => body.all ordinary && match ls with
    | (l,js) :: tail => present8 rows q G ((l,body ++ js) :: tail) nm
    | [] => false
  | some (.perform a q) => ordinary a && jobs8 d0 levels false [a] nm G
      (fun names H => present8 rows q H ls names)
  | some (.fallTo q) => unw8 g d0 rows give ls nm G (.wFall q)
  | some .continueLoop => unw8 g d0 rows give ls nm G .wAgain
  | some (.returnView n fs) => viewOk d0 n fs && unw8 g d0 rows give ls nm G (.wView n fs)
  | _ => false

end Core0.GraphIndex
