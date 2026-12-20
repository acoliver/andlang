# Effort trial 1 · bounded record reader

Freeze this protocol, the claims and Python oracle before implementing the reader. Use a 64-bit target. A streaming reader consumes at most a specified byte budget and stops after the first LF within that window. CR is data. Byte positions inside UTF-8 sequences are legal. A zero budget or exhausted source returns the starting position. No overflow is permitted, even at the maximum budget.

The three implementation goals are the exact clipped end of the read window, the first LF position or end, and the next offset returned by the client. Each must hold on all valid inputs without a fault. The executable reference definitions are part of the claims. The external oracle uses byte partitioning. Neither reference counts as proof.

1. Fill only the three body slots. Try the ordinary checker and the ownership pilot. Exercise each contract on the frozen corpus, including invalid input controls. Run a finite external comparison with contracts both enabled and disabled.
2. Replace only the scanner algorithm while preserving the claims and caller. Measure changed source lines, added proof material, interventions and iterations. If no static result exists, report proof maintenance as unmeasurable.
3. Inject an incorrect body for each function. Require an independent mismatch and an executable contract failure. Include an invalid borrow control to test the distinction between ownership and functional behavior.
4. Count one attempt per distinct submitted application revision, including failed submissions. Log infrastructure retries separately. Report elapsed agent session time separately from compiler runtime and future human effort. Track application clauses, helper source, proof edits, compiler edits and discharges with explicit denominators. Unavailable verification is a capability gap. Never convert execution success into a proof.
