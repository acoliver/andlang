; Design fixtures for #11. Run with z3 contract-examples.smt2.
; Each query asks for a counterexample. SAT means one exists in this model.
; These are solver experiments, not checked Andlang or Rocq certificates.
(set-logic QF_LIA)
(define-fun U ((x Int)) Bool (and (<= 0 x) (<= x 18446744073709551615)))
(declare-const b Int)
(declare-const w Int)
(declare-const f Int)
(declare-const x Int)
(declare-const y Int)
(define-fun domain () Bool (and (U b) (U w) (U f)))
; Abstract observable encoding. -2 InvalidAmount, -1 NSF, otherwise Ok(balance).
; Int arithmetic in the specification. No negative executable unsigned values.
(define-fun bad () Bool (= w 0))
(define-fun nsf () Bool (and (> w 0) (> (+ w f) b)))
(define-fun ok () Bool (and (> w 0) (<= (+ w f) b)))
(define-fun spec ((out Int)) Bool
  (or (and bad (= out (- 2))) (and nsf (= out (- 1)))
      (and ok (= out (- b w f)))))
(define-fun weak ((out Int)) Bool
  (or (and bad (= out (- 2))) (and nsf (= out (- 1)))
      (and ok (U out) (<= out b))))
(define-fun implementation () Int
  (ite bad (- 2) (ite (> w b) (- 1)
    (ite (> f (- b w)) (- 1) (- b w f)))))
; A concrete witness for existence at each input also checks the implementation.

; One and only one guard | expected unsat
(push 1)
(assert (and domain (not (= 1 (+ (ite bad 1 0) (ite nsf 1 0) (ite ok 1 0))))))
(check-sat)
(pop 1)

; Omit NSF, leaving a hole | expected sat
(push 1)
(assert (and domain (not (or bad ok))))
(check-sat)
(get-value (b w f))
(pop 1)

; No admitted result for the implementation witness | expected unsat
(push 1)
(assert (and domain (not (spec implementation))))
(check-sat)
(pop 1)

; Two different observable results | expected unsat
(push 1)
(assert (and domain (spec x) (spec y) (distinct x y)))
(check-sat)
(pop 1)

; Weakened success clause admits two balances | expected sat
(push 1)
(assert (and domain (= b 100) (= w 20) (= f 3) (weak x) (weak y) (distinct x y)))
(check-sat)
(get-value (b w f x y))
(pop 1)

; New weak contract violates previous guarantee | expected sat
(push 1)
(assert (and domain (weak x) (not (spec x))))
(check-sat)
(get-value (b w f x))
(pop 1)

; Narrowed precondition excludes required NSF inputs | expected sat
(push 1)
(assert (and domain (not (<= (+ w f) b)) (> w 0)))
(check-sat)
(get-value (b w f))
(pop 1)

; Original executable sum can overflow | expected sat
(push 1)
(assert (and domain (> w 0) (not (U (+ w f)))))
(check-sat)
(get-value (b w f))
(pop 1)

; Both executed subtractions fit in guarded implementation | expected unsat
(push 1)
(assert (and domain (> w 0) (<= w b) (or (not (U (- b w))) (and (<= f (- b w)) (not (U (- b w f)))))))
(check-sat)
(pop 1)

; One fresh lease identity, one acquisition, normal success or query error.
; At the boundary exactly one verified terminal action or authorized transfer
; is owed on acquisition. Here this caller promises zero transfers.
(declare-const acquired Bool)
(declare-const queryError Bool)
(declare-const tookLease Bool)
(declare-const returnedToPool Bool)
(declare-const retired Bool)
(define-fun balanced () Bool
  (and (not tookLease)
       (= (ite acquired 1 0)
          (+ (ite returnedToPool 1 0) (ite retired 1 0)))))
; Each Boolean stands for one modeled event. Repeated events, provenance,
; actual driver correctness, cleanup failures and eventual progress need
; separate proofs. A real verifier checks transitions and identities.

; Early error bypasses release | expected sat
(push 1)
(assert (and (= returnedToPool (and acquired (not queryError))) (not retired) (not tookLease) (not balanced)))
(check-sat)
(get-value (acquired queryError returnedToPool))
(pop 1)

; Release on success and retire on error, neither on failed acquisition | expected unsat
(push 1)
(assert (and (= returnedToPool (and acquired (not queryError))) (= retired (and acquired queryError)) (not tookLease) (not balanced)))
(check-sat)
(pop 1)

; Silently passing responsibility out violates the caller contract | expected sat
(push 1)
(assert (and acquired tookLease (not retired) (not returnedToPool) (not balanced)))
(check-sat)
(pop 1)

; Range-only producer feeding a consumer that needs a prime.
; A small closed interval makes the prime predicate exact by enumeration.
; This is not a general primality checker or a randomness claim.
(define-fun inRange ((n Int)) Bool (and (<= 10 n) (<= n 20)))
(define-fun primeHere ((n Int)) Bool (or (= n 11) (= n 13) (= n 17) (= n 19)))

; Range alone permits a composite | expected sat
(push 1)
(assert (and (inRange x) (not (primeHere x))))
(check-sat)
(get-value (x))
(pop 1)

; Trial division by 2 and 3 in this interval supplies the consumer precondition | expected unsat
(push 1)
(assert (and (inRange x) (distinct (mod x 2) 0) (distinct (mod x 3) 0)
     (not (primeHere x))))
(check-sat)
(pop 1)

; Prime contract still admits a constant producer | expected sat
(push 1)
(assert (and (= x 11) (inRange x) (primeHere x)))
(check-sat)
(get-value (x))
(pop 1)

; Ranks are a sufficient rule for the modeled blocking acquisitions only.
(declare-const rankA Int)
(declare-const rankB Int)
; A then B is orderable | expected sat
(push 1)
(assert (< rankA rankB))
(check-sat)
(pop 1)
; Reversed nested acquisitions cannot share a strict order | expected unsat
(push 1)
(assert (and (< rankA rankB) (< rankB rankA)))
(check-sat)
(pop 1)

; Two individually synchronized reads followed by unguarded decisions to grant.
; Interleaving read-A, read-B, grant-A, grant-B from one free slot.
(declare-const free0 Bool)
(declare-const grantA Bool)
(declare-const grantB Bool)
; Both grants are possible in this schedule | expected sat
(push 1)
(assert (and free0 (= grantA free0) (= grantB free0) grantA grantB))
(check-sat)
(pop 1)
; Two atomic take-if-free transitions, naming the first winner A by symmetry.
; No intervening release. The implementation must separately prove atomicity.
; Double grant | expected unsat
(push 1)
(assert (and (= grantA free0) (= grantB (and free0 (not grantA))) grantA grantB))
(check-sat)
(pop 1)
