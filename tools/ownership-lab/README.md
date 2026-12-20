# Andlang ownership experiments

Base [eec311845](https://github.com/acoliver/andlang/commit/eec3118458c87c2b53bb1294ca446cb07a59037b) · Linux x86-64 · GCC 14.2.0 · shared host

Keep [#246](https://github.com/acoliver/andlang/issues/246) focused on the next shared lifetime rule. These experiments are independent of S5 and do not change admission or proof requirements. The only compiler change on this branch is in [oc_live.and](../../compiler/src/oc_live.and). Leave it experimental given the full census result.

## How much work falls on a programmer?

The census measures coverage of compiler rules. It cannot tell us how many edits a programmer needs to verify a new module. At the base revision, a single rule for reading elements of a returned slice made ten existing functions count as decided without new proofs in Rocq. That is reuse within the compiler. It gives no automatic proof of what a function computes.

A useful separate trial would give an agent an unseen byte-buffer operation and a caller, fix the contract first, and permit edits only in the application. Record the first successful check, number of revisions, invariants or lemmas added, and any compiler assistance needed. Repeat with a different implementation preserving the same interface. Check that a deliberately incorrect neighbor still fails. Count a required compiler change or custom proof exporter as a tooling gap. Report ownership, runtime contract checks and static functional correctness separately.

Today [the lexer pilot](../../formal/pilot/BytesAt.md) still puts its loop invariant in Rocq. A programmer should eventually need to describe how the prefix already examined relates to the desired answer. Proving how the interpreter steps through each block should be reusable toolchain work.

## What to try next

Profile evidence generation on the functions with the most rows at the same program counter (PC). Check if they differ only in independent shared origins. Preserve different cleanup stacks, conditional moves, partial initialization and ties between names. A factored encoding should demonstrate that it represents exactly the same rows or prove a sound weakening for every incoming edge. Keep exact rows as a fallback. Never turn a budget failure into approval.

### Full compiler census

The profiled baseline and candidate ran concurrently on the same unmodified compiler source. Their `oc-census --blockers compiler` output matched byte for byte. Of 3,992 function rows including instances, 3,893 had a valid frame and 3,315 were valid throughout their reachable calls. The checker rejected 13, refused to build 86 and hit zero budgets. The largest frame held 4,780 rows against a 5,000-row limit. The peak at a single PC was 209.

| Single run | Liveness CPU | Evidence generation CPU | Elapsed |
|---|---:|---:|---:|
| Baseline | 1.235 s | 181.94 s | 510.42 s |
| Candidate | 1.081 s | 183.87 s | 513.72 s |

The liveness saving was about 0.03% of elapsed time. There was no end-to-end speedup. Evidence generation alone took about 147 times as much CPU as baseline liveness. These measurements do not establish how the remaining time is distributed.

`results/single-blockers.txt` counts distinct pairs of caller key and sole reachable blocker, excluding self-pairs and lists with multiple blockers. At this revision 15 other keys list `Parser.array_len`. Its focused dump shows a rejected call at +34 lending slot 9 twice. This is a lead, not an established cause. Eight each list `diag.json_borrow` and `Globals.expr_hint_inner`. A newly built function may reveal additional dependencies. Recheck after each rule.

### Liveness

The candidate consumes the operation list in order, avoiding repeated removal from its front. It indexes other branch destinations once per function. At label i, an End is needed for each name live after a predecessor and dead at i. Subtracting the live set at i removes i's own contribution from every predecessor. That leaves only the live sets at the other successors. The fixed point, grant stack, emitted operations and validator rules are unchanged.

- The pinned C seed was checked against Git blob `20989b06e397e42a1237517ce6a11945c415bbc5`. The original and patched compilers each checked their own source. The pilot found the two changed functions valid in isolation.
- `compare.py` extracted 378 distinct stand-alone literal inputs from four ownership test sources. Both compilers produced identical stdout, stderr and exit status for `oc` and `oc-mir`. The 163 true, 138 false and 77 refused inputs check agreement. This does not establish that all baseline decisions are correct.
- `check_edges.py` checked the label identity on 52,728 label decisions covering all three-node graphs with up to two ordered successors per node and all one-bit live-in assignments. These include cycles, duplicate targets and unreachable labels.
- With five measured runs after one warm-up and alternating order, median `oc-mir` process wall time on 512 sequential branches went from 364.77 to 188.26 ms. Each run checked identical MIR. The test stresses the changed code. See `results/mir.timings` for smaller cases and variation.
- An instrumented sample of 37 selected compiler functions yielded 35 built frames and two refusals. Graph dumps matched byte for byte. The original spent 0.049 s in liveness, including 0.0068 s in predecessor lookup, and 14.12 s generating evidence. The patch spent 0.041 s, 0.00024 s and 14.37 s respectively. CPU timings are single runs. Nested timers and competing jobs make small differences unreliable. Generation excludes the later validation pass. Avoid making the liveness patch a prerequisite for Gate 3.

A second instrumented pass recorded individual frames in `results/frames.tsv`. Of 15.03 CPU seconds generating evidence, 9.73 went to checking the body of `og_lower.expr` and 2.35 to `og_lower.call`. These are functions **being analysed** by the MIR checker, not time spent running the old lowering. They belong to the old path slated for retirement. The graph of `og_lower.expr` reaches 208 different rows at one PC. The graph of `oc_emit.emit_op` has three at most and still takes 1.37 s. Measure both row count and transfer cost before proposing a general merge rule. This is a selected sample, not a projection for every program.

### Branches

`nine-views.and` repeats one Boolean condition, creates nine views of two different strings, and keeps all the views live. The ownership graph follows both successors at each test. The program has just two runtime choices for that flag. The analysis explores combinations independently.

| Live views | Actual rows for main | Peak rows at one PC | Offline records | Pilot |
|---|---:|---:|---:|---|
| 3 | 111 | 8 | 49 | Accepted |
| 5 | 449 | 32 | 75 | Accepted |
| 7 | 1,795 | 128 | 101 | Accepted |
| 8 | 3,588 | 256 | 114 | Accepted |
| 9 | 5,001 | 256 so far | Incomplete | Over budget |

`probe.py` groups actual exported rows with identical PCs, facts, cleanup, name identities and suffixes. It varies only the slot numbers for shared local loan origins. It checks that the full Cartesian product of the per-name origin sets exactly matches the rows before counting them as one record. A correlated pair fails the product test. A separate finite model checks writes to both possible owners and a disjoint one. Both actual writes before the last read are rejected in the three-view controls.

This measures representational redundancy after generation. It saves no compiler time today. The 114 records are a count, not a byte size or a replacement validator. A future proof must establish that the compressed transfer and membership checks preserve every obligation. The nine-view limit remains in place.

### Correspondence

`probe.py` independently maps a small subset of the printed ownership MIR into expected main-body graph nodes, including absolute branch targets, watches, aliases, ends and calls. It compares these to the actual graph exported by `oc`. It detected 15 deliberate node changes across two fixtures. The probe checks one main function with a known prologue and stand-in convention. It cannot distinguish details absent from the dump, validate stand-in bodies, connect source to MIR or certify the compiler. The two outputs share the same frontend. Never use this check to accept code.

For 0.3, give ownership-relevant operations stable identities before execution and ownership diverge. Check the projection in both directions, including cleanup edges and all source effects. Where one event expands into multiple nodes, check the sequence, arguments and successors. Refuse unmatched effects. Retain the scope restrictions until the bridge has a formal statement and replayable evidence.

## Reproduce

Use a clean checkout of this research branch with the base commit available. Use Bash, Python 3.10+, Git and GCC. From the repository root run `bash tools/ownership-lab/reproduce.sh`. The runner restores the original liveness file from the base commit into a temporary baseline. It measures both compilers on that same baseline. Add `--sample` for the instrumented sample or `--profile` for the slower whole-compiler comparison. The runner works on a temporary copy. It uses the C seed at -O1 and compiles both generated compilers at -O0 so the numbers describe a development build. Run Python with assertions enabled.

The original run and the clean rerun used a patch applied to a temporary candidate. The branch runner reconstructs the same pair from Git. See `results/rerun.txt` for the second set of measurements. The instrumented comparisons were run separately. No Rust test harness, Rocq replay, release performance comparison or macOS/ARM/mobile build was run. This is a review candidate. Recheck current main, proof parity and independent review before considering integration.
