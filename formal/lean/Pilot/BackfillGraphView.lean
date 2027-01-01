import Pilot.BackfillGraphRegionMain

set_option autoImplicit false
namespace Core0.GraphView
open Pilot.Memory Pilot.Ownership CallGraph GraphCheck GraphForward GraphNested GraphScope GraphRegion
open Pilot.Ownership (field)
open Core1 (Formals Result Origins loanMode originIndices)

/-- All record paths, including the empty path, accepted by a view result. -/
def pathsOf (t : Ty) : List path :=
  [] :: match t with
    | .record l r => (pathsOf l).map (field.Fst :: ·) ++ (pathsOf r).map (field.Snd :: ·)
    | _ => []

/-- A selector is a borrowed parameter origin and a path of the declared view type. -/
def selectorB (ps : Formals) (m : mode) (t : Ty) (o : Origins) (n : Nat) (fs : path) : Bool :=
  (originIndices ps o).any (n == ·) &&
    match ps[n]? with
    | some (pm,input) =>
      match loanMode pm with
      | some source =>
        may_use (borrow_intent m) source &&
          match getFields fs input with
          | some u => shapeEq u t
          | none => false
      | none => false
    | none => false

/-- Boolean form of the declared origin-validity condition. -/
def borrowedWith (ps : Formals) (m : mode) (i : Nat) : Bool :=
  match ps[i]? with
  | some (pm,_) =>
    match loanMode pm with
    | some source => may_use (borrow_intent m) source
    | none => false
  | none => false

def noDupB : List Nat → Bool
  | [] => true
  | n :: rest => !(rest.contains n) && noDupB rest

def validOriginB (ps : Formals) : Result → Bool
  | .owned _ => true
  | .view m _ o =>
    let ns := originIndices ps o
    !ns.isEmpty && noDupB ns && ns.all (borrowedWith ps m)
  | .scopedTree _ o =>
    let ns := originIndices ps o
    !ns.isEmpty && noDupB ns && ns.all (borrowedWith ps .Shared)

/-- Locks carried by symbolic call grants for the selected origins. -/
def viewFootprint (gsym : List (Option GraphScope.Plan)) (m : mode) : List Nat → Option (List (mode × Source))
  | [] => some []
  | n :: rest =>
    match gsym[n]?, viewFootprint gsym m rest with
    | some (some ((_,s),_)), some fp => some ((m,s) :: fp)
    | _, _ => none

def viewOk (d0 : Core2.Definition) (n : Nat) (fs : path) : Bool :=
  match d0.returns with
  | .view m t o => selectorB d0.parameters m t o n fs && validOriginB d0.parameters d0.returns
  | .owned _ | .scopedTree _ _ => false

/-- A return-view continuation requires a row for every allowed origin/path pair. -/
def viewCont (rows : List Row5) (ls : List Level) (d : Core2.Definition)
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
            present5 rows q G (.lChild m (sext sn fs) chn fp :: ls)
      | _, _ => false
    | none => false
  | .owned _ | .scopedTree _ _ => false

def finV (d0 : Core2.Definition) (rows : List Row5) (ls : List Level) (d : Core2.Definition)
    (gsym : List (Option GraphScope.Plan)) (q : Nat) (G : Facts) :=
  ready5 d0 ls [] d gsym G && viewCont rows ls d gsym G q

def viewCall (g : Program) (d0 : Core2.Definition) (rows : List Row5) (ls : List Level)
    (G : Facts) (fn : Nat) (args : List Core2.Argument) (q : Nat) : Bool :=
  match g.functions[fn]? with
  | some (d,_) => match d.returns with
    | .view .. => validOriginB d.parameters d.returns &&
      match symReserve3 d0 ls true [] d.parameters (args.map plain) with
      | some (L,gsym) => ready5 d0 ls [] d gsym G &&
        args5 (eval5 g d0 ls [L]) d0 ls [L] d.parameters args G (finV d0 rows ls d gsym q)
      | none => false
    | _ => false
  | none => false

def node6Ok (g : Program) (d0 : Core2.Definition) (rows : List Row5) (give : Kont) (r : Row5) :=
  let ((pc,G),ls) := r
  wflb d0 ls && match g.code pc with
  | some (.eval e k) => match k with
    | .bindView q => match e with
      | .call fn args => viewCall g d0 rows ls G fn args q
      | .atom _ => false
    | _ => publicSink k && eval5 g d0 ls [] G e (sink5 give d0 rows ls k)
  | some (.openRegion .block q) => present5 rows q G (.lOpen .block :: ls)
  | some (.borrow m a q) => match sauth d0 ls m a with
    | some (s,ch) => srcReady d0 G s && present5 rows q G (.lChild m s ch [(m,s)] :: ls)
    | none => false
  | some (.endChild q) => match ls with
    | .lChild .. :: tail => present5 rows q G (.lHidden :: tail)
    | _ => false
  | some (.fallTo q) => match ls with
    | _ :: tail => present5 rows q G tail
    | [] => false
  | some (.returnView n fs) => viewOk d0 n fs
  | _ => false

end Core0.GraphView
