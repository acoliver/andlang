// External scanner for the Andlang tree-sitter grammar.
//
// Implements:
//   - statement termination by line breaks [lex.semi]
//   - string contents (so `//` inside strings is not a comment)
//   - raw strings r"..." / r#"..."# [lex.literal.string]
//   - nested block comments [lex.comment]
//   - the `{` that opens a function body, so that a body brace on the line
//     after a signature or contract clause continues the declaration

#include "tree_sitter/parser.h"

#include <stdbool.h>
#include <string.h>
#include <wctype.h>

enum TokenType {
  END,
  STRING_CONTENT,
  ML_STRING_CONTENT,
  RAW_STRING,
  BLOCK_COMMENT,
  FN_BODY_LBRACE,
  KW_WHERE,
  KW_REQUIRES,
  KW_ENSURES,
  KW_INVARIANT,
  KW_DECREASES,
  ERROR_SENTINEL,
};

void *tree_sitter_andlang_external_scanner_create(void) { return NULL; }
void tree_sitter_andlang_external_scanner_destroy(void *payload) {}
unsigned tree_sitter_andlang_external_scanner_serialize(void *payload, char *buffer) { return 0; }
void tree_sitter_andlang_external_scanner_deserialize(void *payload, const char *buffer,
                                                       unsigned length) {}

static inline void advance(TSLexer *lexer) { lexer->advance(lexer, false); }
static inline void skip(TSLexer *lexer) { lexer->advance(lexer, true); }

static inline bool is_ident_char(int32_t c) {
  return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_';
}

// Skip a nested block comment whose leading '/' has already been consumed and
// whose '*' is the lookahead. Returns false on end of file.
static bool consume_block_comment_body(TSLexer *lexer) {
  advance(lexer);  // '*'
  unsigned depth = 1;
  while (depth > 0) {
    if (lexer->eof(lexer)) return false;
    if (lexer->lookahead == '/') {
      advance(lexer);
      if (lexer->lookahead == '*') {
        advance(lexer);
        depth++;
      }
    } else if (lexer->lookahead == '*') {
      advance(lexer);
      if (lexer->lookahead == '/') {
        advance(lexer);
        depth--;
      }
    } else {
      advance(lexer);
    }
  }
  return true;
}

// After a line break: skip blank lines and comment-only lines. This is
// lookahead only; the END token has already been marked. Returns true if a
// lone '/' (the division operator) was found, which continues the line.
static bool skip_trivia(TSLexer *lexer) {
  for (;;) {
    while (!lexer->eof(lexer) && iswspace(lexer->lookahead)) advance(lexer);
    if (lexer->lookahead != '/') return false;
    advance(lexer);
    if (lexer->lookahead == '/') {
      while (!lexer->eof(lexer) && lexer->lookahead != '\n') advance(lexer);
    } else if (lexer->lookahead == '*') {
      if (!consume_block_comment_body(lexer)) return false;
    } else {
      return true;
    }
  }
}

typedef enum { CONT_NO, CONT_YES, CONT_FN_BODY } Continuation;

// Decide whether the token starting at the lookahead continues the previous
// line ([lex.semi] continuation tokens).
static Continuation starts_continuation(TSLexer *lexer, const bool *valid_symbols) {
  int32_t c = lexer->lookahead;
  switch (c) {
    case '+': case '%': case '^': case '=': case '<': case '>': case '&':
    case '|': case ',': case ')': case ']':
      return CONT_YES;
    case '-':
    case '*':
      advance(lexer);
      // `-=`, `*=` continue; `->` continues (return type on the next line);
      // otherwise `-` / `*` are prefix operators starting a new statement.
      return (lexer->lookahead == '=' || (c == '-' && lexer->lookahead == '>')) ? CONT_YES
                                                                              : CONT_NO;
    case '!':
      advance(lexer);
      return lexer->lookahead == '=' ? CONT_YES : CONT_NO;
    case '.':
      advance(lexer);
      return lexer->lookahead != '.' ? CONT_YES : CONT_NO;  // `..` is a prefix range
    case '?':
      advance(lexer);
      return lexer->lookahead == '.' ? CONT_YES : CONT_NO;
    case '{':
      return valid_symbols[FN_BODY_LBRACE] ? CONT_FN_BODY : CONT_NO;
    default:
      break;
  }
  if (iswalpha(c) || c == '_') {
    char word[16];
    unsigned n = 0;
    bool too_long = false;
    while (is_ident_char(lexer->lookahead)) {
      if (n < sizeof(word) - 1) word[n++] = (char)lexer->lookahead;
      else too_long = true;
      advance(lexer);
    }
    if (too_long) return CONT_NO;
    word[n] = 0;
    if (strcmp(word, "as") == 0 || strcmp(word, "is") == 0 || strcmp(word, "else") == 0)
      return CONT_YES;
    bool kw = (strcmp(word, "where") == 0 && valid_symbols[KW_WHERE]) ||
              (strcmp(word, "requires") == 0 && valid_symbols[KW_REQUIRES]) ||
              (strcmp(word, "ensures") == 0 && valid_symbols[KW_ENSURES]) ||
              (strcmp(word, "invariant") == 0 && valid_symbols[KW_INVARIANT]) ||
              (strcmp(word, "decreases") == 0 && valid_symbols[KW_DECREASES]);
    return kw ? CONT_YES : CONT_NO;
  }
  return CONT_NO;
}

static bool scan_string_content(TSLexer *lexer, bool multiline) {
  bool has_content = false;
  for (;;) {
    if (lexer->eof(lexer)) return has_content;
    int32_t c = lexer->lookahead;
    if (c == '\\' || c == '{' || c == '}') break;
    if (!multiline && (c == '"' || c == '\n')) break;
    if (multiline && c == '"') {
      // Stop before a closing """; a single or double quote is content.
      lexer->mark_end(lexer);
      advance(lexer);
      if (lexer->lookahead == '"') {
        advance(lexer);
        if (lexer->lookahead == '"') {
          lexer->result_symbol = ML_STRING_CONTENT;
          return has_content;  // token ends at mark
        }
      }
      has_content = true;
      continue;
    }
    advance(lexer);
    has_content = true;
  }
  lexer->mark_end(lexer);
  lexer->result_symbol = multiline ? ML_STRING_CONTENT : STRING_CONTENT;
  return has_content;
}

static bool scan_raw_string(TSLexer *lexer) {
  if (lexer->lookahead != 'r') return false;
  advance(lexer);
  unsigned hashes = 0;
  while (lexer->lookahead == '#') {
    hashes++;
    advance(lexer);
  }
  if (lexer->lookahead != '"') return false;
  advance(lexer);
  for (;;) {
    if (lexer->eof(lexer)) return false;
    if (lexer->lookahead == '"') {
      advance(lexer);
      unsigned seen = 0;
      while (seen < hashes && lexer->lookahead == '#') {
        seen++;
        advance(lexer);
      }
      if (seen == hashes) {
        lexer->mark_end(lexer);
        lexer->result_symbol = RAW_STRING;
        return true;
      }
    } else {
      advance(lexer);
    }
  }
}

bool tree_sitter_andlang_external_scanner_scan(void *payload, TSLexer *lexer,
                                               const bool *valid_symbols) {
  if (valid_symbols[ERROR_SENTINEL]) return false;

  if (valid_symbols[STRING_CONTENT] || valid_symbols[ML_STRING_CONTENT]) {
    bool ml = valid_symbols[ML_STRING_CONTENT] && !valid_symbols[STRING_CONTENT];
    return scan_string_content(lexer, ml);
  }

  if (valid_symbols[END]) {
    while (lexer->lookahead == ' ' || lexer->lookahead == '\t' || lexer->lookahead == '\r')
      skip(lexer);
    if (lexer->eof(lexer) || lexer->lookahead == '}') {
      lexer->mark_end(lexer);
      lexer->result_symbol = END;
      return true;
    }
    if (lexer->lookahead == '\n') {
      advance(lexer);
      lexer->mark_end(lexer);
      if (skip_trivia(lexer)) return false;  // line starts with '/' operator
      if (lexer->eof(lexer) || lexer->lookahead == '}') {
        lexer->result_symbol = END;
        return true;
      }
      switch (starts_continuation(lexer, valid_symbols)) {
        case CONT_NO:
          lexer->result_symbol = END;
          return true;
        case CONT_FN_BODY:
          // The body brace on its own line: emit it here, because the internal
          // lexer cannot produce this external token.
          advance(lexer);
          lexer->mark_end(lexer);
          lexer->result_symbol = FN_BODY_LBRACE;
          return true;
        case CONT_YES:
          return false;
      }
    }
  }

  while (iswspace(lexer->lookahead)) skip(lexer);

  if (valid_symbols[FN_BODY_LBRACE] && lexer->lookahead == '{') {
    advance(lexer);
    lexer->mark_end(lexer);
    lexer->result_symbol = FN_BODY_LBRACE;
    return true;
  }

  if (valid_symbols[RAW_STRING] && lexer->lookahead == 'r') {
    return scan_raw_string(lexer);
  }

  if (valid_symbols[BLOCK_COMMENT] && lexer->lookahead == '/') {
    advance(lexer);
    if (lexer->lookahead != '*') return false;
    if (!consume_block_comment_body(lexer)) return false;
    lexer->mark_end(lexer);
    lexer->result_symbol = BLOCK_COMMENT;
    return true;
  }

  return false;
}
