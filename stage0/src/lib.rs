//! Stage0: the bootstrap compiler for Andlang, written in Rust (decision
//! D001). It compiles the core profile to C11 until the self-hosted compiler
//! reaches its fixed point (v0.1). See docs/roadmap/v0.01-hello-world.md.

pub mod ast;
pub mod borrow;
pub mod cfg;
pub mod check;
pub mod consteval;
pub mod derive;
pub mod diag;
pub mod driver;
pub mod emit_c;
pub mod exhaust;
pub mod explain;
pub mod flow;
pub mod ir;
pub mod lexer;
pub mod package;
pub mod parser;
pub mod resolve;
pub mod source;
pub mod testgen;
