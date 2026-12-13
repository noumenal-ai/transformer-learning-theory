import Lake
open Lake DSL
package noumenalUniform
require mathlib from git "https://github.com/leanprover-community/mathlib4.git" @ "fabf563a7c95a166b8d7b6efca11c8b4dc9d911f"
lean_lib TLT_Proofs
lean_lib HeadDepth
lean_lib UniformResearch where
  roots := #[`GaussianMargin, `HeadDepthMarginBridge, `ConstantWidthLookup, `UniformScalar, `UniformModel]
