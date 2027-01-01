import Std

namespace DropOrphanDelta

/-- Classification after nominal-template resolution. A missing enum
    declaration and nonnominal/builtin types are foreign. -/
inductive NominalType where
  | structType (declStd : Bool)
  | enumType (declStd : Option Bool)
  | otherType

def foreignType : NominalType → Bool
  | .structType std => std
  | .enumType (some std) => std
  | .enumType none => true
  | .otherType => true

def rejectOrphan (siteStd traitStd : Bool) (ty : NominalType) : Bool :=
  (!siteStd && traitStd) && foreignType ty

def rejectDrop (siteStd : Bool) (ty : NominalType) : Bool :=
  rejectOrphan siteStd true ty

theorem shared_library_guard (siteStd : Bool) (ty : NominalType) :
    rejectDrop siteStd ty = rejectOrphan siteStd true ty := rfl

theorem package_drop_iff_foreign (ty : NominalType) :
    rejectDrop false ty = foreignType ty := by
  cases ty <;> rfl

theorem library_drop_not_orphan (ty : NominalType) :
    rejectDrop true ty = false := by
  cases ty <;> rfl

theorem own_trait_not_orphan (siteStd : Bool) (ty : NominalType) :
    rejectOrphan siteStd false ty = false := by
  cases siteStd <;> rfl

theorem package_own_struct :
    rejectDrop false (.structType false) = false := rfl

theorem package_own_enum :
    rejectDrop false (.enumType (some false)) = false := rfl

theorem package_library_struct :
    rejectDrop false (.structType true) = true := rfl

theorem package_library_enum :
    rejectDrop false (.enumType (some true)) = true := rfl

theorem package_builtin_enum :
    rejectDrop false (.enumType none) = true := rfl

theorem package_builtin :
    rejectDrop false .otherType = true := rfl

end DropOrphanDelta
