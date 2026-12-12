import GaussianMargin

/-!
Scalar analysis of a fixed-weight, length-independent positional construction.
Exact real arithmetic only. This module does not assert historical novelty.
The generic table statement permits supplied labels; the parity specialization
uses one fixed alternating positional feature.
-/

noncomputable section

open Finset

namespace UniformAttention

def uniformReciprocal (n k : ℕ) : ℝ :=
  1 / ((k : ℝ) + 1 + ((n - k : ℕ) : ℝ) * Real.exp (-8 * ((n : ℝ) + 1) ^ 2))

def uniformLogit (n k : ℕ) (j : Fin (n + 1)) : ℝ :=
  12 * ((j.val : ℝ) + 1) ^ 2 -
    8 * uniformReciprocal n k * ((j.val : ℝ) + 1) ^ 3

def uniformTableScore (n k : ℕ) (nu : Fin (n + 1) → ℝ) : ℝ :=
  (∑ j, nu j * Real.exp (uniformLogit n k j)) /
    (∑ j : Fin (n + 1), Real.exp (uniformLogit n k j))

def uniformScalarScore (n k : ℕ) : ℝ :=
  uniformTableScore n k (fun j => if Odd j.val then 1 else -1)

private def cubicLogit (t r : ℝ) : ℝ := 12 * r ^ 2 - 8 * t * r ^ 3

lemma ideal_cubic_gap (a r : ℝ) (ha : 0 < a) (hr : 0 ≤ r) :
    cubicLogit (1 / a) r - cubicLogit (1 / a) a ≤ -4 * (r - a) ^ 2 := by
  have hid : cubicLogit (1 / a) r - cubicLogit (1 / a) a =
      -4 * (r - a) ^ 2 - (8 * r / a) * (r - a) ^ 2 := by
    unfold cubicLogit
    field_simp [ha.ne']
    ring
  rw [hid]
  have hp : 0 ≤ (8 * r / a) * (r - a) ^ 2 := by positivity
  linarith only [hp]

lemma exp_quadratic_remainder (N : ℝ) :
    8 * N ^ 4 * Real.exp (-8 * N ^ 2) < (1 / 4 : ℝ) := by
  have hTaylor := Real.sum_le_exp_of_nonneg
    (show (0 : ℝ) ≤ 8 * N ^ 2 by positivity) 3
  norm_num [sum_range_succ] at hTaylor
  have he : 32 * N ^ 4 < Real.exp (8 * N ^ 2) := by
    nlinarith only [hTaylor, sq_nonneg N]
  have hpos : 0 < Real.exp (8 * N ^ 2) := Real.exp_pos _
  rw [show -8 * N ^ 2 = -(8 * N ^ 2) by ring, Real.exp_neg]
  change (8 * N ^ 4) / Real.exp (8 * N ^ 2) < (1 / 4 : ℝ)
  exact (div_lt_iff₀ hpos).mpr (by nlinarith only [he])

lemma reciprocal_error (N a : ℝ) (ha : 1 ≤ a) (haN : a ≤ N) :
    0 ≤ 1 / a - 1 / (a + (N - a) * Real.exp (-8 * N ^ 2)) ∧
    1 / a - 1 / (a + (N - a) * Real.exp (-8 * N ^ 2)) ≤
      N * Real.exp (-8 * N ^ 2) := by
  let c := (N - a) * Real.exp (-8 * N ^ 2)
  have hc : 0 ≤ c := by
    exact mul_nonneg (sub_nonneg.mpr haN) (Real.exp_pos _).le
  have ha0 : 0 < a := by linarith
  have hac : 0 < a + c := by linarith
  have hprod : 0 < a * (a + c) := mul_pos ha0 hac
  have hid : 1 / a - 1 / (a + c) = c / (a * (a + c)) := by
    field_simp [ha0.ne', hac.ne']
    ring
  have hge : 1 ≤ a * (a + c) := by
    nlinarith only [ha, sq_nonneg (a - 1), mul_nonneg ha0.le hc]
  have hle : c / (a * (a + c)) ≤ c := by
    apply (div_le_iff₀ hprod).mpr
    nlinarith only [mul_nonneg hc (sub_nonneg.mpr hge)]
  have hcN : c ≤ N * Real.exp (-8 * N ^ 2) := by
    dsimp [c]
    exact mul_le_mul_of_nonneg_right (by linarith) (Real.exp_pos _).le
  change 0 ≤ 1 / a - 1 / (a + c) ∧
    1 / a - 1 / (a + c) ≤ N * Real.exp (-8 * N ^ 2)
  rw [hid]
  exact ⟨div_nonneg hc hprod.le, hle.trans hcN⟩

lemma actual_cubic_gap (N a r : ℝ) (ha : 1 ≤ a) (haN : a ≤ N)
    (hr : 0 ≤ r) (hrN : r ≤ N) :
    cubicLogit (1 / (a + (N - a) * Real.exp (-8 * N ^ 2))) r -
      cubicLogit (1 / (a + (N - a) * Real.exp (-8 * N ^ 2))) a
      < -4 * (r - a) ^ 2 + 1 / 4 := by
  let t := 1 / (a + (N - a) * Real.exp (-8 * N ^ 2))
  let eps := 1 / a - t
  have ha0 : 0 < a := by linarith
  have hN : 0 ≤ N := by linarith
  have heps := reciprocal_error N a ha haN
  change 0 ≤ eps ∧ eps ≤ N * Real.exp (-8 * N ^ 2) at heps
  have hideal := ideal_cubic_gap a r ha0 hr
  have hpow : r ^ 3 ≤ N ^ 3 := by gcongr
  have hprod : 8 * eps * r ^ 3 ≤ 8 * N ^ 4 * Real.exp (-8 * N ^ 2) := by
    calc
      8 * eps * r ^ 3 ≤ 8 * (N * Real.exp (-8 * N ^ 2)) * N ^ 3 := by
        exact mul_le_mul
          (mul_le_mul_of_nonneg_left heps.2 (by norm_num)) hpow
          (pow_nonneg hr 3) (by positivity)
      _ = _ := by ring
  have hid : cubicLogit t r - cubicLogit t a =
      cubicLogit (1 / a) r - cubicLogit (1 / a) a +
        8 * eps * (r ^ 3 - a ^ 3) := by
    dsimp only [cubicLogit, eps]
    ring
  have hdrop : cubicLogit t r - cubicLogit t a ≤
      -4 * (r - a) ^ 2 + 8 * eps * r ^ 3 := by
    rw [hid]
    nlinarith only [hideal, mul_nonneg heps.1 (pow_nonneg ha0.le 3)]
  change cubicLogit t r - cubicLogit t a < _
  linarith only [hdrop, hprod, exp_quadratic_remainder N]

theorem uniformLogit_gap {n : ℕ} (k j : Fin (n + 1)) (hjk : j ≠ k) :
    uniformLogit n k.val j - uniformLogit n k.val k ≤
      -(15 / 4 : ℝ) * ((j.val : ℝ) - (k.val : ℝ)) ^ 2 := by
  have hk : k.val ≤ n := Nat.le_of_lt_succ k.isLt
  have hj : j.val ≤ n := Nat.le_of_lt_succ j.isLt
  have hkr : (k.val : ℝ) ≤ (n : ℝ) := by exact_mod_cast hk
  have hjr : (j.val : ℝ) ≤ (n : ℝ) := by exact_mod_cast hj
  have hk0 : (0 : ℝ) ≤ (k.val : ℝ) := Nat.cast_nonneg _
  have hg := actual_cubic_gap ((n : ℝ) + 1) ((k.val : ℝ) + 1)
    ((j.val : ℝ) + 1) (by linarith)
    (by linarith) (by positivity) (by linarith)
  have heq : ((n : ℝ) + 1 - ((k.val : ℝ) + 1)) = ((n - k.val : ℕ) : ℝ) := by
    rw [Nat.cast_sub hk]
    ring
  rw [heq] at hg
  have hd : ((j.val : ℝ) + 1 - ((k.val : ℝ) + 1)) =
      ((j.val : ℝ) - (k.val : ℝ)) := by ring
  rw [hd] at hg
  change uniformLogit n k.val j - uniformLogit n k.val k <
    -4 * ((j.val : ℝ) - (k.val : ℝ)) ^ 2 + 1 / 4 at hg
  have hoff := HeadDepthRefinement.sq_sub_ge_offset hjk
  have hnonneg : (0 : ℝ) ≤ (HeadDepthRefinement.offset j k : ℕ) := Nat.cast_nonneg _
  nlinarith only [hg, hoff, hnonneg]

lemma uniformTableScore_centered (n k : ℕ) (nu : Fin (n + 1) → ℝ)
    (target : Fin (n + 1)) :
    uniformTableScore n k nu =
      (∑ j, nu j * Real.exp (uniformLogit n k j - uniformLogit n k target)) /
        (∑ j, Real.exp (uniformLogit n k j - uniformLogit n k target)) := by
  let c := Real.exp (uniformLogit n k target)
  have hc : c ≠ 0 := (Real.exp_pos _).ne'
  have hexp : ∀ j : Fin (n + 1), Real.exp (uniformLogit n k j) =
      c * Real.exp (uniformLogit n k j - uniformLogit n k target) := by
    intro j
    dsimp only [c]
    rw [← Real.exp_add]
    congr 1
    ring
  unfold uniformTableScore
  simp only [hexp]
  have hn : (∑ j, nu j * (c * Real.exp (uniformLogit n k j - uniformLogit n k target))) =
      c * ∑ j, nu j * Real.exp (uniformLogit n k j - uniformLogit n k target) := by
    rw [mul_sum]
    exact sum_congr rfl fun j _ => by ring
  rw [hn, ← mul_sum, mul_div_mul_left _ _ hc]

theorem uniformTableScore_margin {n k : ℕ} (hk : k ≤ n)
    (nu : Fin (n + 1) → ℝ) (hnu : ∀ j, nu j = 1 ∨ nu j = -1) :
    (1 / 2 : ℝ) < nu ⟨k, Nat.lt_succ_of_le hk⟩ * uniformTableScore n k nu := by
  let target : Fin (n + 1) := ⟨k, Nat.lt_succ_of_le hk⟩
  let w : Fin (n + 1) → ℝ := fun j =>
    Real.exp (uniformLogit n k j - uniformLogit n k target)
  have htail : (∑ j ∈ univ.erase target, w j) ≤ 2 / (Real.exp (15 / 4 : ℝ) - 1) := by
    apply le_trans _ (HeadDepthRefinement.gaussian_tail_le target (show (0 : ℝ) < 15 / 4 by norm_num))
    apply sum_le_sum
    intro j hj
    exact Real.exp_le_exp.mpr (uniformLogit_gap target j (ne_of_mem_erase hj))
  have hm := HeadDepthRefinement.signed_margin_of_tail target w nu
    (fun j => (Real.exp_pos _).le) (by simp [w]) hnu htail
  have he2 : (7 : ℝ) < Real.exp 2 := by
    have h := Real.sum_le_exp_of_nonneg (show (0 : ℝ) ≤ 2 by norm_num) 6
    norm_num [sum_range_succ] at h
    linarith
  have he : (7 : ℝ) < Real.exp (15 / 4 : ℝ) :=
    he2.trans_le (Real.exp_le_exp.mpr (by norm_num))
  have hden : 0 < Real.exp (15 / 4 : ℝ) - 1 := by linarith
  have hR0 : 0 ≤ 2 / (Real.exp (15 / 4 : ℝ) - 1) := by positivity
  have hR : 2 / (Real.exp (15 / 4 : ℝ) - 1) < (1 / 3 : ℝ) := by
    exact (div_lt_iff₀ hden).mpr (by linarith)
  have hD : 0 < 1 + 2 / (Real.exp (15 / 4 : ℝ) - 1) := by linarith
  have hhalf : (1 / 2 : ℝ) <
      (1 - 2 / (Real.exp (15 / 4 : ℝ) - 1)) /
        (1 + 2 / (Real.exp (15 / 4 : ℝ) - 1)) := by
    exact (lt_div_iff₀ hD).mpr (by linarith)
  have hfinal := hhalf.trans_le hm
  rw [uniformTableScore_centered n k nu target]
  exact hfinal

theorem uniformScalarScore_margin {n k : ℕ} (hk : k ≤ n) :
    (1 / 2 : ℝ) < (if Odd k then (1 : ℝ) else -1) * uniformScalarScore n k := by
  simpa only [uniformScalarScore] using uniformTableScore_margin hk
    (fun j => if Odd j.val then (1 : ℝ) else -1)
    (by intro j; split_ifs <;> simp_all)

end UniformAttention

#print axioms UniformAttention.uniformLogit_gap
#print axioms UniformAttention.uniformTableScore_margin
#print axioms UniformAttention.uniformScalarScore_margin
