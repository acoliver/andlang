"""Translate the validator's Rocq JSON extraction into executable, total Lean."""
import re

TYPES = dict(unit="Unit", nat="Nat", bool="Bool", prod="Prod", list="List", option="Option")
CONS = {
    "Tt": "Unit.unit", "O": "Nat.zero", "S": "Nat.succ", "True": "true", "False": "false",
    "Pair": "Prod.mk", "Nil": "List.nil", "Cons": "List.cons", "Some": "Option.some",
    "None": "Option.none",
}


BASE_CONS = CONS.copy()

def reset():
    CONS.clear()
    CONS.update(BASE_CONS)


def ident(n):
    if not re.fullmatch("[a-zA-Z_][a-zA-Z_0-9']*", n):
        raise ValueError(n)
    return "r_" + n


def var(n):
    return "_" if n == "_" else "x_" + ident(n)


def app(f, args):
    return "(" + " ".join([f, *args]) + ")" if args else f


def ty(t):
    k = t["what"]
    if k == "type:arrow":
        return "(" + ty(t["left"]) + " → " + ty(t["right"]) + ")"
    if k == "type:varidx":
        return "A" + str(t["name"])
    if k == "type:var":
        return var(t["name"])
    if k == "type:glob":
        n = t["name"]
        args = t["args"]
        if args == [{"what": "type:unknown"}] and n in ("carrier", "bit", "erased", "option"):
            args = []
        return app(TYPES.get(n, ident(n)), [ty(a) for a in args])
    raise ValueError(t)


def expr(t):
    k = t["what"]
    if k == "expr:rel":
        return var(t["name"])
    if k == "expr:global":
        return ident(t["name"])
    if k == "expr:apply":
        return app(expr(t["func"]), [expr(a) for a in t["args"]])
    if k == "expr:constructor":
        if t["name"] in ("O","S"):
            n = 0
            while t["what"] == "expr:constructor" and t.get("name") == "S":
                n += 1
                t = t["args"][0]
            if t["what"] != "expr:constructor" or t.get("name") != "O":
                return "(Nat.add " + expr(t) + " " + str(n) + ")"
            return str(n)
        return app(CONS[t["name"]], [expr(a) for a in t["args"]])
    if k == "expr:coerce":
        # Let Lean check the recovered leaf type. Never insert a cast.
        return expr(t["value"])
    if k == "expr:lambda":
        if not t["argnames"]:
            return expr(t["body"])
        return "(fun " + " ".join(map(var,t["argnames"])) + " => " + expr(t["body"]) + ")"
    if k == "expr:let":
        return "(let " + var(t["name"]) + " := " + expr(t["nameval"]) + "; " + expr(t["body"]) + ")"
    if k == "expr:case":
        out = "(match " + expr(t["expr"]) + " with"
        for c in t["cases"]:
            p = c["pat"]
            if p["what"] == "pat:wild":
                pat = "_"
            elif p["what"] == "pat:rel":
                pat = var(p["name"])
            elif p["what"] == "pat:constructor":
                pat = app(CONS[p["name"]], list(map(var, p["argnames"])))
            else:
                raise ValueError(p)
            out += " | " + pat + " => " + expr(c["body"])
        return out + ")"
    raise ValueError(t)


def decl(d):
    k, n = d["what"], d["name"]
    if k == "decl:ind":
        if n in TYPES:
            return
        if any(c["name"] == "ToArgument" for c in d["constructors"]):
            print("mutual")
        if n.startswith("expression") and "Lend" + n[10:] not in CONS:
            print("mutual")
        params = d["argnames"]
        kind = "Type → Type" if n == "tree" else "Type"
        print("inductive", ident(n), "".join(f" ({var(a)} : {kind})" for a in params), ": Type where")
        for c in d["constructors"]:
            cn = ident(c["name"])
            CONS[c["name"]] = ident(n) + "." + cn
            args = list(map(ty, c["argtypes"]))
            if n == "tree" and c["name"] in ("Int", "Unit"):
                args = ["(x_r_F " + ("r_z" if c["name"] == "Int" else "Unit") + ")"]
            print("  |", cn, ":", " → ".join(args + [app(ident(n), list(map(var,params)))]))
        if any(c["name"] == "WantValue" for c in d["constructors"]):
            print("end")
        if n.startswith("argument") and any(c["name"] == "TakeExpr" for c in d["constructors"]):
            print("end")
    elif k == "decl:type":
        print("abbrev", ident(n), "".join(f" ({var(a)} : Type)" for a in d["argnames"]), ":=", ty(d["value"]))
    # JSON extraction erases the type constructor argument. Restore the
    # two leaf indices and the polymorphic mapper from Syntax and Memory.
    elif n == "tree_map":
        print("""def r_tree_map {F G : Type → Type} (f : (A : Type) → F A → G A) (t : r_tree F) : r_tree G :=
  match t with
  | .r_Int x => .r_Int (f r_z x)
  | .r_Unit x => .r_Unit (f Unit x)
  | .r_Record a b => .r_Record (r_tree_map f a) (r_tree_map f b)""")
    elif k in ("decl:term", "fixgroup:item"):
        t, v = d["type"], d["value"]
        s = ty(t)
        params = sorted(set(re.findall(r"\bA\d+\b", s)))
        par = ""
        for a in params:
            kind = "Type → Type" if "r_tree "+a+")" in s else "Type"
            par += f" {{{a} : {kind}}}"
        if t.get("name") == "iface" or (v["argnames"] and t["what"] != "type:arrow"):
            print(f"def {ident(n)} : {s} := {expr(v)}")
            return
        result = t
        for _ in v["argnames"]:
            if result["what"] != "type:arrow":
                print(f"def {ident(n)} : {s} := {expr(v)}")
                return
            result = result["right"]
        for name in v["argnames"]:
            par += f" ({var(name)} : {ty(t['left'])})"
            t = t["right"]
        body = expr(v["body"])
        if n in ("args5", "eval5", "args_with", "eval_ok", "plain_e"):
            for varname in (("g", "ifc") if n == "plain_e" else ("g",)):
                old = re.search(r"x_r_" + varname + r"[0-9]*\b", par)[0]
                body, par = (re.sub(old + r"\b", "x_r_"+varname, z) for z in (body, par))
        if n in ("args5", "eval5", "args_with", "eval_ok", "plain_e"):
            for name, normal in (("d", "d0"), ("args", "args"), ("a", "a")):
                if name == "a" and n != "plain_e":
                    continue
                if name == "d" and n == "plain_e":
                    continue
                found = re.search(r"x_r_" + name + r"[0-9]*\b", body if n == "plain_e" or n in ("eval5", "eval_ok") and name == "args" else par)
                if found:
                    old = found[0]
                    body, par = (re.sub(old + r"\b", "x_r_" + normal, z) for z in (body, par))
            program = ty(d["type"]["left"])
        if n not in ("eval5", "eval_ok", "plain_e"):
            print(f"def {ident(n)}{par} : {ty(t)} :=\n  {body}")
        # Specialise the two callbacks that visit nested TakeExpr nodes.
        # Expose the smaller expression to Lean's termination checker.
        global args5
        if n in ("args5", "args_with"):
            args5 = (par[par.index(" (x_r_d"):],body)
        if n in ("eval5", "eval_ok"):
            callback = "(fun x_r_g' x_r_e' x_r_k' => (r_eval5 x_r_g x_r_d0 x_r_ls (List.cons x_r_l x_r_ss) x_r_g' x_r_e' x_r_k'))"
            fn, helper, nested, levels = "r_eval5", "r_args5", "nestedArgs", "x_r_ls "
            if n == "eval_ok":
                fn, helper, nested, levels = "r_eval_ok", "r_args_with", "firstArgs", ""
                callback = callback.replace("r_eval5", fn).replace("x_r_ls ", "")
            if body.count(callback) != 1:
                raise ValueError(f"{fn} changed")
            ps, inner = args5
            inner = inner.replace(helper + " x_r_ev", nested + " prog").replace(
                "x_r_ev x_r_g ", f"{fn} prog x_r_d0 {levels}x_r_ss x_r_g ")
            body = body.replace(helper + " " + callback, nested + " x_r_g")
            print(f"""mutual
def {fn}{par} : Bool :=
  {body}
termination_by sizeOf x_r_e
decreasing_by simp_wf; omega
def {nested} (prog : {program}){ps} : Bool :=
  {inner}
termination_by sizeOf x_r_args
decreasing_by all_goals simp_wf; omega
end""")
        if n == "plain_e":
            argument = CONS["TakeExpr"].split(".")[0]
            callback = "(r_forallb (fun x_r_a => (match x_r_a with | (" + argument + ".r_TakeExpr x_r_e') => (r_plain_e x_r_g x_r_ifc x_r_e') | _ => true)) x_r_args)"
            if body.count(callback) != 1:
                raise ValueError("plain_e changed")
            body = body.replace(callback, "(plainArgs x_r_g x_r_ifc x_r_args)")
            print(f"""mutual
def r_plain_e{par} : Bool :=
  {body}
termination_by sizeOf x_r_e
decreasing_by simp_wf; omega
def plainArgs (g : {program}) (i : r_iface) (xs : List {argument}) : Bool :=
  match xs with
  | [] => true
  | .r_TakeExpr e :: rest => r_plain_e g i e && plainArgs g i rest
  | _ :: rest => plainArgs g i rest
termination_by sizeOf xs
decreasing_by all_goals simp_wf; omega
end""")
    else:
        raise ValueError(k)
