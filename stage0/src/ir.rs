//! Checked, lowered program. At v0.01 this is a flat list of functions whose
//! bodies are calls; it grows into the core language of [sem.core]
//! (monomorphized, explicit drops and checks) over the following milestones.

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Builtin {
    Print,
    Println,
    Eprint,
    Eprintln,
}

impl Builtin {
    pub fn from_name(name: &str) -> Option<Builtin> {
        Some(match name {
            "print" => Builtin::Print,
            "println" => Builtin::Println,
            "eprint" => Builtin::Eprint,
            "eprintln" => Builtin::Eprintln,
            _ => return None,
        })
    }

    pub fn runtime_fn(self) -> &'static str {
        match self {
            Builtin::Print => "and_print",
            Builtin::Println => "and_println",
            Builtin::Eprint => "and_eprint",
            Builtin::Eprintln => "and_eprintln",
        }
    }
}

#[derive(Debug)]
pub enum Stmt {
    /// Call a printing built-in with a string constant.
    Print(Builtin, String),
    /// Call a user function (index into `Program::fns`).
    Call(usize),
}

#[derive(Debug)]
pub struct Function {
    pub name: String,
    pub body: Vec<Stmt>,
}

#[derive(Debug)]
pub struct Program {
    /// Package name used in symbol mangling.
    pub package: String,
    /// Module name used in symbol mangling.
    pub module: String,
    pub fns: Vec<Function>,
    pub main: usize,
}
