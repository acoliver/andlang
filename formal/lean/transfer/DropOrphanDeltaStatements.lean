import DropOrphanDelta
open DropOrphanDelta

example (siteStd : Bool) (ty : NominalType) :
    rejectDrop siteStd ty = rejectOrphan siteStd true ty := shared_library_guard siteStd ty
example (ty : NominalType) : rejectDrop false ty = foreignType ty := package_drop_iff_foreign ty
example (ty : NominalType) : rejectDrop true ty = false := library_drop_not_orphan ty
example (siteStd : Bool) (ty : NominalType) :
    rejectOrphan siteStd false ty = false := own_trait_not_orphan siteStd ty
example : rejectDrop false (.structType false) = false := package_own_struct
example : rejectDrop false (.enumType (some false)) = false := package_own_enum
example : rejectDrop false (.structType true) = true := package_library_struct
example : rejectDrop false (.enumType (some true)) = true := package_library_enum
example : rejectDrop false (.enumType none) = true := package_builtin_enum
example : rejectDrop false .otherType = true := package_builtin
