import Pilot.OriginOrder

/- Independent contracts for the audited OriginOrder declarations. These
   propositions are restated here so the compiler checks the public statements
   rather than only the declarations' names. -/

open OriginOrder
open OriginOrder.Cases
open Origins
open Pilot.Ownership

example : ∀ e : Env, Below e e := OriginOrder.reflexive

example : ∀ {e a b : Env}, Below e a → Below a b → Below e b :=
  @OriginOrder.transitive

example : ∀ {e a : Env}, Below e a → ∀ op : Op, ∀ {b : Env},
    transfer a op = some b → ∃ f, transfer e op = some f ∧ Below f b :=
  @OriginOrder.monotone

example : ∀ (g : Graph) (entry : Nat) (post : Env → Prop) (I : Invariant),
    OriginOrder.represented I entry [] →
      (∀ p A, I p A → ∃ es, g p = some es ∧
        (es = [] → ∀ E, Below E A → post E) ∧
        ∀ op q, (op,q) ∈ es →
          ∃ B, transfer A op = some B ∧ OriginOrder.represented I q B) →
      Certificate g entry post (OriginOrder.represented I) :=
  @OriginOrder.compressed

example : ∀ A : Env,
    Below (slot (.loan x)) A → Below (slot (.loan y)) A → False :=
  OriginOrder.Cases.noCommonState

example : transfer [] (.write x) = some [] ∧
    transfer (slot (.loan x)) (.write x) = none :=
  OriginOrder.Cases.droppingIsUnsafe

example : transfer (slot .scalar) (.use 0) = some (slot .scalar) ∧
    transfer [] (.use 0) = none :=
  OriginOrder.Cases.inventingIsUnsafe
