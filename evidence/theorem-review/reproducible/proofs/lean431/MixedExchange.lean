import NeuralArtifacts.Policy

/-!
# Explicit mixed-block specialization of the recovered exchange theorem

Original source dependency: noumenal-ai/design-lab at
54ab74cfc5c3b905f36efe60740b3f5531fe7d42, Lean 4.31.0.

This file adds no replacement definitions for the recovered libraries. It is
an explicit specialization, not a new historical novelty claim.

The interface has one independently pooled channel with at most b^k codes,
and W-k independently pooled channels with at most b codes each. Within the
large channel, an arbitrary finite commutative operation is allowed. This is
an update-algebra budget, not a theorem that a joint readout of unchanged
coordinatewise arithmetic obtains the same bound.
-/

set_option autoImplicit false

noncomputable section
open Classical
open scoped BigOperators

namespace Noumenal.MixedExchange

open NeuralArtifacts

/-- `none` is the coupled block; `some j` is an independent material channel. -/
def Budget (b W k : ℕ) : Option (Fin (W - k)) → ℕ
  | none => b ^ k
  | some _ => b

def capacity (b W k : ℕ) : ℕ := (b ^ k - 1) + (W - k) * (b - 1)

/-- The explicit physical-allocation condition k≤W is retained. Channel
carrier types and operations are existential, exactly as in CutExchange. -/
def Feasible (n b W k : ℕ) : Prop :=
  k ≤ W ∧ CutExchange.Feasible n (Budget b W k)

theorem budget_positive (b W k : ℕ) (hb : 1 ≤ b) :
    ∀ j, 1 ≤ Budget b W k j := by
  intro j
  cases j with
  | none => exact CoupledWidth.one_le_pow b hb k
  | some _ => exact hb

theorem budget_sum (b W k : ℕ) :
    (∑ j : Option (Fin (W - k)), (Budget b W k j - 1)) = capacity b W k := by
  simp [Budget, capacity, Fintype.sum_option]

/-- Exact necessary and sufficient chain-task capacity of the mixed budget.
Every quantifier on histories, embeddings, decoders and channel operations is
inherited unchanged from CutExchange.Feasible. -/
theorem feasible_iff (n b W k : ℕ) (hb : 1 ≤ b) :
    Feasible n b W k ↔ k ≤ W ∧ n ≤ (b ^ k - 1) + (W - k) * (b - 1) := by
  unfold Feasible
  rw [CutExchange.feasible_iff n (Budget b W k) (budget_positive b W k hb)]
  simp only [budget_sum, capacity]

/-- The maximal chain is feasible and has a history attaining this many
strict semantic-state descents. This is an existence result for a designed
chain task, not a bound on total running time or a training guarantee. -/
theorem capacity_attained (b W k : ℕ) (hb : 1 ≤ b) (hk : k ≤ W) :
    Feasible (capacity b W k) b W k ∧
      Policy.descents (id : Fin (capacity b W k + 1) → Fin (capacity b W k + 1)) id
        (Policy.chainHistory (capacity b W k)) = capacity b W k := by
  constructor
  · exact (feasible_iff (capacity b W k) b W k hb).mpr ⟨hk, le_rfl⟩
  · exact Policy.chain_descents (capacity b W k)

section ArbitraryTask

variable {b W k : ℕ}
variable {Channels : Option (Fin (W - k)) → Type*}
variable [∀ j, CommMonoid (Channels j)] [∀ j, Fintype (Channels j)]
variable {P Y R : Type*} [SemilatticeInf R] [OrderTop R] [Fintype R]

/-- The same budget bounds the observational quotient of any generated
finite meet task computed correctly on all histories. The quotient, not
necessarily the full raw version space, is the conclusion. -/
theorem observational_height_le
    (hbudget : ∀ j, Fintype.card (Channels j) ≤ Budget b W k j)
    (e : P → ∀ j, Channels j) (out : (∀ j, Channels j) → Y)
    (g : P → R) (rho : R → Y) (hg : Inference.Generated g)
    (hc : ∀ s, out (Pooling.aggregate e s) = rho (Inference.eval g s)) :
    FiniteOrder.height (Inference.State rho) - 1 ≤ capacity b W k := by
  have h := Pooling.independent_card_height e out g rho hg hc
  have hsum : (∑ j, (Fintype.card (Channels j) - 1)) ≤
      ∑ j, (Budget b W k j - 1) := by
    apply Finset.sum_le_sum
    intro j _
    exact Nat.sub_le_sub_right (hbudget j) 1
  exact (h.trans hsum).trans (le_of_eq (budget_sum b W k))

/-- The bound counts strict semantic-state descents on a branch. -/
theorem descents_le
    (hbudget : ∀ j, Fintype.card (Channels j) ≤ Budget b W k j)
    (e : P → ∀ j, Channels j) (out : (∀ j, Channels j) → Y)
    (g : P → R) (rho : R → Y) (hg : Inference.Generated g)
    (hc : ∀ s, out (Pooling.aggregate e s) = rho (Inference.eval g s)) (s : List P) :
    Policy.descents rho g s ≤ capacity b W k :=
  (Policy.changes_le_height rho g s).trans
    (observational_height_le hbudget e out g rho hg hc)

end ArbitraryTask

theorem all_independent (n b W : ℕ) (hb : 1 ≤ b) :
    Feasible n b W 0 ↔ n ≤ W * (b - 1) := by
  simpa using feasible_iff n b W 0 hb

theorem all_coupled (n b W : ℕ) (hb : 1 ≤ b) :
    Feasible n b W W ↔ n ≤ b ^ W - 1 := by
  simpa using feasible_iff n b W W hb

/-- At k=0 this is precisely the original independent feasibility interface. -/
theorem independent_endpoint_matches_original (n b W : ℕ) (hb : 1 ≤ b) :
    Feasible n b W 0 ↔ CutExchange.Feasible (J := Fin W) n (fun _ => b) := by
  rw [all_independent n b W hb, CutExchange.uniform_feasible_iff n b W hb]

/-- At k=W the budget formulation is equivalent to the original coupled
operation on the literal W-coordinate b-value box. -/
theorem coupled_endpoint_matches_original (n b W : ℕ) (hb : 1 ≤ b) :
    Feasible n b W W ↔ CoupledWidth.Feasible n b W := by
  rw [all_coupled n b W hb, CoupledWidth.feasible_iff]
  have hpos := CoupledWidth.one_le_pow b hb W
  omega

#print axioms feasible_iff
#print axioms capacity_attained
#print axioms observational_height_le
#print axioms descents_le
#print feasible_iff
#print Feasible
#print Budget

end Noumenal.MixedExchange

end
