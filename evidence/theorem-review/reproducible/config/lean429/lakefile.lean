import Lake
open Lake DSL
package recoveredHistoricalBridgeAudit where
  leanOptions := #[⟨`pp.unicode.fun, true⟩, ⟨`autoImplicit, false⟩,
    ⟨`relaxedAutoImplicit, false⟩, ⟨`backward.privateInPublic, false⟩,
    ⟨`backward.privateInPublic.warn, false⟩]
  moreLeanArgs := #["-j2"]
require mathlib from git "https://github.com/leanprover-community/mathlib4" @ "8a178386ffc0f5fef0b77738bb5449d50efeea95"
lean_lib NN where
  roots := #[`NN.Spec.Core.Context,
    `NN.Floats.IEEEExec.Exec32,
    `NN.Floats.IEEEExec.MkBitsToDyadic,
    `NN.Spec.Floats.RoundFinitenessStaged,
    `NN.Spec.Core.Shape,
    `NN.Spec.Core.Tensor.Core,
    `NN.Spec.Core.Tensor.Constructors,
    `NN.Spec.Core.Tensor.Linalg,
    `NN.Spec.Core.TensorOps,
    `NN.Spec.Core.TensorReductionShape,
    `NN.Spec.Layers.Activation,
    `NN.Spec.Layers.SoftmaxVecCoordReadStaged]
lean_lib HistoricalAudit
