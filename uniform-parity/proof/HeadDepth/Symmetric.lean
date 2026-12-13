/-
Copyright (c) 2026 Dhruv Gupta. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Dhruv Gupta
-/
import HeadDepth.ThresholdDegree
import Mathlib.LinearAlgebra.Lagrange

/-!
# Symmetric functions at depth `L`

For a symmetric `f` with Hamming-weight profile `F` and `C(F)` value changes:

* **depth one** (Theorem 5 of arXiv 2610.25341): `H*_1(f) = deg±(f) = C(F)`. The upper bound is
  a partial-fraction decomposition `P(z)/B(z) = c + ∑_{h<C(F)} d_h/(z + h + 1)` of a sign-pattern
  polynomial `P` of degree `C(F)` (`lfrac_le_changes`, via Lagrange interpolation); the lower bound is
  `HeadDepth.ThresholdDegree`.
* **depth two and beyond**: a single head per layer suffices for each symmetric function
  (`realizable_symm_two`). The bottom head averages the bits uniformly, so the query reads the weight
  `k = |x|`; the top head's logits `λ(2jk − j²) = λ(k² − (j−k)²)` peak at position `j = k`
  (a tangent-line lookup over the `n + 1` positions, the query included), and the positional readout
  `ν_j = ±1` returns `F(k)`. The softmax leakage `n·e^{−λ}` stays below `1` for `λ = n + 1`
  (`sign_sum_softmax`).

Assembled (`headPerLayer_symm`, `headTotal_symm`, `degSign_symm`), for each nonzero sharpness and
each mask:

* `H*_L(f) = C(F)` at `L = 1`, `min(C(F), 1)` at `L ≥ 2`;
* `H^tot_L(f) = C(F)` at `L = 1`, `min(C(F), 2)` at `L ≥ 2`;
* at `L = 0`, both are `0` for constant `f` and `⊤` otherwise; `deg±(f) = C(F)`.

The formulas do not depend on `n` beyond `C(F) ≤ n`.
-/

open Polynomial Matrix

noncomputable section

namespace HeadDepth

variable {n : ℕ}

/-! ## Constant versus non-constant symmetric functions -/

lemma IsSymm.const_of_changes_eq_zero {f : Cube n → Bool} {F : ℕ → Bool} (hf : IsSymm f F)
    (h0 : changes n F = 0) : ∀ x, f x = F 0 := by
  have hstep : ∀ k < n, F k = F (k + 1) := by
    intro k hk
    by_contra hne
    have : k ∈ (Finset.range n).filter fun k => F k ≠ F (k + 1) :=
      Finset.mem_filter.mpr ⟨Finset.mem_range.mpr hk, hne⟩
    rw [changes, Finset.card_eq_zero] at h0
    rw [h0] at this
    exact Finset.notMem_empty _ this
  have hall : ∀ k ≤ n, F k = F 0 := by
    intro k
    induction k with
    | zero => intro; rfl
    | succ k ih => intro hk; rw [← hstep k (by omega), ih (by omega)]
  intro x
  rw [hf x, hall _ (weight_le x)]

lemma IsSymm.exists_ne_of_changes_ne_zero {f : Cube n → Bool} {F : ℕ → Bool} (hf : IsSymm f F)
    (h0 : changes n F ≠ 0) : ∃ x y, f x ≠ f y := by
  obtain ⟨k, hk⟩ := Finset.card_pos.mp (Nat.pos_of_ne_zero h0)
  obtain ⟨hkn, hFk⟩ := Finset.mem_filter.mp hk
  have hkn' := Finset.mem_range.mp hkn
  obtain ⟨x, hx⟩ := exists_weight_eq (n := n) hkn'.le
  obtain ⟨y, hy⟩ := exists_weight_eq (n := n) (show k + 1 ≤ n by omega)
  exact ⟨x, y, by rw [hf x, hf y, hx, hy]; exact hFk⟩

/-- With `C(F) ≠ 0`, no model without heads represents `f`. -/
lemma IsSymm.not_realizable_of_profile {f : Cube n → Bool} {F : ℕ → Bool} (hf : IsSymm f F)
    (h0 : changes n F ≠ 0) {β : ℝ} {M : Mask n} {hs : List ℕ} (hz : ∀ k ∈ hs, k = 0) :
    ¬ Realizable n β M hs f := by
  intro hr
  obtain ⟨x, y, hxy⟩ := hf.exists_ne_of_changes_ne_zero h0
  exact hxy (hr.const_of_profile hz x y)

lemma IsSymm.realizable_of_changes_eq_zero {f : Cube n → Bool} {F : ℕ → Bool} (hf : IsSymm f F)
    (h0 : changes n F = 0) (β : ℝ) (M : Mask n) (hs : List ℕ) : Realizable n β M hs f := by
  have : f = fun _ => F 0 := funext (hf.const_of_changes_eq_zero h0)
  rw [this]
  exact realizable_const β M hs (F 0)

/-! ## The sign-pattern polynomial -/

/-- The change points of `F` on `{0,…,n}`. -/
def changeSet (n : ℕ) (F : ℕ → Bool) : Finset ℕ := (Finset.range n).filter fun k => F k ≠ F (k + 1)

lemma card_changeSet (n : ℕ) (F : ℕ → Bool) : (changeSet n F).card = changes n F := rfl

/-- The half-integer roots `k + 1/2`. -/
def halfRoot (k : ℕ) : ℝ := k + 1 / 2

lemma eval_nodal_halfRoot_ne_zero (T : Finset ℕ) (j : ℕ) :
    (Lagrange.nodal T halfRoot).eval (j : ℝ) ≠ 0 := by
  rw [Lagrange.eval_nodal, Finset.prod_ne_zero_iff]
  intro k _ h
  have h2 : (2 : ℝ) * j = 2 * k + 1 := by simp only [halfRoot] at h; linarith
  have h3 : 2 * j = 2 * k + 1 := by exact_mod_cast h2
  omega

/-- Crossing from `j` to `j + 1` flips the sign of the nodal polynomial iff `j` is a node. -/
lemma eval_nodal_halfRoot_step (T : Finset ℕ) (j : ℕ) :
    (Lagrange.nodal T halfRoot).eval ((j + 1 : ℕ) : ℝ) * (Lagrange.nodal T halfRoot).eval (j : ℝ) < 0
      ↔ j ∈ T := by
  classical
  rw [Lagrange.eval_nodal, Lagrange.eval_nodal, ← Finset.prod_mul_distrib]
  have hfac : ∀ k ∈ T, k ≠ j → 0 < (((j + 1 : ℕ) : ℝ) - halfRoot k) * ((j : ℝ) - halfRoot k) := by
    intro k _ hkj
    simp only [halfRoot]
    push_cast
    rcases Nat.lt_or_gt_of_ne hkj with h | h
    · have : (k : ℝ) + 1 ≤ j := by exact_mod_cast h
      exact mul_pos (by linarith) (by linarith)
    · have : (j : ℝ) + 1 ≤ k := by exact_mod_cast h
      exact mul_pos_of_neg_of_neg (by linarith) (by linarith)
  constructor
  · intro hneg
    by_contra hj
    have : 0 < ∏ k ∈ T, (((j + 1 : ℕ) : ℝ) - halfRoot k) * ((j : ℝ) - halfRoot k) :=
      Finset.prod_pos fun k hk => hfac k hk fun h => hj (h ▸ hk)
    linarith
  · intro hj
    rw [← Finset.mul_prod_erase T _ hj]
    have hjj : (((j + 1 : ℕ) : ℝ) - halfRoot j) * ((j : ℝ) - halfRoot j) < 0 := by
      simp only [halfRoot]; push_cast; nlinarith
    have hrest : 0 < ∏ k ∈ T.erase j, (((j + 1 : ℕ) : ℝ) - halfRoot k) * ((j : ℝ) - halfRoot k) :=
      Finset.prod_pos fun k hk => hfac k (Finset.mem_of_mem_erase hk) (Finset.ne_of_mem_erase hk)
    exact mul_neg_of_neg_of_pos hjj hrest

lemma pos_iff_of_mul_neg {u v : ℝ} (h : u * v < 0) : 0 < u ↔ ¬ 0 < v := by
  constructor
  · intro hu hv; linarith [mul_pos hu hv]
  · intro hv
    by_contra hu
    have hu' : u ≤ 0 := not_lt.mp hu
    have hv' : v ≤ 0 := not_lt.mp hv
    linarith [mul_nonneg_of_nonpos_of_nonpos hu' hv']

lemma pos_iff_of_mul_pos {u v : ℝ} (h : 0 < u * v) : 0 < u ↔ 0 < v := by
  constructor
  · intro hu; exact pos_of_mul_pos_right h hu.le
  · intro hv; exact pos_of_mul_pos_left h hv.le

/-- The sign of the polynomial `σ · ∏_{k ∈ T}(z − k − 1/2)` at the integers `0,…,n` follows `F`. -/
def signSign (n : ℕ) (F : ℕ → Bool) : ℝ :=
  (if F 0 then 1 else -1) * (-1) ^ (changeSet n F).card

lemma signSign_ne_zero (n : ℕ) (F : ℕ → Bool) : signSign n F ≠ 0 := by
  unfold signSign; split_ifs <;> simp

theorem sign_pattern (F : ℕ → Bool) :
    ∀ j ≤ n, (0 < signSign n F * (Lagrange.nodal (changeSet n F) halfRoot).eval (j : ℝ) ↔
      F j = true) := by
  intro j
  induction j with
  | zero =>
      intro _
      have hprod : (-1 : ℝ) ^ (changeSet n F).card *
          (Lagrange.nodal (changeSet n F) halfRoot).eval ((0 : ℕ) : ℝ)
            = ∏ k ∈ changeSet n F, halfRoot k := by
        rw [Lagrange.eval_nodal, ← Finset.prod_const, ← Finset.prod_mul_distrib]
        refine Finset.prod_congr rfl fun k _ => ?_
        push_cast; ring
      have hpos : 0 < ∏ k ∈ changeSet n F, halfRoot k :=
        Finset.prod_pos fun k _ => by simp only [halfRoot]; positivity
      have : signSign n F * (Lagrange.nodal (changeSet n F) halfRoot).eval ((0 : ℕ) : ℝ)
          = (if F 0 then 1 else -1) * ∏ k ∈ changeSet n F, halfRoot k := by
        rw [signSign, mul_assoc, hprod]
      rw [this]
      cases h : F 0 <;> simp [hpos, not_lt.mpr hpos.le]
  | succ j ih =>
      intro hj
      have ih' := ih (by omega)
      have hne0 := eval_nodal_halfRoot_ne_zero (changeSet n F) j
      have hne1 := eval_nodal_halfRoot_ne_zero (changeSet n F) (j + 1)
      have hσ := signSign_ne_zero n F
      have hmem : j ∈ changeSet n F ↔ F j ≠ F (j + 1) := by
        simp [changeSet, show j < n by omega]
      have hstep := eval_nodal_halfRoot_step (changeSet n F) j
      set a := (Lagrange.nodal (changeSet n F) halfRoot).eval (j : ℝ)
      set b := (Lagrange.nodal (changeSet n F) halfRoot).eval ((j + 1 : ℕ) : ℝ)
      set σ := signSign n F
      have hσ2 : 0 < σ * σ := mul_self_pos.mpr hσ
      have hid : (σ * b) * (σ * a) = (σ * σ) * (b * a) := by ring
      by_cases hc : j ∈ changeSet n F
      · have hba : b * a < 0 := hstep.mpr hc
        have hFj := hmem.mp hc
        have key : 0 < σ * b ↔ ¬ 0 < σ * a :=
          pos_iff_of_mul_neg (by rw [hid]; exact mul_neg_of_pos_of_neg hσ2 hba)
        rw [key, ih']
        cases hF : F j <;> cases hF' : F (j + 1) <;> simp_all
      · have hba : 0 < b * a :=
          lt_of_le_of_ne (not_lt.mp (mt hstep.mp hc)) (mul_ne_zero hne1 hne0).symm
        have hFj : F j = F (j + 1) := by by_contra h; exact hc (hmem.mpr h)
        have key : 0 < σ * b ↔ 0 < σ * a :=
          pos_iff_of_mul_pos (by rw [hid]; exact mul_pos hσ2 hba)
        rw [key, ih', hFj]

/-! ## Depth one: `L_frac(f) ≤ C(F)` by partial fractions -/

/-- **Partial fractions.** With `m = C(F)` poles at `−1, …, −m`, the sign-pattern polynomial
divided by `∏_h (z + h + 1)` is `c + ∑_h d_h/(z + h + 1)` for `z ≥ 0`. -/
theorem exists_partialFraction (F : ℕ → Bool) :
    ∃ (c : ℝ) (dh : Fin (changes n F) → ℝ), ∀ z : ℝ, 0 ≤ z →
      c + ∑ h, dh h / (z + ((h : ℕ) + 1)) =
        signSign n F * (Lagrange.nodal (changeSet n F) halfRoot).eval z /
          (Lagrange.nodal (Finset.univ : Finset (Fin (changes n F)))
            (fun h => -(((h : ℕ) : ℝ) + 1))).eval z := by
  classical
  set m := changes n F
  set s : Finset (Fin m) := Finset.univ
  set v : Fin m → ℝ := fun h => -(((h : ℕ) : ℝ) + 1)
  set σ := signSign n F
  set p := Lagrange.nodal (changeSet n F) halfRoot
  set q := Lagrange.nodal s v
  have hinj : Set.InjOn v s := fun a _ b _ hab => by
    have : ((a : ℕ) : ℝ) = (b : ℕ) := by simp only [v] at hab; linarith
    exact Fin.ext (by exact_mod_cast this)
  have hdegp : p.degree = m := by rw [Lagrange.degree_nodal, card_changeSet]
  have hdegq : q.degree = m := by rw [Lagrange.degree_nodal]; simp [s]
  set R := Polynomial.C σ * (p - q)
  have hRdeg : R.degree < (s.card : ℕ) := by
    have hcard : (s.card : WithBot ℕ) = m := by simp [s]
    rw [hcard]
    refine (degree_C_mul (signSign_ne_zero n F)).le.trans_lt ?_
    rcases eq_or_ne (p - q) 0 with h0 | h0
    · rw [h0, degree_zero]; exact WithBot.bot_lt_coe m
    · rw [← hdegp]
      exact degree_sub_lt (hdegp.trans hdegq.symm) (Lagrange.nodal_ne_zero)
        ((Lagrange.nodal_monic).leadingCoeff.trans (Lagrange.nodal_monic).leadingCoeff.symm)
  have hR := Lagrange.eq_interpolate hinj hRdeg
  refine ⟨σ, fun h => Lagrange.nodalWeight s v h * R.eval (v h), fun z hz => ?_⟩
  have hzv : ∀ i ∈ s, z ≠ v i := fun i _ h => by
    simp only [v] at h; have : (0 : ℝ) ≤ (i : ℕ) := Nat.cast_nonneg _; linarith
  have hq0 : 0 < q.eval z := by
    rw [Lagrange.eval_nodal]
    exact Finset.prod_pos fun i _ => by
      simp only [v]; have : (0 : ℝ) ≤ (i : ℕ) := Nat.cast_nonneg _; linarith
  have hRz : R.eval z = q.eval z * ∑ i ∈ s, Lagrange.nodalWeight s v i * (z - v i)⁻¹ *
      R.eval (v i) := by
    conv_lhs => rw [hR]
    exact Lagrange.eval_interpolate_not_at_node _ hzv
  have hpz : σ * p.eval z = σ * q.eval z + R.eval z := by
    simp only [R, eval_mul, eval_C, eval_sub]; ring
  rw [eq_div_iff hq0.ne', hpz, hRz, add_mul, Finset.sum_mul]
  rw [mul_comm (q.eval z) (∑ _ ∈ _, _), Finset.sum_mul]
  congr 1
  refine Finset.sum_congr rfl fun h _ => ?_
  have : z - v h = z + ((h : ℕ) + 1) := by simp only [v]; ring
  rw [this]
  simp only [div_eq_mul_inv]
  ring

/-- **`C(F)` admissible atoms represent a symmetric `f`**: `c + ∑_{h<C(F)} d_h/(|x| + h + 1)`. -/
theorem exists_lf_changes {f : Cube n → Bool} {F : ℕ → Bool} (hf : IsSymm f F) :
    ∃ (c : ℝ) (A : Fin (changes n F) → Fin n → ℝ) (b : Fin (changes n F) → ℝ)
      (C : Fin (changes n F) → Fin n → ℝ) (d : Fin (changes n F) → ℝ),
      (∀ h, Admissible (A h) (b h) (C h) (d h)) ∧
      Represents (fun x => c + ∑ h, lfAtom (A h) (b h) (C h) (d h) x) f := by
  obtain ⟨c, dh, hpf⟩ := exists_partialFraction (n := n) F
  have hadm : ∀ h : Fin (changes n F), Admissible (fun _ : Fin n => (0 : ℝ)) (dh h) (fun _ => 1)
      (((h : ℕ) : ℝ) + 1) := by
    intro h
    refine ⟨fun x => ?_, Or.inl fun _ => one_pos,
      fun hC => Or.inl fun i => absurd (hC i) one_ne_zero⟩
    have h1 : (0 : ℝ) ≤ ∑ i, 1 * bitR (x i) :=
      Finset.sum_nonneg fun i _ => by rw [one_mul]; exact bitR_nonneg _
    have h2 : (0 : ℝ) ≤ ((h : ℕ) : ℝ) := Nat.cast_nonneg _
    linarith
  refine ⟨c, fun _ _ => 0, dh, fun _ _ => 1, fun h => ((h : ℕ) : ℝ) + 1, hadm, fun x => ?_⟩
  show f x = true ↔ 0 < c + ∑ h, lfAtom (fun _ => 0) (dh h) (fun _ => 1) (((h : ℕ) : ℝ) + 1) x
  have hw := sum_bitR_eq_weight x
  have hatom : ∀ h : Fin (changes n F), lfAtom (fun _ => 0) (dh h) (fun _ => 1)
      (((h : ℕ) : ℝ) + 1) x = dh h / ((weight x : ℝ) + ((h : ℕ) + 1)) := by
    intro h
    simp only [lfAtom, zero_mul, Finset.sum_const_zero, zero_add, one_mul, hw]
  simp only [hatom]
  rw [hpf (weight x) (Nat.cast_nonneg _)]
  have hq0 : 0 < (Lagrange.nodal (Finset.univ : Finset (Fin (changes n F)))
      (fun h => -(((h : ℕ) : ℝ) + 1))).eval (weight x : ℝ) := by
    rw [Lagrange.eval_nodal]
    exact Finset.prod_pos fun i _ => by
      have : (0 : ℝ) ≤ (i : ℕ) := Nat.cast_nonneg _
      have : (0 : ℝ) ≤ (weight x : ℝ) := Nat.cast_nonneg _
      linarith
  rw [div_pos_iff_of_pos_right hq0, hf x]
  exact (sign_pattern F (weight x) (weight_le x)).symm

/-- **`L_frac(f) ≤ C(F)`** for symmetric `f`. -/
theorem lfrac_le_changes {f : Cube n → Bool} {F : ℕ → Bool} (hf : IsSymm f F) :
    Lfrac f ≤ changes n F :=
  iInf₂_le (changes n F) (exists_lf_changes hf)

/-- A one-layer model with `C(F)` heads represents a symmetric `f`. -/
theorem realizable_one_changes {f : Cube n → Bool} {F : ℕ → Bool} (hf : IsSymm f F) {β : ℝ}
    (hβ : β ≠ 0) (M : Mask n) : Realizable n β M [changes n F] f := by
  obtain ⟨c, A, b, C, d, hadm, hr⟩ := exists_lf_changes hf
  exact ⟨_, (scoreRealizable_one_iff hβ M _ _).mpr ⟨c, A, b, C, d, hadm, fun x => rfl⟩, hr⟩

/-! ## Depth two: the lookup head -/

/-- Sign of a softmax-weighted `±1` readout when one logit dominates by a margin `γ` with
`N·e^{−γ} < 1`. -/
theorem sign_sum_softmax {N : ℕ} (z ν : Fin (N + 1) → ℝ) (k : Fin (N + 1)) (γ : ℝ)
    (hν : ∀ j, ν j = 1 ∨ ν j = -1) (hgap : ∀ j, j ≠ k → z j + γ ≤ z k)
    (hγ : (N : ℝ) * Real.exp (-γ) < 1) :
    0 < ∑ j, ν j * TLT.softmax z j ↔ ν k = 1 := by
  classical
  have hZ : 0 < ∑ j, Real.exp (z j) := Finset.sum_pos (fun j _ => Real.exp_pos _)
    Finset.univ_nonempty
  have hsplit : ∑ j, ν j * TLT.softmax z j = (∑ j, ν j * Real.exp (z j)) / ∑ j, Real.exp (z j) := by
    rw [Finset.sum_div]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [TLT.softmax]; ring
  rw [hsplit, div_pos_iff_of_pos_right hZ]
  have hrest : ∑ j ∈ Finset.univ.erase k, Real.exp (z j) < Real.exp (z k) := by
    calc ∑ j ∈ Finset.univ.erase k, Real.exp (z j)
        ≤ ∑ _j ∈ Finset.univ.erase k, Real.exp (z k) * Real.exp (-γ) :=
          Finset.sum_le_sum fun j hj => by
            rw [← Real.exp_add]
            exact Real.exp_le_exp.mpr (by linarith [hgap j (Finset.ne_of_mem_erase hj)])
      _ = N * (Real.exp (z k) * Real.exp (-γ)) := by
          rw [Finset.sum_const, Finset.card_erase_of_mem (Finset.mem_univ k)]
          simp
      _ < Real.exp (z k) := by
          have := Real.exp_pos (z k)
          nlinarith
  have hbound : |∑ j ∈ Finset.univ.erase k, ν j * Real.exp (z j)|
      ≤ ∑ j ∈ Finset.univ.erase k, Real.exp (z j) := by
    refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun j _ => ?_)
    rcases hν j with h | h <;> simp [h, abs_of_pos (Real.exp_pos (z j))]
  rw [← Finset.add_sum_erase _ _ (Finset.mem_univ k)]
  have habs := abs_le.mp hbound
  rcases hν k with h | h
  · simp only [h, one_mul, iff_true]; linarith
  · simp only [h, neg_one_mul]
    constructor
    · intro hpos; exfalso; linarith
    · intro h1; norm_num at h1

/-- Feature selector on the depth-one feature space: `u j` on the kept base feature "position `j`",
`0` elsewhere. -/
def keepPos (u : Fin (n + 1) → ℝ) : Feat n [1] → ℝ := fun p =>
  match (p : Option (Fin 1) × Feat n []) with
  | (none, f) => baseElim u 0 f
  | (some _, _) => 0

@[simp] lemma keepPos_featKeep_featPos (u : Fin (n + 1) → ℝ) (j : Fin (n + 1)) :
    keepPos u (featKeep (featPos j)) = u j := rfl

@[simp] lemma keepPos_featKeep_featBit (u : Fin (n + 1) → ℝ) :
    keepPos u (featKeep (featBit : Feat n [])) = 0 := rfl

@[simp] lemma keepPos_featAtom (u : Fin (n + 1) → ℝ) (h : Fin 1) (f : Feat n []) :
    keepPos u (featAtom h f) = 0 := rfl

lemma sum_keepPos_mul (u : Fin (n + 1) → ℝ) (g : Feat n [1] → ℝ) :
    ∑ f, keepPos u f * g f = ∑ j, u j * g (featKeep (featPos j)) := by
  rw [sum_feat_cons, sum_feat_nil]
  simp

/-- The bottom layer of the lookup program: one atom with the zero form (uniform attention). -/
def bottomProg : Prog n [1] := (fun _ => 0, ())

/-- The top form of the lookup program: the logit of key `j` is `λ(2·j·|x| − j²)`. -/
def topForm (lam : ℝ) : Matrix (Feat n [1]) (Feat n [1]) ℝ := fun f g =>
  keepPos (fun j => 2 * lam * (n + 1) * ((j : ℕ) : ℝ)) f *
      (if g = featAtom 0 featBit then 1 else 0) +
    keepPos (fun j => -lam * ((j : ℕ) : ℝ) ^ 2) f *
      (if g = featKeep (featPos (Fin.last n)) then 1 else 0)

/-- The lookup program. -/
def lookupProg (lam : ℝ) : Prog n [1, 1] := (fun _ => topForm lam, bottomProg)

@[simp] lemma lookupProg_fst (lam : ℝ) (h : Fin 1) : (lookupProg (n := n) lam).1 h = topForm lam :=
  rfl

@[simp] lemma lookupProg_snd (lam : ℝ) : (lookupProg (n := n) lam).2 = bottomProg := rfl

/-- The readout `ν_j` on the top atom's average of the position indicators. -/
def lookupRead (ν : Fin (n + 1) → ℝ) : Feat n [1, 1] → ℝ := fun p =>
  match (p : Option (Fin 1) × Feat n [1]) with
  | (none, _) => 0
  | (some _, f) => keepPos ν f

lemma softmax_zero_eq {N : ℕ} (j : Fin (N + 1)) :
    TLT.softmax (fun _ : Fin (N + 1) => (0 : ℝ)) j = 1 / (N + 1) := by
  simp [TLT.softmax]

lemma lookup_bottom_query (M : Mask n) (x : Cube n) :
    psi M [1] (bottomProg (n := n)) x (Fin.last n) (featAtom 0 featBit)
      = (weight x : ℝ) / (n + 1) := by
  rw [psi_featAtom]
  have hw : atomW M (bottomProg (n := n)) 0 x (Fin.last n) = fun _ => 1 / ((n : ℝ) + 1) := by
    funext j
    rw [atomW, attnW_query]
    have : (fun j => bil ((bottomProg (n := n)).1 0) (psi M [] (bottomProg (n := n)).2 x j)
        (psi M [] (bottomProg (n := n)).2 x (Fin.last n))) = fun _ => (0 : ℝ) := by
      funext j; simp [bil, bottomProg]
    rw [this, softmax_zero_eq]
  rw [hw]
  simp only [psi_featBit]
  rw [← Finset.mul_sum, sum_tokBit_eq_weight]
  ring

lemma topForm_mulVec_query (M : Mask n) (lam : ℝ) (x : Cube n) :
    topForm lam *ᵥ psi M [1] (bottomProg (n := n)) x (Fin.last n)
      = fun f => keepPos (fun j => 2 * lam * (n + 1) * ((j : ℕ) : ℝ)) f * ((weight x : ℝ) / (n + 1))
          + keepPos (fun j => -lam * ((j : ℕ) : ℝ) ^ 2) f := by
  funext f
  rw [mulVec, dotProduct]
  simp only [topForm, add_mul, mul_assoc]
  rw [Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum]
  simp only [ite_mul, one_mul, zero_mul]
  rw [Finset.sum_ite_eq', Finset.sum_ite_eq']
  simp only [Finset.mem_univ, if_true]
  rw [lookup_bottom_query, psi_featKeep, psi_featPos, if_pos rfl, mul_one]

lemma lookup_logit (M : Mask n) (lam : ℝ) (x : Cube n) (j : Fin (n + 1)) :
    bil (topForm lam) (psi M [1] (bottomProg (n := n)) x j)
        (psi M [1] (bottomProg (n := n)) x (Fin.last n))
      = lam * (2 * ((j : ℕ) : ℝ) * weight x - ((j : ℕ) : ℝ) ^ 2) := by
  rw [bil, topForm_mulVec_query, dotProduct]
  have hsplit : ∀ f : Feat n [1], psi M [1] (bottomProg (n := n)) x j f *
      (keepPos (fun j => 2 * lam * (n + 1) * ((j : ℕ) : ℝ)) f * ((weight x : ℝ) / (n + 1))
        + keepPos (fun j => -lam * ((j : ℕ) : ℝ) ^ 2) f)
      = ((weight x : ℝ) / (n + 1)) * (keepPos (fun j => 2 * lam * (n + 1) * ((j : ℕ) : ℝ)) f *
          psi M [1] (bottomProg (n := n)) x j f)
        + keepPos (fun j => -lam * ((j : ℕ) : ℝ) ^ 2) f * psi M [1] (bottomProg (n := n)) x j f := by
    intro f; ring
  simp only [hsplit]
  rw [Finset.sum_add_distrib, ← Finset.mul_sum, sum_keepPos_mul, sum_keepPos_mul]
  simp only [psi_featKeep, psi_featPos, mul_ite, mul_one, mul_zero]
  rw [Finset.sum_ite_eq', Finset.sum_ite_eq']
  simp only [Finset.mem_univ, if_true]
  field_simp
  ring

lemma lookup_score (M : Mask n) (lam : ℝ) (ν : Fin (n + 1) → ℝ) (x : Cube n) :
    progScore M [1, 1] (lookupProg (n := n) lam) (lookupRead ν) 0 x
      = ∑ j, ν j * TLT.softmax (fun j => lam * (2 * ((j : ℕ) : ℝ) * weight x - ((j : ℕ) : ℝ) ^ 2)) j := by
  have hw : atomW M (lookupProg (n := n) lam) 0 x (Fin.last n)
      = TLT.softmax (fun j => lam * (2 * ((j : ℕ) : ℝ) * weight x - ((j : ℕ) : ℝ) ^ 2)) := by
    rw [atomW, attnW_query, lookupProg_fst, lookupProg_snd]
    congr 1
    funext j
    exact lookup_logit M lam x j
  unfold progScore
  rw [dotProduct, sum_feat_cons]
  have h1 : ∀ f : Feat n [1], lookupRead ν (featKeep f) = 0 := fun _ => rfl
  have h2 : ∀ f : Feat n [1], lookupRead ν (featAtom 0 f) = keepPos ν f := fun _ => rfl
  simp only [h1, zero_mul, Finset.sum_const_zero, zero_add, add_zero, Fin.sum_univ_one, h2]
  rw [sum_keepPos_mul]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [psi_featAtom, hw, lookupProg_snd]
  simp only [psi_featKeep, psi_featPos, mul_ite, mul_one, mul_zero]
  rw [Finset.sum_ite_eq]
  simp

/-- **Depth two, one head per layer, represents each symmetric function.** -/
theorem realizable_symm_two {f : Cube n → Bool} {F : ℕ → Bool} (hf : IsSymm f F) {β : ℝ}
    (hβ : β ≠ 0) (M : Mask n) : Realizable n β M [1, 1] f := by
  let ν : Fin (n + 1) → ℝ := fun j => if F j then 1 else -1
  refine ⟨_, (scoreRealizable_iff_prog hβ M [1, 1] _).mpr
    ⟨lookupProg (n + 1), lookupRead ν, 0, fun x => rfl⟩, fun x => ?_⟩
  show f x = true ↔ 0 < progScore M [1, 1] (lookupProg (n := n) (n + 1)) (lookupRead ν) 0 x
  rw [lookup_score]
  have hk : weight x < n + 1 := Nat.lt_succ_of_le (weight_le x)
  have hsign := sign_sum_softmax (fun j : Fin (n + 1) => ((n : ℝ) + 1) *
      (2 * ((j : ℕ) : ℝ) * weight x - ((j : ℕ) : ℝ) ^ 2)) ν ⟨weight x, hk⟩ ((n : ℝ) + 1)
    (fun j => by simp only [ν]; split_ifs <;> simp)
    (fun j hj => by
      have hjk : (j : ℕ) ≠ weight x := fun h => hj (Fin.ext h)
      have hsq : (1 : ℝ) ≤ (((j : ℕ) : ℝ) - weight x) ^ 2 := by
        rcases Nat.lt_or_gt_of_ne hjk with h | h
        · have : ((j : ℕ) : ℝ) + 1 ≤ weight x := by exact_mod_cast h
          nlinarith
        · have : (weight x : ℝ) + 1 ≤ (j : ℕ) := by exact_mod_cast h
          nlinarith
      show ((n : ℝ) + 1) * (2 * ((j : ℕ) : ℝ) * weight x - ((j : ℕ) : ℝ) ^ 2) + ((n : ℝ) + 1)
        ≤ ((n : ℝ) + 1) * (2 * (weight x : ℝ) * weight x - (weight x : ℝ) ^ 2)
      nlinarith [mul_nonneg (show (0 : ℝ) ≤ (n : ℝ) + 1 by positivity) (sub_nonneg.mpr hsq)])
    (by
      have h1 : (n : ℝ) + 1 + 1 < Real.exp ((n : ℝ) + 1) := Real.add_one_lt_exp (by positivity)
      have h2 : Real.exp (-((n : ℝ) + 1)) * Real.exp ((n : ℝ) + 1) = 1 := by
        rw [← Real.exp_add]; simp
      have h3 := Real.exp_pos (-((n : ℝ) + 1))
      nlinarith [mul_lt_mul_of_pos_left h1 h3])
  rw [hsign, hf x]
  have hν : ν ⟨weight x, hk⟩ = if F (weight x) then 1 else -1 := rfl
  rw [hν]
  by_cases h : F (weight x) = true
  · simp [h]
  · rw [if_neg h]
    norm_num [h]

/-! ## Assembly: the exact formulas -/

lemma realizable_replicate_one {f : Cube n → Bool} {β : ℝ} {M : Mask n}
    (h : Realizable n β M [1, 1] f) : ∀ L, 2 ≤ L → Realizable n β M (List.replicate L 1) f := by
  intro L hL
  induction L with
  | zero => omega
  | succ L ih =>
      rcases Nat.lt_or_ge L 2 with hL2 | hL2
      · have : L = 1 := by omega
        subst this; exact h
      · exact (ih hL2).succ_depth

lemma headPerLayer_eq_zero_of_changes {f : Cube n → Bool} {F : ℕ → Bool} (hf : IsSymm f F)
    (h0 : changes n F = 0) (β : ℝ) (M : Mask n) (L : ℕ) : headPerLayer β M L f = 0 :=
  le_antisymm (headPerLayer_le (H := 0) (hf.realizable_of_changes_eq_zero h0 β M _)) zero_le

/-- **H3, per layer.** For symmetric `f` with profile `F`, each nonzero sharpness and each mask:
`H*_L(f) = C(F)` at `L = 1` and `min(C(F), 1)` at `L ≥ 2` (and `0`/`⊤` at `L = 0`). -/
theorem headPerLayer_symm {f : Cube n → Bool} {F : ℕ → Bool} (hf : IsSymm f F) {β : ℝ}
    (hβ : β ≠ 0) (M : Mask n) (L : ℕ) :
    headPerLayer β M L f =
      if L = 0 then (if changes n F = 0 then 0 else ⊤)
      else if L = 1 then (changes n F : ℕ∞) else min (changes n F : ℕ∞) 1 := by
  by_cases hL0 : L = 0
  · -- depth zero
    subst hL0
    rw [if_pos rfl]
    split_ifs with h0
    · exact headPerLayer_eq_zero_of_changes hf h0 β M 0
    · refine le_antisymm le_top (le_headPerLayer fun H hH => absurd hH ?_)
      exact hf.not_realizable_of_profile h0 (by simp)
  rw [if_neg hL0]
  by_cases hL1 : L = 1
  · -- depth one
    subst hL1
    rw [if_pos rfl, headPerLayer_one_eq_Lfrac hβ]
    exact le_antisymm (lfrac_le_changes hf) ((changes_le_degSign hf).trans (degSign_le_Lfrac f))
  · -- depth `L ≥ 2`
    rw [if_neg hL1]
    have hL : 2 ≤ L := by omega
    by_cases h0 : changes n F = 0
    · rw [h0, Nat.cast_zero, min_eq_left zero_le]
      exact headPerLayer_eq_zero_of_changes hf h0 β M _
    · have h1 : (1 : ℕ∞) ≤ changes n F := by exact_mod_cast Nat.one_le_iff_ne_zero.mpr h0
      rw [min_eq_right h1]
      refine le_antisymm (headPerLayer_le (realizable_replicate_one
        (realizable_symm_two hf hβ M) L hL)) (le_headPerLayer fun H hH => ?_)
      rcases Nat.eq_zero_or_pos H with hH0 | hH0
      · subst hH0
        exact absurd hH (hf.not_realizable_of_profile h0 (by simp))
      · exact_mod_cast hH0

lemma filter_ne_zero_of_sum_le_one :
    ∀ hs : List ℕ, hs.sum ≤ 1 → hs.filter (fun k => k ≠ 0) = [] ∨ hs.filter (fun k => k ≠ 0) = [1]
  | [], _ => Or.inl rfl
  | a :: t, h => by
      rw [List.sum_cons] at h
      by_cases ha : a = 0
      · subst ha
        rw [List.filter_cons_of_neg (by simp)]
        exact filter_ne_zero_of_sum_le_one t (by omega)
      · have ha1 : a = 1 := by omega
        have ht : t.sum = 0 := by omega
        subst ha1
        rw [List.filter_cons_of_pos (by simp)]
        right
        rw [List.sum_eq_zero_iff] at ht
        rw [List.filter_eq_nil_iff.mpr (fun k hk => by simp [ht k hk])]

lemma Realizable.prepend_zeros {β : ℝ} {M : Mask n} {hs : List ℕ} {f : Cube n → Bool}
    (h : Realizable n β M hs f) (L : ℕ) : Realizable n β M (List.replicate L 0 ++ hs) f := by
  induction L with
  | zero => simpa using h
  | succ L ih => rw [List.replicate_succ, List.cons_append]; exact ih.cons_zero 0

/-- At depth one, total head complexity is head complexity. -/
lemma headTotal_one (β : ℝ) (M : Mask n) (f : Cube n → Bool) :
    headTotal β M 1 f = headPerLayer β M 1 f := by
  refine le_antisymm ?_ (headPerLayer_le_headTotal β M 1 f)
  refine le_headPerLayer fun H hH => ?_
  have := headTotal_le (L := 1) (hs := [H]) rfl (by simpa using hH)
  simpa using this

/-- **H3, total heads.** For symmetric `f`: `H^tot_L(f) = C(F)` at `L = 1` and `min(C(F), 2)` at
`L ≥ 2` (and `0`/`⊤` at `L = 0`). -/
theorem headTotal_symm {f : Cube n → Bool} {F : ℕ → Bool} (hf : IsSymm f F) {β : ℝ}
    (hβ : β ≠ 0) (M : Mask n) (L : ℕ) :
    headTotal β M L f =
      if L = 0 then (if changes n F = 0 then 0 else ⊤)
      else if L = 1 then (changes n F : ℕ∞) else min (changes n F : ℕ∞) 2 := by
  have hone : headPerLayer β M 1 f = changes n F := by
    rw [headPerLayer_symm hf hβ M 1, if_neg one_ne_zero, if_pos rfl]
  by_cases hL0 : L = 0
  · subst hL0
    rw [headTotal_zero, headPerLayer_symm hf hβ M 0, if_pos rfl, if_pos rfl]
  rw [if_neg hL0]
  by_cases hL1 : L = 1
  · subst hL1
    rw [if_pos rfl, headTotal_one, hone]
  rw [if_neg hL1]
  have hL : 2 ≤ L := by omega
  by_cases h0 : changes n F = 0
  · rw [h0, Nat.cast_zero, min_eq_left zero_le]
    refine le_antisymm ?_ zero_le
    have := headTotal_le (L := L) (hs := List.replicate L 0) (by simp)
      (hf.realizable_of_changes_eq_zero h0 β M _)
    simpa using this
  -- no model without heads represents `f`
  have hlow1 : ∀ hs : List ℕ, Realizable n β M hs f → 1 ≤ hs.sum := by
    intro hs hr
    by_contra hlt
    push Not at hlt
    have hsum : hs.sum = 0 := by omega
    rw [List.sum_eq_zero_iff] at hsum
    exact hf.not_realizable_of_profile h0 hsum hr
  by_cases h1 : changes n F = 1
  · rw [h1, Nat.cast_one, min_eq_left (by norm_num)]
    refine le_antisymm ?_ (le_headTotal fun hs _ hr => by exact_mod_cast hlow1 hs hr)
    -- one head at the bottom, `L − 1` empty layers on top
    have hreal : Realizable n β M [1] f := by
      have := realizable_one_changes hf hβ M
      rwa [h1] at this
    have := headTotal_le (L := L) (hs := List.replicate (L - 1) 0 ++ [1])
      (by simp only [List.length_append, List.length_replicate, List.length_singleton]; omega)
      (hreal.prepend_zeros (L - 1))
    simpa using this
  have h2 : (2 : ℕ∞) ≤ changes n F := by
    have : 2 ≤ changes n F := by omega
    exact_mod_cast this
  rw [min_eq_right h2]
  refine le_antisymm ?_ (le_headTotal fun hs _ hr => ?_)
  · have := headTotal_le (L := L) (hs := List.replicate (L - 2) 0 ++ [1, 1])
      (by simp only [List.length_append, List.length_replicate, List.length_cons,
        List.length_nil]; omega) ((realizable_symm_two hf hβ M).prepend_zeros (L - 2))
    simpa using this
  · by_contra hlt
    push Not at hlt
    have hsum : hs.sum ≤ 1 := by
      have : hs.sum < 2 := by exact_mod_cast hlt
      omega
    have hfr := hr.filter
    rcases filter_ne_zero_of_sum_le_one hs hsum with he | he
    · rw [he] at hfr
      exact hf.not_realizable_of_profile h0 (by simp) hfr
    · rw [he] at hfr
      have hle : headPerLayer β M 1 f ≤ ((1 : ℕ) : ℕ∞) :=
        headPerLayer_le (L := 1) (H := 1) (by simpa using hfr)
      rw [hone] at hle
      have : changes n F ≤ 1 := by exact_mod_cast hle
      omega

/-- **`deg±(f) = C(F)`** for symmetric `f` (the middle equality of Theorem 5 of arXiv 2610.25341). -/
theorem degSign_symm {f : Cube n → Bool} {F : ℕ → Bool} (hf : IsSymm f F) :
    degSign f = changes n F :=
  le_antisymm ((degSign_le_Lfrac f).trans (lfrac_le_changes hf)) (changes_le_degSign hf)

/-- **Theorem 5 of arXiv 2610.25341** (the depth-one row): `H*_1(f) = deg±(f) = C(F)`. -/
theorem headPerLayer_one_symm {f : Cube n → Bool} {F : ℕ → Bool} (hf : IsSymm f F) {β : ℝ}
    (hβ : β ≠ 0) (M : Mask n) :
    headPerLayer β M 1 f = degSign f ∧ degSign f = changes n F := by
  refine ⟨?_, degSign_symm hf⟩
  rw [degSign_symm hf, headPerLayer_symm hf hβ M 1]
  simp

end HeadDepth
