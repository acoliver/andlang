; Symbolic Slot obligations for #11. Run with z3 protocol-examples.smt2.
; SAT and UNSAT refer to the displayed query. These fixtures are not replay certificates.
(set-logic QF_LIA)
; -1 denotes no owner. Clients and generations are nonnegative.
(declare-const g Int)
(declare-const h Int)
(declare-const c Int)
(declare-const a Int)
(declare-const b Int)
(declare-const u Int)
(declare-const v Int)
(declare-const grant Bool)
(declare-const other Bool)
(define-fun inv ((n Int) (o Int)) Bool
  (and (>= n 0) (>= o (- 1)) (=> (= n 0) (= o (- 1)))))
(define-fun free () Bool (= h (- 1)))
(define-fun step ((n Int) (o Int) (ok Bool)) Bool
  (ite free (and ok (= n (+ g 1)) (= o c))
            (and (not ok) (= n g) (= o h))))
(define-fun loose ((n Int) (o Int) (ok Bool)) Bool
  (ite free (and ok (> n g) (= o c))
            (and (not ok) (= n g) (= o h))))
(assert (and (inv g h) (>= c 0)))

; Initial state inhabited | expected sat
(push 1)
(assert (and (= g 0) free))
(check-sat)
(pop 1)

; Contradictory initial owner | expected unsat
(push 1)
(assert (and (= g 0) (= h c)))
(check-sat)
(pop 1)

; Opposite outcomes are harmless on disjoint guards | expected unsat
(push 1)
(assert (and free (>= h 0)))
(check-sat)
(pop 1)

; Required busy case omitted. State reached by one successful call | expected sat
(push 1)
(assert (and (= g 1) (= h 0) (= c 1) (not free)))
(check-sat)
(get-value (g h c))
(pop 1)

; Free guard is reachable | expected sat
(push 1)
(assert (and (= g 0) free))
(check-sat)
(pop 1)

; Conflict on that guard. Grant and unchanged owner cannot both hold | expected unsat
(push 1)
(assert (and free (step a u grant) (= u h)))
(check-sat)
(pop 1)

; A constructed successor witnesses feasibility for every legal input. Seek failure | expected unsat
(push 1)
(assert (not (step (ite free (+ g 1) g) (ite free c h) free)))
(check-sat)
(pop 1)

; Inductive preservation. Seek a bad successor | expected unsat
(push 1)
(assert (and (step a u grant) (not (inv a u))))
(check-sat)
(pop 1)

; Two different observations for fixed input | expected unsat
(push 1)
(assert (and (step a u grant) (step b v other) (or (distinct a b) (distinct u v) (distinct grant other))))
(check-sat)
(pop 1)

; Weak rule permits two different fresh generations | expected sat
(push 1)
(assert (and (= g 0) free (loose a u grant) (loose b v other) (= a 1) (= b 2)))
(check-sat)
(get-value (g h c a b))
(pop 1)

; Two representations of a free slot differ privately but project identically | expected sat
(push 1)
(assert (and free (= u 42) (= v 99) (distinct u v) (= (ite free (- 1) u) (ite free (- 1) v))))
(check-sat)
(pop 1)

; An old lease with generation 1 is presented after a later acquisition.
; Compute the actual next owner for two candidate release policies.
(define-fun releaseOwnerOnly () Int (ite (= h c) (- 1) h))
(define-fun releaseChecked () Int (ite (and (= h c) (= a g)) (- 1) h))
; Stale release after grant, release, regrant to same client. Owner-only check accepts | expected sat
(push 1)
(assert (and (= g 2) (= h c) (= a 1) (distinct a g) (= u releaseOwnerOnly) (distinct u h)))
(check-sat)
(get-value (h c g a u))
(pop 1)

; Generation-aware check denies stale release | expected unsat
(push 1)
(assert (and (distinct a g) (distinct releaseChecked h)))
(check-sat)
(pop 1)

; 8-bit wrapping implementation fails natural-number refinement | expected sat
(push 1)
(assert (and free (= g 255) (= a (mod (+ g 1) 256)) (not (step a c true))))
(check-sat)
(get-value (g a))
(pop 1)

; Always refusing preserves invariant but violates availability | expected sat
(push 1)
(assert (and free (= a g) (= u h) (inv a u) (not (step a u false))))
(check-sat)
(get-value (g h c))
(pop 1)

; Provider can report unknown commit, client accepts only success or rollback. Tags 0,1,2 | expected sat
(push 1)
(assert (and (or (= a 0) (= a 1) (= a 2)) (not (or (= a 0) (= a 1)))))
(check-sat)
(get-value (a))
(pop 1)
; Infinite retry in this particular model is witnessed by a repeatable
; self-loop with no fairness premise. A strict rank cannot decrease on it.

; A pending request can retry unchanged forever. The state has no other fields.
(define-fun retry ((n Int) (o Int) (pending Bool)) Bool
  (and pending (= n g) (= o h) (inv n o)))
; A reachable idle slot with a pending request has a repeatable retry | expected sat
(push 1)
(assert (and (= g 0) free (retry g h true)))
(check-sat)
(pop 1)
; The candidate rank g + h cannot decrease on this retry | expected unsat
(push 1)
(assert (and (retry a u true) (< (+ a u) (+ g h))))
(check-sat)
(pop 1)
