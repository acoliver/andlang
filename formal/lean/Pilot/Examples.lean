import Pilot.Safety
namespace Core0.Examples
open Pilot.Memory Pilot.Ownership

def s : place := (0,[])
def w : place := (1,[])
def headField : place := (0,[.Fst])
def tailField : place := (0,[.Snd])
def buffer (x y : Int) : Value := .record (.int x) (.int y)
def clearS := Stmt.assign (.Owner s) (.lit (buffer 0 0))
def viewRead := Expr.copyInt (.Via 0 [.Fst])
def entry (b : Bool) : Facts := [.record (.int true) (.int true), .int b]
def entryStore : Store := [occupied (buffer 7 8), .int none]
def hole : Facts := [.record (.int false) (.int true), .int false]
def reassign := Stmt.seq (.assign (.Owner w) (.viewAsValue s))
  (.seq clearS (.eval (.copyInt (.Owner w))))
def lexical := Stmt.borrow .Shared s (.seq clearS (.eval viewRead))
def branch := Stmt.borrow .Shared s
  (.seq (.branch (.lit (.int 1)) clearS .skip) (.eval viewRead))

theorem rejectReassign (f g : Facts) : ¬ StmtType [] f reassign g := by
  intro h
  cases h with
  | seq left _ => cases left with
    | assign e _ _ _ _ _ => cases e

theorem rejectWrite {ls : loans} {f g : Facts} {p : place} {e : Expr}
    (blocked : clear_of .Change p ls = false) : ¬ StmtType ls f (.assign (.Owner p) e) g := by
  intro h
  cases h with
  | assign _ allowed _ _ _ _ => simp [resolve,blocked] at allowed

theorem rejectLexical (f g : Facts) : ¬ StmtType [] f lexical g := by
  intro h
  cases h with
  | borrow _ _ body => cases body with
    | seq left _ => exact rejectWrite (p := s) (ls := [(.Shared,s)]) rfl left

theorem rejectBranch (f g : Facts) : ¬ StmtType [] f branch g := by
  intro h
  cases h with
  | borrow _ _ body => cases body with
    | seq first _ => cases first with
      | branch _ left _ _ _ => exact rejectWrite (p := s) (ls := [(.Shared,s)]) rfl left

theorem ownerReady (b : Bool) : available (entry b) s :=
  ⟨.record (.int true) (.int true),rfl,rfl,rfl⟩
theorem readView (b : Bool) :
    ExprType [(.Shared,s)] (entry b) viewRead intTy (entry b) :=
  .copy (p := headField) (base := some s) rfl (ownerReady b) rfl
theorem clearType (b : Bool) : StmtType [] (entry b) clearS (entry b) :=
  .assign (p := s) (base := none) (old := .record (.int true) (.int true))
    .literal rfl trivial rfl rfl rfl

theorem forgetSelf (f : Facts) : forgets f f := by
  induction f with
  | nil => exact .nil
  | cons x _ ih =>
    refine .cons ?_ ih
    induction x with
    | int => exact .int id
    | unit => exact .unit id
    | record _ _ l r => exact .record l r

def snapshot := Stmt.seq (.borrow .Shared s (.assign (.Owner w) viewRead))
  (.seq clearS (.eval (.copyInt (.Owner w))))
theorem snapshotType : StmtType [] (entry false) snapshot (entry true) :=
  .seq (g := entry true)
    (.borrow rfl (ownerReady false) (.assign (p := w) (base := none) (old := .int false)
      (readView false) rfl trivial rfl rfl rfl))
    (.seq (clearType true) (.eval (.copy (p := w) (base := none) rfl trivial rfl)))

def scopedLoan := Stmt.seq (.borrow .Shared s (.branch (.lit (.int 1)) (.eval viewRead) .skip)) clearS
theorem scopedType : StmtType [] (entry false) scopedLoan (entry false) :=
  .seq (.borrow rfl (ownerReady false)
    (.branch .literal (.eval (readView false)) .skip (forgetSelf _) (forgetSelf _)))
    (clearType false)

theorem snapshotStarts : wellTyped (start entryStore snapshot) :=
  ⟨_,_,.cons (filled (buffer 7 8)) (.cons (.int (by simp [present])) .nil),snapshotType,.stop⟩

theorem repair : StmtType [] (entry false)
    (.seq (.eval (.move headField))
      (.seq (.eval (.copyInt (.Owner tailField)))
        (.seq (.assign (.Owner headField) (.lit (.int 9))) (.eval (.move s)))))
    [.record (.int false) (.int false), .int false] :=
  .seq (g := hole) (.eval (.move (t := .int true) rfl rfl rfl rfl))
    (.seq (.eval (.copy (p := tailField) (base := none) rfl trivial rfl))
      (.seq (g := entry false) (.assign (p := headField) (base := none) (old := .int false)
        .literal rfl trivial rfl rfl rfl)
        (.eval (.move (t := .record (.int true) (.int true)) rfl rfl ⟨rfl,rfl⟩ rfl))))

def missing : Store := [.record (.int none) (.int (some 8)), .int none]
theorem partialMove : advance (start missing (.eval (.copyInt (.Owner headField)))) = .wrong := rfl
theorem expired : advance (start entryStore (.eval viewRead)) = .wrong := rfl
theorem deadAnchor : advance (.run missing [(.Shared,s)] (.eval (.copyInt (.Via 0 [.Snd])))
    [.endLoan]) = .wrong := rfl
theorem conflict : advance (.run entryStore [(.Shared,s)] clearS [.endLoan]) = .wrong := rfl

theorem exclusive : StmtType [] (entry false)
    (.borrow .Exclusive headField (.borrow .Exclusive tailField
      (.assign (.Via 1 []) (.copyInt (.Via 0 []))))) (entry false) :=
  .borrow rfl ⟨.int true,rfl,rfl⟩
    (.borrow rfl ⟨.int true,rfl,rfl⟩
      (.assign (p := headField) (base := some headField) (old := .int true)
        (.copy (p := tailField) (base := some tailField) rfl ⟨.int true,rfl,rfl⟩ rfl)
        rfl ⟨.int true,rfl,rfl⟩ rfl rfl rfl))

theorem shared : StmtType [] (entry false)
    (.borrow .Shared s (.borrow .Shared headField (.eval (.copyInt (.Via 1 [.Fst]))))) (entry false) :=
  .borrow rfl (ownerReady false) (.borrow rfl ⟨.int true,rfl,rfl⟩
    (.eval (.copy (p := headField) (base := some s) rfl (ownerReady false) rfl)))

theorem whileGuard : StmtType [] (entry true)
    (.loop (.copyInt (.Owner w)) (.assign (.Owner w) (.lit (.int 0)))) (entry true) :=
  .loop (.copy (p := w) (base := none) rfl trivial rfl)
    (.assign (p := w) (base := none) (old := .int true) .literal rfl trivial rfl rfl rfl)
    (forgetSelf _)
end Core0.Examples
