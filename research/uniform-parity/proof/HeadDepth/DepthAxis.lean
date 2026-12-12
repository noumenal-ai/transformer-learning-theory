/-
Copyright (c) 2026 Dhruv Gupta. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Dhruv Gupta
-/
import HeadDepth.Symmetric

/-!
# The depth axis

* **Monotonicity** (`headPerLayer_succ_le`, `headTotal_succ_le` in `HeadDepth.Model`):
  `H*_{L+1}(f) ≤ H*_L(f)` and `H^tot_{L+1}(f) ≤ H^tot_L(f)` for all `f`.
* **A strict instance**: parity on `n` bits has `H*_1 = n` and `H*_L = 1` for each `L ≥ 2`
  (`headPerLayer_parity`), so `H*_2 < H*_1` as soon as `n ≥ 2` (`headPerLayer_two_lt_one_parity`).
* **The threshold-degree lower bound** `deg± ≤ H*_L` holds at `L = 1` (`degSign_le_headPerLayer_one`)
  and fails at each `L ≥ 2`: parity has `deg± = n` (the largest value `deg±` takes on `n` bits,
  `degSign_le`) and `H*_L = 1` (`headPerLayer_lt_degSign_parity`). The failure is unbounded: for
  `L ≥ 2`, functions with `H*_L = 1` have arbitrarily large `deg±` (`degSign_unbounded`). What
  survives at `L ≥ 2` is exactly the indicator of non-constancy: for symmetric `f`,
  `H*_L(f) = min(deg±(f), 1)` (`headPerLayer_symm_eq_min_degSign`).
* **Zero sharpness** (`not_realizable_parity_beta_zero`): at `β = 0` no model of any depth and
  width represents parity on `n ≥ 2` bits, while at each `β ≠ 0` one head per layer at depth two
  does — the realizable class is constant on `β ≠ 0` (`headPerLayer_congr_beta`) and collapses at
  `β = 0`, the class-level counterpart of the corpus fact that the argmax route of a softmax gate
  does not see the temperature for `β > 0` (`TLT.TemperedDesignLaw.softGate_eq_gate`).
-/

open Polynomial

noncomputable section

namespace HeadDepth

variable {n : ℕ}

/-! ## Parity -/

/-- The weight profile of parity. -/
def parityProfile (k : ℕ) : Bool := decide (k % 2 = 1)

/-- Parity on `n` bits. -/
def parity (n : ℕ) (x : Cube n) : Bool := parityProfile (weight x)

lemma parity_isSymm : IsSymm (parity n) parityProfile := fun _ => rfl

lemma changes_parity : changes n parityProfile = n := by
  unfold changes
  rw [Finset.filter_true_of_mem, Finset.card_range]
  intro k _
  simp only [parityProfile, ne_eq, decide_eq_decide]
  omega

/-- **Parity at each depth.** `H*_L(parity_n)` is `n` at `L = 1` and `min(n, 1)` at `L ≥ 2`. -/
theorem headPerLayer_parity {β : ℝ} (hβ : β ≠ 0) (M : Mask n) (L : ℕ) :
    headPerLayer β M L (parity n) =
      if L = 0 then (if n = 0 then 0 else ⊤) else if L = 1 then (n : ℕ∞) else min (n : ℕ∞) 1 := by
  rw [headPerLayer_symm parity_isSymm hβ M L, changes_parity]

/-- **The strict instance.** On `n ≥ 2` bits, two layers with one head each represent parity, which
needs `n` heads in one layer. -/
theorem headPerLayer_two_lt_one_parity {β : ℝ} (hβ : β ≠ 0) (M : Mask n) (hn : 2 ≤ n) :
    headPerLayer β M 2 (parity n) < headPerLayer β M 1 (parity n) := by
  rw [headPerLayer_parity hβ M 2, headPerLayer_parity hβ M 1]
  have h1 : (1 : ℕ∞) ≤ n := by exact_mod_cast (show 1 ≤ n by omega)
  rw [if_neg (show (2 : ℕ) ≠ 0 by decide), if_neg (show (2 : ℕ) ≠ 1 by decide),
    if_neg (show (1 : ℕ) ≠ 0 by decide), if_pos (show (1 : ℕ) = 1 from rfl), min_eq_right h1]
  exact_mod_cast (show 1 < n by omega)

/-- **Depth is strictly more expressive than width at the first step**: some function has
`H*_2 < H*_1` (`n ≥ 2`). -/
theorem exists_headPerLayer_two_lt_one {β : ℝ} (hβ : β ≠ 0) (M : Mask n) (hn : 2 ≤ n) :
    ∃ f : Cube n → Bool, headPerLayer β M 2 f < headPerLayer β M 1 f :=
  ⟨parity n, headPerLayer_two_lt_one_parity hβ M hn⟩

/-! ## The threshold degree along the depth axis -/

/-- `deg±(parity_n) = n`. -/
theorem degSign_parity : degSign (parity n) = n := by
  rw [degSign_symm parity_isSymm, changes_parity]

lemma prod_indicator_eq (x y : Cube n) :
    ∏ i, (if y i then bitR (x i) else 1 - bitR (x i)) = if y = x then 1 else 0 := by
  by_cases hxy : y = x
  · subst hxy
    rw [if_pos rfl]
    refine Finset.prod_eq_one fun i _ => ?_
    rcases Bool.eq_false_or_eq_true (y i) with h | h <;> simp [h]
  · rw [if_neg hxy]
    obtain ⟨i, hi⟩ : ∃ i, y i ≠ x i := by
      by_contra h
      push Not at h
      exact hxy (funext h)
    refine Finset.prod_eq_zero (Finset.mem_univ i) ?_
    cases hy : y i <;> cases hx : x i <;> simp_all

/-- Each `f` on `n` bits is sign-represented in degree `≤ n` (multilinear interpolation), so
`deg± ≤ n`. -/
theorem degSign_le (f : Cube n → Bool) : degSign f ≤ n := by
  classical
  let P : MvPolynomial (Fin n) ℝ := ∑ y : Cube n, MvPolynomial.C (if f y then (1 : ℝ) else -1) *
    ∏ i, (if y i then MvPolynomial.X i else 1 - MvPolynomial.X i)
  refine iInf₂_le n ⟨P, ?_, fun x => ?_⟩
  · refine (MvPolynomial.totalDegree_finsetSum _ _).trans (Finset.sup_le fun y _ => ?_)
    refine (MvPolynomial.totalDegree_mul _ _).trans ?_
    rw [MvPolynomial.totalDegree_C, zero_add]
    refine (MvPolynomial.totalDegree_finsetProd _ _).trans ?_
    calc ∑ i, (if y i then MvPolynomial.X i else 1 - MvPolynomial.X i :
          MvPolynomial (Fin n) ℝ).totalDegree
        ≤ ∑ _i : Fin n, 1 := Finset.sum_le_sum fun i _ => by
          split_ifs
          · rw [MvPolynomial.totalDegree_X]
          · refine (MvPolynomial.totalDegree_sub _ _).trans (max_le ?_ ?_)
            · simp
            · rw [MvPolynomial.totalDegree_X]
      _ = n := by simp
  · have heval : MvPolynomial.eval (bitVec x) P = if f x then 1 else -1 := by
      simp only [P, map_sum, map_mul, map_prod, MvPolynomial.eval_C]
      have : ∀ y : Cube n, ∏ i, MvPolynomial.eval (bitVec x)
          (if y i then MvPolynomial.X i else 1 - MvPolynomial.X i)
          = if y = x then 1 else 0 := by
        intro y
        rw [← prod_indicator_eq x y]
        refine Finset.prod_congr rfl fun i _ => ?_
        split_ifs <;> simp [bitVec]
      simp only [this, mul_ite, mul_one, mul_zero, Finset.sum_ite_eq', Finset.mem_univ, if_true]
    rw [heval]
    cases h : f x <;> norm_num

/-- **The bound fails at each depth `L ≥ 2`**: parity on `n ≥ 2` bits has `H*_L = 1 < n = deg±`. -/
theorem headPerLayer_lt_degSign_parity {β : ℝ} (hβ : β ≠ 0) (M : Mask n) {L : ℕ} (hL : 2 ≤ L)
    (hn : 2 ≤ n) : headPerLayer β M L (parity n) < degSign (parity n) := by
  rw [headPerLayer_parity hβ M L, degSign_parity]
  have h1 : (1 : ℕ∞) ≤ n := by exact_mod_cast (show 1 ≤ n by omega)
  rw [if_neg (show L ≠ 0 by omega), if_neg (show L ≠ 1 by omega), min_eq_right h1]
  exact_mod_cast (show 1 < n by omega)

/-- **What survives at depth `L ≥ 2`**: for symmetric `f`, `H*_L(f) = min(deg±(f), 1)`. -/
theorem headPerLayer_symm_eq_min_degSign {f : Cube n → Bool} {F : ℕ → Bool} (hf : IsSymm f F)
    {β : ℝ} (hβ : β ≠ 0) (M : Mask n) {L : ℕ} (hL : 2 ≤ L) :
    headPerLayer β M L f = min (degSign f) 1 := by
  rw [headPerLayer_symm hf hβ M L, degSign_symm hf, if_neg (show L ≠ 0 by omega),
    if_neg (show L ≠ 1 by omega)]

/-- **The failure is unbounded.** At each depth `L ≥ 2` and for each family of masks, functions
with `H*_L = 1` have arbitrarily large threshold degree. -/
theorem degSign_unbounded {β : ℝ} (hβ : β ≠ 0) (M : ∀ n, Mask n) {L : ℕ} (hL : 2 ≤ L) (m : ℕ) :
    ∃ (k : ℕ) (f : Cube k → Bool), headPerLayer β (M k) L f = 1 ∧ (m : ℕ∞) ≤ degSign f := by
  refine ⟨m + 1, parity (m + 1), ?_, ?_⟩
  · rw [headPerLayer_parity hβ (M (m + 1)) L, if_neg (show L ≠ 0 by omega),
      if_neg (show L ≠ 1 by omega)]
    exact min_eq_right (by exact_mod_cast (show 1 ≤ m + 1 by omega))
  · rw [degSign_parity]
    exact_mod_cast (show m ≤ m + 1 by omega)

/-! ## Zero sharpness -/

lemma sum_bitR_single {i₀ : Fin n} (a : Fin n → ℝ) :
    ∑ k, a k * bitR (decide (k = i₀)) = a i₀ := by
  simp only [bitR, decide_eq_true_eq, mul_ite, mul_one, mul_zero]
  rw [Finset.sum_ite_eq']
  simp

lemma sum_bitR_pair {i₀ i₁ : Fin n} (h : i₀ ≠ i₁) (a : Fin n → ℝ) :
    ∑ k, a k * bitR (decide (k = i₀ ∨ k = i₁)) = a i₀ + a i₁ := by
  have : ∀ k, a k * bitR (decide (k = i₀ ∨ k = i₁))
      = a k * bitR (decide (k = i₀)) + a k * bitR (decide (k = i₁)) := by
    intro k
    by_cases h0 : k = i₀
    · subst h0; simp [bitR, h]
    · by_cases h1 : k = i₁
      · subst h1; simp [bitR, h0]
      · simp [bitR, h0, h1]
  simp only [this, Finset.sum_add_distrib, sum_bitR_single]

lemma weight_single (i₀ : Fin n) : weight (fun k => decide (k = i₀)) = 1 := by
  unfold weight
  rw [show (Finset.univ.filter fun k : Fin n => decide (k = i₀) = true) = {i₀} by
    ext k; simp]
  simp

lemma weight_pair {i₀ i₁ : Fin n} (h : i₀ ≠ i₁) :
    weight (fun k => decide (k = i₀ ∨ k = i₁)) = 2 := by
  unfold weight
  rw [show (Finset.univ.filter fun k : Fin n => decide (k = i₀ ∨ k = i₁) = true) = {i₀, i₁} by
    ext k; simp]
  exact Finset.card_pair h

lemma weight_zero : weight (fun _ : Fin n => false) = 0 := by simp [weight]

/-- **Zero sharpness.** At `β = 0` no model, of any depth and head profile and under any mask,
represents parity on `n ≥ 2` bits: its score is affine in the bits, and parity of two bits is not
a linear threshold. -/
theorem not_realizable_parity_beta_zero (hn : 2 ≤ n) (M : Mask n) (hs : List ℕ) :
    ¬ Realizable n 0 M hs (parity n) := by
  rintro ⟨S, hS, hr⟩
  obtain ⟨a, c, hSa⟩ := hS.isAffine_of_beta_zero
  set i₀ : Fin n := ⟨0, by omega⟩
  set i₁ : Fin n := ⟨1, by omega⟩
  have h01 : i₀ ≠ i₁ := by simp [i₀, i₁, Fin.ext_iff]
  have e00 := hr fun _ => false
  have e10 := hr fun k => decide (k = i₀)
  have e01 := hr fun k => decide (k = i₁)
  have e11 := hr fun k => decide (k = i₀ ∨ k = i₁)
  simp only [parity, parityProfile, weight_zero, weight_single, weight_pair h01] at e00 e10 e01 e11
  rw [hSa] at e00 e10 e01 e11
  simp only [bitR_false, mul_zero, Finset.sum_const_zero, add_zero, sum_bitR_single,
    sum_bitR_pair h01] at e00 e10 e01 e11
  norm_num at e00 e10 e01 e11
  linarith

/-- At `β = 0`, `H*_L(parity_n) = ⊤` at each depth (`n ≥ 2`), against `1` at each `β ≠ 0` and
`L ≥ 2`. -/
theorem headPerLayer_parity_beta_zero (hn : 2 ≤ n) (M : Mask n) (L : ℕ) :
    headPerLayer 0 M L (parity n) = ⊤ :=
  le_antisymm le_top (le_headPerLayer fun _ hH =>
    absurd hH (not_realizable_parity_beta_zero hn M _))

end HeadDepth
