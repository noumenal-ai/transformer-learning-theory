import NN.Spec.Floats.RoundFinitenessStaged
import NN.Spec.Layers.SoftmaxVecCoordReadStaged

#check TorchLean.Floats.IEEE754.IEEE32Exec.expField_ofBits_mkBits_of_lt
#print axioms TorchLean.Floats.IEEE754.IEEE32Exec.expField_ofBits_mkBits_of_lt
#check TorchLean.Floats.IEEE754.IEEE32Exec.isFinite_ofBits_mkBits_of_lt
#print axioms TorchLean.Floats.IEEE754.IEEE32Exec.isFinite_ofBits_mkBits_of_lt
#check TorchLean.Floats.IEEE754.IEEE32Exec.isFinite_roundDyadicToIEEE32_of_le
#print axioms TorchLean.Floats.IEEE754.IEEE32Exec.isFinite_roundDyadicToIEEE32_of_le
#check TorchLean.Staged.SoftmaxCoord.softmaxVecSpec_eq_fp32
#print axioms TorchLean.Staged.SoftmaxCoord.softmaxVecSpec_eq_fp32
#check TorchLean.Staged.SoftmaxCoord.vecGet_softmaxVecSpec_ie
#print axioms TorchLean.Staged.SoftmaxCoord.vecGet_softmaxVecSpec_ie
