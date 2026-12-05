# MultiPL-E translator for Andlang (docs/evals/llm.md): the HumanEval
# prompts (signature and docstring, doctests translated) and their tests,
# in the shape of MultiPL-E's dataset_builder/humaneval_to_rs.py.
#
# Unlike Rust, Andlang has no list literal and does not infer the element
# type of an empty list, so test values are translated against the
# expected type rather than as text. Each gen_* method returns a `Value`:
# a string (what MultiPL-E's driver prints when no type is known) that
# also keeps its Python shape, rendered with the type of the parameter or
# result it stands for.
#
#   int -> i64, float -> f64, bool -> bool
#   str -> `str` as a parameter, `String` elsewhere
#   List[T] -> List[T], Tuple[...] -> (...), Optional[T] -> T?,
#   Dict[K, V] -> Map[K, V] (compared with a generated `map_eq`)
#
# Problems whose types cannot be expressed (Union, Any, untyped) or whose
# values do not fit (integers beyond i64) are skipped, and counted by the
# builder.

import ast
import re
from typing import List, Optional

DOCSTRING_LINESTART_RE = re.compile("""\n(\\s*)""")

I64_MIN, I64_MAX = -(2**63), 2**63 - 1

MAP_EQ = """
fn map_eq[K: Eq + Hash, V: PartialEq](a: Map[K, V], b: Map[K, V]) -> bool {
    if a.len() != b.len() { return false }
    for (k, v) in a {
        match b.get(k) {
            Some(w) => if !(v == w) { return false },
            None => return false,
        }
    }
    true
}
"""


class Value(str):
    """A translated expression, with its Python shape for typed rendering."""

    def __new__(cls, text, kind, value=None, items=(), keys=()):
        v = super().__new__(cls, text)
        v.kind, v.value, v.items, v.keys = kind, value, list(items), list(keys)
        return v


def translate_type(t, param=False) -> str:
    match t:
        case ast.Subscript(ast.Name(id), slice, _ctx):
            match id:
                case "List":
                    return "List[" + translate_type(slice) + "]"
                case "Tuple":
                    match slice:
                        case ast.Tuple(elts, _ctx):
                            return "(" + ", ".join(translate_type(e) for e in elts) + ")"
                        case _:
                            raise Exception(f"bad tuple: {slice}")
                case "Dict":
                    match slice:
                        case ast.Tuple([k, v], _ctx):
                            return f"Map[{translate_type(k)}, {translate_type(v)}]"
                        case _:
                            raise Exception(f"bad dict: {slice}")
                case "Optional":
                    return translate_type(slice) + "?"
                case other:
                    raise Exception(f"unsupported generic {other}")
        case ast.Name("int") | "int":
            return "i64"
        case ast.Name("float") | "float":
            return "f64"
        case ast.Name("bool") | "bool":
            return "bool"
        case ast.Name("str") | "str":
            return "str" if param else "String"
        case None:
            raise Exception("implicitly untyped")
        case _:
            raise Exception(f"unsupported annotation: {ast.dump(t) if isinstance(t, ast.AST) else t}")


def quote(s: str) -> str:
    out = []
    for ch in s:
        match ch:
            case "\\":
                out.append("\\\\")
            case '"':
                out.append('\\"')
            case "\n":
                out.append("\\n")
            case "\t":
                out.append("\\t")
            case "\r":
                out.append("\\r")
            case "{":
                out.append("{{")
            case "}":
                out.append("}}")
            case _ if ord(ch) < 0x20:
                out.append(f"\\u{{{ord(ch):x}}}")
            case _:
                out.append(ch)
    return '"' + "".join(out) + '"'


def render(v: Value, t, param=False) -> str:
    """`v` as an Andlang expression of the type annotated `t`."""
    match t:
        case ast.Subscript(ast.Name("Optional"), inner, _):
            if v.kind == "none":
                return "None"
            return f"Some({render(v, inner)})"
        case ast.Subscript(ast.Name("List"), elem, _):
            if v.kind != "list":
                raise Exception(f"expected a list, found {v}")
            if not v.items:
                return f"List[{translate_type(elem)}].new()"
            return "[" + ", ".join(render(x, elem) for x in v.items) + "][..].to_list()"
        case ast.Subscript(ast.Name("Tuple"), ast.Tuple(elts, _), _):
            if v.kind not in ("tuple", "list") or len(v.items) != len(elts):
                raise Exception(f"expected a tuple of {len(elts)}, found {v}")
            return "(" + ", ".join(render(x, e) for x, e in zip(v.items, elts)) + ")"
        case ast.Subscript(ast.Name("Dict"), ast.Tuple([kt, vt], _), _):
            if v.kind != "dict":
                raise Exception(f"expected a dict, found {v}")
            ty = f"Map[{translate_type(kt)}, {translate_type(vt)}]"
            if not v.keys:
                return f"{ty}.new()"
            inserts = "; ".join(f"m.insert({render(k, kt)}, {render(x, vt)})" for k, x in zip(v.keys, v.items))
            return f"{{ var m = {ty}.new(); {inserts}; m }}"
        case ast.Name("int") | "int":
            if v.kind != "int":
                raise Exception(f"expected an int, found {v}")
            if not I64_MIN <= v.value <= I64_MAX:
                raise Exception(f"{v.value} does not fit in i64")
            if v.value == I64_MIN:
                return "(-9223372036854775807 - 1)"
            return str(v.value)
        case ast.Name("float") | "float":
            if v.kind not in ("int", "float"):
                raise Exception(f"expected a float, found {v}")
            f = float(v.value)
            if f != f or f in (float("inf"), float("-inf")):
                raise Exception("non-finite float")
            r = repr(f)
            return r if any(c in r for c in ".e") else r + ".0"
        case ast.Name("bool") | "bool":
            if v.kind != "bool":
                raise Exception(f"expected a bool, found {v}")
            return "true" if v.value else "false"
        case ast.Name("str") | "str":
            if v.kind != "str":
                raise Exception(f"expected a str, found {v}")
            return quote(v.value) if param else quote(v.value) + ".to_string()"
        case _:
            raise Exception(f"cannot render {v} as {ast.dump(t) if isinstance(t, ast.AST) else t}")


def uses_dict(t) -> bool:
    return t is not None and "Dict" in ast.dump(t)


class Translator:
    stop = ["\n}"]

    def file_ext(self):
        return "and"

    def __init__(self):
        self.name = None
        self.arg_types = []
        self.ret = None

    def translate_prompt(self, name: str, args: List[ast.arg], returns, description: str) -> Optional[str]:
        description = "/// " + re.sub(DOCSTRING_LINESTART_RE, "\n/// ", description.strip()) + "\n"
        self.name = name
        self.arg_types = [a.annotation for a in args]
        self.ret = returns
        try:
            params = ", ".join(f"{a.arg}: {translate_type(a.annotation, param=True)}" for a in args)
            ret = translate_type(returns)
        except Exception as e:
            print(e)
            return None
        return f"{description}fn {name}({params}) -> {ret} {{\n"

    def test_suite_prefix_lines(self, entry_point) -> List[str]:
        # The closing brace is the stop word, as in the Rust translator.
        helper = MAP_EQ.split("\n") if uses_dict(self.ret) else []
        return ["}", *helper, "", "fn main() {", f"    const candidate = {entry_point}"]

    def test_suite_suffix_lines(self) -> List[str]:
        return ["}\n"]

    def deep_equality(self, left: str, right: str) -> str:
        if uses_dict(self.ret):
            return f"    assert(map_eq({left}, {right}))"
        return f"    assert({left} == {right})"

    def gen_literal(self, c):
        if type(c) == bool:
            return Value(str(c).lower(), "bool", c)
        if type(c) == str:
            return Value(quote(c), "str", c)
        if type(c) == int:
            return Value(str(c), "int", c)
        if type(c) == float:
            return Value(repr(c), "float", c)
        if c is None:
            return Value("None", "none")
        raise Exception(f"unsupported literal {c!r}")

    def gen_unaryop(self, op: str, v: str) -> str:
        return op + v

    def gen_var(self, v: str) -> str:
        if v == "None":
            return Value("None", "none")
        return Value(v, "var", v)

    def gen_list(self, l: List[str]) -> str:
        return Value("[" + ", ".join(l) + "]", "list", items=l)

    def gen_tuple(self, t: List[str]) -> str:
        return Value("(" + ", ".join(t) + ")", "tuple", items=t)

    def gen_dict(self, keys: List[str], values: List[str]) -> str:
        return Value("{" + ", ".join(f"{k}: {v}" for k, v in zip(keys, values)) + "}", "dict", items=values, keys=keys)

    def gen_call(self, func: str, args: List[str]) -> str:
        if func in ("candidate", self.name):
            if len(args) != len(self.arg_types):
                raise Exception("wrong number of arguments")
            args = [render(a, t, param=True) for a, t in zip(args, self.arg_types)]
            return func + "(" + ", ".join(args) + ")"
        # A doctest that names another function: left as written, as the
        # Rust translator does.
        return func + "(" + ", ".join(args) + ")"

    def finalize(self, result, context) -> str:
        match context:
            case "lhs":
                return str(result)
            case "rhs":
                return render(result, self.ret)
            case _:
                raise Exception("bad context to finalize")
