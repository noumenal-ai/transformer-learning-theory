import UniformModel

-- Reporting only: the theorem sources are imported without changes.
#check UniformAttention.uniformLogit_gap
#check UniformAttention.uniformTableScore_margin
#check UniformAttention.uniformScalarScore_margin
#check UniformAttention.MatrixModel.witness_layers_uniform
#check UniformAttention.MatrixModel.witness_profile
#check UniformAttention.MatrixModel.reciprocal_query
#check UniformAttention.MatrixModel.witness_score
#check UniformAttention.MatrixModel.witness_margin
#check UniformAttention.MatrixModel.witness_represents
#check UniformAttention.MatrixModel.witness_mask_independent

#print UniformAttention.MatrixModel.position
#print UniformAttention.MatrixModel.token
#print UniformAttention.MatrixModel.queryToken
#print UniformAttention.MatrixModel.bottomHead
#print UniformAttention.MatrixModel.topHead
#print UniformAttention.MatrixModel.witness
#print HeadDepth.Mask
#print HeadDepth.Model.score
#print HeadDepth.Represents

#print axioms UniformAttention.uniformLogit_gap
#print axioms UniformAttention.uniformTableScore_margin
#print axioms UniformAttention.uniformScalarScore_margin
#print axioms UniformAttention.MatrixModel.witness_layers_uniform
#print axioms UniformAttention.MatrixModel.witness_profile
#print axioms UniformAttention.MatrixModel.reciprocal_query
#print axioms UniformAttention.MatrixModel.witness_score
#print axioms UniformAttention.MatrixModel.witness_margin
#print axioms UniformAttention.MatrixModel.witness_represents
#print axioms UniformAttention.MatrixModel.witness_mask_independent
