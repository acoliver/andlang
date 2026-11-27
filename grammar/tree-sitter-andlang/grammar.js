/**
 * tree-sitter grammar for Andlang.
 *
 * Normative source: docs/spec/full/02-grammar.md (gram.*) and
 * docs/spec/full/01-lexical.md (lex.*). Statement termination [lex.semi],
 * string contents, raw strings and nested block comments are handled by the
 * external scanner in src/scanner.c.
 */

const PREC = {
  closure: -1,
  range: 1,
  or: 2,
  and: 3,
  compare: 4,
  bitor: 5,
  bitxor: 6,
  bitand: 7,
  shift: 8,
  additive: 9,
  multiplicative: 10,
  cast: 11,
  unary: 12,
  postfix: 13,
  path: 14,
};

const commaSep1 = (rule) => seq(rule, repeat(seq(',', rule)), optional(','));
const commaSep = (rule) => optional(commaSep1(rule));

module.exports = grammar({
  name: 'andlang',

  word: ($) => $.identifier,

  externals: ($) => [
    $._end,
    $._string_content,
    $._ml_string_content,
    $.raw_string,
    $.block_comment,
    $._fn_body_lbrace,
    'where',
    'requires',
    'ensures',
    'invariant',
    'decreases',
    $._error_sentinel,
  ],

  extras: ($) => [/\s/, $.line_comment, $.block_comment],


  conflicts: ($) => [
    [$.closure_params, $.unit_expression],
    [$.closure_params, $._primary],
    [$._multi_path],
    [$.argument, $.label],
    [$.closure],
    [$.variant_pattern],
    [$._pattern_alt, $.range_pattern],
    [$.attribute],
    [$.borrow_type],
    [$.param_mode, $.closure, $.unary_expression],
    [$._return_type, $._base_type],
    [$.origin_type],
    [$.param_mode, $.borrow_type],
    [$._primary, $.label],
    [$.generic_param, $.type_path],
    [$._primary, $.closure_param],
    [$._primary, $.path],
  ],

  rules: {
    source_file: ($) => repeat(choice($.import, $.item)),

    // ---------------------------------------------------------------- items

    import: ($) =>
      seq(
        repeat($.attribute),
        'import',
        choice(
          seq('c', $.string_literal, optional(seq('as', $.identifier))),
          seq($.import_path, optional(seq('as', $.identifier))),
          // `.{` is one token here so the path needs only one token of lookahead.
          seq($.import_path, token(seq('.', /\s*/, '{')), commaSep1($.import_entry), '}'),
        ),
        $._stmt_end,
      ),
    import_path: ($) =>
      prec.right(seq(choice($.identifier, 'self', 'pkg'), repeat(seq('.', $.identifier)))),
    import_entry: ($) => seq($.identifier, optional(seq('as', $.identifier))),

    item: ($) => seq(repeat($.attribute), optional($.visibility), $._item_kind),
    visibility: (_) => choice('pub', 'pkg'),

    _item_kind: ($) =>
      choice(
        $.function,
        $.struct_declaration,
        $.enum_declaration,
        $.trait_declaration,
        $.impl_block,
        $.const_declaration,
        $.static_declaration,
        $.type_alias,
        $.extern_block,
      ),

    // Items allowed inside blocks: everything except `const`, which is a
    // local binding there ([gram.stmt]).
    _local_item_kind: ($) =>
      choice(
        $.function,
        $.struct_declaration,
        $.enum_declaration,
        $.trait_declaration,
        $.impl_block,
        $.static_declaration,
        $.type_alias,
      ),

    _stmt_end: ($) => choice($._end, ';'),

    // ------------------------------------------------------------ functions

    function: ($) =>
      prec.right(
        seq(
          optional('comptime'),
          optional('pure'),
          optional('unsafe'),
          optional($.extern_abi),
          'fn',
          field('name', $.identifier),
          optional($.generic_params),
          $.parameters,
          optional(seq('->', field('return_type', $._return_type))),
          optional($.where_clause),
          repeat($.contract_clause),
          choice(field('body', $.function_body), $._stmt_end),
        ),
      ),
    function_body: ($) => seq($._fn_body_lbrace, repeat($._statement), '}'),
    extern_abi: ($) => seq('extern', $.string_literal),

    contract_clause: ($) =>
      prec.right(
        seq(
          choice(seq('requires', optional(seq('(', 'safety', ')'))), 'ensures'),
          $._expression,
        ),
      ),

    parameters: ($) =>
      seq(
        '(',
        optional(
          choice(
            seq(
              $.parameter,
              repeat(seq(',', $.parameter)),
              optional(seq(',', optional($.variadic))),
            ),
            $.variadic,
          ),
        ),
        ')',
      ),
    variadic: (_) => '...',
    parameter: ($) =>
      seq(
        repeat($.attribute),
        choice(
          seq(optional($.param_mode), 'self'),
          seq(optional($.param_mode), field('name', $.identifier), ':', field('type', $._type)),
        ),
      ),
    param_mode: (_) => choice('mut', 'take'),

    _return_type: ($) => choice($._type, $.borrow_type),
    origin: ($) => seq('(', commaSep1(choice($.identifier, 'static', 'self')), ')'),

    // ------------------------------------------------------------- generics

    generic_params: ($) => seq('[', commaSep1($.generic_param), ']'),
    generic_param: ($) =>
      choice(
        seq($.identifier, optional(seq(':', $.bounds)), optional(seq('=', $._type))),
        seq('comptime', $.identifier, ':', $._type),
      ),
    bounds: ($) => prec.left(seq($.type_path, repeat(seq('+', $.type_path)))),
    where_clause: ($) =>
      prec.right(seq('where', $.where_item, repeat(seq(',', $.where_item)), optional(','))),
    where_item: ($) => seq($._type, ':', $.bounds),
    generic_args: ($) => seq('[', commaSep1($.generic_arg), ']'),
    generic_arg: ($) =>
      choice(
        $._type,
        seq($.identifier, '=', $._type),
        $.integer_literal,
        seq('-', $.integer_literal),
        $.boolean_literal,
        $.char_literal,
        $.block,
      ),

    // ---------------------------------------------------------------- types

    _type: ($) => choice($._base_type, $.optional_type, $.origin_type),
    optional_type: ($) => prec(1, seq($._base_type, '?')),
    origin_type: ($) => prec(1, seq($._base_type, $.origin, optional('?'))),
    _base_type: ($) =>
      choice(
        $.type_path,
        $.unit_type,
        $.tuple_type,
        $.paren_type,
        $.slice_type,
        $.array_type,
        $.pointer_type,
        $.function_type,
        $.dyn_type,
        $.impl_type,
        $.borrow_type,
      ),
    type_path: ($) =>
      prec.right(
        seq(choice($.identifier, 'Self'), repeat(seq('.', $.identifier)), optional($.generic_args)),
      ),
    unit_type: (_) => seq('(', ')'),
    tuple_type: ($) => seq('(', $._type, ',', commaSep($._type), ')'),
    paren_type: ($) => seq('(', $._type, ')'),
    slice_type: ($) => seq('[', $._type, ']'),
    array_type: ($) => seq('[', $._type, ';', $._expression, ']'),
    pointer_type: ($) => prec.right(seq('*', optional('mut'), $._type)),
    function_type: ($) =>
      prec.right(
        seq(
          optional($.extern_abi),
          'fn',
          '(',
          optional(
            seq(
              $.fn_type_param,
              repeat(seq(',', $.fn_type_param)),
              optional(seq(',', optional('...'))),
            ),
          ),
          ')',
          optional(seq('->', $._return_type)),
        ),
      ),
    fn_type_param: ($) => seq(optional($.param_mode), $._type),
    dyn_type: ($) => prec.right(seq('dyn', $.bounds)),
    impl_type: ($) => prec.right(seq('impl', $.bounds)),
    borrow_type: ($) => prec.right(seq(optional('mut'), 'ref', optional($.origin), $._type)),

    // ------------------------------------------- structs, enums, traits, impls

    struct_declaration: ($) =>
      prec.right(
        seq(
          optional('copy'),
          optional('scoped'),
          'struct',
          field('name', $.identifier),
          optional($.generic_params),
          optional($.where_clause),
          choice($.field_list, seq($.tuple_fields, $._stmt_end), $._stmt_end),
          repeat($.invariant_clause),
        ),
      ),
    invariant_clause: ($) => prec.right(seq('invariant', $._expression)),
    field_list: ($) => seq('{', repeat(seq($.field, choice(',', $._end))), '}'),
    field: ($) =>
      seq(
        repeat($.attribute),
        optional($.visibility),
        field('name', $.identifier),
        ':',
        field('type', $._type),
        optional(seq('=', $._expression)),
      ),
    tuple_fields: ($) =>
      seq('(', commaSep(seq(repeat($.attribute), optional($.visibility), $._type)), ')'),

    enum_declaration: ($) =>
      prec.right(
        seq(
          optional('copy'),
          optional('scoped'),
          'enum',
          field('name', $.identifier),
          optional($.generic_params),
          optional(seq(':', $._type)),
          optional($.where_clause),
          '{',
          repeat(seq($.variant, choice(',', $._end))),
          '}',
          repeat($.invariant_clause),
        ),
      ),
    variant: ($) =>
      seq(
        repeat($.attribute),
        field('name', $.identifier),
        optional(seq('(', commaSep1(seq(optional(seq($.identifier, ':')), $._type)), ')')),
        optional(seq('=', $._expression)),
      ),

    trait_declaration: ($) =>
      seq(
        optional('unsafe'),
        'trait',
        field('name', $.identifier),
        optional($.generic_params),
        optional(seq(':', $.bounds)),
        optional($.where_clause),
        '{',
        repeat($._trait_member),
        '}',
      ),
    _trait_member: ($) =>
      choice(
        seq(repeat($.attribute), $.function),
        $.associated_type,
        $.associated_const,
      ),
    associated_type: ($) =>
      seq(
        repeat($.attribute),
        'type',
        $.identifier,
        optional(seq(':', $.bounds)),
        optional(seq('=', $._type)),
        $._stmt_end,
      ),
    associated_const: ($) =>
      seq(
        repeat($.attribute),
        'const',
        $.identifier,
        ':',
        $._type,
        optional(seq('=', $._expression)),
        $._stmt_end,
      ),

    impl_block: ($) =>
      seq(
        optional('unsafe'),
        'impl',
        optional($.generic_params),
        optional(seq(field('trait', $.type_path), 'for')),
        field('type', $._type),
        optional($.where_clause),
        '{',
        repeat($._impl_member),
        '}',
      ),
    _impl_member: ($) =>
      choice(
        seq(repeat($.attribute), optional($.visibility), $.function),
        $.associated_type,
        $.associated_const,
      ),

    const_declaration: ($) =>
      seq('const', $.identifier, ':', $._type, '=', $._expression, $._stmt_end),
    static_declaration: ($) =>
      seq(
        'static',
        optional('mut'),
        $.identifier,
        ':',
        $._type,
        optional(seq('=', $._expression)),
        $._stmt_end,
      ),
    type_alias: ($) =>
      seq('type', $.identifier, optional($.generic_params), '=', $._type, $._stmt_end),
    extern_block: ($) =>
      seq(
        'extern',
        $.string_literal,
        '{',
        repeat(
          seq(
            repeat($.attribute),
            optional($.visibility),
            choice($.function, $.static_declaration),
          ),
        ),
        '}',
      ),

    // ------------------------------------------------------------ statements

    block: ($) => seq('{', repeat($._statement), '}'),

    _statement: ($) =>
      choice(
        $.binding_statement,
        $.ref_statement,
        $.assignment_statement,
        $.defer_statement,
        $.lock_statement,
        $.local_item,
        $._expression_statement,
        ';',
      ),

    local_item: ($) => seq(repeat($.attribute), $._local_item_kind),

    binding_statement: ($) =>
      seq(
        choice('const', 'var'),
        field('pattern', $._pattern),
        optional(seq(':', field('type', $._type))),
        optional(seq('=', field('value', $._expression))),
        optional(seq('else', $.block)),
        $._stmt_end,
      ),
    ref_statement: ($) =>
      seq(
        optional('mut'),
        'ref',
        $.identifier,
        optional(seq(':', $._type)),
        '=',
        $._expression,
        $._stmt_end,
      ),
    assignment_statement: ($) =>
      seq(
        field('left', $._expression),
        field(
          'operator',
          choice('=', '+=', '-=', '*=', '/=', '%=', '&=', '|=', '^=', '<<=', '>>='),
        ),
        field('right', $._expression),
        $._stmt_end,
      ),
    defer_statement: ($) => seq('defer', $._expression, $._stmt_end),
    lock_statement: ($) => seq('lock', $._expression, 'as', $.identifier, $.block),

    _expression_statement: ($) =>
      choice(prec(1, $._block_like), seq($._expression, $._stmt_end)),

    // ----------------------------------------------------------- expressions

    _expression: ($) =>
      choice(
        $.closure,
        $.return_expression,
        $.break_expression,
        $.continue_expression,
        $.range_expression,
        $.binary_expression,
        $.is_expression,
        $.cast_expression,
        $.unary_expression,
        $.call_expression,
        $.field_expression,
        $.index_expression,
        $.try_expression,
        $.optional_chain_expression,
        $._primary,
      ),

    return_expression: ($) => prec.right(seq('return', optional($._expression))),
    // `break outer` vs `break value`: one form; name resolution decides
    // whether the identifier names an enclosing label ([gram.ambiguity]).
    break_expression: ($) => prec.right(seq('break', optional($._expression))),
    continue_expression: ($) => prec.right(seq('continue', optional($.identifier))),

    closure: ($) =>
      prec(
        PREC.closure,
        seq(
          optional('take'),
          $.closure_params,
          optional(seq('->', $._type)),
          '=>',
          $._expression,
        ),
      ),
    closure_params: ($) =>
      choice($.identifier, seq('(', commaSep($.closure_param), ')')),
    closure_param: ($) =>
      seq(optional($.param_mode), $.identifier, optional(seq(':', $._type))),

    range_expression: ($) =>
      choice(
        prec.left(PREC.range, seq($._expression, choice('..', '..='), $._expression)),
        prec.left(PREC.range, seq($._expression, '..')),
        prec.left(PREC.range, seq(choice('..', '..='), $._expression)),
        prec.left(PREC.range, '..'),
      ),

    binary_expression: ($) => {
      const table = [
        [PREC.or, '||'],
        [PREC.and, '&&'],
        [PREC.compare, choice('==', '!=', '<', '>', '<=', '>=')],
        [PREC.bitor, '|'],
        [PREC.bitxor, '^'],
        [PREC.bitand, '&'],
        [PREC.shift, choice('<<', '>>')],
        [PREC.additive, choice('+', '-')],
        [PREC.multiplicative, choice('*', '/', '%')],
      ];
      return choice(
        ...table.map(([p, op]) =>
          prec.left(
            p,
            seq(field('left', $._expression), field('operator', op), field('right', $._expression)),
          ),
        ),
      );
    },
    is_expression: ($) => prec.left(PREC.compare, seq($._expression, 'is', $._pattern)),
    cast_expression: ($) =>
      prec.left(PREC.cast, seq($._expression, choice('as', 'as?', 'as!'), $._type)),
    unary_expression: ($) =>
      prec(PREC.unary, seq(choice('-', '!', '~', '*', 'take'), $._expression)),

    call_expression: ($) => prec(PREC.postfix, seq($._expression, $.arguments)),
    arguments: ($) => seq('(', commaSep($.argument), ')'),
    argument: ($) =>
      seq(
        optional(seq(field('name', $.identifier), ':')),
        optional(choice('mut', 'take')),
        $._expression,
      ),
    field_expression: ($) =>
      prec(PREC.postfix, seq($._expression, '.', choice($.identifier, $.integer_literal))),
    index_expression: ($) =>
      prec(PREC.postfix, seq($._expression, '[', commaSep1($._index_item), ']')),
    _index_item: ($) =>
      choice($._expression, $.borrow_type, $.function_type, $.dyn_type, $.impl_type,
        alias(seq('*', 'mut', $._type), $.pointer_type)),
    try_expression: ($) => prec(PREC.postfix, seq($._expression, '?')),
    optional_chain_expression: ($) =>
      prec(PREC.postfix, seq($._expression, '?.', $.identifier)),

    _primary: ($) =>
      choice(
        $._literal,
        $.identifier,
        'self',
        'Self',
        $.inferred_variant,
        $.parenthesized_expression,
        $.unit_expression,
        $.tuple_expression,
        $.array_expression,
        $.struct_literal,
        $._block_like,
        $.asm_expression,
      ),

    inferred_variant: ($) => prec(PREC.path, seq('.', $.identifier)),
    parenthesized_expression: ($) => seq('(', $._expression, ')'),
    unit_expression: (_) => seq('(', ')'),
    tuple_expression: ($) => seq('(', $._expression, ',', commaSep($._expression), ')'),
    array_expression: ($) =>
      seq('[', optional(choice(commaSep1($._expression), seq($._expression, ';', $._expression))), ']'),

    path: ($) => seq($.identifier, repeat(seq('.', $.identifier))),
    struct_literal: ($) =>
      prec.dynamic(
        -1,
        seq(
          $.path,
          optional($.generic_args),
          '{',
          optional(seq(commaSep1($.field_init), optional(seq('..', $._expression)))),
          optional(seq('..', $._expression)),
          '}',
        ),
      ),
    field_init: ($) => seq($.identifier, optional(seq(':', $._expression))),

    _block_like: ($) =>
      choice(
        $.block,
        $.unsafe_block,
        $.comptime_block,
        $.if_expression,
        $.match_expression,
        $.loop_expression,
      ),
    unsafe_block: ($) => seq('unsafe', $.block),
    comptime_block: ($) => seq('comptime', $.block),

    if_expression: ($) =>
      prec.right(
        seq('if', field('condition', $._expression), $.block,
          optional(seq('else', choice($.if_expression, $.block)))),
      ),
    match_expression: ($) =>
      seq('match', field('value', $._expression), '{', repeat($.match_arm), optional($.last_match_arm), '}'),
    match_arm: ($) =>
      seq(
        $._pattern,
        optional(seq('if', $._expression)),
        '=>',
        choice(prec(1, seq($.block, optional(','))), seq($._expression, ',')),
      ),
    last_match_arm: ($) =>
      seq($._pattern, optional(seq('if', $._expression)), '=>', $._expression),

    loop_expression: ($) =>
      seq(
        optional($.label),
        choice(
          seq('loop', $.block),
          seq('while', $._expression, repeat($.loop_spec), $.block),
          seq(
            'for',
            $._pattern,
            'in',
            optional(choice('mut', 'take')),
            $._expression,
            repeat($.loop_spec),
            $.block,
          ),
        ),
      ),
    label: ($) => seq($.identifier, ':'),
    loop_spec: ($) => prec.right(seq(choice('invariant', 'decreases'), $._expression)),

    asm_expression: ($) =>
      seq('asm', '(', $.string_literal, repeat(seq(',', $.asm_operand)), optional(','), ')'),
    asm_operand: ($) =>
      choice(
        seq(
          choice('in', 'out', 'inout', 'lateout'),
          '(',
          choice($.string_literal, $.identifier),
          ')',
          $._expression,
        ),
        seq('clobber_abi', '(', $.string_literal, ')'),
        seq('options', '(', commaSep($.identifier), ')'),
      ),

    // -------------------------------------------------------------- patterns

    _pattern: ($) => choice($._pattern_alt, $.or_pattern),
    or_pattern: ($) => prec.left(seq($._pattern, '|', $._pattern)),
    _pattern_alt: ($) =>
      choice(
        $.wildcard_pattern,
        $._literal_pattern,
        $.range_pattern,
        $.binding_pattern,
        $.tuple_pattern,
        $.variant_pattern,
        $.struct_pattern,
        $.slice_pattern,
        seq('(', $._pattern, ')'),
      ),
    wildcard_pattern: (_) => '_',
    _literal_pattern: ($) =>
      choice(
        $.integer_literal,
        $.float_literal,
        alias(seq('-', choice($.integer_literal, $.float_literal)), $.negative_literal),
        $.char_literal,
        $.byte_literal,
        $.string_literal,
        $.raw_string,
        $.boolean_literal,
      ),
    range_pattern: ($) =>
      prec.right(seq($._literal_pattern, choice('..', '..='), optional($._literal_pattern))),
    binding_pattern: ($) =>
      prec.right(
        seq(
          optional(choice('ref', seq('mut', 'ref'), 'var')),
          $.identifier,
          optional(seq('@', $._pattern_alt)),
        ),
      ),
    tuple_pattern: ($) => seq('(', optional(seq($._pattern, ',', commaSep($._pattern))), ')'),
    variant_pattern: ($) =>
      prec(
        1,
        choice(
          seq(choice(seq('.', $.identifier), $._multi_path), optional($.variant_pattern_fields)),
          seq($.identifier, $.variant_pattern_fields),
        ),
      ),
    _multi_path: ($) => seq($.identifier, repeat1(seq('.', $.identifier))),
    variant_pattern_fields: ($) =>
      seq(
        '(',
        optional(
          choice(
            seq(commaSep1(seq(optional(seq($.identifier, ':')), $._pattern)), optional('..')),
            '..',
          ),
        ),
        ')',
      ),
    struct_pattern: ($) =>
      seq(
        choice($.identifier, $._multi_path),
        '{',
        optional(choice(seq(commaSep1($.field_pattern), optional('..')), '..')),
        '}',
      ),
    field_pattern: ($) => seq($.identifier, optional(seq(':', $._pattern))),
    slice_pattern: ($) =>
      seq('[', commaSep(choice($._pattern, '..', seq($.identifier, '@', '..'))), ']'),

    // ------------------------------------------------------------ attributes

    attribute: ($) =>
      seq('@', $.identifier, optional(seq('(', commaSep($.attribute_arg), ')'))),
    attribute_arg: ($) => choice($._expression, seq($.identifier, '=', $._expression)),

    // -------------------------------------------------------------- literals

    _literal: ($) =>
      choice(
        $.integer_literal,
        $.float_literal,
        $.char_literal,
        $.byte_literal,
        $.string_literal,
        $.multiline_string_literal,
        $.raw_string,
        $.byte_string_literal,
        $.c_string_literal,
        $.boolean_literal,
      ),

    boolean_literal: (_) => choice('true', 'false'),

    integer_literal: (_) =>
      token(
        seq(
          choice(
            /[0-9][0-9_]*/,
            /0x[0-9a-fA-F][0-9a-fA-F_]*/,
            /0o[0-7][0-7_]*/,
            /0b[01][01_]*/,
          ),
          optional(/(i8|i16|i32|i64|i128|isize|u8|u16|u32|u64|u128|usize)/),
        ),
      ),
    float_literal: (_) =>
      token(
        choice(
          /[0-9][0-9_]*\.[0-9][0-9_]*([eE][+-]?[0-9][0-9_]*)?(f32|f64)?/,
          /[0-9][0-9_]*[eE][+-]?[0-9][0-9_]*(f32|f64)?/,
          /[0-9][0-9_]*(f32|f64)/,
        ),
      ),
    char_literal: (_) =>
      token(seq('\'', choice(/[^'\\\n]/, /\\[nrt\\0"'{}]/, /\\u\{[0-9a-fA-F]{1,6}\}/), '\'')),
    byte_literal: (_) =>
      token(seq('b\'', choice(/[\x20-\x26\x28-\x5b\x5d-\x7e]/, /\\[nrt\\0"']/, /\\x[0-9a-fA-F]{2}/), '\'')),

    string_literal: ($) =>
      seq(
        '"',
        repeat(choice($._string_content, $.escape_sequence, $.brace_escape, $.interpolation)),
        token.immediate('"'),
      ),
    multiline_string_literal: ($) =>
      seq(
        '"""',
        repeat(choice($._ml_string_content, $.escape_sequence, $.brace_escape, $.interpolation)),
        token.immediate('"""'),
      ),
    escape_sequence: (_) =>
      token.immediate(seq('\\', choice(/[nrt\\0"'{}]/, /u\{[0-9a-fA-F]{1,6}\}/))),
    brace_escape: (_) => token.immediate(choice('{{', '}}')),
    interpolation: ($) =>
      seq(
        token.immediate('{'),
        $._expression,
        optional(seq(':', alias(token.immediate(/[^}"\n]*/), $.format_spec))),
        '}',
      ),
    byte_string_literal: (_) => token(seq('b"', repeat(choice(/[^"\\\n]/, /\\./)), '"')),
    c_string_literal: (_) => token(seq('c"', repeat(choice(/[^"\\\n]/, /\\./)), '"')),

    // ------------------------------------------------------- identifiers etc.

    identifier: (_) => /(r#)?[A-Za-z_][A-Za-z0-9_]*/,

    line_comment: (_) => token(seq('//', /.*/)),
  },
});
