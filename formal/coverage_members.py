"""Explicit constructor and field names of one type declaration.

The input has comments and strings blanked. Only plain forms are read. Other
forms raise ValueError, so a table is not accepted against a partial set.
"""
import re

ROCQ_TYPES = frozenset("Inductive Variant Record Structure Class".split())
_BRACKETS = r"[(\[{⦃⟨)\]}⦄⟩]"
_ROCQ_NESTING = _BRACKETS + r"|(?<![\w'.])(?:match|end)(?![\w'])"
_OPENERS = frozenset(("(", "[", "{", "⦃", "⟨", "match"))


def _word(words):
    return rf"(?<![\w'.])(?:{words})(?![\w'])"


def _depth(text, nesting, start, end):
    return sum(1 if token in _OPENERS else -1
               for token in re.compile(nesting).findall(text, start, end))


def _top(text, pattern, nesting=_BRACKETS):
    """Matches of ``pattern`` that no bracket or block encloses."""
    depth, at = 0, 0
    for found in re.finditer(pattern, text):
        depth += _depth(text, nesting, at, found.start())
        at = found.start()
        if not depth:
            yield found


def _split(text, pattern, nesting=_BRACKETS):
    parts, at = [], 0
    for found in _top(text, pattern, nesting):
        parts.append(text[at:found.start()])
        at = found.end()
    return parts + [text[at:]]


def _name(chunk, pattern):
    found = re.match(pattern, chunk)
    if not found or found.group(1) in ("_", "private", "protected"):
        raise ValueError(f"unsupported member syntax: {chunk.strip()[:40]!r}")
    return found.group(1)


def rocq_members(sentence, name):
    """Members of ``name`` in a type sentence, which may be a ``with`` block."""
    sentence = sentence.rstrip().removesuffix(".")
    keyword = re.search(_word("|".join(ROCQ_TYPES)), sentence)
    for part in _split(sentence[keyword.end():], _word("with"), _ROCQ_NESTING):
        if re.match(rf"\s*{re.escape(name)}(?![\w'])", part):
            break
    else:
        raise ValueError(f"unsupported member syntax: no body for {name}")
    assign = next(_top(part, ":=", _ROCQ_NESTING), None)
    if not assign:
        raise ValueError(f"unsupported member syntax: {name} has no ':='")
    body = _split(part[assign.end():], _word("where"), _ROCQ_NESTING)[0].strip()
    ident = r"\s*([A-Za-z_][\w']*)(?![\w'])"
    if keyword.group() in ("Inductive", "Variant"):
        chunks = _split(body, r"(?<!\|)\|(?!\|)", _ROCQ_NESTING) if body else []
        if chunks and not chunks[0].strip():
            del chunks[0]
        return {"constructors": [_name(c, ident) for c in chunks], "fields": []}
    record = re.fullmatch(r"([A-Za-z_][\w']*)?\s*\{(.*)\}", body, re.S)
    if not record:
        raise ValueError(f"unsupported member syntax: {name} is not a braced record")
    items = _split(record.group(2), ";", _ROCQ_NESTING)
    if not items[-1].strip():
        del items[-1]
    return {"constructors": [record.group(1)] if record.group(1) else [],
            "fields": [_name(item, ident) for item in items]}


_LEAN_NAME = r"\s*([^\W\d][\w'?!]*)"


def lean_members(command):
    """Return (explicit, implicit) members of one Lean type command."""
    keyword = re.search(r"(?<![\w'.@\[])(inductive|structure|class)(?![\w'])", command)
    if not keyword:
        raise ValueError("unsupported member syntax: no type keyword")
    body = _split(command[keyword.end():], _word("deriving"))[0]
    opening = next(_top(body, _word("where") + "|:="), None)
    if keyword.group() == "inductive":
        return _lean_inductive(body, opening), {}
    if not opening or re.search(_word("extends"), body[:opening.start()]):
        raise ValueError("unsupported member syntax: structure without a plain field block")
    constructors, fields = _lean_fields(body[opening.end():])
    implicit = {} if constructors else {"constructors": ["mk"]}
    return {"constructors": constructors, "fields": fields}, implicit


def _lean_inductive(body, opening):
    bar = r"(?<![|<])\|(?![|>])"
    if opening:
        header, chunks = body[:opening.start()], _split(body[opening.end():], bar)
        if chunks[0].strip():
            raise ValueError("unsupported member syntax: constructor without '|'")
    else:
        chunks = _split(body, bar)
        header = chunks[0]
    if re.search(_word("match|fun") + "|λ", body):
        raise ValueError("unsupported member syntax: '|' may belong to a match or fun")
    return {"constructors": [_name(c, _LEAN_NAME + r"(?=[\s({\[⦃:]|$)") for c in chunks[1:]],
            "fields": []}


def _lean_fields(block):
    """One field per line at one indentation. Only an open bracket continues a line."""
    constructors, fields, indent, depth = [], [], None, 0
    first, *lines = block.split("\n")
    if first.strip():
        raise ValueError("unsupported member syntax: field on the 'where' line")
    for line in lines:
        lead = len(line) - len(line.lstrip())
        if line.strip() and not depth:
            indent = lead if indent is None else indent
            if lead != indent:
                raise ValueError(f"unsupported member syntax: indentation of {line.strip()!r}")
            constructor = re.fullmatch(_LEAN_NAME + r"\s*::\s*", line)
            if constructor and not (constructors or fields):
                constructors.append(constructor.group(1))
            else:
                fields.append(_name(line, _LEAN_NAME + r"(?=\s*(?:[({\[⦃]|:(?!:)|$))"))
        depth += _depth(line, _BRACKETS, 0, len(line))
    return constructors, fields
