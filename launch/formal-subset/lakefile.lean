import Lake
open Lake DSL
package launchFormalSubset where
  leanOptions := #[⟨`autoImplicit, false⟩]
  moreLeanArgs := #["-j2"]
require mathlib from git "https://github.com/leanprover-community/mathlib4" @ "8a178386ffc0f5fef0b77738bb5449d50efeea95"
lean_lib LaunchSupport
lean_lib TLT_Proofs
lean_lib Audit
