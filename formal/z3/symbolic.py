"""Symbolic execution shared by the two validated Core exporters."""
import z3 as z


def require(condition, message):
    if not condition:
        raise ValueError(message)


def execute(fn, inputs, checks, helper=None, *, links=(), depth=0):
    """Follow typed Core paths. A budget exhaustion is an error, never an infeasible path."""
    require(depth <= 16, "call depth exceeded")
    traps = ("bounds", "fail", "requires", "overflow")
    outcomes = {tag: [] for tag in ("false", "true", *traps)}
    work = [(fn.entry, dict(enumerate(inputs)), {}, z.BoolVal(True))]
    visits = 0
    while work:
        pc, slots, regs, path = work.pop()
        path = z.simplify(path)
        if z.is_false(path):
            continue
        visits += 1
        require(visits <= 128, "path budget exceeded")
        ops, (term, args) = fn.blocks[pc]
        for op, (dst, *src), _ in ops:
            if op in ("Load", "GetSrc"):
                regs[dst] = slots[src[0]]
                continue
            if op == "ConstUsize":
                require(0 <= src[0] < 2**64, "bad usize constant")
                regs[dst] = z.BitVecVal(src[0], 64)
                continue
            if op == "ConstBool":
                require(src[0] in ("true", "false"), "bad Boolean constant")
                regs[dst] = z.BoolVal(src[0] == "true")
                continue
            r = [regs[x] for x in src]
            if op == "Store":
                slots[dst] = r[0]
            elif op == "Len":
                regs[dst] = r[0][0]
            elif op == "ByteAt":
                length, data = r[0]
                valid = z.ULT(r[1], length)
                outcomes["bounds"].append(z.And(path, z.Not(valid)))
                path = z.And(path, valid)
                regs[dst] = z.Select(data, r[1])
            elif op in ("Lt", "Le", "Gt", "Ge"):
                regs[dst] = {"Lt": z.ULT, "Le": z.ULE, "Gt": z.UGT, "Ge": z.UGE}[op](*r)
            elif op in ("AddUsize", "SubUsize"):
                x, y = r
                result = x + y if op == "AddUsize" else x - y
                ok = z.UGE(result, x) if op == "AddUsize" else z.UGE(x, y)
                outcomes["overflow"].append(z.And(path, z.Not(ok)))
                path = z.And(path, ok)
                regs[dst] = z.simplify(result)
            elif op == "Eq":
                regs[dst] = r[0] == r[1]
            elif op == "Ne":
                regs[dst] = r[0] != r[1]
            elif op == "Not":
                regs[dst] = z.Not(r[0])
            elif op == "ContractsOn":
                regs[dst] = checks
            elif op in ("CallEnsures", "CallTextEnsures", "CallLinked", "CallSelf"):
                if op == "CallSelf":
                    pred = execute(fn, r, checks, helper, links=links, depth=depth+1)
                else:
                    require(helper is not None, "missing callee")
                    pred = execute(helper, r, checks, links[0] if links else None,
                                   links=links[1:], depth=depth+1)
                for tag in traps:
                    outcomes[tag].append(z.And(path, pred[tag]))
                path = z.And(path, z.Or(pred["true"], pred["false"]))
                regs[dst] = pred["true"]
            else:
                raise ValueError(f"unsupported instruction {op}")
        if term == "Ret":
            bit = regs[args[0]]
            outcomes["true"].append(z.And(path, bit))
            outcomes["false"].append(z.And(path, z.Not(bit)))
        elif term == "RequiresFail":
            outcomes["requires"].append(path)
        elif term == "ContractFail":
            outcomes["fail"].append(path)
        elif term == "Goto":
            work.append((args[0], slots, regs, path))
        elif term == "Branch":
            test, yes, no = args
            work.append((yes, slots.copy(), regs.copy(), z.And(path, regs[test])))
            work.append((no, slots, regs, z.And(path, z.Not(regs[test]))))
        else:
            raise ValueError(f"unsupported exit {term}")
    return {key: z.simplify(z.Or(*paths)) for key, paths in outcomes.items()}
