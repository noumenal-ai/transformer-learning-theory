import ExchangeWitness.Volume

/-!
Signature, axiom and definition audit of original recovered declarations.
No original source or theorem is redefined here.
Source: noumenal-ai/design-lab@54ab74cfc5c3b905f36efe60740b3f5531fe7d42.
-/

set_option autoImplicit false
set_option pp.universes true
set_option pp.explicit false

-- Eleven core original declarations.
#check NeuralArtifacts.FiniteMonoid.exchange_height
#print axioms NeuralArtifacts.FiniteMonoid.exchange_height

#check NeuralArtifacts.Pooling.independent_height
#print axioms NeuralArtifacts.Pooling.independent_height

#check NeuralArtifacts.CutExchange.feasible_iff
#print axioms NeuralArtifacts.CutExchange.feasible_iff

#check NeuralArtifacts.CoupledWidth.feasible_iff
#print axioms NeuralArtifacts.CoupledWidth.feasible_iff

#check ExchangeWitness.QLA.state_eq_aggregate
#print axioms ExchangeWitness.QLA.state_eq_aggregate

#check ExchangeWitness.QLA.exchange_height
#print axioms ExchangeWitness.QLA.exchange_height

#check ExchangeWitness.chainFeasible_iff
#print axioms ExchangeWitness.chainFeasible_iff

#check ExchangeWitness.QLA.descents_le
#print axioms ExchangeWitness.QLA.descents_le

#check ExchangeWitness.search_depth_exact
#print axioms ExchangeWitness.search_depth_exact

#check NeuralArtifacts.GeneralWidth.boolean_independent_exact
#print axioms NeuralArtifacts.GeneralWidth.boolean_independent_exact

#check NeuralArtifacts.GeneralWidth.boolean_coupled_exact
#print axioms NeuralArtifacts.GeneralWidth.boolean_coupled_exact

-- Arithmetic examples already in the imported original closure.
#check ExchangeWitness.saturating_volume_exact
#print axioms ExchangeWitness.saturating_volume_exact

#check ExchangeWitness.clamp_lawful_iff
#print axioms ExchangeWitness.clamp_lawful_iff

#check ExchangeWitness.maxPool_capacity_optimal
#print axioms ExchangeWitness.maxPool_capacity_optimal

#check ExchangeWitness.wrap_computable_iff
#print axioms ExchangeWitness.wrap_computable_iff

-- The substantive premises and interface shape behind those signatures.
#print ExchangeWitness.Arith
#print ExchangeWitness.Arith.Lawful
#print ExchangeWitness.QLA
#print ExchangeWitness.QLA.Correct
#print ExchangeWitness.ChainFeasible
#print ExchangeWitness.QLA.ofWrites
#print ExchangeWitness.QLA.softmax
#print NeuralArtifacts.CutExchange.Feasible
#print NeuralArtifacts.CoupledWidth.Feasible
#print NeuralArtifacts.Inference.Generated
#print NeuralArtifacts.Inference.Eqv
#print NeuralArtifacts.Inference.State
#print NeuralArtifacts.Policy.descents
#print NeuralArtifacts.FiniteOrder.height
