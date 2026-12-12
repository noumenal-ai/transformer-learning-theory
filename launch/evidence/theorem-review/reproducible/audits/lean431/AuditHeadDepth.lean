/-
Read-only signature and axiom audit of the recovered original HeadDepth sources.
This imports compiled modules from the pinned Lean 4.31 audit environment.
It introduces no theorem, changes no original declaration, and rebuilds no dependency.
-/
import HeadDepth.DepthAxis

-- Model and dimension contracts.
#check HeadDepth.Model
#check HeadDepth.Head
#check HeadDepth.Embedding
#check HeadDepth.Mask
#check HeadDepth.ScoreRealizable
#check HeadDepth.Realizable
#check HeadDepth.headPerLayer
#check HeadDepth.headTotal
#print HeadDepth.ScoreRealizable
#print HeadDepth.Feat0
#print HeadDepth.Feat
#check HeadDepth.exists_layers_of_prog
#print axioms HeadDepth.exists_layers_of_prog

-- Eight core declarations discussed in HEADS_DEPTH_AUDIT.md.
#check HeadDepth.scoreRealizable_iff_prog
#print axioms HeadDepth.scoreRealizable_iff_prog

#check HeadDepth.headPerLayer_one_symm
#print axioms HeadDepth.headPerLayer_one_symm

#check HeadDepth.realizable_symm_two
#print axioms HeadDepth.realizable_symm_two

#check HeadDepth.headPerLayer_symm
#print axioms HeadDepth.headPerLayer_symm

#check HeadDepth.headTotal_symm
#print axioms HeadDepth.headTotal_symm

#check HeadDepth.headPerLayer_parity
#print axioms HeadDepth.headPerLayer_parity

#check HeadDepth.degSign_unbounded
#print axioms HeadDepth.degSign_unbounded

#check HeadDepth.not_realizable_parity_beta_zero
#print axioms HeadDepth.not_realizable_parity_beta_zero

-- Source equations connected to the new margin refinement.
#check HeadDepth.lookup_bottom_query
#check HeadDepth.lookup_logit
#check HeadDepth.lookup_score
#check HeadDepth.sign_sum_softmax
#print axioms HeadDepth.lookup_score
