import Pilot.BackfillCore1Soundness

/- `formal/theories/Core1Examples.v`. -/

set_option autoImplicit false

namespace Core1.Examples
open Core1 Pilot.Ownership Pilot.Memory
open Core0 (Expr Facts ready intTy)

def tablePlace : place := (0,[])
def keyPlace : place := (1,[])
def pairTy : Ty := .record intTy intTy
def lookupParams : Formals := [(.byBorrow,pairTy), (.byBorrow,intTy)]
def lookupResult : Result := .view .Shared intTy (.named [0])
def lookup : Definition :=
  ⟨lookupParams, lookupResult, [], .skip, .returnView (.Via 0 [.Fst])⟩
def localEscape : Definition :=
  ⟨lookupParams, lookupResult, [intTy],
    .assign (.Owner (2,[])) (.atom (.lit (.int 5))), .returnView (.Owner (2,[]))⟩
def lookupArgs : List Argument := [.lend (.Owner tablePlace), .lend (.Owner keyPlace)]
def lookupFacts : Facts := [.record (.int true) (.int true), .int true]
def lookupStore : Store :=
  [occupied (.record (.int 7) (.int 9)), occupied (.int 3)]
def lookupGrants : List (Option Grant) :=
  [some (lendGrant .Shared tablePlace []), some (lendGrant .Shared keyPlace [])]

theorem lookupInputs (d : Definition) (params : d.parameters = lookupParams) :
    inputsOk lookupFacts emptyScope d lookupGrants := by
  constructor
  · intro g member guard inside
    simp [calleeScope, emptyScope, lookupGrants, install] at member
    cases member with
    | inl h => subst h; simp [lendGrant, tablePlace] at inside; subst inside; exact (by decide : 0 < 2)
    | inr h => subst h; simp [lendGrant, keyPlace] at inside; subst inside; exact (by decide : 1 < 2)
  · intro n pm t m found mode_
    rw [params] at found
    match n with
    | 0 =>
      simp [lookupParams] at found
      obtain ⟨rfl, rfl⟩ := found
      simp [loanMode] at mode_
      subst m
      have layout : calleeLayout lookupFacts.length d = ⟨2, [.byBorrow, .byBorrow]⟩ := by
        simp [calleeLayout, params, lookupParams, lookupFacts]
      refine ⟨lendGrant .Shared tablePlace [], [0], rfl, rfl, ?_, _, rfl, ?_, rfl⟩
      · rw [layout]; rfl
      · exact ⟨rfl, rfl⟩
    | 1 =>
      simp [lookupParams] at found
      obtain ⟨rfl, rfl⟩ := found
      simp [loanMode] at mode_
      subst m
      have layout : calleeLayout lookupFacts.length d = ⟨2, [.byBorrow, .byBorrow]⟩ := by
        simp [calleeLayout, params, lookupParams, lookupFacts]
      refine ⟨lendGrant .Shared keyPlace [], [1], rfl, rfl, ?_, _, rfl, ?_, rfl⟩
      · rw [layout]; rfl
      · exact rfl
    | n+2 => simp [lookupParams] at found

theorem localViewRejected (T : Table) : ¬ functionType T localEscape := by
  intro ⟨_, body⟩
  obtain ⟨H, _, bad⟩ := body lookupFacts emptyScope lookupGrants (lookupInputs localEscape rfl)
  cases bad

theorem lookupSelector {n : Nat} {fs : path}
    (sel : selector lookupParams .Shared intTy (.named [0]) n fs) :
    n = 0 ∧ (fs = [.Fst] ∨ fs = [.Snd]) := by
  obtain ⟨member, pm, input, source, found, _, _, route⟩ := sel
  simp [originIndices] at member
  subst n
  simp [lookupParams] at found
  obtain ⟨rfl, rfl⟩ := found
  refine ⟨rfl, ?_⟩
  match fs with
  | [] => simp [getFields, pairTy, intTy] at route
  | [f] => cases f <;> simp
  | f :: f' :: rest => cases f <;> cases f' <;> simp [getFields, pairTy, intTy] at route

theorem lookupTyped (T : Table) : functionType T lookup := by
  constructor
  · refine ⟨by simp [lookup, originIndices], .cons (by simp) .nil, ?_⟩
    intro i member
    simp [lookup, originIndices] at member
    subst i
    exact ⟨.byBorrow, pairTy, .Shared, rfl, rfl, rfl⟩
  · intro P C gs _
    refine ⟨entryFacts lookup, .skip, .origin rfl ⟨by simp [originIndices], ?_⟩⟩
    exact ⟨.byBorrow, pairTy, .Shared, rfl, rfl, rfl, rfl⟩

def setKey : Statement := .assign (.Owner keyPlace) (.atom (.lit (.int 4)))
def setTable : Statement :=
  .assign (.Owner tablePlace) (.atom (.lit (.record (.int 0) (.int 0))))
def readResult : Statement := .eval (.atom (.copyInt (.Via 0 [])))
def goodLookup : Statement := .refCall 0 lookupArgs (.seq setKey readResult)
def badLookup : Statement := .refCall 0 lookupArgs (.seq setTable readResult)

theorem lookupArguments :
    ArgumentsType mainLayout emptyScope [] [] lookupFacts lookupParams lookupArgs
      lookupFacts lookupGrants := by
  refine .cons (.lend (m := .Shared) (via := []) rfl rfl rfl ?first)
    (.cons (.lend (m := .Shared) (via := []) rfl rfl rfl ?second) .nil)
  case first => exact ⟨_, rfl, ⟨rfl, rfl⟩, rfl⟩
  case second => exact ⟨_, rfl, rfl, rfl⟩

theorem lookupKeyWriteTyped : programType ⟨[lookup], goodLookup⟩ lookupFacts := by
  constructor
  · intro d member
    simp at member
    subst d
    exact lookupTyped _
  · refine ⟨lookupFacts, StmtType.refCallSource (d := lookup) (gs := lookupGrants)
      rfl rfl lookupArguments (lookupInputs _ rfl) ?_⟩
    intro n fs sel
    obtain ⟨rfl, field⟩ := lookupSelector sel
    cases field with
    | inl h =>
      subst h
      refine ⟨_, rfl, .seq (G := lookupFacts) (.assign (G := lookupFacts) (.atom .literal)
        (.owner (old := .int true) (via := []) rfl rfl rfl rfl))
        (.eval (.atom (.copy (p := (0,[.Fst])) (via := [0]) rfl rfl)))⟩
    | inr h =>
      subst h
      refine ⟨_, rfl, .seq (G := lookupFacts) (.assign (G := lookupFacts) (.atom .literal)
        (.owner (old := .int true) (via := []) rfl rfl rfl rfl))
        (.eval (.atom (.copy (p := (0,[.Snd])) (via := [0]) rfl rfl)))⟩

theorem atomMoveDeterministic {I C P F p t t' G G'}
    (a : AtomType I C P F (.move p) t G) (b : AtomType I C P F (.move p) t' G') :
    t' = t ∧ G' = G := by
  cases a with
  | move _ atP _ updated =>
    cases b with
    | move _ atP' _ updated' =>
      rw [atP] at atP'
      cases atP'
      rw [updated] at updated'
      cases updated'
      exact ⟨rfl, rfl⟩

theorem argumentDeterministic {I C P seen F p a s1 F1 g1 s2 F2 g2}
    (one : ArgumentType I C P seen F p a s1 F1 g1)
    (two : ArgumentType I C P seen F p a s2 F2 g2) :
    s1 = s2 ∧ F1 = F2 ∧ g1 = g2 := by
  cases one with
  | @takeLiteral v =>
    generalize shape v = t at two
    cases two
    exact ⟨rfl, rfl, rfl⟩
  | takeMove _ atom =>
    cases two with
    | takeMove _ atom' =>
      obtain ⟨_, rfl⟩ := atomMoveDeterministic atom atom'
      exact ⟨rfl, rfl, rfl⟩
  | lend mode_ auth _ _ =>
    cases two with
    | lend mode_' auth' _ _ =>
      rw [mode_] at mode_'
      cases mode_'
      rw [auth] at auth'
      cases auth'
      exact ⟨rfl, rfl, rfl⟩

theorem argumentsDeterministic {I C P seen F ps args G gs}
    (one : ArgumentsType I C P seen F ps args G gs) :
    ∀ {G' gs'}, ArgumentsType I C P seen F ps args G' gs' → G' = G ∧ gs' = gs := by
  induction one with
  | nil => intro G' gs' two; cases two; exact ⟨rfl, rfl⟩
  | cons head _ ih =>
    intro G' gs' two
    cases two with
    | cons head' tail' =>
      obtain ⟨rfl, rfl, rfl⟩ := argumentDeterministic head head'
      obtain ⟨rfl, rfl⟩ := ih tail'
      exact ⟨rfl, rfl⟩

theorem lookupTableWriteRejected (G : Facts) :
    ¬ StmtType [lookup] mainLayout emptyScope [] lookupFacts badLookup G := by
  intro typed
  cases typed with
  | @refCall _ _ _ _ _ _ d m t o G' gs _ found sig arguments _ isPresent bodies =>
    simp at found
    subst d
    cases sig
    obtain ⟨rfl, rfl⟩ := argumentsDeterministic lookupArguments arguments
    have sel : selector lookupParams .Shared intTy (.named [0]) 0 [.Fst] :=
      ⟨by simp [originIndices], .byBorrow, pairTy, .Shared, rfl, rfl, rfl, rfl⟩
    have body := bodies 0 [.Fst] _ sel rfl
    cases body with
    | seq first _ =>
      cases first with
      | assign _ written =>
        cases written with
        | owner auth _ _ _ => cases auth

def pairCall : Definition :=
  ⟨[(.byMut,intTy), (.byBorrow,intTy)], .owned (shape (F := Id) (.unit ())), [], .skip,
    .returnOwned (.atom (.lit (.unit ())))⟩
def aliasCall : Statement :=
  .eval (.call 0 [.lend (.Owner tablePlace), .lend (.Owner tablePlace)])

theorem sameMutAndBorrowRejected (F G : Facts) :
    ¬ StmtType [pairCall] mainLayout emptyScope [] F aliasCall G := by
  intro typed
  cases typed with
  | eval expr =>
    cases expr with
    | callOwned found _ arguments _ =>
      simp at found
      subst found
      cases arguments with
      | cons first rest =>
        cases first with
        | lend mode_ auth _ _ =>
          simp [loanMode] at mode_
          subst mode_
          cases auth
          cases rest with
          | cons second _ =>
            cases second with
            | lend mode_' auth' clear' _ =>
              simp [loanMode] at mode_'
              subst mode_'
              cases auth'
              cases clear'

def takeIdentity : Definition :=
  ⟨[(.byTake,intTy)], .owned intTy, [], .skip, .returnOwned (.atom (.move tablePlace))⟩
def callTake : Statement := .eval (.call 0 [.takeMove tablePlace])
def useAfterTake : Statement :=
  .seq callTake (.eval (.atom (.copyInt (.Owner tablePlace))))

theorem useAfterTakeRejected (G : Facts) :
    ¬ StmtType [takeIdentity] mainLayout emptyScope [] [.int true] useAfterTake G := by
  intro typed
  cases typed with
  | seq call read =>
    cases call with
    | eval expr =>
      cases expr with
      | callOwned found _ arguments _ =>
        simp at found
        subst found
        change ArgumentsType mainLayout emptyScope [] [] [.int true] [(.byTake, intTy)]
          [.takeMove tablePlace] _ _ at arguments
        generalize intTy = t at arguments
        cases arguments with
        | cons first rest =>
          cases first with
          | takeMove _ atom =>
            have moved : AtomType mainLayout emptyScope [] [.int true] (.move tablePlace)
                (shape (F := fun _ => Bool) (.int true)) [.int false] :=
              .move rfl rfl rfl rfl
            obtain ⟨_, rfl⟩ := atomMoveDeterministic moved atom
            cases rest
            cases read with
            | eval expr' =>
              cases expr' with
              | atom atom' =>
                cases atom' with
                | copy auth atP' =>
                  cases auth
                  cases atP'

def replay : Nat → Config → Outcome
  | 0, c => .more c
  | n+1, c =>
    match advance c with
    | .more next => replay n next
    | o => o

theorem lookupExecutes :
    replay 25 (start ⟨[lookup], goodLookup⟩ lookupStore) =
      .done [occupied (.record (.int 7) (.int 9)), occupied (.int 4)] := by
  rfl

theorem takeAndReturnExecutes :
    replay 20 (start ⟨[takeIdentity], callTake⟩ [occupied (.int 5)]) =
      .done [.int none] := by
  rfl

def recursive : Definition := ⟨[], .owned intTy, [], .skip, .returnOwned (.call 0 [])⟩

theorem recursionTyped : programType ⟨[recursive], .eval (.call 0 [])⟩ [] := by
  have calls : ∀ I C (P F : Facts), scopeBounded (P++F).length C →
      ExprType [recursive] I C P F (.call 0 []) intTy F := by
    intro I C P F bound
    refine .callOwned (d := recursive) (gs := []) rfl rfl .nil ⟨?_, ?_⟩
    · simpa [calleeScope, install] using bound
    · intro n pm t m found
      simp [recursive] at found
  constructor
  · intro d member
    simp at member
    subst d
    refine ⟨trivial, ?_⟩
    intro P C gs ⟨bound, _⟩
    refine ⟨_, .skip, .returnOwned rfl (calls _ _ _ _ ?_)⟩
    simpa [entryFacts, recursive] using bound
  · exact ⟨_, .eval (calls _ _ _ _ (by intro g member; cases member))⟩

theorem takeIdentityTyped (T : Table) : functionType T takeIdentity := by
  refine ⟨trivial, ?_⟩
  intro P C gs ⟨bound, _⟩
  have allowed : ownerMoveOk (calleeLayout P.length takeIdentity) (calleeScope C gs)
      tablePlace = true := by
    have fresh : permit (calleeScope C gs) .Change
        (localPlace (calleeLayout P.length takeIdentity) tablePlace) [] = true :=
      freshPermitted bound (by simp [localPlace, calleeLayout, tablePlace])
    have usable : localUsable (calleeLayout P.length takeIdentity) .Read tablePlace = true := rfl
    simp only [ownerMoveOk, usable, fresh, Bool.and_self]
  exact ⟨entryFacts takeIdentity, .skip,
    .returnOwned rfl (.atom (.move (old := .int true) (G := [.int false]) allowed rfl rfl rfl))⟩

theorem takeIdentityProgramTyped : programType ⟨[takeIdentity], callTake⟩ [.int true] := by
  constructor
  · intro d member
    simp at member
    subst d
    exact takeIdentityTyped _
  · refine ⟨[.int false], .eval (.callOwned (d := takeIdentity) (gs := [none]) rfl rfl
      (.cons (.takeMove rfl (.move (old := .int true) rfl rfl rfl rfl)) .nil) ⟨?_, ?_⟩)⟩
    · intro g member
      cases member
    · intro n pm t m found mode_
      match n with
      | 0 =>
        simp [takeIdentity] at found
        obtain ⟨rfl, rfl⟩ := found
        simp [loanMode] at mode_
      | n+1 => simp [takeIdentity] at found

end Core1.Examples
