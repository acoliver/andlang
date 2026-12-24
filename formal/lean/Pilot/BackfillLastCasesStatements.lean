import Pilot.BackfillLastCasesProofs

set_option autoImplicit false

namespace Core0.LastCases.Statements
open Pilot.Memory Pilot.Ownership CallGraph CallCases

example (nodes : List Node) (pc : Nat) : (graph nodes).code pc = nodes.get? pc := rfl
example : List Job → Program := chain
example : Bool → Program := saved
example : certified lastUse (fun v F => v = .int 7 ∧ F = full) 0 full := lastUseChecks
example : run lastUse never initial = some (.done (.int 7) [occupied (.int 0)] []) :=
  cleanupChangesSlot
example : ∀ post : Value → Facts → Prop, ¬ certified lies post 0 full := forgedLast
example : ∀ post : Value → Facts → Prop, ¬ certified noEnd post 0 full := stillLive
example : ∀ post : Value → Facts → Prop,
    ¬ certified (chain (reassigned ++ [clear, .touch 1])) post 0 full := reassignmentBad
example : certified (chain (reassigned ++ [.touch 1, .last 1, clear]))
    (fun v F => v = .int 7 ∧ F = full) 0 full := overwrittenSlot
example : ∀ post : Value → Facts → Prop, ¬ certified join post 0 full := oneArmBad
example : ∀ post : Value → Facts → Prop, ¬ certified (saved false) post 0 full := savedFallBad
example : ∀ post : Value → Facts → Prop, ¬ certified (saved true) post 0 full := savedBreakBad
example : ∀ post : Value → Facts → Prop, ¬ certified crossCall post 0 full := cannotDelegateWriter

example : ∀ (jobs : List Job) (post : Value → Facts → Prop),
    run (chain jobs) never pairStore = some .wrong → ¬ certified (chain jobs) post 0 pairFacts :=
  pairBad
example : ∀ post : Value → Facts → Prop,
    ¬ certified (chain [.watch 0 x [.Fst], replacePair, .touch 0]) post 0 pairFacts := discriminant
example : ∀ post : Value → Facts → Prop,
    ¬ certified (chain [.watch 0 x [.Fst], changeOther, .touch 0]) post 0 pairFacts := indexedSibling
example : run (chain [.watch 0 (fieldPlace .Fst) [], changeOther, .touch 0]) never pairStore =
    some (.done (.int 7) [occupied (.record (.int 3) (.int 9))] []) := fieldSibling

example : ∀ (f : Activation) (extra : loans) (p : place),
    clear_of .Change p (Core2.protect (effective f) extra).pending = true →
    Origins.transfer f.namesOf.active (.write p) = some f.namesOf.active := pendingWrite
example : ∀ (f : Activation) (extra : loans) (a : access) (p : place) (via : List Nat),
    Core2.authorize f.layoutOf (Core2.protect (effective f) extra) .Change a = some (p, via) →
    Origins.transfer f.namesOf.active (.write p) = some f.namesOf.active := writeProjects
example : ∀ (f : Activation) (extra : loans) (p : place),
    Core2.atomAllowed f.layoutOf (Core2.protect (effective f) extra) (.move p) = true →
    Origins.transfer f.namesOf.active (.write (Core1.localPlace f.layoutOf p)) =
      some f.namesOf.active := moveProjects
example : ∀ (f : Activation) (n : Nat) (e : Expr), named f n = some e →
    Origins.transfer f.namesOf.active (.use n) = some f.namesOf.active := readProjects
example : certified ownedExit (fun v F => v = .int 7 ∧ F = full) 0 full := ownedExitChecks

-- The other two roots of LastCasesAssumptions.v are inherited from Live.
example : ∀ (s : Live.Names) (xs : List Origins.Op) (t : Live.Names), Live.History s xs t →
    ∀ c v, Origins.agrees s.active c v →
      ∃ d w, Origins.run c v xs = some (d, w) ∧ Origins.agrees t.active d w := Live.erasedLast
example : ∀ (e : Origins.Env) (p : place), clear_of .Change p (Live.locks e) = true ↔
    Origins.transfer e (.write p) = some e := Live.maskExact

end Core0.LastCases.Statements
