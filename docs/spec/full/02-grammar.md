# 2. Grammar

## 2.1 Notation [gram.notation]

ISO-style EBNF: `=` defines, `;` ends a rule, `|` alternates, `[ x ]` is
optional, `{ x }` repeats zero or more times, `( )` groups, `"x"` is a
literal token, `(* *)` is a comment. Lexical tokens (`identifier`,
`int_lit`, `float_lit`, `char_lit`, `string_lit`) are defined in
[`01-lexical.md`](01-lexical.md). `NL` is a statement-terminating line break
as defined in [lex.semi].

Productions marked `(* full *)` are not part of the core profile.

## 2.2 Design constraints [gram.constraints] [core]

- The grammar is parseable by recursive descent with bounded lookahead, plus
  one unbounded scan: deciding whether `(` begins a closure parameter list
  (look for `)` followed by `=>` or `->`).
- Parsing never needs type information or name resolution.
- `a[b](c)` and `a[b]` are parsed the same way (an "index-or-instantiate"
  node). Name resolution decides whether `a` is generic (instantiation) or a
  value (indexing) ([gen.explicit]).
- A struct literal `Name { ... }` is not allowed directly in the condition of
  `if`, `while`, `match` or `for` (wrap it in parentheses), so `{` there
  always begins the body.

## 2.3 Files and items [gram.items]

```ebnf
file            = [ module_doc ] { attribute } { import | item } ;

import          = "import" import_path [ "as" identifier ] NL
                | "import" import_path "." "{" import_list "}" NL
                | "import" "c" string_lit [ "as" identifier ] NL     (* full *)
                ;
import_path     = identifier { "." identifier } ;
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

## 2.4 Functions [gram.fn]

```ebnf
function        = [ "pure" ] [ "unsafe" ] [ extern_abi ] "fn" identifier
                  [ generic_params ] "(" [ param_list ] ")"
                  [ "->" return_type ] [ where_clause ]
                  { contract_clause }
                  ( block | NL ) ;      (* NL only inside traits and extern blocks *)
contract_clause = ( "requires" [ "(" "safety" ")" ] | "ensures" ) expr NL ;
                                         (* contract.syntax; contextual keywords *)
extern_abi      = "extern" string_lit ;

param_list      = param { "," param } [ "," ] ;
param           = { attribute } self_param
                | { attribute } [ param_mode ] identifier ":" type ;
self_param      = [ param_mode ] "self" ;
param_mode      = "mut" | "take" ;

return_type     = type
                | [ "mut" ] "ref" [ origin ] type      (* returns a borrow *)
                ;
origin          = "(" identifier { "," identifier } ")" ;   (* full, experimental *)
```

## 2.5 Generics [gram.generics]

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

## 2.6 Types [gram.types]

```ebnf
type            = base_type [ "?" ] ;
base_type       = type_path
                | "Self"
                | "(" ")"                                   (* unit *)
                | "(" type "," [ type { "," type } [ "," ] ] ")"   (* tuple *)
                | "(" type ")"
                | "[" type "]"                              (* slice view *)
                | "[" type ";" expr "]"                     (* fixed array *)
                | "*" type | "*" "mut" type                 (* raw pointer *)
                | "fn" "(" [ fn_type_params ] ")" [ "->" return_type ]
                | "dyn" bounds                              (* full *)
                | "impl" bounds                             (* full *)
                | "ref" type | "mut" "ref" type             (* only where allowed: own.ref.where *)
                ;
type_path       = identifier { "." identifier } [ generic_args ] ;
fn_type_params  = fn_type_param { "," fn_type_param } [ "," ] ;
fn_type_param   = [ param_mode ] type ;
```

## 2.7 Structs, enums, traits, impls [gram.decls]

```ebnf
struct_decl     = [ "copy" ] [ "scoped" ] "struct" identifier [ generic_params ]
                  [ where_clause ] ( struct_body | tuple_fields NL | NL )
                  { invariant_clause } ;
invariant_clause = "invariant" expr NL ;    (* contract.meaning *)
struct_body     = "{" { field "," | field NL } "}" ;
field           = { attribute } [ visibility ] identifier ":" type [ "=" expr ] ;
tuple_fields    = "(" [ tuple_field { "," tuple_field } [ "," ] ] ")" ;
tuple_field     = { attribute } [ visibility ] type ;

enum_decl       = [ "copy" ] [ "scoped" ] "enum" identifier [ generic_params ]
                  [ ":" type ] [ where_clause ] "{" { variant ( "," | NL ) } "}"
                  { invariant_clause } ;
variant         = { attribute } identifier [ variant_fields ] [ "=" expr ] ;
variant_fields  = "(" variant_field { "," variant_field } [ "," ] ")" ;
variant_field   = [ identifier ":" ] type ;

trait_decl      = [ "unsafe" ] "trait" identifier [ generic_params ]
                  [ ":" bounds ] [ where_clause ] "{" { trait_member } "}" ;
trait_member    = { attribute } function
                | { attribute } "type" identifier [ ":" bounds ] [ "=" type ] NL
                | { attribute } "const" identifier ":" type [ "=" expr ] NL ;

impl_block      = [ "unsafe" ] "impl" [ generic_params ]
                  [ type_path "for" ] type [ where_clause ]
                  "{" { impl_member } "}" ;
impl_member     = { attribute } [ visibility ] function
                | { attribute } "type" identifier "=" type NL
                | { attribute } "const" identifier ":" type "=" expr NL ;

const_decl      = "const" identifier ":" type "=" expr NL ;
static_decl     = "static" [ "mut" ] identifier ":" type "=" expr NL ;
type_alias      = "type" identifier [ generic_params ] "=" type NL ;
extern_block    = "extern" string_lit "{" { { attribute } [ visibility ] function
                  | { attribute } [ visibility ] static_decl } "}" ;
```

## 2.8 Statements [gram.stmt]

```ebnf
block           = "{" { statement } [ expr ] "}" ;
statement       = binding_stmt
                | ref_stmt
                | assign_stmt
                | defer_stmt
                | item
                | expr NL
                | ";"
                ;
binding_stmt    = ( "const" | "var" ) pattern [ ":" type ] [ "=" expr ]
                  [ "else" block ] NL ;
ref_stmt        = [ "mut" ] "ref" identifier [ ":" type ] "=" expr NL ;
assign_stmt     = place assign_op expr NL ;
assign_op       = "=" | "+=" | "-=" | "*=" | "/=" | "%=" | "&=" | "|="
                | "^=" | "<<=" | ">>=" ;
place           = expr ;              (* must be a place expression: own.place *)
defer_stmt      = "defer" ( block | expr ) NL ;
```

Assignment is a statement, not an expression. `x = y = 0` is a syntax error
(E0201).

Inside a block, a statement beginning with `const` is always a
`binding_stmt`, never a `const_decl` item. Module-level `const` is always a
`const_decl` and requires a type annotation and a compile-time initializer
([items.const]).

## 2.9 Expressions [gram.expr]

Precedence, from tightest to loosest. All binary operators are
left-associative unless stated.

| Level | Operators | Notes |
|---|---|---|
| 1 | `.f` `.m(...)` `(...)` `[...]` `?` `?.` | postfix |
| 2 | `-` `!` `~` `*` | prefix; `*` is raw-pointer dereference (unsafe) |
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
expr            = closure | range_expr | jump_expr ;
jump_expr       = "return" [ expr ]
                | "break" [ label ] [ expr ]
                | "continue" [ label ] ;
label           = identifier ;

closure         = [ "take" ] closure_params [ "->" type ] "=>" ( expr | block ) ;
                  (* `take x => e` is a closure; `take x` without a following
                     `=>` is an explicit move *)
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
                | "take" postfix_expr                   (* explicit move: own.move.explicit *)
                | postfix_expr ;

postfix_expr    = primary { postfix } ;
postfix         = "." identifier                        (* field *)
                | "." int_lit                           (* tuple field *)
                | "." identifier call_args              (* method call *)
                | call_args
                | "[" index_or_args "]"                 (* index or generic args *)
                | "?"                                   (* propagate *)
                | "?." identifier [ call_args ]         (* optional chaining; full *)
                ;
call_args       = "(" [ arg { "," arg } [ "," ] ] ")" ;
arg             = [ identifier ":" ] [ "mut" ] expr ;
index_or_args   = expr { "," expr } [ "," ] | type { "," type } [ "," ] ;

primary         = literal
                | path_expr
                | "self" | "Self"
                | "." identifier [ call_args ]          (* inferred enum variant *)
                | "(" expr ")"
                | "(" ")"
                | "(" expr "," [ expr { "," expr } [ "," ] ] ")"   (* tuple *)
                | "[" [ expr { "," expr } [ "," ] ] "]"            (* array *)
                | "[" expr ";" expr "]"                            (* repeated array *)
                | struct_lit
                | block
                | "unsafe" block
                | "comptime" block                       (* full *)
                | if_expr
                | match_expr
                | loop_expr
                ;
literal         = int_lit | float_lit | char_lit | string_lit | "true" | "false" ;
path_expr       = identifier { "." identifier } ;
struct_lit      = path_expr [ generic_args ] "{" [ field_init { "," field_init } [ "," ] ]
                  [ ".." expr ] "}" ;
field_init      = identifier [ ":" expr ] ;

if_expr         = "if" expr block [ "else" ( if_expr | block ) ] ;
match_expr      = "match" expr "{" { match_arm } "}" ;
match_arm       = pattern [ "if" expr ] "=>" ( expr | block ) ( "," | NL ) ;
loop_expr       = [ label ":" ] ( "loop" block
                | "while" expr { loop_spec } block
                | "for" pattern "in" expr { loop_spec } block   (* loop_spec: full *)
                ) ;
loop_spec       = ( "invariant" | "decreases" ) expr NL ;   (* contract.loop, full *)
```

`x.y` where `x` is a module or type is a path; where `x` is a value it is a
field access. Name resolution decides.

## 2.10 Patterns [gram.pat]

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
literal_pat     = [ "-" ] ( int_lit | float_lit ) | char_lit | string_lit
                | "true" | "false" ;
range_pat       = literal_pat ( ".." | "..=" ) [ literal_pat ] ;
binding_pat     = [ "ref" | "mut" "ref" | "var" ] identifier [ "@" pattern ] ;
tuple_pat       = "(" [ pattern { "," pattern } [ "," ] ] ")" ;
variant_pat     = ( path_expr | "." identifier ) [ "(" [ variant_pat_field
                  { "," variant_pat_field } ] [ "," ".." ] ")" ] ;
variant_pat_field = [ identifier ":" ] pattern ;
struct_pat      = path_expr "{" [ field_pat { "," field_pat } ] [ "," ".." ] "}" ;
field_pat       = identifier [ ":" pattern ] ;
slice_pat       = "[" [ slice_elem { "," slice_elem } [ "," ] ] "]" ;
slice_elem      = pattern | ".." | identifier "@" ".." ;
```

A bare identifier in a pattern is a binding unless it resolves to a constant
or a unit enum variant in scope, in which case it is matched as a value.

## 2.11 Attributes [gram.attr]

```ebnf
attribute       = "@" identifier [ "(" [ attr_arg { "," attr_arg } [ "," ] ] ")" ] ;
attr_arg        = expr | identifier "=" expr ;
module_doc      = { "//!" ... } ;     (* lexical; see lex.comment *)
```
