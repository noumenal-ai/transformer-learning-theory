/-
New refinement of the recovered quadratic lookup construction.
The original HeadDepth files are imported without alteration.
This bridge is an exact-real statement, not a floating-point implementation theorem.
Historical novelty remains unresolved.
-/
import HeadDepth.Symmetric
import GaussianMargin

noncomputable section

open Finset HeadDepth

namespace HeadDepthRefinement

/-- The recovered program's score equals the literal scalar formula audited
in GaussianMargin.lean. -/
theorem lookup_program_eq_raw {n : ℕ} (M : Mask n) (lam : ℝ)
    (nu : Fin (n + 1) → ℝ) (x : Cube n) :
    progScore M [1, 1] (lookupProg (n := n) lam) (lookupRead nu) 0 x =
      rawLookupScore ⟨weight x, Nat.lt_succ_of_le (weight_le x)⟩ lam nu := by
  rw [lookup_score]
  unfold rawLookupScore
  rw [Finset.sum_div]
  refine sum_congr rfl fun j _ => ?_
  simp only [TLT.softmax]
  ring

/-- Uniform signed margin of the actual recovered program at coefficient two. -/
theorem lookup_program_margin_two {n : ℕ} (M : Mask n)
    (nu : Fin (n + 1) → ℝ) (hnu : ∀ j, nu j = 1 ∨ nu j = -1) (x : Cube n) :
    (1 / 2 : ℝ) < nu ⟨weight x, Nat.lt_succ_of_le (weight_le x)⟩ *
      progScore M [1, 1] (lookupProg (n := n) 2) (lookupRead nu) 0 x := by
  rw [lookup_program_eq_raw]
  exact rawLookupScore_margin_two _ nu hnu

/-- The supplied symmetric-function realization can be strengthened to a
uniform signed score margin greater than one half at constant quadratic
coefficient two. Dimensions remain those of the supplied grammar converse.
The target-dependent label table and unrestricted real parameters remain. -/
theorem realizable_symm_two_uniform_margin {n : ℕ} {f : Cube n → Bool}
    {F : ℕ → Bool} (hf : IsSymm f F) {beta : ℝ} (hbeta : beta ≠ 0) (M : Mask n) :
    ∃ S : Cube n → ℝ, ScoreRealizable n beta M [1, 1] S ∧
      ∀ x, (1 / 2 : ℝ) < (if f x then 1 else -1) * S x := by
  let nu : Fin (n + 1) → ℝ := fun j => if F j then 1 else -1
  refine ⟨progScore M [1, 1] (lookupProg (n := n) 2) (lookupRead nu) 0, ?_, fun x => ?_⟩
  · exact (scoreRealizable_iff_prog hbeta M [1, 1] _).mpr
      ⟨lookupProg 2, lookupRead nu, 0, fun _ => rfl⟩
  · have hnu : ∀ j, nu j = 1 ∨ nu j = -1 := by
      intro j
      dsimp only [nu]
      split_ifs <;> simp
    simpa only [nu, hf x] using lookup_program_margin_two M nu hnu x

end HeadDepthRefinement

#print axioms HeadDepthRefinement.lookup_program_eq_raw
#print axioms HeadDepthRefinement.lookup_program_margin_two
#print axioms HeadDepthRefinement.realizable_symm_two_uniform_margin
