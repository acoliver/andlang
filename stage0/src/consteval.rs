//! Compile-time evaluation of constant expressions ([ct.const]).
//!
//! The evaluator runs on checked IR, so it sees resolved types. Its results
//! must be identical to what the generated program would compute at run
//! time: integer operations are checked exactly as in [types.int.overflow],
//! and float operations use the same IEEE 754 arithmetic (Rust's `f32`/`f64`
//! operations, and Rust's `as`, which saturates float-to-integer conversions
//! just as `as!` is specified to).

use crate::ir::{BinOp, Conversion, Expr, ExprKind, FloatTy, IntTy, Ty, UnOp};
use crate::source::Span;

#[derive(Clone, Debug, PartialEq)]
pub enum Value {
    Int(i128),
    Float(f64),
    Bool(bool),
    Str(String),
    Unit,
    /// A struct (fields in declaration order), tuple or array value.
    Agg(Vec<Value>),
    /// An enum value: the variant index and its payload in declaration
    /// order.
    Variant(u32, Vec<Value>),
}

/// Why evaluation failed.
pub enum EvalError {
    /// The expression would panic at run time (overflow, division by zero,
    /// bad shift). E1002.
    Panic(&'static str, Span),
    /// Not a constant expression. E1004.
    NotConstant(Span),
}

type R = Result<Value, EvalError>;

pub fn eval(e: &Expr) -> R {
    match &e.kind {
        ExprKind::Int(v) => Ok(Value::Int(*v)),
        ExprKind::Float(v) => Ok(Value::Float(*v)),
        ExprKind::Bool(b) => Ok(Value::Bool(*b)),
        ExprKind::Str(s) => Ok(Value::Str(s.clone())),
        ExprKind::Unit => Ok(Value::Unit),
        ExprKind::Unary(op, x) => {
            let v = eval(x)?;
            unary(*op, v, e.ty, e.loc.span)
        }
        ExprKind::Binary(op @ (BinOp::And | BinOp::Or), l, r) => {
            let Value::Bool(lv) = eval(l)? else { unreachable!() };
            // Short-circuit, as at run time.
            if (*op == BinOp::And) != lv {
                return Ok(Value::Bool(lv));
            }
            eval(r)
        }
        ExprKind::Binary(op, l, r) => {
            let lv = eval(l)?;
            let rv = eval(r)?;
            binary(*op, lv, rv, l.ty, e.loc.span)
        }
        ExprKind::Convert(conv, x) => {
            let v = eval(x)?;
            Ok(convert(*conv, v, e.ty))
        }
        ExprKind::Tuple(elems) | ExprKind::Array(elems) => {
            Ok(Value::Agg(elems.iter().map(eval).collect::<Result<_, _>>()?))
        }
        // A `char` is its scalar value.
        ExprKind::Char(c) => Ok(Value::Int(*c as i128)),
        ExprKind::Repeat(x, n) => {
            let v = eval(x)?;
            Ok(Value::Agg(vec![v; *n as usize]))
        }
        ExprKind::Struct(_, fields) => {
            // Evaluated in source order, stored in declaration order.
            let mut vals = vec![Value::Unit; fields.len()];
            for (i, f) in fields {
                vals[*i as usize] = eval(f)?;
            }
            Ok(Value::Agg(vals))
        }
        ExprKind::Variant(_, v, fields) => {
            let mut vals = vec![Value::Unit; fields.len()];
            for (i, f) in fields {
                vals[*i as usize] = eval(f)?;
            }
            Ok(Value::Variant(*v, vals))
        }
        ExprKind::Tag(x, tags) => match eval(x)? {
            Value::Variant(v, _) => Ok(Value::Int(tags[v as usize])),
            _ => unreachable!("tag of a non-enum constant"),
        },
        ExprKind::Field(base, i) => match eval(base)? {
            Value::Agg(mut v) => Ok(v.swap_remove(*i as usize)),
            _ => unreachable!("field of a non-aggregate constant"),
        },
        ExprKind::Block(b) if b.stmts.is_empty() && b.tail.is_some() => eval(b.tail.as_ref().unwrap()),
        _ => Err(EvalError::NotConstant(e.loc.span)),
    }
}

fn int_ty(t: Ty) -> IntTy {
    match t {
        Ty::Int(i) => i,
        other => unreachable!("expected an integer type, found {:?}", other),
    }
}

/// Rounds an `f64` to the nearest `f32` (stored back as `f64`).
fn round_f32(v: f64) -> f64 {
    v as f32 as f64
}

fn fit(v: i128, t: IntTy, msg: &'static str, span: Span) -> R {
    if v < t.min() || v > t.max() {
        Err(EvalError::Panic(msg, span))
    } else {
        Ok(Value::Int(v))
    }
}

/// Keeps the low bits of `v` as a value of type `t` (two's complement).
pub fn wrap(v: i128, t: IntTy) -> i128 {
    let bits = t.bits();
    let mask: i128 = (1i128 << bits) - 1;
    let low = v & mask;
    if t.signed() && low >= (1i128 << (bits - 1)) {
        low - (1i128 << bits)
    } else {
        low
    }
}

fn unary(op: UnOp, v: Value, ty: Ty, span: Span) -> R {
    match (op, v) {
        (UnOp::Not, Value::Bool(b)) => Ok(Value::Bool(!b)),
        (UnOp::Neg, Value::Int(i)) => fit(-i, int_ty(ty), "attempt to negate with overflow", span),
        (UnOp::Neg | UnOp::WrappingNeg, Value::Float(f)) => Ok(Value::Float(-f)),
        (UnOp::WrappingNeg, Value::Int(i)) => Ok(Value::Int(wrap(-i, int_ty(ty)))),
        (UnOp::BitNot, Value::Int(i)) => Ok(Value::Int(wrap(!i, int_ty(ty)))),
        _ => unreachable!("ill-typed unary operation"),
    }
}

/// The `@unchecked` operators ([attr.unchecked]): results wrap, and shift
/// counts are masked to the bit width.
fn wrapping(op: BinOp, a: i128, b: i128, t: IntTy) -> i128 {
    let count = (b & (t.bits() as i128 - 1)) as u32;
    match op {
        BinOp::WrappingAdd => wrap(a.wrapping_add(b), t),
        BinOp::WrappingSub => wrap(a.wrapping_sub(b), t),
        BinOp::WrappingMul => wrap(a.wrapping_mul(b), t),
        BinOp::WrappingShl => wrap(a << count, t),
        BinOp::WrappingShr => a >> count,
        _ => unreachable!("not a wrapping operator"),
    }
}

fn binary(op: BinOp, l: Value, r: Value, operand_ty: Ty, span: Span) -> R {
    use BinOp::*;
    match (l, r) {
        (Value::Int(a), Value::Int(b)) => {
            let t = int_ty(operand_ty);
            match op {
                Add => fit(a + b, t, "attempt to add with overflow", span),
                Sub => fit(a - b, t, "attempt to subtract with overflow", span),
                Mul => match a.checked_mul(b) {
                    Some(v) => fit(v, t, "attempt to multiply with overflow", span),
                    None => Err(EvalError::Panic("attempt to multiply with overflow", span)),
                },
                Div | Rem => {
                    if b == 0 {
                        let msg = if op == Div {
                            "attempt to divide by zero"
                        } else {
                            "attempt to calculate the remainder with a divisor of zero"
                        };
                        return Err(EvalError::Panic(msg, span));
                    }
                    if t.signed() && a == t.min() && b == -1 {
                        let msg = if op == Div {
                            "attempt to divide with overflow"
                        } else {
                            "attempt to calculate the remainder with overflow"
                        };
                        return Err(EvalError::Panic(msg, span));
                    }
                    // Rust's `/` and `%` on i128 truncate toward zero, like C.
                    Ok(Value::Int(if op == Div { a / b } else { a % b }))
                }
                Shl | Shr => {
                    if b < 0 || b >= t.bits() as i128 {
                        let msg = if op == Shl {
                            "attempt to shift left with overflow"
                        } else {
                            "attempt to shift right with overflow"
                        };
                        return Err(EvalError::Panic(msg, span));
                    }
                    if op == Shl {
                        Ok(Value::Int(wrap(a << b, t)))
                    } else {
                        // Arithmetic for signed values (a is sign-correct in
                        // i128), logical for unsigned (a is non-negative).
                        Ok(Value::Int(a >> b))
                    }
                }
                WrappingAdd | WrappingSub | WrappingMul | WrappingShl | WrappingShr => {
                    Ok(Value::Int(wrapping(op, a, b, t)))
                }
                BitAnd => Ok(Value::Int(a & b)),
                BitOr => Ok(Value::Int(a | b)),
                BitXor => Ok(Value::Int(a ^ b)),
                _ => Ok(Value::Bool(compare(op, a.cmp(&b)))),
            }
        }
        (Value::Float(a), Value::Float(b)) => {
            let f32_ = operand_ty == Ty::Float(FloatTy::F32);
            let r = match op {
                Add => a + b,
                Sub => a - b,
                Mul => a * b,
                Div => a / b,
                Rem => a % b,
                Eq => return Ok(Value::Bool(a == b)),
                Ne => return Ok(Value::Bool(a != b)),
                Lt => return Ok(Value::Bool(a < b)),
                Gt => return Ok(Value::Bool(a > b)),
                Le => return Ok(Value::Bool(a <= b)),
                Ge => return Ok(Value::Bool(a >= b)),
                _ => unreachable!("ill-typed float operation"),
            };
            // f32 operands are exact f32 values; an f64 operation followed
            // by rounding to f32 gives the correctly rounded f32 result for
            // + - * / (the f64 result is exact enough), and `%` is exact.
            Ok(Value::Float(if f32_ { round_f32(r) } else { r }))
        }
        (Value::Bool(a), Value::Bool(b)) => Ok(Value::Bool(compare(op, a.cmp(&b)))),
        (Value::Str(a), Value::Str(b)) => Ok(Value::Bool(compare(op, a.as_bytes().cmp(b.as_bytes())))),
        _ => unreachable!("ill-typed binary operation"),
    }
}

fn compare(op: BinOp, o: std::cmp::Ordering) -> bool {
    use std::cmp::Ordering::*;
    match op {
        BinOp::Eq => o == Equal,
        BinOp::Ne => o != Equal,
        BinOp::Lt => o == Less,
        BinOp::Gt => o == Greater,
        BinOp::Le => o != Greater,
        BinOp::Ge => o != Less,
        _ => unreachable!(),
    }
}

/// Converts a value to `target`. Lossless conversions were verified by the
/// checker, so both kinds compute the same function here.
pub fn convert(_conv: Conversion, v: Value, target: Ty) -> Value {
    match (v, target) {
        (Value::Int(i), Ty::Int(t)) => Value::Int(wrap(i, t)),
        (Value::Bool(b), Ty::Int(_)) => Value::Int(b as i128),
        // `char as u32`, `u8 as char`: the value is the scalar value.
        (Value::Int(i), Ty::Char) => Value::Int(i),
        (Value::Int(i), Ty::Float(FloatTy::F64)) => Value::Float(i as f64),
        (Value::Int(i), Ty::Float(FloatTy::F32)) => Value::Float(i as f32 as f64),
        (Value::Float(f), Ty::Float(FloatTy::F64)) => Value::Float(f),
        (Value::Float(f), Ty::Float(FloatTy::F32)) => Value::Float(round_f32(f)),
        (Value::Float(f), Ty::Int(t)) => {
            // Saturating, NaN to 0 (Rust's `as` does exactly this).
            let v = f as i128;
            Value::Int(v.clamp(t.min(), t.max()))
        }
        (v, _) => v,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn wrapping() {
        assert_eq!(wrap(300, IntTy::U8), 44);
        assert_eq!(wrap(255, IntTy::I8), -1);
        assert_eq!(wrap(-1, IntTy::U64), u64::MAX as i128);
        assert_eq!(wrap(1 << 63, IntTy::I64), i64::MIN as i128);
    }

    #[test]
    fn saturating_float_to_int() {
        let c = |f: f64, t| convert(Conversion::Wrapping, Value::Float(f), Ty::Int(t));
        assert_eq!(c(1e10, IntTy::I32), Value::Int(i32::MAX as i128));
        assert_eq!(c(-1.5, IntTy::U8), Value::Int(0));
        assert_eq!(c(f64::NAN, IntTy::I64), Value::Int(0));
        assert_eq!(c(-2.9, IntTy::I8), Value::Int(-2));
    }
}
