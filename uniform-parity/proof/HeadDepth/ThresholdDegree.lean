/-
Copyright (c) 2026 Dhruv Gupta. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Dhruv Gupta
-/
import HeadDepth.LinearFractional
import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.RingTheory.Polynomial.Pochhammer
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Topology.Algebra.Polynomial
import Mathlib.Topology.Order.IntermediateValue

/-!
# Threshold degree: the lower bound at depth one and the symmetric degree

* `degSign f` (`deg±`): the least total degree of a real polynomial `P` with
  `f x = 1 ↔ P(x) > 0` on the cube.
* `degSign_le_Lfrac`, `degSign_le_headPerLayer_one` (Theorem 2 of arXiv 2610.25341): clearing the
  positive denominators of `c + ∑_{h<H} N_h/D_h` gives a sign-representing polynomial of degree
  `≤ H`, so `deg± ≤ H*_1`.
* `levelSum_eq` (symmetrization): for `P` of total degree `≤ d`, the weight-`k` level sum of `P` is
  `C(n,k)·q(k)` for one univariate polynomial `q` of degree `≤ d`. The proof counts, for each monomial
  with support `S`, the weight-`k` points containing `S` (`C(n−|S|, k−|S|) = C(n,k)C(k,|S|)/C(n,|S|)`).
* `changes_le_of_signs` (root counting): a univariate polynomial of degree `≤ d` that is positive
  where `F` is `1` and nonpositive where `F` is `0` on `{0,…,n}` has `≥ C(F)` roots after a small
  downward shift, so `C(F) ≤ d`.
* `changes_le_degSign`: for symmetric `f` with Hamming-weight profile `F`, `C(F) ≤ deg±(f)`.

`C(F) = #{k < n : F k ≠ F (k+1)}` (`changes`) counts the value changes of `F` along the weight
axis — the same alternation count that the corpus's width separation (`quadWidthGrade_ssubset_succ`,
`binTrace_alternations_le`) performs along a line of inputs.
-/

open Polynomial

noncomputable section

namespace HeadDepth

variable {n : ℕ}

/-! ## Definitions -/

/-- The point of `ℝⁿ` with coordinates the bits of `x`. -/
def bitVec (x : Cube n) : Fin n → ℝ := fun i => bitR (x i)

/-- `P` sign-represents `f`: `f x = 1 ↔ P(x) > 0`. -/
def SignRep (P : MvPolynomial (Fin n) ℝ) (f : Cube n → Bool) : Prop :=
  ∀ x, f x = true ↔ 0 < MvPolynomial.eval (bitVec x) P

/-- **Threshold degree** `deg±(f)`, in `ℕ∞` to compare with the head complexities (it is at most `n`,
`HeadDepth.degSign_le`). -/
def degSign (f : Cube n → Bool) : ℕ∞ :=
  ⨅ (d : ℕ) (_ : ∃ P : MvPolynomial (Fin n) ℝ, P.totalDegree ≤ d ∧ SignRep P f), (d : ℕ∞)

/-- The number of value changes of `F` along `0, 1, …, n`: `C(F) = #{k < n : F k ≠ F (k+1)}`. -/
def changes (n : ℕ) (F : ℕ → Bool) : ℕ := ((Finset.range n).filter fun k => F k ≠ F (k + 1)).card

/-- `f` is symmetric with Hamming-weight profile `F`. -/
def IsSymm (f : Cube n → Bool) (F : ℕ → Bool) : Prop := ∀ x, f x = F (weight x)

/-! ## Theorem 2: `deg± ≤ H*_1` -/

/-- The affine polynomial `b + ∑ A_i X_i`. -/
def affPoly (A : Fin n → ℝ) (b : ℝ) : MvPolynomial (Fin n) ℝ :=
  MvPolynomial.C b + ∑ i, MvPolynomial.C (A i) * MvPolynomial.X i

lemma eval_affPoly (A : Fin n → ℝ) (b : ℝ) (x : Cube n) :
    MvPolynomial.eval (bitVec x) (affPoly A b) = ∑ i, A i * bitR (x i) + b := by
  simp [affPoly, bitVec, add_comm]

lemma totalDegree_affPoly_le (A : Fin n → ℝ) (b : ℝ) : (affPoly A b).totalDegree ≤ 1 := by
  refine (MvPolynomial.totalDegree_add _ _).trans (max_le ?_ ?_)
  · simp
  · refine (MvPolynomial.totalDegree_finsetSum _ _).trans (Finset.sup_le fun i _ => ?_)
    refine (MvPolynomial.totalDegree_mul _ _).trans ?_
    simp [MvPolynomial.totalDegree_X]

/-- Clearing denominators: `c + ∑ N_h/D_h` with `D_h > 0` has the sign of a polynomial of total
degree `≤ H`. -/
theorem exists_poly_of_lf {H : ℕ} (c : ℝ) (A : Fin H → Fin n → ℝ) (b : Fin H → ℝ)
    (C : Fin H → Fin n → ℝ) (d : Fin H → ℝ) (hadm : ∀ h, Admissible (A h) (b h) (C h) (d h)) :
    ∃ P : MvPolynomial (Fin n) ℝ, P.totalDegree ≤ H ∧ ∀ x,
      (0 < MvPolynomial.eval (bitVec x) P ↔ 0 < c + ∑ h, lfAtom (A h) (b h) (C h) (d h) x) := by
  classical
  let N : Fin H → MvPolynomial (Fin n) ℝ := fun h => affPoly (A h) (b h)
  let D : Fin H → MvPolynomial (Fin n) ℝ := fun h => affPoly (C h) (d h)
  refine ⟨MvPolynomial.C c * ∏ h, D h + ∑ h, N h * ∏ g ∈ Finset.univ.erase h, D g, ?_,
    fun x => ?_⟩
  · refine (MvPolynomial.totalDegree_add _ _).trans (max_le ?_ ?_)
    · refine (MvPolynomial.totalDegree_mul _ _).trans ?_
      rw [MvPolynomial.totalDegree_C, zero_add]
      refine (MvPolynomial.totalDegree_finsetProd _ _).trans ?_
      calc ∑ h, (D h).totalDegree ≤ ∑ _h : Fin H, 1 :=
            Finset.sum_le_sum fun h _ => totalDegree_affPoly_le _ _
        _ = H := by simp
    · refine (MvPolynomial.totalDegree_finsetSum _ _).trans (Finset.sup_le fun h _ => ?_)
      refine (MvPolynomial.totalDegree_mul _ _).trans ?_
      have h1 := totalDegree_affPoly_le (A h) (b h)
      have h2 : (∏ g ∈ Finset.univ.erase h, D g).totalDegree ≤ H - 1 := by
        refine (MvPolynomial.totalDegree_finsetProd _ _).trans ?_
        calc ∑ g ∈ Finset.univ.erase h, (D g).totalDegree
            ≤ ∑ _g ∈ Finset.univ.erase h, 1 :=
              Finset.sum_le_sum fun g _ => totalDegree_affPoly_le _ _
          _ = H - 1 := by simp [Finset.card_erase_of_mem]
      have : 1 ≤ H := Nat.one_le_iff_ne_zero.mpr fun h0 => by subst h0; exact h.elim0
      simp only [N] at h1 ⊢
      omega
  · have hD : ∀ h, 0 < MvPolynomial.eval (bitVec x) (D h) := fun h => by
      simp only [D, eval_affPoly]; exact (hadm h).1 x
    have hprod : 0 < ∏ h, MvPolynomial.eval (bitVec x) (D h) :=
      Finset.prod_pos fun h _ => hD h
    have key : MvPolynomial.eval (bitVec x)
        (MvPolynomial.C c * ∏ h, D h + ∑ h, N h * ∏ g ∈ Finset.univ.erase h, D g)
        = (c + ∑ h, lfAtom (A h) (b h) (C h) (d h) x) * ∏ h, MvPolynomial.eval (bitVec x) (D h) := by
      simp only [map_add, map_mul, map_prod, map_sum, MvPolynomial.eval_C, add_mul, Finset.sum_mul]
      congr 1
      refine Finset.sum_congr rfl fun h _ => ?_
      rw [← Finset.mul_prod_erase Finset.univ (fun g => MvPolynomial.eval (bitVec x) (D g))
        (Finset.mem_univ h)]
      simp only [N, D, eval_affPoly, lfAtom]
      field_simp [(hadm h).1 x |>.ne']
    rw [key]
    exact ⟨fun hp => pos_of_mul_pos_left hp hprod.le, fun hp => mul_pos hp hprod⟩

/-- `deg± ≤ L_frac`. -/
theorem degSign_le_Lfrac (f : Cube n → Bool) : degSign f ≤ Lfrac f := by
  refine le_iInf₂ fun H hH => ?_
  obtain ⟨c, A, b, C, d, hadm, hr⟩ := hH
  obtain ⟨P, hP, hPsign⟩ := exists_poly_of_lf c A b C d hadm
  exact iInf₂_le H ⟨P, hP, fun x => (hr x).trans (hPsign x).symm⟩

/-- **Theorem 2 of arXiv 2610.25341: `deg±(f) ≤ H*_1(f)`**, at each sharpness (`β = 0`
included) and each mask. -/
theorem degSign_le_headPerLayer_one (β : ℝ) (M : Mask n) (f : Cube n → Bool) :
    degSign f ≤ headPerLayer β M 1 f :=
  (degSign_le_Lfrac f).trans (Lfrac_le_headPerLayer_one β M f)

/-! ## Symmetrization -/

/-- The cube is the power set of the coordinates. -/
def cubeEquivFinset : Cube n ≃ Finset (Fin n) where
  toFun x := Finset.univ.filter fun i => x i = true
  invFun T i := decide (i ∈ T)
  left_inv x := by funext i; simp
  right_inv T := by ext i; simp

lemma weight_eq_card (x : Cube n) : weight x = (cubeEquivFinset x).card := rfl

lemma bitR_eq_ite (x : Cube n) (i : Fin n) :
    bitR (x i) = if i ∈ cubeEquivFinset x then 1 else 0 := by
  simp only [cubeEquivFinset, Equiv.coe_fn_mk, Finset.mem_filter, Finset.mem_univ, true_and]
  cases x i <;> simp

lemma bitR_pow (b : Bool) {e : ℕ} (he : e ≠ 0) : bitR b ^ e = bitR b := by
  cases b <;> simp [he]

/-- A monomial evaluated at a cube point is the indicator that the point contains its support. -/
lemma eval_monomial_bitVec (m : Fin n →₀ ℕ) (a : ℝ) (x : Cube n) :
    MvPolynomial.eval (bitVec x) (MvPolynomial.monomial m a)
      = a * if m.support ⊆ cubeEquivFinset x then 1 else 0 := by
  rw [MvPolynomial.eval_monomial, Finsupp.prod]
  congr 1
  have h1 : ∏ i ∈ m.support, bitVec x i ^ m i
      = ∏ i ∈ m.support, (if i ∈ cubeEquivFinset x then (1 : ℝ) else 0) :=
    Finset.prod_congr rfl fun i hi => by
      rw [bitVec, bitR_pow _ (Finsupp.mem_support_iff.mp hi), bitR_eq_ite]
  rw [h1, Finset.prod_boole]
  simp only [Finset.subset_iff]
  split_ifs <;> rfl

/-- The number of weight-`k` points containing a set `S`, as a real number:
`C(n,k)·C(k,|S|)/C(n,|S|)`. -/
lemma levelCount (S : Finset (Fin n)) (k : ℕ) :
    (∑ x : Cube n, (if weight x = k then (1 : ℝ) else 0) *
        (if S ⊆ cubeEquivFinset x then (1 : ℝ) else 0))
      = (n.choose k : ℝ) * (k.choose S.card : ℝ) / (n.choose S.card : ℝ) := by
  classical
  have hS : S.card ≤ n := by simpa using Finset.card_le_univ S
  have hpos : (0 : ℝ) < n.choose S.card := by exact_mod_cast Nat.choose_pos hS
  simp only [ite_mul, one_mul, zero_mul]
  rw [← Equiv.sum_comp cubeEquivFinset.symm]
  simp only [Equiv.apply_symm_apply, weight_eq_card]
  rw [← Finset.sum_filter, ← Finset.sum_filter]
  simp only [Finset.sum_const, nsmul_eq_mul, mul_one, Finset.filter_filter]
  have hfil : (Finset.univ.filter fun T : Finset (Fin n) => T.card = k ∧ S ⊆ T)
      = ((Finset.univ : Finset (Fin n)).powersetCard k).filter (S ⊆ ·) := by
    ext T; simp [Finset.mem_powersetCard]
  rw [hfil]
  by_cases hk : S.card ≤ k
  · rw [Finset.card_filter_powersetCard_subset S Finset.univ k (Finset.subset_univ S) hk,
      Finset.card_univ, Fintype.card_fin, eq_div_iff hpos.ne']
    have := Nat.choose_mul (n := n) (k := k) (s := S.card) hk
    exact_mod_cast (by rw [mul_comm ((n - S.card).choose _)]; exact this.symm)
  · push Not at hk
    rw [Nat.choose_eq_zero_of_lt hk]
    simp only [Nat.cast_zero, mul_zero, zero_div, Nat.cast_eq_zero, Finset.card_eq_zero]
    rw [Finset.filter_eq_empty_iff]
    intro T hT hST
    have := Finset.card_le_card hST
    rw [(Finset.mem_powersetCard.mp hT).2] at this
    omega

/-- The univariate polynomial `k ↦ C(k, s)`. -/
def choosePoly (s : ℕ) : Polynomial ℝ := Polynomial.C ((s.factorial : ℝ)⁻¹) * descPochhammer ℝ s

lemma eval_choosePoly (s k : ℕ) : (choosePoly s).eval (k : ℝ) = (k.choose s : ℝ) := by
  rw [choosePoly, eval_mul, eval_C, descPochhammer_eval_eq_descFactorial,
    Nat.descFactorial_eq_factorial_mul_choose, Nat.cast_mul]
  have : (s.factorial : ℝ) ≠ 0 := by exact_mod_cast (Nat.factorial_pos s).ne'
  field_simp

lemma natDegree_choosePoly_le (s : ℕ) : (choosePoly s).natDegree ≤ s :=
  (natDegree_C_mul_le _ _).trans (descPochhammer_natDegree ℝ s).le

/-- **Symmetrization.** For `P` of total degree `≤ d` there is a univariate `q` of degree `≤ d` with
`∑_{|x| = k} P(x) = C(n,k)·q(k)` for all `k`. -/
theorem levelSum_eq (P : MvPolynomial (Fin n) ℝ) {d : ℕ} (hP : P.totalDegree ≤ d) :
    ∃ q : Polynomial ℝ, q.natDegree ≤ d ∧ ∀ k : ℕ,
      (∑ x : Cube n, if weight x = k then MvPolynomial.eval (bitVec x) P else 0)
        = (n.choose k : ℝ) * q.eval (k : ℝ) := by
  classical
  refine ⟨∑ m ∈ P.support, Polynomial.C (MvPolynomial.coeff m P / (n.choose m.support.card : ℝ)) *
    choosePoly m.support.card, ?_, fun k => ?_⟩
  · refine natDegree_sum_le_of_forall_le _ _ fun m hm => ?_
    refine (natDegree_C_mul_le _ _).trans ((natDegree_choosePoly_le _).trans ?_)
    refine le_trans ?_ ((MvPolynomial.le_totalDegree hm).trans hP)
    calc m.support.card = ∑ _i ∈ m.support, 1 := by simp
      _ ≤ ∑ i ∈ m.support, m i :=
          Finset.sum_le_sum fun i hi => Nat.one_le_iff_ne_zero.mpr (Finsupp.mem_support_iff.mp hi)
      _ = m.sum fun _ e => e := rfl
  · have h1 : ∀ x : Cube n, (if weight x = k then MvPolynomial.eval (bitVec x) P else 0)
        = ∑ m ∈ P.support, MvPolynomial.coeff m P * ((if weight x = k then (1 : ℝ) else 0) *
          (if m.support ⊆ cubeEquivFinset x then (1 : ℝ) else 0)) := by
      intro x
      conv_lhs => rw [P.as_sum]
      rw [map_sum]
      simp only [eval_monomial_bitVec]
      split_ifs <;> simp
    simp only [h1]
    rw [Finset.sum_comm, eval_finsetSum, Finset.mul_sum]
    refine Finset.sum_congr rfl fun m _ => ?_
    rw [← Finset.mul_sum, levelCount, eval_mul, eval_C, eval_choosePoly]
    ring

/-! ## Root counting -/

lemma exists_pos_lt_of_finite (q : Polynomial ℝ) (F : ℕ → Bool)
    (hF : ∀ k ≤ n, F k = true → 0 < q.eval (k : ℝ)) :
    ∃ ε > 0, ∀ k ≤ n, F k = true → ε < q.eval (k : ℝ) := by
  set s := (Finset.range (n + 1)).filter fun k => F k = true
  rcases s.eq_empty_or_nonempty with hs | hs
  · refine ⟨1, one_pos, fun k hk hFk => absurd (?_ : k ∈ s) (by simp [hs])⟩
    simp [s, Nat.lt_succ_iff.mpr hk, hFk]
  · obtain ⟨k₀, hk₀, hmin⟩ := s.exists_min_image (fun k => q.eval (k : ℝ)) hs
    have hk₀' := Finset.mem_filter.mp hk₀
    have hpos : 0 < q.eval (k₀ : ℝ) :=
      hF k₀ (Nat.lt_succ_iff.mp (Finset.mem_range.mp hk₀'.1)) hk₀'.2
    refine ⟨q.eval (k₀ : ℝ) / 2, by positivity, fun k hk hFk => ?_⟩
    have := hmin k (by simp [s, Nat.lt_succ_iff.mpr hk, hFk])
    linarith

/-- **Root counting.** A univariate polynomial of degree `≤ d` that is positive where `F` is `1` and
nonpositive where `F` is `0` on `{0,…,n}` forces `C(F) ≤ d`. -/
theorem changes_le_of_signs (q : Polynomial ℝ) {d : ℕ} (hq : q.natDegree ≤ d) (F : ℕ → Bool)
    (hF : ∀ k ≤ n, (F k = true → 0 < q.eval (k : ℝ)) ∧ (F k = false → q.eval (k : ℝ) ≤ 0)) :
    changes n F ≤ d := by
  classical
  obtain ⟨ε, hε, hεlt⟩ := exists_pos_lt_of_finite q F fun k hk => (hF k hk).1
  set q' := q - Polynomial.C ε
  have hpos : ∀ k ≤ n, F k = true → 0 < q'.eval (k : ℝ) := fun k hk hFk => by
    simp only [q', eval_sub, eval_C]; linarith [hεlt k hk hFk]
  have hneg : ∀ k ≤ n, F k = false → q'.eval (k : ℝ) < 0 := fun k hk hFk => by
    simp only [q', eval_sub, eval_C]; linarith [(hF k hk).2 hFk]
  have hq' : q'.natDegree ≤ d :=
    (natDegree_sub_le _ _).trans (max_le hq (by simp))
  have hne : q' ≠ 0 := by
    intro h0
    cases hF0 : F 0
    · have := hneg 0 (Nat.zero_le n) hF0; rw [h0] at this; simp at this
    · have := hpos 0 (Nat.zero_le n) hF0; rw [h0] at this; simp at this
  -- a root of `q'` strictly between `t` and `t + 1` at each change point `t`
  have hroot : ∀ t ∈ (Finset.range n).filter (fun k => F k ≠ F (k + 1)),
      ∃ r ∈ Set.Ioo (t : ℝ) (t + 1), q'.eval r = 0 := by
    intro t ht
    obtain ⟨htn, hFt⟩ := Finset.mem_filter.mp ht
    have htn' : t < n := Finset.mem_range.mp htn
    have hcont : ContinuousOn (fun r => q'.eval r) (Set.Icc (t : ℝ) (t + 1)) :=
      q'.continuous.continuousOn
    have hle : (t : ℝ) ≤ t + 1 := by linarith
    cases hFa : F t <;> cases hFb : F (t + 1)
    · exact absurd (hFa.trans hFb.symm) hFt
    · have h0 : q'.eval (t : ℝ) < 0 := hneg t htn'.le hFa
      have h1 : 0 < q'.eval ((t + 1 : ℕ) : ℝ) := hpos (t + 1) htn' hFb
      push_cast at h1
      obtain ⟨r, hr, hr0⟩ := intermediate_value_Ioo hle hcont ⟨h0, h1⟩
      exact ⟨r, hr, hr0⟩
    · have h0 : 0 < q'.eval (t : ℝ) := hpos t htn'.le hFa
      have h1 : q'.eval ((t + 1 : ℕ) : ℝ) < 0 := hneg (t + 1) htn' hFb
      push_cast at h1
      obtain ⟨r, hr, hr0⟩ := intermediate_value_Ioo' hle hcont ⟨h1, h0⟩
      exact ⟨r, hr, hr0⟩
    · exact absurd (hFa.trans hFb.symm) hFt
  choose! ρ hρmem hρroot using hroot
  set T := (Finset.range n).filter fun k => F k ≠ F (k + 1)
  have hinj : Set.InjOn ρ T := by
    intro t ht t' ht' htt'
    have h1 := hρmem t ht
    have h2 := hρmem t' ht'
    rw [htt'] at h1
    have a1 : (t : ℝ) < t' + 1 := h1.1.trans h2.2
    have a2 : (t' : ℝ) < t + 1 := h2.1.trans h1.2
    have b1 : t < t' + 1 := by exact_mod_cast a1
    have b2 : t' < t + 1 := by exact_mod_cast a2
    omega
  have hsub : (T.image ρ).val ⊆ q'.roots := by
    intro r hr
    have hr' : r ∈ T.image ρ := hr
    obtain ⟨t, ht, rfl⟩ := Finset.mem_image.mp hr'
    exact (mem_roots hne).mpr (hρroot t ht)
  calc changes n F = T.card := rfl
    _ = (T.image ρ).card := (Finset.card_image_of_injOn hinj).symm
    _ ≤ q'.natDegree := card_le_degree_of_subset_roots hsub
    _ ≤ d := hq'

/-! ## The symmetric lower bound -/

lemma exists_weight_eq {k : ℕ} (hk : k ≤ n) : ∃ x : Cube n, weight x = k := by
  obtain ⟨T, hT⟩ := Finset.powersetCard_nonempty_of_le (s := (Finset.univ : Finset (Fin n)))
    (by simpa using hk)
  refine ⟨cubeEquivFinset.symm T, ?_⟩
  rw [weight_eq_card, Equiv.apply_symm_apply]
  exact (Finset.mem_powersetCard.mp hT).2

/-- **The symmetric lower bound: `C(F) ≤ deg±(f)`.** -/
theorem changes_le_degSign {f : Cube n → Bool} {F : ℕ → Bool} (hf : IsSymm f F) :
    (changes n F : ℕ∞) ≤ degSign f := by
  refine le_iInf₂ fun d hd => ?_
  obtain ⟨P, hP, hsign⟩ := hd
  obtain ⟨q, hq, hlevel⟩ := levelSum_eq P hP
  refine Nat.cast_le.mpr (changes_le_of_signs q hq F fun k hk => ⟨fun hFk => ?_, fun hFk => ?_⟩)
  · have hck : (0 : ℝ) < n.choose k := by exact_mod_cast Nat.choose_pos hk
    obtain ⟨x₀, hx₀⟩ := exists_weight_eq hk
    have hsum : 0 < ∑ x : Cube n, if weight x = k then MvPolynomial.eval (bitVec x) P else 0 := by
      refine Finset.sum_pos' (fun x _ => ?_) ⟨x₀, Finset.mem_univ _, ?_⟩
      · split_ifs with hx
        · exact ((hsign x).mp (by rw [hf x, hx, hFk])).le
        · exact le_rfl
      · rw [if_pos hx₀]
        exact (hsign x₀).mp (by rw [hf x₀, hx₀, hFk])
    rw [hlevel k] at hsum
    exact pos_of_mul_pos_right hsum hck.le
  · have hck : (0 : ℝ) < n.choose k := by exact_mod_cast Nat.choose_pos hk
    have hsum : (∑ x : Cube n, if weight x = k then MvPolynomial.eval (bitVec x) P else 0) ≤ 0 := by
      refine Finset.sum_nonpos fun x _ => ?_
      split_ifs with hx
      · exact not_lt.mp fun h => by
          have := (hsign x).mpr h
          rw [hf x, hx, hFk] at this
          exact Bool.false_ne_true this
      · exact le_rfl
    rw [hlevel k] at hsum
    by_contra hcon
    push Not at hcon
    linarith [mul_pos hck hcon]

end HeadDepth
