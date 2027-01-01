import Pilot.BackfillCore2Soundness

/- `formal/theories/Core2Examples.v`. -/

set_option autoImplicit false

namespace Core2.Examples
open Core2 Pilot.Ownership Pilot.Memory
open Core0 (Expr Facts intTy)
open Core1 (Passing Grant Layout mainLayout localPlace lendGrant readyAt)

def xs : place := (0,[])
def xsFirst : place := (0,[.Fst])
def pairTy : Ty := .record intTy intTy
def pairVal (l r : Int) : Value := .record (.int l) (.int r)
def initialFacts : Facts := [.record (.int true) (.int true)]
def initialStore : Store := [occupied (pairVal 7 9)]
def xsGrant (m : mode) : Option Grant := some (lendGrant m xs [])
def receiverMask : loans := [(.Shared,xs)]
def strictMask : loans := [(.Exclusive,xs)]
def nameXs : access := .Owner xs

/- Push and set both model updating the second field with an owned integer. -/
def push : Definition :=
  ⟨[(.byMut,pairTy), (.byTake,intTy)], .owned (shape (F := Id) (.unit ())), [],
    .assign (.Via 0 [.Snd]) (.atom (.copyInt (.Owner (1,[])))),
    .returnOwned (.atom (.lit (.unit ())))⟩
def len : Definition :=
  ⟨[(.byBorrow,pairTy)], .owned intTy, [], .skip,
    .returnOwned (.atom (.copyInt (.Via 0 [.Fst])))⟩
def writer : Definition :=
  ⟨[(.byMut,pairTy)], .owned intTy, [],
    .assign (.Via 0 []) (.atom (.lit (pairVal 10 11))),
    .returnOwned (.atom (.lit (.int 0)))⟩
def lateMut : Definition :=
  ⟨[(.byTake,intTy), (.byMut,pairTy), (.byTake,intTy)], .owned (shape (F := Id) (.unit ())), [],
    .skip, .returnOwned (.atom (.lit (.unit ())))⟩
def pushLend (mode : Passing) : Definition :=
  ⟨[(.byMut,pairTy), (mode,intTy)], .owned (shape (F := Id) (.unit ())), [], .skip,
    .returnOwned (.atom (.lit (.unit ())))⟩
def defs : Table := [push, len, writer, lateMut, pushLend .byBorrow, pushLend .byMut]

theorem copyOwned {I : Layout} {C : Scope} {P F : Facts} {a : access} {p : place}
    {via : List Nat} (auth : authorize I C .Read a = some (p,via))
    (got : Pilot.Memory.get (P++F) p = some (.int true)) :
    ExprType defs I C P F (.atom (.copyInt a)) intTy F := by
  refine .atom ⟨?_, .copy (authorizeParts auth).1 got⟩
  simp [atomAllowed, copyAllowed, auth]

theorem intReadyGet {F : Facts} {p : place} (h : readyAt F p intTy) :
    Pilot.Memory.get F p = some (.int true) := by
  obtain ⟨a, got, isReady, sh⟩ := h
  cases a with
  | int b => simp [Core0.ready] at isReady; subst b; exact got
  | unit => simp [intTy, shape, treeMap] at sh
  | record => simp [intTy, shape, treeMap] at sh

theorem pushTyped : functionType defs push := by
  refine ⟨trivial, ?_⟩
  intro P C gs ⟨bound, mask, inp⟩
  obtain ⟨g, via, _, _, auth, isReady⟩ := inp 0 .byMut pairTy .Exclusive rfl rfl
  have field := authorizedViaField [.Snd] auth
  have live := readyAtAppend (entryFacts push)
    (Core1.readySubplace (fs := [.Snd]) (u := intTy) isReady rfl)
  refine ⟨entryFacts push,
    .assign (G := entryFacts push) (t := intTy) ?source
      ⟨⟨_, _, field⟩, .via (authorizeParts field).1 live⟩,
    .returnOwned rfl (.atom ⟨rfl, .literal⟩)⟩
  have fresh : P.length ≤ (localPlace (calleeLayout P.length push) (1,[])).1 := by
    exact Nat.le_succ _
  have raw : Core1.authorize (calleeLayout P.length push) (calleeScope C gs).granted .Read
      (.Owner (1,[])) = some (localPlace (calleeLayout P.length push) (1,[]), []) := by
    have usable : Core1.localUsable (calleeLayout P.length push) .Read (1,[]) = true := rfl
    have permitted : Core1.permit (calleeScope C gs).granted .Read
        (localPlace (calleeLayout P.length push) (1,[])) [] = true :=
      Core1.freshPermitted bound fresh
    simp only [Core1.authorize, usable, permitted, Bool.and_self, if_true]
  have allowed : authorize (calleeLayout P.length push) (calleeScope C gs) .Read
      (.Owner (1,[])) = some (localPlace (calleeLayout P.length push) (1,[]), []) := by
    have clear : clear_of .Read (localPlace (calleeLayout P.length push) (1,[]))
        (calleeScope C gs).pending = true := freshPending _ mask fresh
    simp only [authorize, raw, clear, if_true]
  refine copyOwned allowed ?_
  rw [Core1.getLocalBase (I := calleeLayout P.length push) (P := P) _ _ rfl]
  rfl

theorem lenTyped : functionType defs len := by
  refine ⟨trivial, ?_⟩
  intro P C gs ⟨_, _, inp⟩
  obtain ⟨g, via, _, _, auth, isReady⟩ := inp 0 .byBorrow pairTy .Shared rfl rfl
  refine ⟨entryFacts len, .skip, .returnOwned (G := entryFacts len) rfl ?_⟩
  exact copyOwned (authorizedViaField [.Fst] auth)
    (intReadyGet (readyAtAppend _ (Core1.readySubplace (fs := [.Fst]) (u := intTy) isReady rfl)))

theorem writerTyped {T : Table} : functionType T writer := by
  refine ⟨trivial, ?_⟩
  intro P C gs ⟨_, _, inp⟩
  obtain ⟨g, via, _, _, auth, isReady⟩ := inp 0 .byMut pairTy .Exclusive rfl rfl
  exact ⟨entryFacts writer,
    .assign (G := entryFacts writer) (t := pairTy) (.atom ⟨rfl, .literal⟩)
      ⟨⟨_, _, auth⟩, .via (authorizeParts auth).1 (readyAtAppend _ isReady)⟩,
    .returnOwned rfl (.atom ⟨rfl, .literal⟩)⟩

theorem defsTyped : tableType defs := by
  have idle : ∀ d : Definition, d.returns = .owned (shape (F := Id) (.unit ())) →
      d.body = .skip → d.final = .returnOwned (.atom (.lit (.unit ()))) →
      Core1.validOrigin d.parameters d.returns ∧
      ∀ P C gs, inputsOk P C d gs →
        ∃ H, StmtType defs (calleeLayout P.length d) (calleeScope C gs) P (entryFacts d)
            d.body H ∧
          TailType defs (calleeLayout P.length d) (calleeScope C gs) P H d d.final := by
    intro d sig body final
    refine ⟨by rw [sig]; exact trivial, fun P C gs _ => ⟨entryFacts d, ?_, ?_⟩⟩
    · rw [body]; exact .skip
    · rw [final]; exact .returnOwned sig (.atom ⟨rfl, .literal⟩)
  intro d member
  simp only [defs, List.mem_cons, List.not_mem_nil, or_false] at member
  obtain rfl | rfl | rfl | rfl | rfl | rfl := member
  · exact pushTyped
  · exact lenTyped
  · exact writerTyped
  · exact idle _ rfl rfl rfl
  · exact idle _ rfl rfl rfl
  · exact idle _ rfl rfl rfl

theorem pushInputs : inputsOk initialFacts emptyScope push [xsGrant .Exclusive, none] := by
  refine ⟨?_, ?_, ?_⟩
  · intro g member guard_ inside
    simp [calleeScope, Core2.emptyScope, Core1.calleeScope, Core1.emptyScope, xsGrant,
      Core1.install] at member
    subst g
    simp [lendGrant, xs] at inside
    subst inside
    exact (by decide : 0 < 1)
  · intro guard_ member; cases member
  · intro n pm t m found mode_
    match n with
    | 0 =>
      simp [push] at found
      obtain ⟨rfl, rfl⟩ := found
      simp [Core1.loanMode] at mode_
      subst m
      exact ⟨_, [0], rfl, rfl, rfl, _, rfl, ⟨rfl, rfl⟩, rfl⟩
    | 1 =>
      simp [push] at found
      obtain ⟨rfl, rfl⟩ := found
      simp [Core1.loanMode] at mode_
    | n+2 => simp [push] at found

theorem lenInputs :
    inputsOk initialFacts (protect emptyScope receiverMask) len [xsGrant .Shared] := by
  refine ⟨?_, ?_, ?_⟩
  · intro g member guard_ inside
    simp [calleeScope, protect, Core2.emptyScope, Core1.calleeScope, Core1.emptyScope, xsGrant,
      Core1.install] at member
    subst g
    simp [lendGrant, xs] at inside
    subst inside
    exact (by decide : 0 < 1)
  · intro guard_ member
    simp [protect, Core2.emptyScope, receiverMask] at member
    subst guard_
    exact (by decide : 0 < 1)
  · intro n pm t m found mode_
    match n with
    | 0 =>
      simp [len] at found
      obtain ⟨rfl, rfl⟩ := found
      simp [Core1.loanMode] at mode_
      subst m
      exact ⟨_, [0], rfl, rfl, rfl, _, rfl, ⟨rfl, rfl⟩, rfl⟩
    | n+1 => simp [len] at found

def lenXs : Expression := .call 1 [.lend nameXs]
def pushArg (a : Argument) : Expression := .call 0 [.lend nameXs, a]

theorem pushOwnedTyped (e : Expression)
    (typed : ExprType defs mainLayout (protect emptyScope receiverMask) [] initialFacts e intTy
      initialFacts) :
    programType ⟨defs, .eval (pushArg (.takeExpr e))⟩ initialFacts :=
  ⟨defsTyped, initialFacts,
    .eval (.callOwned (d := push) (L := receiverMask) (gs := [xsGrant .Exclusive, none]) rfl rfl
      (.reserved rfl pushInputs)
      (.lend (m := .Exclusive) rfl (.takeExpr rfl typed .nil))
      pushInputs)⟩

theorem pushLenTypable : programType ⟨defs, .eval (pushArg (.takeExpr lenXs))⟩ initialFacts :=
  pushOwnedTyped _
    (.callOwned (d := len) (L := receiverMask) (gs := [xsGrant .Shared]) rfl rfl
      (.reserved rfl lenInputs) (.lend (m := .Shared) rfl .nil) lenInputs)

def setCopy : Expression := pushArg (.takeExpr (.atom (.copyInt (.Owner xsFirst))))

theorem setCopyTypable : programType ⟨defs, .eval setCopy⟩ initialFacts :=
  pushOwnedTyped _ (copyOwned (p := xsFirst) (via := []) rfl rfl)

def replay : Nat → Config → Outcome
  | 0, c => .more c
  | n+1, c =>
    match advance c with
    | .more next => replay n next
    | o => o

theorem pushLenExecutes :
    replay 40 (start ⟨defs, .eval (pushArg (.takeExpr lenXs))⟩ initialStore) =
      .done [occupied (pairVal 7 7)] := by
  rfl

theorem setCopyExecutes :
    replay 40 (start ⟨defs, .eval setCopy⟩ initialStore) = .done [occupied (pairVal 7 7)] := by
  rfl

/- Invert just the source call rules; the failing premise is different in
   each case. The function table used here is itself well typed. -/
def pushLends (f : Nat) : Statement := .eval (.call f [.lend nameXs, .lend (.Owner xsFirst)])

theorem laterSharedLendRejected (G : Facts) :
    ¬ StmtType defs mainLayout emptyScope [] initialFacts (pushLends 4) G := by
  intro typed
  cases typed with
  | eval expr =>
    cases expr with
    | callOwned found _ plan _ _ =>
      cases found
      cases plan with
      | reserved plan _ => cases plan

theorem laterExclusiveLendRejected (G : Facts) :
    ¬ StmtType defs mainLayout emptyScope [] initialFacts (pushLends 5) G := by
  intro typed
  cases typed with
  | eval expr =>
    cases expr with
    | callOwned found _ plan _ _ =>
      cases found
      cases plan with
      | reserved plan _ => cases plan

theorem receiverFieldMoveRejected (G : Facts) :
    ¬ StmtType defs mainLayout emptyScope [] initialFacts
      (.eval (pushArg (.takeMove xsFirst))) G := by
  intro typed
  cases typed with
  | eval expr =>
    cases expr with
    | callOwned found _ plan arguments _ =>
      cases found
      cases plan with
      | reserved plan _ =>
        cases plan
        cases arguments with
        | lend _ rest =>
          cases rest with
          | takeExpr owned evaluated _ =>
            cases owned
            cases evaluated with
            | atom atom => cases atom.1

def lateMutWithLen : Statement :=
  .eval (.call 3 [.takeLiteral (.int 1), .lend nameXs, .takeExpr lenXs])

theorem nonreceiverMutRejectsCopyout (G : Facts) :
    ¬ StmtType defs mainLayout emptyScope [] initialFacts lateMutWithLen G := by
  intro typed
  cases typed with
  | eval expr =>
    cases expr with
    | callOwned found _ plan arguments _ =>
      cases found
      cases plan with
      | reserved plan _ =>
        cases plan
        cases arguments with
        | takeExpr owned evaluated rest =>
          cases owned
          cases evaluated with
          | atom atom =>
            cases atom.2
            cases rest with
            | lend _ rest =>
              cases rest with
              | takeExpr owned evaluated _ =>
                cases owned
                cases evaluated with
                | callOwned found _ plan _ _ =>
                  cases found
                  cases plan with
                  | reserved plan _ => cases plan

theorem nestedReceiverWriterRejected (G : Facts) :
    ¬ StmtType defs mainLayout emptyScope [] initialFacts
      (.eval (pushArg (.takeExpr (.call 2 [.lend nameXs])))) G := by
  intro typed
  cases typed with
  | eval expr =>
    cases expr with
    | callOwned found _ plan arguments _ =>
      cases found
      cases plan with
      | reserved plan _ =>
        cases plan
        cases arguments with
        | lend _ rest =>
          cases rest with
          | takeExpr owned evaluated _ =>
            cases owned
            cases evaluated with
            | callOwned found _ plan _ _ =>
              cases found
              cases plan with
              | reserved plan _ => cases plan

end Core2.Examples
