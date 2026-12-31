# Verifying your programs

You can put executable contracts on your own Andlang functions today.
This guide uses two ordinary programs to show how to find a contract that
allows a wrong answer. It then shows which questions the planned static
verifier must answer for an application. For the proposed syntax, see
[the two-package debit](#prove-the-debit-in-another-package-proposal) and
[the batch proof](#check-every-prefix-of-a-batch).

## Check a withdrawal

The rule for this example is simple. A successful withdrawal must debit
the requested amount **and the fee**. For an opening balance of 100, an
amount of 30 and a fee of 2, the only correct closing balance is 68.

Here is the first implementation in [`withdraw.and`](../formal/cases/adequacy/withdraw.and).

```andlang
fn charged(balance: i64, withdrawal: i64, fee: i64) -> i64
    requires balance >= 0 && withdrawal > 0 && withdrawal <= balance
    requires fee >= 0 && fee <= balance - withdrawal
    ensures result >= 0 && result < balance
{
    balance - withdrawal - fee
}
```

The `requires` clauses define the inputs this function accepts. The caller
has to meet them. The `ensures` clause states what a caller can rely on
if the function returns normally. This body deducts the fee, but the
contract also permits 70. A caller relying only on this contract cannot
establish that the fee was charged.

### Try a different result

From the repository root, [build the self-hosted compiler](../README.md#build-and-run).
Use the compiler from this checkout so the examples and interpreter match.
The commands below use a POSIX shell and a fresh directory for the reports.
If you followed the [C bootstrap](../bootstrap/README.md), set `andc=./andlang`
instead of the first line.

```sh
andc=compiler/target/andl/release/andlang
reports=$(mktemp -d)
"$andc" interp --contracts=all --observe charged --alternative 70 \
  -o "$reports/weak.json" formal/cases/adequacy/withdraw.and
cat "$reports/weak.json"
```

The program runs normally. In the JSON file, look at `calls[0]`. The
function returned 68. The interpreter evaluated the same postcondition
with the supplied alternative, 70. Both satisfy it, so `weak` is true.
The interpreter checks the alternative you supply. It does not search
for one.

### State the exact debit

[`exact_fee.and`](../formal/cases/adequacy/exact_fee.and) tightens the
postcondition with `ensures balance - withdrawal - fee == result`. Run
the same observation against that program.

```sh
"$andc" interp --contracts=all --observe charged --alternative 70 \
  -o "$reports/exact.json" formal/cases/adequacy/exact_fee.and
cat "$reports/exact.json"
```

| Report and call | Opening balance | Actual result | Does 70 satisfy every postcondition? | `weak` |
|---|---:|---:|---|---|
| `weak.json`, first | 100 | 68 | Yes | `true` |
| `exact.json`, first | 100 | 68 | No | `false` |
| `exact.json`, second | 102 | 70 | Yes, it is the actual result | `false` |

A single pair of different permitted results demonstrates ambiguity for
a deterministic operation. A `false` flag only rules out this particular
witness. It leaves other inputs and alternatives open. For operations
that intentionally allow several results, specify which differences matter.

For your own code, start with `--contracts=all` and a call from `main`.
Observation currently supports a [restricted set of functions and methods](design/observed-calls.md).
Use a fresh output path for each run. The interpreter refuses to overwrite
an existing report. Ordinary [runtime contracts](spec/full/19-contracts.md)
support a wider range of programs.

## From one call to an application proof

The [formal plan](roadmap/formal-plan.md) separates three judgments.
The withdrawal shows why an application needs all three.

| Question | What a proof would establish |
|---|---|
| **Implementation** | For every admitted input, the body can perform both subtractions safely and meets its postconditions on return. |
| **Adequacy** | The contract covers the required inputs and determines the observable balance. A contract requiring exactly 70 for this input would also be deterministic. |
| **Requirements** | The public guarantees imply the independent rule that the account loses exactly the withdrawal plus the fee. A deterministic but incorrect contract fails here. |

Now consider insufficient funds. Both `charged` examples exclude them
through their preconditions. A public API required to handle that case
needs a wider domain. The `debit` function in [`withdraw.and`](../formal/cases/adequacy/withdraw.and)
returns a `Result` and specifies when the caller gets an error. The
[reference cases](../formal/cases/adequacy/README.md) check the debit law
in a mathematical model and replay selected Andlang calls. Proving those
properties for the compiled application is a further step.

## When your program uses the standard library

Suppose a payment is appended to a list. To prove the ledger still
contains every earlier payment, you need more than the new length.
You need a guarantee that `List.push` leaves all earlier entries in
order. Your application can use that guarantee at each call. The
library must prove it even when the list grows and moves its storage.

Andlang requires [proofs for the entire standard library](roadmap/formal-plan.md#standard-library-proofs-before-10)
before 1.0. Until a dependency has checked evidence, an application
proof relying on its contract remains conditional. A claim about an
external service, such as whether a write reaches durable storage,
also depends on the guarantees of that service.

## What works and what is planned

**Available today.** The compiler checks contract types and restricts effects
in clauses and in your `pure` functions. It trusts the bodies of `pure`
functions in the standard library. You can run preconditions, postconditions
and struct invariants. The interpreter can replay selected witnesses as above.
The [lexer pilot](../formal/pilot/Report.md) connects three real functions to
hand-written Rocq proofs. Its report names the assumptions behind each result.

The [application debit example](verification-application-debit.md) records a checked-input run, a weak contract with a fee-waiving implementation, the hand-written Rocq model, and the obligations a future independent replay must reconstruct. Its model is not derived from emitted Core, and its Rocq file is not yet kernel-checked.
There is no general `andlang verify` command yet.

**Planned workflow.** Write contracts, requirements and proof-only
definitions in ordinary `.and` modules. Keep the requirements independently
reviewable. A verifier will check functions against the contracts of
their dependencies, then check that those contracts compose to meet the
requirements. [Protocols](design/protocols.md) extend the same idea to
histories of operations, such as acquiring, transferring and releasing a
resource.

- **During development**, recheck the obligations affected by an edit.
  A private fix with an unchanged contract can reuse the caller's proof.
  The replacement implementation still has to meet that contract.
- **During review**, compare requirements, contracts and their dependencies
  against the approved baseline. Changing a helper that defines the fee
  can weaken a guarantee even when the contract text stays the same.
- **In strict CI**, require independently replayed evidence for required
  claims. Conditional results need explicit approval of their named
  assumptions. Missing evidence, unsupported features and timeouts leave
  the claim open. Ordinary builds run no proof search or replay.

The [roadmap](roadmap/README.md) gives the delivery order. The
[verification architecture](design/formal-verification.md) explains how
the same semantics applies to applications and to the compiler that
builds them. [Chapter 20](spec/full/20-semantics.md) describes how far
a checked source property is intended to carry into generated code.

## Prove the debit in another package (proposal)

The remaining examples are conformance cases for the [proposed rules](spec/full/19-contracts.md#first-profile).
Their syntax and commands are inactive. All output, including exit status,
is illustrative. Start each variation from the indicated files. The
[design review](design/application-verification.md) explains the choices.

Use two [library packages](spec/full/09-modules.md). Give `shop` the path
dependency `pay = { path = "../pay" }`. Run the proposed commands from
`shop`. A reviewer supplies the rule in `shop/src/laws.and`: for every
funded payment, the closing balance plus the two charges must equal the
opening balance. Count in mathematical integers so that even asking
whether the funds suffice cannot overflow.

```andlang-fragment
import pay

ghost requirement debit(b: i64, w: i64, f: i64) for pay.charged {
    requires w > 0 && f >= 0 && math(w) + math(f) <= math(b)
    ensures math(result) + math(w) + math(f) == math(b)
}
```

Here is `pay/src/lib.and`, adapted from [`exact_fee.and`](../formal/cases/adequacy/exact_fee.and).
It has no `mut` parameter, so it may write nothing its caller can see. It
uses machine subtraction even in the executable clauses.

```andlang-fragment
pub fn charged(balance: i64, withdrawal: i64, fee: i64) -> i64
    requires withdrawal > 0 && withdrawal <= balance
    requires fee >= 0 && fee <= balance - withdrawal
    ensures balance > result
    ensures balance - withdrawal - fee == result
{
    balance - withdrawal - fee
}
```

The client in `shop/src/lib.and` needs only the public interface:

```andlang-fragment
import pay

pub fn receipt() -> i64
    ensures result == 68
{
    pay.charged(100, 30, 2)
}
```

Neither library imports `laws`. List it in `shop/andlang.toml` so that the
proposed [driver](spec/full/19-contracts.md#roots-and-laws) reads
`shop/src/laws.and` alongside `lib.and`:

```toml
[verify]
laws = ["laws"]
```

Even selecting only
`--root=shop:lib:receipt` reaches `pay:lib:charged` and therefore
`shop:laws:debit`. That law is why `charged` must determine its result. No
law names the receipt, so it owes the `determined` row only when a policy
asks for it. The policy in `/ci/shop.base` does, and `result == 68` meets
it. The policy requires R only for `charged`.

To check the same law from `pay`, supply `shop` separately. Adding a
dependency on `shop` to `pay` would create a package cycle.

```sh
andlang claims --law-package=../shop --baseline=/ci/pay.base
andlang verify --law-package=../shop --root=pay:lib:charged --total --bundle=pay.av
andlang proof replay pay.av --strict --baseline=/ci/pay.base
```

`shop` resolves its import to this instance of `pay`. The driver attaches
`debit` without selecting `receipt`. Replay takes `../shop` from `pay.av`
and resolves it again. Assume `/ci/pay.base` protects `shop` and this
attachment and approves the `front` premise below. All three commands
exit 0. Without the extra package, the command
`andlang verify --total --strict --baseline=/ci/pay.base` reports
`uncovered:missing-law` (exit 1). Return to `shop` for the receipt proof.

At the call, prove `0 < 30 <= 100`, then `0 <= 2 <= 100 - 30`.
Substitute in the second guarantee: `100 - 30 - 2 == result`.
Thus the receipt can promise 68. The first guarantee alone only puts
an upper bound on the result.

No hand proof is needed. For arbitrary admitted `b, w, f`, the first
precondition puts `b - w` in `[0, b)` even on entries rejected by the
second. The second puts `(b - w) - f` in `[0, b - w]`. Both intervals
fit `i64`. Check five subtraction sites separately: one in the second
precondition, two in the body and two in the guarantee. The body returns
the specified value, strictly below `b`. For adequacy, `(1,1,0)`
inhabits the domain, every required input satisfies both preconditions,
and the same arithmetic supplies a feasible result. Equality fixes it
uniquely. For the requirement, add `w` and `f` back to **any** result
allowed by the interface. The range proofs justify that step.

```sh
andlang claims --baseline=/ci/shop.base --format=json
andlang verify --total --baseline=/ci/shop.base --bundle=debit.av
andlang proof replay debit.av --strict --baseline=/ci/shop.base
```

For these examples assume a Linux x86-64 target, contracts `all`,
checked Core semantics and replay for every successful goal, and one
open premise `front` (the resolved source elaborates to this Core).
Assume the protected baseline approves that exact premise for these
claims and providers. These are test inputs. No such application replay
has run. Here is an extract of the text rows, followed by one row from
the same `verify` with `--format=json`. Paths start at the package name.
Each span is line, column and length in bytes.

```text
pay/src/lib.and:1:8/7 A/pay:lib:charged/determined/root conditional evidence=g2:t2 premises=front next=discharge front
pay/src/lib.and:5:5/44 I/pay:lib:charged/clause-holds/ensures.1 conditional evidence=g1:t1 premises=front next=discharge front
shop/src/lib.and:4:5/20 I/shop:lib:receipt/clause-holds/ensures.0 conditional evidence=g4:t4 premises=front next=discharge front
shop/src/laws.and:5:5/51 R/shop:laws:debit/law/ensures.0 conditional evidence=g3:t3 premises=front next=discharge front
```

```json
{
  "id": "I/pay:lib:charged/clause-holds/ensures.1",
  "judgment": "I", "function": "pay:lib:charged",
  "kind": "clause-holds", "identity": "ensures.1",
  "span": {"file":"pay/src/lib.and","line":5,"column":5,"bytes":44},
  "status": "conditional", "premises": ["front"],
  "evidence": [{"goal":"g1","theorem":"t1"}], "next":"discharge front"
}
```

Each command exits 0. Remove approval for `front` and strict replay
exits 1 with the same conditional rows. Replaying these Core goals cannot
close `front`. That takes separate checked evidence that the source
elaborates to this Core. With that evidence replayed too, the rows become
`proved` with empty premise lists.

Leave the baseline out of `verify` and the bundle has no proof that the
receipt determines its result. Strict replay cannot search for one, so it
reports `A/shop:lib:receipt/determined/root` as `uncovered` and exits 1.

### Read a report without a bundle

Put `fn idle() {}` alone in `small/src/lib.and` and run `andlang verify
--root=small:lib:idle --format=json`. The private function has no checks or
calls. At the default level only its empty frame needs proof. This complete
development report exits 0. The digests are illustrative. `g1` and `t1` refer
to the in-memory manifest. Add `--bundle=idle.av` to retain the evidence.

```json
{
  "schema":"app1-v1", "command":"verify", "profile":"app1",
  "target":"x86_64-unknown-linux-gnu", "mode":"all", "level":"aorte",
  "roots":["small:lib:idle"], "law_packages":[], "attachments":[],
  "strict":false,
  "inputs":{
    "sources":"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
    "core":"bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"
  },
  "budgets":{"search_ms":5000,"replay_ms":30000},
  "changes":[], "diagnostics":[],
  "trust":[{"id":"front","proposition":"the resolved source elaborates to this Core"}],
  "rows":[{
    "id":"I/small:lib:idle/frame/root", "judgment":"I",
    "function":"small:lib:idle", "kind":"frame", "identity":"root",
    "span":{"file":"small/src/lib.and","line":1,"column":4,"bytes":4},
    "status":"conditional", "premises":["front"],
    "evidence":[{"goal":"g1","theorem":"t1"}], "next":"discharge front"
  }]
}
```

### Remove the law but keep the code

Back in `shop`, remove `src/laws.and` and its `laws` entry in the manifest
without approval. Removing only the file is a source error (exit 2),
because the manifest still names the module. The receipt still returns 68.
Without a baseline, `andlang verify --total` reports no attached laws and
exits 0 under the same proof assumptions. It makes no claim about debit
intent. Compare against the protected inventory:

```sh
andlang claims --baseline=/ci/shop.base
andlang verify --total --strict --baseline=/ci/shop.base
```

The comparison exits 0. Strict verification exits 1 even with a fresh
proof of the receipt. Here are selected lines with shortened digests:

```text
removed A/pay:lib:charged/inclusion/shop:laws:debit old=2f14 new=null readers=[R/shop:laws:debit/law/ensures.0,R/shop:laws:debit/service/root] approval=missing
removed R/shop:laws:debit/law/ensures.0 old=5b17 new=null readers=[] approval=missing
strict refusal: R/shop:laws:debit/law/ensures.0 uncovered:missing-law next=restore shop/src/laws.and
```

The full output also lists the law's `domain` and `service` rows, and the
`determined` row of `charged` that only this law selected. The law has no
partial operation, so it has no definedness rows. Restore the law and its
manifest entry before the next examples. Adding a public operation also
changes the inventory. Strict CI requires approval and coverage of the new
operation even if a filter still selects only the old receipt.

### Three changes with different repairs

For each trial run `andlang verify --total` again. Each exits 1.
Keep the law fixed. The tables show selected rows by judgment and site.
Assume search proposes the inputs and alternatives shown and the driver
runs them through its library harness. A run of the original fixture alone
cannot supply evidence for a different package.

**Reject the call.** Replace the receipt call with `pay.charged(31, 30, 2)`.
Only 1 remains before the fee. The second precondition fails. The
interpreter can run `receipt()` with checks on to confirm the failure.

| Site | Status | Next action |
|---|---|---|
| I receipt, call-permitted, requires.0 | `conditional` on `front` | `0 < 30 <= 31` holds. |
| I receipt, call-permitted, requires.1 | `refuted` | Handle insufficient funds before calling. |
| I receipt, no-panic | `refuted` | The same run stops at the failed precondition. |
| I receipt, ensures.0 | `uncovered` | Establish the call first. No guarantee applies here. |

The refuted precondition has this row in the JSON report:

```json
{
  "id":"I/shop:lib:receipt/call-permitted/sem.desugar.call@+3%3A5%2F22.requires.1",
  "judgment":"I", "function":"shop:lib:receipt",
  "kind":"call-permitted",
  "identity":"sem.desugar.call@+3%3A5%2F22.requires.1",
  "span":{"file":"shop/src/lib.and","line":6,"column":5,"bytes":22},
  "status":"refuted", "reason":"precondition is false",
  "path":["shop:lib:receipt","pay:lib:charged"],
  "premises":[], "evidence":[{"run":"interp:1"}],
  "witness":{"args":[31,30,2],"requires":[true,false]},
  "next":"Handle insufficient funds before calling"
}
```

**Omit the fee.** Restore the client. Replace the provider with the
function from [`omitted_fee.and`](../formal/cases/adequacy/omitted_fee.and),
exported under the same name so the client's imports stay fixed:

```andlang-fragment
pub fn charged(balance: i64, withdrawal: i64, fee: i64) -> i64
    requires balance >= 0 && withdrawal > 0 && withdrawal <= balance
    requires fee >= 0 && fee <= balance - withdrawal
    ensures result == balance - withdrawal - fee
{
    balance - withdrawal
}
```

The extra `balance >= 0` follows from `0 < withdrawal <= balance`, so
both versions admit the same calls. Run `receipt()` in the interpreter.
It reaches the provider's check with 70, where the clause demands 68, and
stops there. No lemma can establish that equality.

| Site | Status | Next action |
|---|---|---|
| I charged, ensures.0 | `refuted` | Restore `- fee` in the body. |
| A charged, determined | `conditional` on `front` | The equality still determines one result. |
| R debit, law | `conditional` on `front` | The summaries still imply the law. |
| R debit, service | `refuted` | The provider fails on a required input. |
| I receipt, ensures.0 | `conditional` on `front` and I charged, ensures.0 | The implication holds, but its second premise is refuted above. |
| I receipt, no-panic | `refuted` | The run stops in the provider's check. |

The receipt's `ensures.0` row says only what follows if the provider keeps
its promise. No approval can waive the refuted premise, so the package
cannot pass until the provider is repaired.

**Weaken the guarantee.** Instead use the correct body and the range
clause from [`withdraw.and`](../formal/cases/adequacy/withdraw.and):

```andlang-fragment
pub fn charged(balance: i64, withdrawal: i64, fee: i64) -> i64
    requires balance >= 0 && withdrawal > 0 && withdrawal <= balance
    requires fee >= 0 && fee <= balance - withdrawal
    ensures result >= 0 && result < balance
{
    balance - withdrawal - fee
}
```

Observe the call from `receipt()` with alternative 70 as in the
[executable example](#try-a-different-result). Both 68 and 70 pass.
The Rocq model evaluates the independent law on that permitted alternative:
`70 + 30 + 2 != 100`. This pair rules out determination. Observing 68
alone could never establish the general debit law.

| Site | Status | Next action |
|---|---|---|
| I charged, ensures.0 | `conditional` on `front` | The body satisfies the range. |
| A charged, determined | `weak` | Exclude the alternative 70. |
| R debit, law | `weak` | Specify the fee for every admitted input. |
| I receipt, ensures.0 | `uncovered` | At 70 the implication from `0 <= r < 100` to `r == 68` fails. The observed body returned 68. |

Here is the corresponding row from `andlang verify --total --format=json`
when the interpreter confirms the alternative. Without confirmation the
solver's pair would remain a `candidate`.

```json
{
  "id":"A/pay:lib:charged/determined/root",
  "judgment":"A", "function":"pay:lib:charged",
  "kind":"determined", "identity":"root",
  "span":{"file":"pay/src/lib.and","line":1,"column":8,"bytes":7},
  "status":"weak", "reason":"two permitted results",
  "path":["shop:lib:receipt","pay:lib:charged"],
  "premises":[], "evidence":[{"run":"interp:1"}],
  "witness":{"args":[100,30,2],"actual":68,"alternative":70,"ensures":[[true],[true]]},
  "next":"Specify the exact debit in pay.charged"
}
```

For comparison, keep the preconditions but use `balance - withdrawal`
as the body and `ensures result == balance - withdrawal` as the guarantee.
Now 70 is the **only** permitted result at `(100,30,2)`. Determination
passes conditionally. That one observation gives
`R/shop:laws:debit/law/ensures.0` status `weak` (exit 1). The run also
refutes `I/shop:lib:receipt/clause-holds/ensures.0`: the receipt's body
produces 70, its exit check requires 68 and the call never returns.

### Check every prefix of a batch

Use a fresh package `batch` with no dependencies. Process at most four
payments of 1 to 100 units each. Charge 2 per payment. Require 408 units
up front even for a shorter list. That policy reserves enough for four
maximum charges. The independent rule in `batch/src/laws.and` counts
payments and fees separately. It covers the empty list too. List the
module under `[verify]` in `batch/andlang.toml`, as for `shop`.

```andlang-fragment
import self.lib

ghost requirement settle(b: i64, xs: [i64]) for lib.post {
    requires b >= 408 && xs.len() <= 4
    requires forall j in 0..xs.len() => xs[j] > 0 && xs[j] <= 100
    ensures math(result) + sum(snapshot(xs), xs.len()) + 2 * math(xs.len()) == math(b)
}
```

Here is `batch/src/lib.and`. The snapshot freezes the input elements.
`sum(s, i)` adds the first `i` elements as mathematical integers.
The lemma opens one step of that definition. Its call supplies the
relation between consecutive sums at the point the loop needs it.

```andlang-fragment
proof fn extend(s: seq, k: usize)
    requires k < s.len()
    ensures sum(s, k + 1) == sum(s, k) + math(s[k])
{
    compute
}

pub fn post(opening: i64, xs: [i64]) -> i64
    requires opening >= 408 && xs.len() <= 4
    requires forall j in 0..xs.len() => xs[j] > 0 && xs[j] <= 100
    ensures ghost math(result) == math(opening) - sum(snapshot(xs), xs.len()) - 2 * math(xs.len())
{
    ghost const s = snapshot(xs)
    var left = opening
    var i: usize = 0
    while i < xs.len()
        invariant i <= xs.len()
        invariant ghost math(left) >= 102 * (4 - math(i))
        invariant ghost math(left) + sum(s, i) + 2 * math(i) == math(opening)
        decreases xs.len() - i
    {
        proof extend(s, i)
        left = left - xs[i] - 2
        i += 1
    }
    left
}
```

For `opening = 408` and `[30, 10]`, check the balances `408, 376, 364`.
The proof covers every admitted list by the following steps:

1. At entry `i = 0`, `sum(s, 0) = 0` and `left = opening >= 4 * 102`.
   The empty list exits here. The length bound makes the initial measure
   defined. The quantifier reads only indices strictly below the length.
2. On the true edge `i < xs.len() = s.len() <= 4`. Thus both reads are
   in bounds, `i + 1` fits `usize` and the lemma's precondition holds.
   For arbitrary `k < s.len()`, the successor fits since the length fits.
   Expanding the successor sum gives exactly the lemma's right side.
3. The quantified clause gives `1 <= xs[i] <= 100`. The reserve gives
   `left >= 102`. Both subtractions stay between zero and the old `left`.
   Spending at most 102 leaves at least `102 * (4 - (i + 1))`.
   Substitute `sum(s,i+1) = sum(s,i) + math(s[i])` and `s[i] = xs[i]` in
   the new balance equation. The extra amount and 2 cancel the debit.
4. The index stays within the length. The measure falls by one and stays
   nonnegative. At exit `i = xs.len()` gives the postcondition. The shared
   borrow leaves the input unchanged. The required domain implies the
   preconditions, and `(408, [])` witnesses admission. The harness builds a
   slice from an array: for `(408, [30])` it binds `const a: [i64; 1] = [30]`
   and calls `post(408, a[..])`. For length `n`, the total charge is between
   `3*n` and `102*n <= 408`. The specified result fits and is unique.
   Rearranging its equation proves `settle` from the summary alone.

Run `andlang verify --total` from `batch` with the same target and
`front` premise. The complete version exits 0. Every row is
`conditional` on `front`, as in this extract:

```text
A/batch:lib:post/determined/root
I/batch:lib:extend/clause-holds/ensures.0
I/batch:lib:extend/step/step.0
I/batch:lib:post/application/call.0
I/batch:lib:post/binding/ghost.0
I/batch:lib:post/descent/loop.0.back.0.decreases.0
I/batch:lib:post/exit/loop.0.false.root
I/batch:lib:post/init/loop.0.entry.invariant.2
I/batch:lib:post/premise/call.0.requires.0
I/batch:lib:post/preserve/loop.0.back.0.invariant.2
R/batch:laws:settle/law/ensures.0
R/batch:laws:settle/service/root
```

The preservation row points to `batch/src/lib.and:19:9`, the third
invariant on the first loop's fallthrough edge. Both edits below keep
that locator. The inputs to its proof change.

**Delete `proof extend(s, i)`.** The application and premise disappear.
So do the rows of `extend` itself, since nothing selected uses it now.
`I/batch:lib:post/preserve/loop.0.back.0.invariant.2` is `unknown`
(exit 1). After substitution and cancellation, the remaining goal is
`sum(s,i+1) == sum(s,i) + math(s[i])` given `i < s.len()`, the snapshot
and the header facts. Default search cannot unfold this symbolic sum.
The guarantee and the `service` row of `settle` depend on this goal and are
`uncovered`. This case assumes a clean session, default search and no
other submitted evidence. A replayed proof found another way would close
the goal. Restore the lemma call.

**Replace the update with `left = left - xs[i]`.** Now
`I/batch:lib:post/preserve/loop.0.back.0.invariant.2` is `refuted`
(exit 1). On `(408, [30])` the interpreter reaches the back edge with
`i = 1` and `left = 378`. Rocq reconstructs `s` from the entry trace
and checks `378 + 30 + 2 != 408` at that visit. The same run returns 378
where the ghost guarantee requires 376, so
`I/batch:lib:post/clause-holds/ensures.0` is `refuted` too. That input is in
the domain of `settle`, so `R/batch:laws:settle/service/root` is also
`refuted`. Restore the fee.

For either failing edit the summary still determines the result and
implies `settle`. Reuse those derivations. To resume, fix the indicated
line and repeat the command. Recheck the affected proof and bind the
new body before accepting the package. The [edit rules](spec/full/19-contracts.md#changes-and-approval)
explain when a caller needs new proof search.

**Weaken only the ghost guarantee.** Restore the body and use
`ensures ghost math(result) <= math(opening)`. Because admission is
executable, the [witness rules](spec/full/19-contracts.md#negative-evidence) require an actual normal return.
On `(408, [30, 10])` the interpreter checks admission and returns 364.
Rocq replays that trace and checks the ghost guarantee for 364 and the
alternative 365 at the same entry. Both pass, so `determined` is `weak`
(exit 1). The law rejects 365 because `365 + 40 + 4 != 408`, so
`R/batch:laws:settle/law/ensures.0` is `weak` as well.

The two rows need different evidence. `determined` needs the actual return
of 364 and the guarantee checked at both results. Without that run the pair
is only a `candidate`. The law row needs the entry checked against both
domains, then the guarantee and the law evaluated at 365. It does not need
the run. If an evaluator refuses a step, only the rows that need that step
lose their evidence.
