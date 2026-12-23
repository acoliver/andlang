# Verifying your programs

You can put executable contracts on your own Andlang functions today.
This guide uses two ordinary programs to show how to find a contract that
allows a wrong answer. It then shows which questions the planned static
verifier must answer for an application.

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

**Available today.** The compiler checks contract types and purity. You
can run preconditions, postconditions and struct invariants. The
interpreter can replay selected witnesses as above. The [lexer pilot](../formal/pilot/Report.md)
connects three real functions to hand-written Rocq proofs. Its report
names the assumptions behind each result. There is no general
`andlang verify` command yet.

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
