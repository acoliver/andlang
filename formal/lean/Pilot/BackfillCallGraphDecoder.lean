import Pilot.BackfillCallGraph

set_option autoImplicit false

namespace Core0.CallGraph
open Pilot.Memory Pilot.Ownership
open Core1 (Grant Formals lendGrant localPlace originLocks originIndices subplace)
open Core2 (Definition Expression Argument Scope authorize protect extend reserve ownedArgument
  calleeLayout calleeScope)
open Effects (Effect)

def nodeStep (f : Activation) (stack : List Saved) (op : Node) : Effect Control :=
  let go := Control.mk f stack
  match op with
  | .passCallback .. | .applyCallback .. => .bad
  | .withClosure caps b us q => closureStep f stack caps b us q
  | .readMut n k =>
    match privateAccess f n with
    | some (c, a) => if publicSink k then
        .readAtom f.layoutOf c (.copyInt a) (fun v => go (.deliver v k)) else .bad
    | none => .bad
  | .readNamed n k =>
    match named f n with
    | some e => if publicSink k then .next (go (.compute (.atom e) k)) else .bad
    | none => .bad
  | .eval e k => if publicSink k then .next (go (.compute e k)) else .bad
  | .openRegion b q => .next ⟨openRegion f b f.current, stack, .atPc q⟩
  | .borrow m a q =>
    match authorize f.layoutOf (effective f) (borrow_intent m) a with
    | some (p, via) => .ready p ⟨openRegion f .block (extend f.current (lendGrant m p via)),
        stack, .atPc q⟩
    | none => .bad
  | .endChild q =>
    match endChild f with
    | some parent => .next ⟨parent, stack, .atPc q⟩
    | none =>
      match endBlock f with
      | some (parent, js) => .next ⟨parent, stack, .jobs js [] (.atPc q)⟩
      | none => .bad
  | .declare slot q =>
    match f.regions with
    | [] => .bad
    | r :: rs => .next ⟨{f with regions := {r with jobs := declare slot r.jobs} :: rs}, stack, .atPc q⟩
  | .defer body q =>
    if body.all ordinary then
      match f.regions with
      | [] => .bad
      | r :: rs => .next ⟨{f with regions := {r with jobs := body ++ r.jobs} :: rs}, stack, .atPc q⟩
    else .bad
  | .perform a q => if ordinary a then .next (go (.jobs [a] [] (.atPc q))) else .bad
  | .fallTo q => .next (go (.unwind (.fall q) []))
  | .continueLoop => .next (go (.unwind .again []))
  | .returnView n fs =>
    match stack with
    | [] => .bad
    | s :: _ =>
      let d := s.signature
      match d.returns with
      | .owned _ | .scopedTree .. => .bad
      | .view m _ o =>
        match originLocks s.grants m (originIndices d.parameters o) with
        | some L => .next (go (.unwind (.viewResult n fs) L))
        | none => .bad

def computeStep (g : Program) (f : Activation) (stack : List Saved) (e : Expression) (k : Sink) :
    Effect Control :=
  let i := f.layoutOf
  let c := effective f
  match e with
  | .atom a => .readAtom i c a (fun v => ⟨f, stack, .deliver v k⟩)
  | .call fn args =>
    match g.functions[fn]? with
    | none => .bad
    | some (d, entry) =>
      match reserve i c true [] d.parameters args with
      | none => .bad
      | some (L, gs) => .reserve c d gs ⟨rescope f (protect f.current L), stack,
          .gather d entry d.parameters args [] gs f.current k⟩

def gatherStep (f : Activation) (stack : List Saved) (d : Definition) (entry : Nat) (ps : Formals)
    (args : List Argument) (slots : Store) (gs : List (Option Grant)) (outer : Scope) (dst : Sink) :
    Effect Control :=
  match ps, args with
  | [], [] =>
    match d.returns, dst with
    | .view .., .bindView _ | .scopedTree .., .bindScoped _
    | .owned _, .carry .. | .owned _, .indexMut .. | .owned _, .indexInto ..
    | .owned _, .ignore _ | .owned _, .store .. | .owned _, .test .. | .owned _, .give
    | .owned _, .leave | .owned _, .argument .. =>
      .push (guarded f outer) d gs slots (fun base =>
        ⟨⟨calleeLayout base d, calleeScope (guarded f outer) gs, [], Live.empty⟩,
          ⟨rescope f outer, d, gs, dst⟩ :: stack, .atPc entry⟩)
    | _, _ => .bad
  | (.byTake, _) :: rest, a :: more =>
    match ownedArgument a with
    | some e => .next ⟨f, stack, .compute e (.argument d entry rest more slots gs outer dst)⟩
    | none => .bad
  | (_, t) :: rest, .lend _ :: more =>
    .next ⟨f, stack, .gather d entry rest more (slots ++ [emptyCells t]) gs outer dst⟩
  | _, _ => .bad

def elements : Ty → List path
  | .int _ => [[]]
  | .unit _ => []
  | .record l r => (elements l).map (.Fst :: ·) ++ (elements r).map (.Snd :: ·)

def selectWith (bind : Nat → place → path → Job) (n : Nat) (p : place) (i q : Nat) (t : Ty)
    (go : Phase → Control) : Effect Control :=
  let ps := elements t
  if i < ps.length then
    match ps[i]? with
    | none => .bad
    | some fs => .next (go (.jobs [bind n p fs] [] (.atPc q)))
  else .panic (.badIndex i ps.length)

def select := selectWith Job.watch

def deliverStep (f : Activation) (stack : List Saved) (v : Value) (k : Sink) : Effect Control :=
  let go := Control.mk f stack
  match k with
  | .carry _ _ after => .next (go (.deliver v after))
  | .indexMut n p q =>
    match v, authorize f.layoutOf (effective f) .Change (.Owner p) with
    | .int z, some (root, _) =>
      let index : Int := z
      if index < 0 then .bad else .shapeOf root (fun t => go (.selectingMut n p index.toNat q t))
    | _, _ => .bad
  | .indexInto n p q =>
    match v, authorize f.layoutOf (effective f) .Read (.Owner p) with
    | .int z, some (root, _) =>
      let index : Int := z
      if index < 0 then .bad else .shapeOf root (fun t => go (.selecting n p index.toNat q t))
    | _, _ => .bad
  | .ignore q => .next (go (.atPc q))
  | .store a q => .write f.layoutOf (effective f) a v (go (.atPc q))
  | .test y n =>
    match v with
    | .int z =>
      let test : Int := z
      .next (go (.atPc (if test == 0 then n else y)))
    | _ => .bad
  | .give => .next (go (.unwind (.ret v) []))
  | .leave => .next (go (.unwind (.brk v) []))
  | .bindView _ | .bindScoped _ => .bad
  | .argument d entry ps args slots gs outer dst =>
    .next (go (.gather d entry ps args (slots ++ [occupied v]) gs outer dst))
  | .hand =>
    match stack with
    | [] => .bad
    | s :: _ =>
      let d := s.signature
      match d.returns with
      | .scopedTree _ o =>
        match originLocks s.grants .Shared (originIndices d.parameters o) with
        | some L => .next (go (.unwind (.ret v) L))
        | none => .bad
      | .owned _ | .view .. => .bad

def returnStep (f : Activation) (stack : List Saved) (why : Exit) : Effect Control :=
  let b := f.layoutOf.bottom
  match why, stack with
  | .ret v, [] => .finish v
  | .ret v, s :: rest =>
    match s.signature.returns with
    | .owned t => if shapeEq (shape v) t then .pop b ⟨s.caller, rest, .deliver v s.destination⟩ else .bad
    | .scopedTree .. | .view .. => .bad
  | .viewResult n fs, s :: rest =>
    match s.destination, s.signature.returns with
    | .bindView q, .view .. => .project b s.caller.current s.signature s.grants n fs
        (fun c => ⟨openRegion s.caller .block c, rest, .atPc q⟩)
    | _, _ => .bad
  | _, _ => .bad

-- Project through the first declared origin. Pin the whole local after installation.
def handStep (f : Activation) (stack : List Saved) (v : Value) : Effect Control :=
  let b := f.layoutOf.bottom
  match stack with
  | [] => .bad
  | s :: rest =>
    match s.signature.returns, s.destination with
    | .scopedTree t o, .bindScoped (.store (.Owner (x, [])) q) =>
      match originIndices s.signature.parameters o with
      | n :: _ =>
        if shapeEq (shape v) t then
          .project b s.caller.current s.signature s.grants n [] (fun c =>
            ⟨bindBlock s.caller c x, rest, .install (.Owner (x, [])) v []
              (.restore (sealScope (localPlace s.caller.layoutOf (x, [])) c) q)⟩)
        else .bad
      | [] => .bad
    | _, _ => .bad

def unwindStep (g : Program) (f : Activation) (stack : List Saved) (why : Exit) (locks : loans) :
    Effect Control :=
  match f.regions with
  | [] =>
    match why, locks with
    | .ret v, _ :: _ => handStep f stack v
    | _, _ => returnStep f stack why
  | r :: rs =>
    match r.jobs with
    | a :: rest =>
      let r' := {r with jobs := rest}
      .next ⟨{f with regions := r' :: rs}, stack, .jobs [a] locks (.unwind why locks)⟩
    | [] =>
      let go := Control.mk {f with current := r.outside, regions := rs} stack
      match why, r.boundary with
      | .fall q, _ => .next (go (.atPc q))
      | .again, .iter h _ => .next (go (.atPc h))
      | .brk v, .iter _ dest =>
        match g.receive dest with
        | some (a, q) => .next (go (.breaking a v q))
        | none => .bad
      | _, _ => .next (go (.unwind why locks))

def capturePrefix : Nat → Formals → Formals → Bool
  | 0, _, _ => true
  | n+1, (.byBorrow, t) :: a, (.byBorrow, u) :: b
  | n+1, (.byMut, t) :: a, (.byMut, u) :: b => shapeEq t u && capturePrefix n a b
  | _, _, _ => false

def ownedSignature (d : Definition) : Bool :=
  match d.returns with
  | .owned _ => true
  | _ => false

def callbackArg (count : Nat) : Argument → Bool
  | .takeLiteral _ => true
  | .takeMove (i, _) | .lend (.Owner (i, _)) | .lend (.Via i _) => decide (count ≤ i)
  | .takeExpr _ => false

def listed (body : List Nat) (pc : Nat) : Bool := body.any (pc == ·)

def callbackSink (body : List Nat) : Sink → Bool
  | .give => true
  | .ignore q => listed body q
  | .test y n => listed body y && listed body n
  | _ => false

def receiverNode (g : Program) (count : Nat) (body : List Nat) (pc : Nat) : Bool :=
  match g.code pc with
  | some (.applyCallback args dst) => args.all (callbackArg count) && callbackSink body dst
  | some (.eval (.atom (.lit _)) .give) => true
  | _ => false

def receiverOk (g : Program) (count : Nat) (body : List Nat) (entry : Nat) : Bool :=
  listed body entry && body.all (receiverNode g count body)

def forward (count : Nat) : List Argument :=
  (List.range count).map fun n => .lend (.Via n [])

def incoming : List Saved → Option (Nat × Nat)
  | s :: _ => match s.destination with
    | .carry fn count _ => some (fn, count)
    | _ => none
  | [] => none

def dispatchNode (g : Program) (f : Activation) (stack : List Saved) (op : Node) : Effect Control :=
  let go := Control.mk f stack
  match op with
  | .applyCallback args dst =>
    match incoming stack with
    | some (fn, count) => .next (go (.compute (.call fn (forward count ++ args)) dst))
    | none => .bad
  | .passCallback body receiver fn caps args dst =>
    match g.functions[receiver]?, g.functions[fn]? with
    | some (d, entry), some (lifted, _) =>
      if publicSink dst && ownedSignature d && ownedSignature lifted &&
          capturePrefix caps.length d.parameters lifted.parameters && receiverOk g caps.length body entry then
        .next (go (.compute (.call receiver (caps.map Argument.lend ++ args)) (.carry fn caps.length dst)))
      else .bad
    | _, _ => .bad
  | _ => nodeStep f stack op

def decode (g : Program) (k : Control) : Effect Control :=
  let f := k.here
  let stack := k.callers
  let go := Control.mk f stack
  let i := f.layoutOf
  let c := effective f
  match k.doing with
  | .atPc p =>
    match g.code p with
    | some op => dispatchNode g f stack op
    | none => .bad
  | .compute e dst => computeStep g f stack e dst
  | .deliver v dst => deliverStep f stack v dst
  | .gather d entry ps args slots gs outer dst => gatherStep f stack d entry ps args slots gs outer dst
  | .unwind why locks => unwindStep g f stack why locks
  | .capture [] after => .next (go after)
  | .capture ((m, p) :: rest) after =>
    match authorize i c (borrow_intent m) (.Owner p) with
    | none => .bad
    | some (root, via) => .ready root
        ⟨rescope f (extend f.current (lendGrant m root via)), stack, .capture rest after⟩
  | .validate [] after => .next (go after)
  | .validate ((a, writeAccess) :: rest) after =>
    match authorize i c (if writeAccess then .Change else .Read) a with
    | none => .bad
    | some _ => .readAtom i c (.copyInt a) (fun _ => go (.validate rest after))
  | .restore outer q => .next ⟨rescope f outer, stack, .atPc q⟩
  | .selectingMut n p z q t => selectWith Job.watchMut n p z q t go
  | .selecting n p z q t => select n p z q t go
  | .checkPath p after => .ready p (go after)
  | .breaking a v q => .write i c a v (go (.atPc q))
  | .install a v locks after => .write i (protect c locks) a v (go after)
  | .jobs [] _ after => .next (go after)
  | .jobs (a :: rest) locks after =>
    let tail := Phase.jobs rest locks after
    match a with
    | .watchMut n p fs =>
      let ns := f.namesOf
      match Live.extract n ns.writers, authorize i (protect c locks) .Change (.Owner p) with
      | none, some (anchor, _) =>
        let fresh := Live.replace ns (⟨n, p, fs⟩ :: ns.writers)
        .ready anchor ⟨rename f fresh, stack, .checkPath (subplace anchor fs) tail⟩
      | _, _ => .bad
    | .setMut n v =>
      match privateAccess f n with
      | some (priv, a') => .write i (protect priv locks) a' v (go tail)
      | none => .bad
    | .lastMut n =>
      match Live.extract n f.namesOf.writers with
      | some (_, rest') => .next ⟨rename f (Live.replace f.namesOf rest'), stack, tail⟩
      | none => .bad
    | .watch n p fs =>
      match authorize i (protect c locks) .Read (.Owner p) with
      | some (anchor, _) => .ready anchor ⟨rename f (Live.bind f.namesOf n anchor fs), stack,
          .checkPath (subplace anchor fs) tail⟩
      | none => .bad
    | .watchAt n a' fs =>
      match authorize i (protect c locks) .Read a' with
      | some (anchor, _) => .ready anchor ⟨rename f (Live.bind f.namesOf n anchor fs), stack,
          .checkPath (subplace anchor fs) tail⟩
      | none => .bad
    | .touchAt n =>
      match Live.selected f.namesOf n with
      | some p => .ready p (go tail)
      | none => .bad
    | .alias dst src =>
      match Live.change f.namesOf (.assignView dst src) with
      | some ns => .next ⟨rename f ns, stack, tail⟩
      | none => .bad
    | .last n =>
      match Live.change f.namesOf (.last n) with
      | some ns => .next ⟨rename f ns, stack, tail⟩
      | none => .bad
    | .touch n =>
      match named f n with
      | some e => .readAtom i (protect c locks) e (fun _ => go tail)
      | none => .bad
    | .inspect e => .readAtom i (protect c locks) e (fun _ => go tail)
    | .assign dst e => .readAtom i (protect c locks) e (fun v => go (.install dst v locks tail))
    | .retireLocal slot =>
      match authorize i (protect c locks) .Change (.Owner (slot, [])) with
      | some (p, _) => .retire p (go tail)
      | none => .bad
    | .raise => .panic .explicit
    | .assert b => if b then .next (go tail) else .panic .assertion
    | .hook n => .emit (.user n) (go tail)

end Core0.CallGraph
