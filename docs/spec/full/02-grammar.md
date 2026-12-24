# 2. Grammar

The executable form of the **bootstrap** grammar is the tree-sitter grammar in
[`grammar/tree-sitter-andlang`](../../../grammar/tree-sitter-andlang/README.md).
CI parses every `andlang` code block in these documents with it
([gram.check]). Where this chapter and the tree-sitter grammar disagree, it
is a bug to be fixed in one of them, and this chapter is normative.
The v0.2 changes in [gram.generics] and [gram.ambiguity] are specified
in advance. The executable grammar and runnable examples still use v0.1.

## 2.1 Notation [gram.notation]

ISO-style EBNF: `=` defines, `;` ends a rule, `|` alternates, `[ x ]` is
optional, `{ x }` repeats zero or more times, `( )` groups, `"x"` is a
literal token, `(* *)` is a comment. Lexical tokens are defined in
[gram.lex].

`END` is a **statement end**: a line break that ends a statement under
[lex.semi], a `;`, or the position just before a `}` or the end of the file.

Productions marked `(* full *)` are not part of the core profile.

## 2.2 Lexical grammar [gram.lex] [core]

Tokens are recognized by longest match, after skipping whitespace and
comments. `char` is any Unicode scalar value.

```ebnf
(* whitespace and comments *)
whitespace      = " " | "\t" | line_break ;
line_break      = "\n" | "\r\n" ;
line_comment    = "//" { char - line_break } ;      (* includes /// and //! doc comments *)
block_comment   = "/*" { block_comment | char } "*/" ;   (* nests; shortest match per level *)

(* identifiers *)
identifier      = ident_start { ident_continue } - keyword - "_"
                | "r#" ident_start { ident_continue } ;   (* raw identifier *)
ident_start     = letter | "_" ;                    (* full: Unicode XID_Start *)
ident_continue  = letter | digit | "_" ;            (* full: Unicode XID_Continue *)
letter          = "a".."z" | "A".."Z" ;
digit           = "0".."9" ;

(* integers *)
int_lit         = ( dec_int | hex_int | oct_int | bin_int ) [ int_suffix ] ;
dec_int         = digit { [ "_" ] digit } ;
hex_int         = "0x" hex_digit { [ "_" ] hex_digit } ;
oct_int         = "0o" oct_digit { [ "_" ] oct_digit } ;
bin_int         = "0b" bin_digit { [ "_" ] bin_digit } ;
hex_digit       = digit | "a".."f" | "A".."F" ;
oct_digit       = "0".."7" ;
bin_digit       = "0" | "1" ;
int_suffix      = "i8" | "i16" | "i32" | "i64" | "i128" | "isize"
                | "u8" | "u16" | "u32" | "u64" | "u128" | "usize" ;

(* floats: digits required on both sides of "." *)
float_lit       = dec_int "." dec_int [ exponent ] [ float_suffix ]
                | dec_int exponent [ float_suffix ]
                | dec_int float_suffix ;
exponent        = ( "e" | "E" ) [ "+" | "-" ] dec_int ;
float_suffix    = "f32" | "f64" ;

(* characters *)
char_lit        = "'" ( char - ( "'" | "\\" | line_break ) | escape ) "'" ;
byte_lit        = "b'" ( ascii_char - ( "'" | "\\" ) | byte_escape ) "'" ;
escape          = "\\" ( "n" | "r" | "t" | "\\" | "0" | "\"" | "'" | "{" | "}" )
                | "\\u{" hex_digit [ hex_digit [ hex_digit [ hex_digit
                  [ hex_digit [ hex_digit ] ] ] ] ] "}" ;
byte_escape     = "\\" ( "n" | "r" | "t" | "\\" | "0" | "\"" | "'" )
                | "\\x" hex_digit hex_digit ;

(* strings *)
string_lit      = plain_string | multiline_string | raw_string
                | byte_string | c_string ;
plain_string    = "\"" { str_char | escape | "{{" | "}}" | interpolation } "\"" ;
str_char        = char - ( "\"" | "\\" | "{" | "}" | line_break ) ;
interpolation   = "{" expr [ ":" format_spec ] "}" ;
                  (* expr is lexed as ordinary tokens until the "}" or ":" at
                     bracket depth zero; see [lex.literal.interp] *)
format_spec     = { char - ( "}" | "\"" | line_break ) } ;
multiline_string = "\"\"\"" line_break { ml_char | escape | "{{" | "}}" | interpolation }
                  "\"\"\"" ;                       (* indentation rule: lex.literal.string *)
ml_char         = char - ( "\\" | "{" | "}" ) ;    (* may not contain the closing """ *)
raw_string      = "r" { "#" }(n) "\"" { char } "\"" { "#" }(n) ;
                  (* n hashes on both sides, n >= 0; the body may not contain
                     the closing quote followed by n hashes; no escapes or
                     interpolation *)
byte_string     = "b\"" { ascii_char - ( "\"" | "\\" ) | byte_escape } "\"" ;
c_string        = "c\"" { char - ( "\"" | "\\" | "\u{0}" ) | escape - "\\0" } "\"" ;

(* punctuation *)
punct           = "+" | "-" | "*" | "/" | "%" | "&" | "|" | "^" | "<<" | ">>"
                | "!" | "~" | "+=" | "-=" | "*=" | "/=" | "%=" | "&=" | "|="
                | "^=" | "<<=" | ">>=" | "==" | "!=" | "<" | ">" | "<=" | ">="
                | "&&" | "||" | "=" | "." | ".." | "..=" | "..." | "," | ":"
                | ";" | "->" | "=>" | "?" | "?." | "@" | "(" | ")" | "[" | "]"
                | "{" | "}" ;
```

- `as?` and `as!` are single tokens.
- `_` alone is the wildcard token, not an identifier.
- Keywords are listed in [lex.keyword]. Contextual keywords are lexed as
  identifiers and recognized by the parser in specific positions.
- `1..2` lexes as `1` `..` `2` because a float needs a digit after `.`.
- `x.0.1` (nested tuple fields) lexes `0.1` as two integer tokens after a
  `.`: after a `.` token, an integer literal never absorbs a following
  `.digit`.

## 2.3 Design constraints [gram.constraints] [core]

- Recursive descent uses bounded lookahead except for the scans in
  [gram.ambiguity]: closure parameter lists and, from v0.2, a trial
  parse of generic arguments in expressions.
- Parsing never needs type information or name resolution.
- A struct literal `Name { ... }` is not allowed at the top level of a
  **condition position**: the condition of `if` and `while`, the scrutinee of
  `match`, the iterable of `for`, the expression of `lock`, and contract and
  loop-specification clauses. Wrap it in parentheses. A struct pattern after
  `is` has the same restriction: write `if (x is P { n: 1 }) { ... }`. So `{`
  in those positions always begins the body (or the next clause).

## 2.4 Files and items [gram.items]

```ebnf
file            = { attribute_line } { import | item } ;
attribute_line  = attribute END ;                  (* file-level attributes *)

import          = "import" import_path [ "as" identifier ] END
                | "import" import_path "." "{" import_list "}" END
                | "import" "c" string_lit [ "as" identifier ] END      (* full *)
                ;
import_path     = ( identifier | "self" | "pkg" ) { "." identifier } ;
import_list     = import_entry { "," import_entry } [ "," ] ;
import_entry    = identifier [ "as" identifier ] ;

item            = { attribute } [ visibility ] item_kind ;
visibility      = "pub" | "pkg" ;
item_kind       = function
                | struct_decl
                | enum_decl
                | trait_decl
                | impl_block
                | const_decl
                | static_decl
                | type_alias
                | extern_block
                ;
```

## 2.5 Functions [gram.fn]

```ebnf
function        = fn_modifiers "fn" identifier [ generic_params ]
                  "(" [ param_list ] ")" [ "->" return_type ]
                  [ where_clause ] { contract_clause }
                  ( block | END ) ;   (* END only in traits and extern blocks *)
fn_modifiers    = [ "comptime" ]                   (* full *)
                  [ "pure" ] [ "unsafe" ] [ extern_abi ] ;
extern_abi      = "extern" string_lit ;
contract_clause = ( "requires" [ "(" "safety" ")" ] | "ensures" ) cond_expr ;
                  (* contract.syntax; requires/ensures/pure are contextual *)

param_list      = param { "," param } [ "," [ "..." ] ]   (* "..." : C variadics, full *)
                | "..." ;
param           = { attribute } self_param
                | { attribute } [ param_mode ] identifier ":" type ;
self_param      = [ param_mode ] "self" ;
param_mode      = "mut" | "take" ;

return_type     = type ;                    (* `ref T` returns a borrow *)
origin          = "(" origin_name { "," origin_name } ")" ;   (* own.origin, full *)
origin_name     = identifier | "static" | "self" ;
```

The `contract_clause` above describes executable clauses. The inactive
proposal in §2.15 shows exactly where to add proof-only clauses and an
optional effect declaration. Neither changes the bootstrap grammar. The
`loop_spec` production in §2.10 also remains outside the bootstrap profile.

## 2.6 Generics [gram.generics]

**v0.2 (D026).** These two productions replace their v0.1 counterparts;
the two spellings are not alternatives within one version.

```ebnf
generic_params  = "<" generic_param { "," generic_param } [ "," ] ">" ;
generic_args    = "<" generic_arg { "," generic_arg } [ "," ] ">" ;
```

In a declaration or type, `<` in a generic-list position on the same
line as the preceding name or `impl` opens the list without a trial or
follower test. A malformed list is a syntax error. `impl<T> ...` declares
a parameter; `impl [T] ...` starts with a slice type. Array and slice
types keep their brackets. In expressions use [gram.ambiguity] instead.

**Bootstrap productions and shared list contents:**

```ebnf
generic_params  = "[" generic_param { "," generic_param } [ "," ] "]" ;
generic_param   = identifier [ ":" bounds ] [ "=" type ]
                | "comptime" identifier ":" type             (* full *)
                ;
bounds          = bound { "+" bound } ;
bound           = type_path ;
where_clause    = "where" where_item { "," where_item } [ "," ] ;
where_item      = type ":" bounds ;
generic_args    = "[" generic_arg { "," generic_arg } [ "," ] "]" ;
generic_arg     = type
                | identifier "=" type                       (* associated type binding *)
                | expr ;                                    (* comptime params; full *)
```

## 2.7 Types [gram.types]

```ebnf
type            = base_type [ origin ] [ "?" ] ;   (* origin on scoped types: full *)
base_type       = type_path
                | "(" ")"                                   (* unit *)
                | "(" type "," [ type { "," type } [ "," ] ] ")"   (* tuple *)
                | "(" type ")"
                | "[" type "]"                              (* slice view *)
                | "[" type ";" expr "]"                     (* fixed array *)
                | "*" type | "*" "mut" type                 (* raw pointer *)
                | [ extern_abi ] "fn" "(" [ fn_type_params ] ")" [ "->" return_type ]
                | "dyn" bounds                              (* full *)
                | "impl" bounds                             (* full *)
                | [ "mut" ] "ref" [ origin ] base_type      (* own.ref.where *)
                ;
type_path       = ( identifier | "Self" ) { "." identifier } [ generic_args ] ;
fn_type_params  = fn_type_param { "," fn_type_param } [ "," [ "..." ] ] ;
fn_type_param   = [ param_mode ] type ;
```

`ref` applies to a base type, so `ref T?` is `Option[ref T]` (an optional
borrow, as returned by `List.get`) and `ref (T?)` borrows an option.

## 2.8 Structs, enums, traits, impls [gram.decls]

```ebnf
struct_decl     = [ "copy" ] [ "scoped" ] "struct" identifier [ generic_params ]
                  [ where_clause ] ( struct_body | tuple_fields END | END )
                  { invariant_clause } ;
invariant_clause = "invariant" cond_expr ;         (* contract.meaning; contextual *)
struct_body     = "{" { field ( "," | END ) } "}" ;
field           = { attribute } [ visibility ] identifier ":" type [ "=" expr ] ;
tuple_fields    = "(" [ tuple_field { "," tuple_field } [ "," ] ] ")" ;
tuple_field     = { attribute } [ visibility ] type ;

enum_decl       = [ "copy" ] [ "scoped" ] "enum" identifier [ generic_params ]
                  [ ":" type ] [ where_clause ] "{" { variant ( "," | END ) } "}"
                  { invariant_clause } ;
variant         = { attribute } identifier [ variant_fields ] [ "=" expr ] ;
variant_fields  = "(" variant_field { "," variant_field } [ "," ] ")" ;
variant_field   = [ identifier ":" ] type ;

trait_decl      = [ "unsafe" ] "trait" identifier [ generic_params ]
                  [ ":" bounds ] [ where_clause ] "{" { trait_member } "}" ;
trait_member    = { attribute } function
                | { attribute } "type" identifier [ ":" bounds ] [ "=" type ] END
                | { attribute } "const" identifier ":" type [ "=" expr ] END ;

impl_block      = [ "unsafe" ] "impl" [ generic_params ]
                  [ type_path "for" ] type [ where_clause ]
                  "{" { impl_member } "}" ;
impl_member     = { attribute } [ visibility ] function
                | { attribute } "type" identifier "=" type END
                | { attribute } "const" identifier ":" type "=" expr END ;

const_decl      = "const" identifier ":" type "=" expr END ;
static_decl     = "static" [ "mut" ] identifier ":" type [ "=" expr ] END ;
                  (* no initializer only inside extern blocks *)
type_alias      = "type" identifier [ generic_params ] "=" type END ;
extern_block    = "extern" string_lit "{" { { attribute } [ visibility ]
                  ( function | static_decl ) } "}" ;
```

## 2.9 Statements [gram.stmt]

```ebnf
block           = "{" { statement } [ expr ] "}" ;
statement       = binding_stmt
                | ref_stmt
                | assign_stmt
                | defer_stmt
                | lock_stmt
                | item
                | expr_stmt
                | ";"
                ;
binding_stmt    = ( "const" | "var" ) pattern [ ":" type ] [ "=" expr ]
                  [ "else" block ] END ;
ref_stmt        = [ "mut" ] "ref" identifier [ ":" type ] "=" expr END ;
assign_stmt     = place assign_op expr END ;
assign_op       = "=" | "+=" | "-=" | "*=" | "/=" | "%=" | "&=" | "|="
                | "^=" | "<<=" | ">>=" ;
place           = expr ;              (* must be a place expression: own.place *)
defer_stmt      = "defer" ( block | expr ) END ;
lock_stmt       = "lock" cond_expr "as" identifier block ;   (* conc.shared, full *)
expr_stmt       = block_like_expr                  (* no END needed *)
                | expr END ;
block_like_expr = block | "unsafe" block | "comptime" block
                | if_expr | match_expr | loop_expr ;
```

- Assignment is a statement, not an expression. `x = y = 0` is a syntax
  error (E0201).
- Inside a block, a statement beginning with `const` is always a
  `binding_stmt`, never a `const_decl` item. Module-level `const` is always
  a `const_decl` and requires a type annotation and a compile-time
  initializer ([items.const]).
- An expression statement that is a block-like expression ends at its
  closing `}`. It is not followed by postfix operators or binary operators
  on the same statement: `if a { x } else { y }.len()` must be written
  `(if a { x } else { y }).len()`.

## 2.10 Expressions [gram.expr]

Precedence, from tightest to loosest. All binary operators are
left-associative unless stated.

| Level | Operators | Notes |
|---|---|---|
| 1 | `.f` `.m(...)` `(...)` `[...]` `?` `?.` | postfix |
| 2 | `-` `!` `~` `*` `take` | prefix; `*` is raw-pointer dereference (unsafe); `take` is an explicit move |
| 3 | `as` `as?` `as!` | conversion |
| 4 | `*` `/` `%` | |
| 5 | `+` `-` | |
| 6 | `<<` `>>` | |
| 7 | `&` | |
| 8 | `^` | |
| 9 | `\|` | |
| 10 | `==` `!=` `<` `>` `<=` `>=` `is` | non-associative: `a < b < c` is an error (E0202) |
| 11 | `&&` | |
| 12 | `\|\|` | |
| 13 | `..` `..=` | non-associative; operands optional |
| 14 | `=>` closures, `return`, `break`, `continue` | |

Mixing `&`, `^`, `|` or `<<`, `>>` with comparison operators without
parentheses is a warning (W0201).

```ebnf
expr            = closure | jump_expr | range_expr ;
cond_expr       = expr ;              (* condition position: gram.constraints *)
jump_expr       = "return" [ expr ]
                | "break" [ label_ref ] [ expr ]
                | "continue" [ label_ref ] ;
label_ref       = identifier ;        (* only if it names an enclosing label *)

closure         = [ "take" ] closure_params [ "->" type ] "=>" ( expr | block ) ;
closure_params  = identifier
                | "(" [ closure_param { "," closure_param } [ "," ] ] ")" ;
closure_param   = [ param_mode ] identifier [ ":" type ] ;

range_expr      = [ or_expr ] ( ".." | "..=" ) [ or_expr ] | or_expr ;
or_expr         = and_expr { "||" and_expr } ;
and_expr        = cmp_expr { "&&" cmp_expr } ;
cmp_expr        = bitor_expr [ cmp_op bitor_expr ]
                | bitor_expr "is" pattern ;
cmp_op          = "==" | "!=" | "<" | ">" | "<=" | ">=" ;
bitor_expr      = bitxor_expr { "|" bitxor_expr } ;
bitxor_expr     = bitand_expr { "^" bitand_expr } ;
bitand_expr     = shift_expr { "&" shift_expr } ;
shift_expr      = add_expr { ( "<<" | ">>" ) add_expr } ;
add_expr        = mul_expr { ( "+" | "-" ) mul_expr } ;
mul_expr        = cast_expr { ( "*" | "/" | "%" ) cast_expr } ;
cast_expr       = unary_expr { ( "as" | "as?" | "as!" ) type } ;
unary_expr      = ( "-" | "!" | "~" | "*" ) unary_expr
                | "take" unary_expr                     (* own.move.explicit *)
                | postfix_expr ;

postfix_expr    = primary { postfix } ;
postfix         = "." identifier                        (* field or method name *)
                | "." int_lit                           (* tuple field *)
                | call_args
                | "[" index_or_args "]"                 (* v0.1; v0.2: see gram.ambiguity *)
                | "?"                                   (* propagate *)
                | "?." identifier                       (* optional chaining; full *)
                ;
call_args       = "(" [ arg { "," arg } [ "," ] ] ")" ;
arg             = [ identifier ":" ] [ "mut" | "take" ] expr ;
index_or_args   = index_item { "," index_item } [ "," ] ;
index_item      = expr | type ;      (* the parser builds one node; resolution decides *)

primary         = literal
                | identifier
                | "self" | "Self"
                | "." identifier                        (* inferred enum variant *)
                | "(" expr ")"
                | "(" ")"
                | "(" expr "," [ expr { "," expr } [ "," ] ] ")"   (* tuple *)
                | "[" [ expr { "," expr } [ "," ] ] "]"            (* array *)
                | "[" expr ";" expr "]"                            (* repeated array *)
                | struct_lit
                | block_like_expr
                | asm_expr                               (* full *)
                ;
literal         = int_lit | float_lit | char_lit | byte_lit | string_lit
                | "true" | "false" ;
struct_lit      = path [ generic_args ] "{" [ field_init { "," field_init } [ "," ] ]
                  [ ".." expr ] "}" ;
path            = identifier { "." identifier } ;
field_init      = identifier [ ":" expr ] ;

if_expr         = "if" cond_expr block [ "else" ( if_expr | block ) ] ;
match_expr      = "match" cond_expr "{" { match_arm } "}" ;
match_arm       = pattern [ "if" expr ] "=>"
                  ( block [ "," ] | expr ( "," | lookahead "}" ) ) ;
loop_expr       = [ label ":" ] ( "loop" block
                | "while" cond_expr { loop_spec } block
                | "for" pattern "in" [ "mut" | "take" ] cond_expr { loop_spec } block
                ) ;
label           = identifier ;
loop_spec       = ( "invariant" | "decreases" ) cond_expr ;   (* contract.loop, full *)

asm_expr        = "asm" "(" string_lit { "," asm_operand } [ "," ] ")" ;  (* hw.asm *)
asm_operand     = asm_dir "(" ( string_lit | identifier ) ")" expr
                | "clobber_abi" "(" string_lit ")"
                | "options" "(" [ identifier { "," identifier } [ "," ] ] ")" ;
asm_dir         = "in" | "out" | "inout" | "lateout" ;
```

- **v0.2:** Replace the `"[" index_or_args "]"` alternative of `postfix`
  with `"[" expr "]"` (including ranges for slicing) and `expr_type_args`
  as defined in [gram.ambiguity]. Drop `index_or_args` and `index_item`.
  Omit `[ generic_args ]` from `struct_lit`: `{` is not a generic-list
  follower. For example, write `const p: Cell<i32> = Cell { value: 0 }`,
  not `Cell<i32> { value: 0 }`. The condition-position restriction in
  [gram.constraints] still applies.
- `x.y` where `x` is a module or type is a path; where `x` is a value it is
  a field access. `x.m(args)` is a method call. Name resolution decides; the
  parser produces the same postfix chain.
- Match arms are separated by commas. An arm whose body is a block needs no
  comma. A line break alone does not separate arms (because an arm may begin
  with `.Variant`, which would otherwise continue the previous arm).

## 2.11 Patterns [gram.pat]

```ebnf
pattern         = pattern_alt { "|" pattern_alt } ;
pattern_alt     = "_"
                | literal_pat
                | range_pat
                | binding_pat
                | tuple_pat
                | variant_pat
                | struct_pat
                | slice_pat
                | "(" pattern ")"
                ;
literal_pat     = [ "-" ] ( int_lit | float_lit ) | char_lit | byte_lit
                | string_lit | "true" | "false" ;
range_pat       = literal_pat ( ".." | "..=" ) [ literal_pat ] ;
binding_pat     = [ "ref" | "mut" "ref" | "var" ] identifier [ "@" pattern_alt ] ;
tuple_pat       = "(" [ pattern { "," pattern } [ "," ] ] ")" ;
variant_pat     = ( path | "." identifier ) [ "(" [ variant_pat_field
                  { "," variant_pat_field } ] [ "," ".." ] ")" ] ;
variant_pat_field = [ identifier ":" ] pattern ;
struct_pat      = path "{" [ field_pat { "," field_pat } ] [ "," ".." ] "}" ;
field_pat       = identifier [ ":" pattern ] ;
slice_pat       = "[" [ slice_elem { "," slice_elem } [ "," ] ] "]" ;
slice_elem      = pattern | ".." | identifier "@" ".." ;
```

A bare identifier in a pattern is a binding unless it resolves to a constant
or a unit enum variant in scope, in which case it is matched as a value.

## 2.12 Attributes [gram.attr]

```ebnf
attribute       = "@" identifier [ "(" [ attr_arg { "," attr_arg } [ "," ] ] ")" ] ;
attr_arg        = expr | identifier "=" expr ;
```

Doc comments (`///`, `//!`) are comments to the parser; the documentation
tool attaches them ([lex.comment]).

## 2.13 Ambiguities and how they are resolved [gram.ambiguity] [core]

### Generic arguments in expressions (v0.2, D026)

After a path (a name or a postfix ending in a named member such as
`codec.parse`), `<` may start a postfix at the same precedence as a
call. There is no turbofish (`::<`). A call result, an index or a tuple
field by itself is not a name. `[]` after an expression is always
indexing or slicing, never instantiation, even inside a trial.

```ebnf
expr_type_args  = "<" type_shape { "," type_shape } [ "," ] ">" ;
```

Decide from tokens and their line breaks alone, before name lookup:

1. Try `expr_type_args` only if there is no line break before `<`.
   Horizontal space does not matter. Each `type_shape` must parse as an
   expression of one of these forms: a name, a named field of a shape,
   a nested instantiation of such a path, `()`, a parenthesized shape,
   a tuple of shapes, a one-element array `[T]`, a repeat `[T; n]` or
   `T?`. Here `T` is a shape and `n` is an expression, not a type test.
   A name counts even if it denotes a value. Calls, arithmetic and bare
   numbers are not shapes. The broader `generic_arg` production for type
   positions does not apply here: neither `zeros<8>()` nor
   `f<Iter<Item = T>>()` passes the trial.
2. At the list's delimiter depth a leading `>` closes the list
   ([lex.token]); it is not a binary operator. Match intervening `()`,
   `[]` and `{}` first. Apply the same trial recursively to nested lists.
   Immediately after each close, require a line break, end of file,
   one of `(` `)` `]` `}` `,` `.` `?` `;` `==` `!=` `&&` `||` `:` `=>`,
   or a `>` closing an enclosing list at that depth. Test any unconsumed
   suffix of a split token first. A line break here permits the parse;
   it does not override statement termination ([lex.semi]).
3. If any test fails, restore the input at `<` and parse it as a
   comparison. Undo all tentative splits, diagnostics and formatter
   marks, including those of successful inner trials. Otherwise commit
   to instantiation. A later name or type error never reopens the choice.

For example, `Map<String, List<i32>>.new()` has two generic lists;
`xs[i](x)` calls the indexed value. In `a < b >> c` the trial fails and
`>>` remains a shift. In `f(a < b, c >= d)` the trial leaves `=`, which
is not a follower, so the comparison keeps `>=`. In `f(a < b, c > d)`
the identifier `d` is not a follower either. Both calls have two arguments.

In contrast, `f(a < b, c > (d))` has **one** argument, `a<b, c>(d)`.
If the base of such a generic call resolves to a non-generic value,
report E0204 at the base (`a` here). Explain that the `(` following `>`
selected generic arguments and suggest parenthesizing the comparisons:
`f((a < b), (c > (d)))`. Spaces alone never trigger E0204. `a < b > c` still fails as a
chained comparison (E0202).

### Other ambiguities and bootstrap rules

| Construct | Ambiguity | Resolution |
|---|---|---|
| `(a, b) => e` vs `(a, b)` | closure parameters vs tuple or parenthesized expression | On `(` in expression position, scan to the matching `)`; if the next token is `=>` or `->`, it is a closure. The scan is bounded by the parenthesized text. |
| `x => e` | closure vs a match arm | Closures are expressions; a match arm's left side is parsed as a pattern, so `pat => e` at arm position is an arm. |
| `take x => e` vs `take x` | `take` closure vs explicit move | After `take`, a closure follows if the next tokens are an identifier followed by `=>`/`->`, or a parenthesized list followed by `=>`/`->` (same scan as above); otherwise `take` is the prefix move operator. |
| `a[b]` (v0.1) | indexing vs explicit generic arguments | Parsed as one index-or-instantiate node; name resolution decides ([gen.explicit]). |
| `x.y` | field vs path | One postfix chain; name resolution decides. |
| `impl [T] ...` (v0.1) | generic parameters vs an impl for the slice type `[T]` | Generic parameters, unless the `]` is followed by `{`, `for` or `where`, in which case `[T]` is the self type. Write `impl[T]` without a space for generic parameters by convention. |
| `import a.b.{X}` | path segment vs import list | A `.` followed by `{` in an import begins the import list (two-token lookahead). |
| `Name {` in `if`/`while`/`match`/`for`/`lock`/contract clauses | struct literal vs body | Never a struct literal in condition position ([gram.constraints]). |
| `label: loop` | label vs other uses of `:` | An identifier followed by `:` at statement start is a label only if the next token is `loop`, `while` or `for`. Andlang has no other statement form `ident :`. |
| `const` | local binding vs constant item | In a block: binding. At module, trait or impl level: constant item. |
| `x is A \| B` | pattern alternation vs bitwise or | The pattern after `is` extends as far as `\|` can continue it. Write `(x is A) \| b` for bitwise or. |
| `str(a)`, `Lexer(src)` | type with origin vs call | Types and expressions are separate contexts. In v0.1 only, inside `[...]` after an expression, the index-or-instantiate node accepts both and resolution decides. |
| `fn f() -> T` + line break + `{` in a trait | declaration without body vs body | In traits and extern blocks, a line break after the signature ends the declaration; the body's `{` must be on the signature's line or after a contract clause. |
| `if c { ... }.f()` | postfix on block-like expression statement | Not allowed at statement start ([gram.stmt]); parenthesize. |
| Line starting with `-` or `*` | binary operator vs new statement with a prefix operator | New statement ([lex.semi]). Put the operator at the end of the previous line to continue. |
| `return` + line break + `x` | return value vs new statement | New statement: `return` ends at the line break. |
| `requires`, `ensures`, `invariant`, `decreases`, `pure`, `lock`, asm operand words (`out`, `inout`, `lateout`, `clobber_abi`, `options`) | contextual keywords vs identifiers | Keywords only where the grammar allows that clause or construct. Elsewhere they are ordinary identifiers. |

## 2.14 Grammar checks [gram.check] [core]

- The tree-sitter grammar in `grammar/tree-sitter-andlang` implements the
  bootstrap grammar, with an external scanner for [lex.semi], raw strings and
  multi-line strings.
- `tools/check_doc_examples.py` extracts every fenced `andlang` code block
  from `docs/` and `README.md` and parses it. A block that does not parse
  fails CI, unless it is marked as an intentional error with a first line
  `// error: Exxxx`, is not meant to be complete code (fence tag
  `andlang-fragment`), or is an API signature listing (fence tag
  `andlang-api`). Examples that mix items with statements are checked by
  wrapping the statements in a function.
- The stage0 parser and the self-hosted parser are tested against the same
  corpus: every corpus file must be accepted or rejected by all parsers
  alike.

## 2.15 Proposed extensions for #170 (inactive)

This is a review grammar for the [staged proposal](../../design/albite.md).
It does not extend the bootstrap profile or reserve any identifiers.
On adoption, add `constant_assertion` and `proof_item` as alternatives to
`item_kind`, and `region_stmt` to `statement`. Limit constant assertions
to module scope initially. Use the existing attribute production for
`@tailrec`, existing generic parameters for constant dimensions and
existing clauses for refined values.

```ebnf
constant_assertion = "comptime" "assert" "(" expr ")" END ;
proof_item         = "proof" "fn" identifier "(" [ param_list ] ")"
                     { proof_pre } proof_post { proof_post } proof_block ;
proof_pre          = "requires" cond_expr ;
proof_post         = "ensures" cond_expr ;
proof_block        = "{" proof_step { proof_step } "}" ;
proof_step         = ( "exact" | "apply" | "rewrite" | "witness" ) expr END
                   | ( "cases" | "induction" ) identifier END
                   | "simp" "(" [ path { "," path } ] ")" END
                   | ( "compute" | "ring" | "omega" ) END ;
region_stmt        = "region" identifier block ;
```

`proof` is already reserved. Treat tactic names contextually only at the
start of a step. Steps consume the first pending goal and prepend new
goals in declaration order. A completed proof has no goals at the closing
brace. Completion is a verification judgment, never a parsing condition.
For the proposed `app1` diagnostics see [§19.8](19-contracts.md#198-ghost-code-and-proofs-contractghost-reserved).
Only immutable value parameters are eligible. Proof calls have no
executable result. Recognize `region` only in the statement prefix
`region identifier {` and `assert` only after item-level `comptime` here.
Keep `region(x)`, `comptime fn` and `comptime { ... }` unchanged.

### Application verification delta (inactive) [gram.proofs] [experimental]

For [§19](19-contracts.md#first-profile) use the following substitutions
only in the proposal. In §2.5 replace `{ contract_clause }` after the
optional `where_clause` with `application_spec`. Add `requirement_item`
to `item_kind` and `ghost_binding` and `lemma_call` to `statement`.
Keep `proof_item` above. In §2.10 replace `{ loop_spec }` with
`[ application_loop ]` for `while` only. Only `loop_inv` accepts
`invariant ghost`. Struct and enum invariants keep §2.8's executable
`invariant_clause`. Add `quantified` to `expr` inside clauses and proof
expressions. Apply condition position to the endpoints and body so that
a following block remains the function or loop body.

```ebnf
application_spec = [ effect_clause ] { application_clause } ;
effect_clause    = "effects" "(" [ effect_root { "," effect_root } ] ")" ;
effect_root      = identifier | "self" ;
application_clause = contract_clause
                   | ( "requires" | "ensures" ) "ghost" cond_expr ;
application_loop = loop_inv { loop_inv } [ "decreases" cond_expr ]
                 | "decreases" cond_expr ;
loop_inv         = "invariant" [ "ghost" ] cond_expr ;
quantified       = ( "forall" | "exists" ) identifier "in"
                   or_expr ".." or_expr "=>" ( quantified | or_expr ) ;
ghost_binding    = "ghost" "const" identifier "=" expr END ;
lemma_call       = "proof" lemma_use END ;
lemma_use        = path "(" [ expr { "," expr } ] ")" ;
requirement_item = "ghost" "requirement" identifier "(" [ param_list ] ")"
                   "for" path "{" { proof_pre [ ";" ] }
                   proof_post [ ";" ] { proof_post [ ";" ] } "}" ;
```

Inside a `requirement_item`, each clause may end with one `;`.
A newline before the next clause adds no `END` [lex.semi]. Test
`requires a; requires b; ensures c; ensures d;` in a requirement body.
Replacing each semicolon with a newline or removing all four must give
the same four clauses. In that body reject `;;`, `requires` after
`ensures` and a missing `ensures`.

Ordinary functions still allow either clause kind in any order without
semicolons (§2.5). Lemmas follow `proof_item`. Steps and statements keep
`END`. Parse `compute; omega` and the newline variant. Reject
`compute omega` on one line. Reject `requires (safety)` in `proof_pre` as a
safety clause outside an `unsafe fn` (§19.4). Write `requires ((safety))`
for a boolean parameter of that name.

Recognize `effects` only when followed by `(` at the clause position of a
function signature, including one in a trait or `extern` block. There it
continues the line like the clause keywords of [lex.semi], so a signature
without a body may put it on the next line. Elsewhere `effects` stays an
ordinary identifier. `self` names a `mut self` receiver. Parsing it does not
admit methods to `app1`.

Recognize `requirement` only after item-level `ghost`, and a quantifier only
with the binder and `in`. Each quantifier endpoint is an `or_expr`, which
cannot be a closure. Do not apply the closure scan of [gram.ambiguity] to it:
in `forall i in 0..(n) => p` and `forall i in 0..n => p` the arrow belongs to
the quantifier. Its body extends as far right as possible but cannot be a
closure, so a second arrow never belongs to it. Parenthesize a quantifier to
use it as an operand or in a match guard: write `x if (forall i in 0..n => ok)
=> true` and reject the same arm without the parentheses. At the outer
delimiter depth of a match guard the first `=>` ends the guard. Never read it
as a closure arrow, even after a name or a parenthesized last operand, as in
`x if ok && (forall i in 0..n => p) => true`. An arrow inside a delimited
subexpression keeps its ordinary meaning. Reject a quantifier binder named
`result`, `old` or a proof built-in, including a raw spelling such as
`r#result`. Resolve `int`, `seq`, `math`, `snapshot`, `sum` and `narrow` as
proof built-ins in proof contexts only. Parse `narrow`'s first argument as a
machine type name. Reject a conflicting unqualified binding there. Use
ordinary expression syntax for calls and `old`.

Restrict `proof_item` and `requirement_item` to module scope, named
parameters without modes or `self`, and no variadics. Parse the #170 step
vocabulary above. Require a `lemma_use` after `apply` in `app1`. Only
`apply`, `compute` and `omega` have verification rules in this profile. For
the other steps check only syntax and name resolution. Their operand types
wait for the #170 rules. A selected lemma that uses one gets an
`unsupported:tactic` `coverage` row, wherever the step stands. Its step rows
follow the order in §19.8. A statement `proof extend(s, i)` adds a fact in a
function body; `apply extend(s, i)` works backwards inside a proof. Reject
`proof fn` in statement position and a ghost value used by an executable
clause. For absent and partial loop annotations see
[§19.7](19-contracts.md#197-loop-invariants-and-assertions-contractloop-full).
Other #170 productions remain separate proposals.

At activation add positive, malformed and identifier-collision cases to
both compiler parsers, tree-sitter, formatter and diagnostics in one change.
Include empty proof bodies, missing postconditions, unknown tactics,
semicolon and newline endings, nested regions and raw identifiers. Include
quantifiers with name and parenthesized endpoints, nested quantifiers, both
forms of the match guard above and each rejected binder name.
