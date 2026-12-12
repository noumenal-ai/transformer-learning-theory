/-
Newly derived refinement of the recovered HeadDepth quadratic-lookup witness.
Historical novelty is unresolved. This file does not modify the supplied source.
The statements concern exact real arithmetic; finite-precision execution is not assumed.
-/
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Algebra.Ring.GeomSum
import Mathlib.Tactic

noncomputable section

open Finset

namespace HeadDepthRefinement

/-- The zero-based distance from a distinct position to the target. -/
def offset {N : ℕ} (j k : Fin (N + 1)) : ℕ :=
  if j.val < k.val then k.val - j.val - 1 else j.val - k.val - 1

lemma offset_lt {N : ℕ} {j k : Fin (N + 1)} (hjk : j ≠ k) : offset j k < N := by
  have hj := j.isLt
  have hk := k.isLt
  have hne : j.val ≠ k.val := fun h => hjk (Fin.ext h)
  unfold offset
  split_ifs <;> omega

lemma offset_injective {N : ℕ} {j l k : Fin (N + 1)} (hjk : j ≠ k) (hlk : l ≠ k)
    (h : (decide (j.val < k.val), offset j k) = (decide (l.val < k.val), offset l k)) : j = l := by
  have hside := congrArg Prod.fst h
  have hoff := congrArg Prod.snd h
  have hjn : j.val ≠ k.val := fun h => hjk (Fin.ext h)
  have hln : l.val ≠ k.val := fun h => hlk (Fin.ext h)
  apply Fin.ext
  simp only [offset] at hoff
  by_cases hj : j.val < k.val <;> by_cases hl : l.val < k.val <;>
    simp [hj, hl] at hside hoff <;> omega

lemma sq_sub_ge_offset {N : ℕ} {j k : Fin (N + 1)} (hjk : j ≠ k) :
    ((offset j k : ℕ) : ℝ) + 1 ≤ ((j.val : ℝ) - (k.val : ℝ)) ^ 2 := by
  have hne : j.val ≠ k.val := fun h => hjk (Fin.ext h)
  have ho : (0 : ℝ) ≤ (offset j k : ℕ) := Nat.cast_nonneg _
  by_cases hj : j.val < k.val
  · have hn : offset j k + 1 + j.val = k.val := by simp only [offset, if_pos hj]; omega
    have hr : (offset j k : ℝ) + 1 + (j.val : ℝ) = (k.val : ℝ) := by exact_mod_cast hn
    nlinarith [sq_nonneg (offset j k : ℝ)]
  · have hn : offset j k + 1 + k.val = j.val := by simp only [offset, if_neg hj]; omega
    have hr : (offset j k : ℝ) + 1 + (k.val : ℝ) = (j.val : ℝ) := by exact_mod_cast hn
    nlinarith [sq_nonneg (offset j k : ℝ)]

/-- A finite geometric tail is bounded uniformly in its truncation length. -/
lemma geom_tail_le (q : ℝ) (hq0 : 0 ≤ q) (hq1 : q < 1) (N : ℕ) :
    (∑ r ∈ range N, q ^ (r + 1)) ≤ q / (1 - q) := by
  have hden : 0 < 1 - q := by linarith
  have hgeom := geom_sum_mul_neg q N
  have hpow : 0 ≤ q ^ N := pow_nonneg hq0 _
  have hs : (∑ r ∈ range N, q ^ (r + 1)) = q * ∑ r ∈ range N, q ^ r := by
    rw [mul_sum]
    exact sum_congr rfl fun r _ => by rw [pow_succ']
  rw [le_div_iff₀ hden, hs]
  calc (q * ∑ r ∈ range N, q ^ r) * (1 - q)
      = q * (1 - q ^ N) := by rw [mul_assoc, hgeom]
    _ ≤ q := by nlinarith

/-- Finite discrete Gaussian tail bound, uniform in the number of positions and target. -/
theorem gaussian_tail_le {N : ℕ} (k : Fin (N + 1)) {lam : ℝ} (hlam : 0 < lam) :
    (∑ j ∈ univ.erase k, Real.exp (-lam * ((j.val : ℝ) - (k.val : ℝ)) ^ 2))
      ≤ 2 / (Real.exp lam - 1) := by
  classical
  let q : ℝ := Real.exp (-lam)
  let code : Fin (N + 1) → Bool × ℕ := fun j => (decide (j.val < k.val), offset j k)
  let s : Finset (Fin (N + 1)) := univ.erase k
  let t : Finset (Bool × ℕ) := univ ×ˢ range N
  have hq0 : 0 ≤ q := (Real.exp_pos _).le
  have hq1 : q < 1 := by simpa [q] using Real.exp_lt_one_iff.mpr (show -lam < 0 by linarith)
  have hinj : Set.InjOn code s := by
    intro j hj l hl h
    exact offset_injective (ne_of_mem_erase hj) (ne_of_mem_erase hl) h
  have hsub : s.image code ⊆ t := by
    intro a ha
    obtain ⟨j, hj, rfl⟩ := mem_image.mp ha
    exact mem_product.mpr ⟨mem_univ _, mem_range.mpr (offset_lt (ne_of_mem_erase hj))⟩
  have hpoint : ∀ j ∈ s, Real.exp (-lam * ((j.val : ℝ) - (k.val : ℝ)) ^ 2)
      ≤ q ^ ((code j).2 + 1) := by
    intro j hj
    have hd := sq_sub_ge_offset (ne_of_mem_erase hj)
    have hcast : ((offset j k + 1 : ℕ) : ℝ) = (offset j k : ℝ) + 1 := by simp
    rw [show (code j).2 = offset j k from rfl, ← Real.exp_nat_mul]
    change Real.exp _ ≤ Real.exp (((offset j k + 1 : ℕ) : ℝ) * (-lam))
    apply Real.exp_le_exp.mpr
    rw [hcast]
    nlinarith
  calc
    (∑ j ∈ univ.erase k, Real.exp (-lam * ((j.val : ℝ) - (k.val : ℝ)) ^ 2))
        ≤ ∑ j ∈ s, q ^ ((code j).2 + 1) := sum_le_sum hpoint
    _ = ∑ a ∈ s.image code, q ^ (a.2 + 1) :=
      (sum_image (f := fun a : Bool × ℕ => q ^ (a.2 + 1)) hinj).symm
    _ ≤ ∑ a ∈ t, q ^ (a.2 + 1) :=
      sum_le_sum_of_subset_of_nonneg hsub (fun a _ _ => pow_nonneg hq0 _)
    _ = 2 * ∑ r ∈ range N, q ^ (r + 1) := by simp [t, sum_product]
    _ ≤ 2 * (q / (1 - q)) := mul_le_mul_of_nonneg_left (geom_tail_le q hq0 hq1 N) (by norm_num)
    _ = 2 / (Real.exp lam - 1) := by
      have he : Real.exp lam ≠ 0 := (Real.exp_pos _).ne'
      have hne : Real.exp lam - 1 ≠ 0 := by
        have : 1 < Real.exp lam := Real.one_lt_exp_iff.mpr hlam
        linarith
      dsimp only [q]
      rw [Real.exp_neg]
      field_simp

/-- Gaussian lookup written after subtracting the common logit `lam * k^2`.
This is an exact-real identity, not a statement that different floating-point
evaluation orders are equivalent. -/
def gaussianScore {N : ℕ} (k : Fin (N + 1)) (lam : ℝ) (nu : Fin (N + 1) → ℝ) : ℝ :=
  (∑ j, nu j * Real.exp (-lam * ((j.val : ℝ) - (k.val : ℝ)) ^ 2)) /
    (∑ j : Fin (N + 1), Real.exp (-lam * ((j.val : ℝ) - (k.val : ℝ)) ^ 2))

/-- A distribution with target mass at least `1/(1+R)` returns any signed label
table with signed margin at least `(1-R)/(1+R)`. -/
theorem signed_margin_of_tail {N : ℕ} (k : Fin (N + 1)) (w nu : Fin (N + 1) → ℝ)
    (hw : ∀ j, 0 ≤ w j) (hwk : w k = 1) (hnu : ∀ j, nu j = 1 ∨ nu j = -1)
    {R : ℝ} (hR : (∑ j ∈ univ.erase k, w j) ≤ R) :
    (1 - R) / (1 + R) ≤ nu k * ((∑ j, nu j * w j) / ∑ j, w j) := by
  classical
  let T := ∑ j ∈ univ.erase k, w j
  have hT : 0 ≤ T := sum_nonneg fun j _ => hw j
  have hR0 : 0 ≤ R := hT.trans hR
  have hden : (∑ j, w j) = 1 + T := by
    rw [← add_sum_erase _ _ (mem_univ k), hwk]
  have hrest : -T ≤ ∑ j ∈ univ.erase k, nu k * (nu j * w j) := by
    change -(∑ j ∈ univ.erase k, w j) ≤ _
    rw [← sum_neg_distrib]
    apply sum_le_sum
    intro j _
    rcases hnu k with hk | hk <;> rcases hnu j with hj | hj <;>
      simp only [hk, hj, one_mul, neg_one_mul, neg_neg] <;> linarith [hw j]
  have hnum : 1 - T ≤ nu k * (∑ j, nu j * w j) := by
    rw [← add_sum_erase _ _ (mem_univ k), mul_add, mul_sum, hwk]
    rcases hnu k with hk | hk <;> simp only [hk, one_mul, neg_one_mul, mul_one, neg_neg] at * <;>
      linarith
  rw [← mul_div_assoc, hden]
  have hD : 0 < 1 + T := by linarith
  have hDR : 0 < 1 + R := by linarith
  have hTR : T ≤ R := hR
  calc
    (1 - R) / (1 + R) ≤ (1 - T) / (1 + T) :=
      (div_le_div_iff₀ hDR hD).mpr (by nlinarith only [hTR])
    _ ≤ (nu k * ∑ j, nu j * w j) / (1 + T) :=
      div_le_div_of_nonneg_right hnum hD.le

/-- The source's quadratic lookup has a signed margin bounded independently of
the sequence length when the quadratic coefficient is fixed. -/
theorem gaussian_signed_margin {N : ℕ} (k : Fin (N + 1)) {lam : ℝ} (hlam : 0 < lam)
    (nu : Fin (N + 1) → ℝ) (hnu : ∀ j, nu j = 1 ∨ nu j = -1) :
    (Real.exp lam - 3) / (Real.exp lam + 1) ≤ nu k * gaussianScore k lam nu := by
  have he : 1 < Real.exp lam := Real.one_lt_exp_iff.mpr hlam
  have ht := signed_margin_of_tail k
    (fun j => Real.exp (-lam * ((j.val : ℝ) - (k.val : ℝ)) ^ 2)) nu
    (fun j => (Real.exp_pos _).le) (by simp) hnu (gaussian_tail_le k hlam)
  change (1 - 2 / (Real.exp lam - 1)) / (1 + 2 / (Real.exp lam - 1)) ≤ _ at ht
  have hid : (1 - 2 / (Real.exp lam - 1)) / (1 + 2 / (Real.exp lam - 1)) =
      (Real.exp lam - 3) / (Real.exp lam + 1) := by
    have hne : Real.exp lam - 1 ≠ 0 := by linarith
    have hn : 1 - 2 / (Real.exp lam - 1) = (Real.exp lam - 3) / (Real.exp lam - 1) := by
      calc
        1 - 2 / (Real.exp lam - 1) =
            (Real.exp lam - 1) / (Real.exp lam - 1) - 2 / (Real.exp lam - 1) := by rw [div_self hne]
        _ = (Real.exp lam - 1 - 2) / (Real.exp lam - 1) := (sub_div _ _ _).symm
        _ = _ := by congr 1; ring
    have hd : 1 + 2 / (Real.exp lam - 1) = (Real.exp lam + 1) / (Real.exp lam - 1) := by
      calc
        1 + 2 / (Real.exp lam - 1) =
            (Real.exp lam - 1) / (Real.exp lam - 1) + 2 / (Real.exp lam - 1) := by rw [div_self hne]
        _ = (Real.exp lam - 1 + 2) / (Real.exp lam - 1) := (add_div _ _ _).symm
        _ = _ := by congr 1; ring
    rw [hn, hd, div_div_div_cancel_right₀ hne]
  rw [hid] at ht
  simpa only [gaussianScore] using ht

/-- A concrete rational margin for the choice `lam = 2`.
The sharper exact bound is `(exp 2 - 3)/(exp 2 + 1)`, about 0.523. -/
theorem gaussian_margin_two {N : ℕ} (k : Fin (N + 1)) (nu : Fin (N + 1) → ℝ)
    (hnu : ∀ j, nu j = 1 ∨ nu j = -1) :
    (1 / 2 : ℝ) < nu k * gaussianScore k 2 nu := by
  have he : (7 : ℝ) < Real.exp 2 := by
    have h := Real.sum_le_exp_of_nonneg (show (0 : ℝ) ≤ 2 by norm_num) 6
    norm_num [sum_range_succ] at h
    linarith
  have hmargin := gaussian_signed_margin k (show (0 : ℝ) < 2 by norm_num) nu hnu
  have hden : 0 < Real.exp 2 + 1 := by positivity
  apply lt_of_lt_of_le _ hmargin
  exact (lt_div_iff₀ hden).mpr (by linarith)

/-- Every Boolean label table is classified correctly at `lam = 2`. -/
theorem gaussian_sign_two {N : ℕ} (k : Fin (N + 1)) (nu : Fin (N + 1) → ℝ)
    (hnu : ∀ j, nu j = 1 ∨ nu j = -1) :
    0 < gaussianScore k 2 nu ↔ nu k = 1 := by
  have hm := gaussian_margin_two k nu hnu
  rcases hnu k with hk | hk
  · rw [hk, one_mul] at hm
    simp only [hk, iff_true]
    linarith
  · rw [hk, neg_one_mul] at hm
    constructor
    · intro h; linarith
    · intro h; norm_num [hk] at h

/-- The literal, uncentered scalar score from `HeadDepth.lookup_score`. -/
def rawLookupScore {N : ℕ} (k : Fin (N + 1)) (lam : ℝ) (nu : Fin (N + 1) → ℝ) : ℝ :=
  (∑ j, nu j * Real.exp (lam * (2 * (j.val : ℝ) * (k.val : ℝ) - (j.val : ℝ) ^ 2))) /
    (∑ j : Fin (N + 1), Real.exp (lam * (2 * (j.val : ℝ) * (k.val : ℝ) - (j.val : ℝ) ^ 2)))

/-- Subtracting the common logit is exact over reals. No equivalence between
floating-point execution orders is asserted. -/
theorem rawLookupScore_eq_gaussianScore {N : ℕ} (k : Fin (N + 1)) (lam : ℝ)
    (nu : Fin (N + 1) → ℝ) : rawLookupScore k lam nu = gaussianScore k lam nu := by
  let c := Real.exp (lam * (k.val : ℝ) ^ 2)
  have hc : c ≠ 0 := (Real.exp_pos _).ne'
  have hexp : ∀ j : Fin (N + 1),
      Real.exp (lam * (2 * (j.val : ℝ) * (k.val : ℝ) - (j.val : ℝ) ^ 2)) =
        c * Real.exp (-lam * ((j.val : ℝ) - (k.val : ℝ)) ^ 2) := by
    intro j
    dsimp only [c]
    rw [← Real.exp_add]
    congr 1
    ring
  unfold rawLookupScore gaussianScore
  simp only [hexp]
  have hn : (∑ j, nu j * (c * Real.exp (-lam * ((j.val : ℝ) - (k.val : ℝ)) ^ 2))) =
      c * ∑ j, nu j * Real.exp (-lam * ((j.val : ℝ) - (k.val : ℝ)) ^ 2) := by
    rw [mul_sum]
    exact sum_congr rfl fun j _ => by ring
  rw [hn, ← mul_sum, mul_div_mul_left _ _ hc]

/-- The uniform margin applies to the original uncentered score formula. -/
theorem rawLookupScore_margin_two {N : ℕ} (k : Fin (N + 1)) (nu : Fin (N + 1) → ℝ)
    (hnu : ∀ j, nu j = 1 ∨ nu j = -1) :
    (1 / 2 : ℝ) < nu k * rawLookupScore k 2 nu := by
  rw [rawLookupScore_eq_gaussianScore]
  exact gaussian_margin_two k nu hnu

end HeadDepthRefinement

#print axioms HeadDepthRefinement.gaussian_tail_le
#print axioms HeadDepthRefinement.signed_margin_of_tail
#print axioms HeadDepthRefinement.gaussian_margin_two
#print axioms HeadDepthRefinement.rawLookupScore_margin_two
