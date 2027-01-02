"""Negative controls over fresh Core. Run with ANDC set."""
from copy import deepcopy
import os
from pathlib import Path
import unittest
from unittest.mock import patch

import byte_is as pilot
import z3 as z


def mutate(fn, before, after):
    result = deepcopy(fn)
    for ops, _ in result.blocks:
        for i, (op, args, rule) in enumerate(ops):
            if op == before:
                ops[i] = after, args, rule
                return result
    raise AssertionError("missing control site")


class Controls(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.body, cls.pred = pilot.load(Path(os.environ["ANDC"]).resolve(),
                                        pilot.ROOT / "compiler")

    def test_unsupported(self):
        with self.assertRaisesRegex(ValueError, "unsupported instruction"):
            pilot.analyze(self.body, mutate(self.pred, "Lt", "MissingOp"))

    def test_inverted_comparison(self):
        with self.assertRaisesRegex(ValueError, "body trap or missing return: sat"):
            pilot.analyze(mutate(self.body, "Eq", "Ne"), self.pred)

    def test_reversed_guard(self):
        body = deepcopy(self.body)
        ops, (term, (test, yes, no)) = body.blocks[1]
        self.assertEqual(term, "Branch")
        body.blocks[1] = ops, (term, (test, no, yes))
        with self.assertRaisesRegex(ValueError, "body trap or missing return: sat"):
            pilot.analyze(body, self.pred)

    def test_unknown_is_inconclusive(self):
        with patch.object(z.Solver, "check", return_value=z.unknown):
            for result in (z.sat, z.unsat):
                with self.assertRaisesRegex(ValueError, "unknown"):
                    pilot.query("incomplete", True, result)


if __name__ == "__main__":
    unittest.main()
