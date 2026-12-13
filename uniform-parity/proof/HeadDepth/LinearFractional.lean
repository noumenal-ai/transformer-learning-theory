/-
Copyright (c) 2026 Dhruv Gupta. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Dhruv Gupta
-/
import HeadDepth.Grammar
import Mathlib.Analysis.SpecialFunctions.Log.Basic

/-!
# Depth one: the grammar's atoms are the admissible linear-fractional atoms

At depth one the canonical grammar of `HeadDepth.Grammar` has, at the query, the atoms
`atom1 π κ ρ δ x = ∑_j softmax_j(π_j + κ·t_j) · (ρ_j + δ·t_j)` (`t_j` the token bit of position `j`,
`0` at the query). On the cube the exponential of a bit is affine in the bit,
`exp(κ·t) = 1 + (e^κ − 1)·t`, so each atom is a ratio of affine functions (`atom1_eq_lfAtom`). This
file proves that the atoms are **exactly** the admissible linear-fractional atoms
`(A·x + b)/(C·x + d)` of arXiv 2610.25341 (positive denominator on the cube; the entries of `C` all
positive, all negative or all zero; if `C = 0`, the entries of `A` all positive, all negative or
all zero) — `exists_atom1_iff` — and recovers that paper's Theorem 1 and the identity
`H* = Lfrac` from the depth-`L` normal form at `L = 1` (`scoreRealizable_one_iff`,
`headPerLayer_one_eq_Lfrac`). The proofs here are independent of the paper's formalization.
-/

open Matrix

noncomputable section

namespace HeadDepth

variable {n : ℕ}

/-! ## The two atom families -/

/-- The depth-one grammar atom at the query: positional logits `π`, bit gain `κ`, positional values
`ρ`, bit value `δ`. -/
def atom1 (π : Fin (n + 1) → ℝ) (κ : ℝ) (ρ : Fin (n + 1) → ℝ) (δ : ℝ) (x : Cube n) : ℝ :=
  ∑ j, TLT.softmax (fun j => π j + κ * tokBit x j) j * (ρ j + δ * tokBit x j)

/-- The linear-fractional atom `(A·x + b)/(C·x + d)`. -/
def lfAtom (A : Fin n → ℝ) (b : ℝ) (C : Fin n → ℝ) (d : ℝ) (x : Cube n) : ℝ :=
  (∑ i, A i * bitR (x i) + b) / (∑ i, C i * bitR (x i) + d)

/-- Admissibility of a linear-fractional atom (arXiv 2610.25341, Definition of `L_frac`). -/
def Admissible (A : Fin n → ℝ) (_b : ℝ) (C : Fin n → ℝ) (d : ℝ) : Prop :=
  (∀ x : Cube n, 0 < ∑ i, C i * bitR (x i) + d) ∧
  ((∀ i, 0 < C i) ∨ (∀ i, C i < 0) ∨ (∀ i, C i = 0)) ∧
  ((∀ i, C i = 0) → ((∀ i, 0 < A i) ∨ (∀ i, A i < 0) ∨ (∀ i, A i = 0)))

/-! ## Closed form of the depth-one atom -/

lemma exp_mul_bitR (κ : ℝ) (b : Bool) : Real.exp (κ * bitR b) = 1 + (Real.exp κ - 1) * bitR b := by
  cases b <;> simp

/-- **The Boolean exponential trick.** On the cube the depth-one atom is linear-fractional, with
`C_i = e^{π_i}(e^κ − 1)`, `d = ∑_j e^{π_j}`, `A_i = e^{π_i}((e^κ − 1)ρ_i + δ e^κ)`,
`b = ∑_j e^{π_j} ρ_j`. -/
lemma atom1_eq_lfAtom (π : Fin (n + 1) → ℝ) (κ : ℝ) (ρ : Fin (n + 1) → ℝ) (δ : ℝ) (x : Cube n) :
    atom1 π κ ρ δ x = lfAtom
      (fun i : Fin n => Real.exp (π i.castSucc) * ((Real.exp κ - 1) * ρ i.castSucc + δ * Real.exp κ))
      (∑ i : Fin n, Real.exp (π i.castSucc) * ρ i.castSucc + Real.exp (π (Fin.last n)) * ρ (Fin.last n))
      (fun i : Fin n => Real.exp (π i.castSucc) * (Real.exp κ - 1))
      (∑ i : Fin n, Real.exp (π i.castSucc) + Real.exp (π (Fin.last n))) x := by
  simp only [atom1, TLT.softmax, div_mul_eq_mul_div, ← Finset.sum_div, lfAtom]
  congr 1
  · rw [Fin.sum_univ_castSucc, tokBit_last]
    simp only [tokBit_castSucc, mul_zero, add_zero, Real.exp_add, exp_mul_bitR]
    rw [← add_assoc, ← Finset.sum_add_distrib]
    congr 1
    refine Finset.sum_congr rfl fun i _ => ?_
    cases x i <;> simp
    ring
  · rw [Fin.sum_univ_castSucc, tokBit_last]
    simp only [tokBit_castSucc, mul_zero, add_zero, Real.exp_add, exp_mul_bitR]
    rw [← add_assoc, ← Finset.sum_add_distrib]
    congr 1
    refine Finset.sum_congr rfl fun i _ => ?_
    cases x i <;> simp
    ring

lemma sum_exp_pos' (π : Fin (n + 1) → ℝ) (κ : ℝ) (x : Cube n) :
    0 < ∑ j, Real.exp (π j + κ * tokBit x j) :=
  Finset.sum_pos (fun _ _ => Real.exp_pos _) Finset.univ_nonempty

/-- Each depth-one atom is an admissible linear-fractional atom. -/
lemma atom1_admissible (π : Fin (n + 1) → ℝ) (κ : ℝ) (ρ : Fin (n + 1) → ℝ) (δ : ℝ) :
    Admissible
      (fun i : Fin n => Real.exp (π i.castSucc) * ((Real.exp κ - 1) * ρ i.castSucc + δ * Real.exp κ))
      (∑ i : Fin n, Real.exp (π i.castSucc) * ρ i.castSucc + Real.exp (π (Fin.last n)) * ρ (Fin.last n))
      (fun i : Fin n => Real.exp (π i.castSucc) * (Real.exp κ - 1))
      (∑ i : Fin n, Real.exp (π i.castSucc) + Real.exp (π (Fin.last n))) := by
  refine ⟨fun x => ?_, ?_, fun hC => ?_⟩
  · have hpos := sum_exp_pos' π κ x
    have key : ∑ j, Real.exp (π j + κ * tokBit x j)
        = ∑ i : Fin n, Real.exp (π i.castSucc) * (Real.exp κ - 1) * bitR (x i)
          + (∑ i : Fin n, Real.exp (π i.castSucc) + Real.exp (π (Fin.last n))) := by
      rw [Fin.sum_univ_castSucc, tokBit_last]
      simp only [tokBit_castSucc, mul_zero, add_zero, Real.exp_add, exp_mul_bitR]
      rw [← add_assoc, ← Finset.sum_add_distrib]
      congr 1
      refine Finset.sum_congr rfl fun i _ => ?_
      ring
    linarith
  · rcases lt_trichotomy (Real.exp κ - 1) 0 with h | h | h
    · exact Or.inr (Or.inl fun i => mul_neg_of_pos_of_neg (Real.exp_pos _) h)
    · exact Or.inr (Or.inr fun i => by simp only [h, mul_zero])
    · exact Or.inl fun i => mul_pos (Real.exp_pos _) h
  · by_cases hγ : Real.exp κ - 1 = 0
    · have hκ : Real.exp κ = 1 := by linarith
      simp only [hκ, sub_self, zero_mul, zero_add, mul_one]
      rcases lt_trichotomy δ 0 with h | h | h
      · exact Or.inr (Or.inl fun i => mul_neg_of_pos_of_neg (Real.exp_pos _) h)
      · exact Or.inr (Or.inr fun i => by simp only [h, mul_zero])
      · exact Or.inl fun i => mul_pos (Real.exp_pos _) h
    · -- `C ≠ 0` entrywise, so the hypothesis `C = 0` forces `n = 0`
      have hne : ∀ i : Fin n, False := fun i =>
        hγ (by have := hC i; simpa [(Real.exp_pos (π i.castSucc)).ne'] using this)
      exact Or.inl fun i => (hne i).elim

/-! ## The converse: each admissible atom is a depth-one atom -/

/-- Choose the positional weights: `a_i = u_i / s > 0` for the bit positions with `∑ a_i < d`, and the
query takes the rest. -/
private lemma choose_weights {u : Fin n → ℝ} {s d : ℝ}
    (hpos : ∀ i, 0 < u i / s) (hsum : ∑ i, u i / s < d) :
    ∃ a : Fin (n + 1) → ℝ, (∀ j, 0 < a j) ∧ (∀ i : Fin n, a i.castSucc = u i / s) ∧
      ∑ i : Fin n, a i.castSucc + a (Fin.last n) = d := by
  refine ⟨Fin.lastCases (motive := fun _ => ℝ) (d - ∑ i, u i / s) (fun i => u i / s),
    fun j => ?_, fun i => by simp, by simp⟩
  induction j using Fin.lastCases with
  | last => simp; linarith
  | cast i => simpa using hpos i

/-- **Converse of the closed form.** Each admissible linear-fractional atom is a depth-one atom. -/
lemma exists_atom1_of_admissible {A : Fin n → ℝ} {b : ℝ} {C : Fin n → ℝ} {d : ℝ}
    (hadm : Admissible A b C d) :
    ∃ (π : Fin (n + 1) → ℝ) (κ : ℝ) (ρ : Fin (n + 1) → ℝ) (δ : ℝ),
      ∀ x, atom1 π κ ρ δ x = lfAtom A b C d x := by
  obtain ⟨hden, hC, hA⟩ := hadm
  have hd : 0 < d := by simpa using hden fun _ => false
  -- the recipe: positional weights `a`, bit gain `γ = e^κ − 1`, values `ρ`, `δ`
  suffices h : ∃ (a : Fin (n + 1) → ℝ) (γ : ℝ) (ρ : Fin (n + 1) → ℝ) (δ : ℝ),
      (∀ j, 0 < a j) ∧ -1 < γ ∧
      (∀ i : Fin n, a i.castSucc * (γ * ρ i.castSucc + δ * (1 + γ)) = A i) ∧
      ∑ i : Fin n, a i.castSucc * ρ i.castSucc + a (Fin.last n) * ρ (Fin.last n) = b ∧
      (∀ i : Fin n, a i.castSucc * γ = C i) ∧ ∑ i : Fin n, a i.castSucc + a (Fin.last n) = d by
    obtain ⟨a, γ, ρ, δ, ha, hγ, hAeq, hbeq, hCeq, hdeq⟩ := h
    refine ⟨fun j => Real.log (a j), Real.log (1 + γ), ρ, δ, fun x => ?_⟩
    have hexpa : ∀ j, Real.exp (Real.log (a j)) = a j := fun j => Real.exp_log (ha j)
    have hexpγ : Real.exp (Real.log (1 + γ)) = 1 + γ := Real.exp_log (by linarith)
    rw [atom1_eq_lfAtom]
    simp only [hexpa, hexpγ, add_sub_cancel_left]
    rw [hbeq, hdeq]
    unfold lfAtom
    congr 2
    · exact Finset.sum_congr rfl fun i _ => by simp only [hAeq i]
    · exact Finset.sum_congr rfl fun i _ => by simp only [hCeq i]
  rcases hC with hCp | hCn | hC0
  · -- all `C_i > 0`: `γ = ∑C/d + 1`
    set m := ∑ i, C i
    have hm : 0 ≤ m := Finset.sum_nonneg fun i _ => (hCp i).le
    set γ : ℝ := m / d + 1
    have hγ : 0 < γ := by positivity
    have hsum : ∑ i, C i / γ < d := by
      rw [← Finset.sum_div, div_lt_iff₀ hγ]
      have : d * γ = m + d := by simp only [γ]; field_simp
      rw [this]; linarith
    obtain ⟨a, ha, hai, had⟩ := choose_weights (fun i => div_pos (hCp i) hγ) hsum
    refine ⟨a, γ, Fin.lastCases (motive := fun _ => ℝ)
      ((b - ∑ i : Fin n, a i.castSucc * (A i / C i)) / a (Fin.last n))
      (fun i => A i / C i), 0, ha, by linarith, fun i => ?_, ?_, fun i => ?_, had⟩
    · simp only [Fin.lastCases_castSucc, zero_mul, add_zero, hai]
      field_simp [(hCp i).ne', hγ.ne']
    · simp only [Fin.lastCases_castSucc, Fin.lastCases_last]
      field_simp [(ha (Fin.last n)).ne']
      ring
    · rw [hai]; field_simp [hγ.ne']
  · -- all `C_i < 0`: `γ = −(m/d + 1)/2` with `m = ∑|C_i| < d`
    set m := -∑ i, C i
    have hm : 0 ≤ m := by
      simp only [m, neg_nonneg]; exact Finset.sum_nonpos fun i _ => (hCn i).le
    have hmd : m < d := by
      have := hden fun _ => true
      simp only [bitR_true, mul_one] at this
      simp only [m]; linarith
    set γ : ℝ := -((m / d + 1) / 2)
    have hγneg : γ < 0 := by simp only [γ]; have : 0 < (m / d + 1) / 2 := by positivity
                             linarith
    have hmd' : m / d < 1 := by rw [div_lt_one hd]; exact hmd
    have hγ1 : -1 < γ := by simp only [γ]; linarith
    have hsum : ∑ i, C i / γ < d := by
      rw [← Finset.sum_div, div_lt_iff_of_neg hγneg]
      have : ∑ i, C i = -m := by simp [m]
      rw [this]
      have : d * γ = -((m + d) / 2) := by simp only [γ]; field_simp
      rw [this]; linarith
    obtain ⟨a, ha, hai, had⟩ := choose_weights (fun i => div_pos_of_neg_of_neg (hCn i) hγneg)
      hsum
    refine ⟨a, γ, Fin.lastCases (motive := fun _ => ℝ)
      ((b - ∑ i : Fin n, a i.castSucc * (A i / C i)) / a (Fin.last n))
      (fun i => A i / C i), 0, ha, hγ1, fun i => ?_, ?_, fun i => ?_, had⟩
    · simp only [Fin.lastCases_castSucc, zero_mul, add_zero, hai]
      field_simp [(hCn i).ne, hγneg.ne]
    · simp only [Fin.lastCases_castSucc, Fin.lastCases_last]
      field_simp [(ha (Fin.last n)).ne']
      ring
    · rw [hai]; field_simp [hγneg.ne]
  · -- all `C_i = 0`: `γ = 0`; the sign pattern of `A` fixes `δ`
    have hCz : ∀ i, C i = 0 := hC0
    rcases hA hC0 with hAp | hAn | hA0
    · set m := ∑ i, A i
      have hm : 0 ≤ m := Finset.sum_nonneg fun i _ => (hAp i).le
      set δ : ℝ := m / d + 1
      have hδ : 0 < δ := by positivity
      have hsum : ∑ i, A i / δ < d := by
        rw [← Finset.sum_div, div_lt_iff₀ hδ]
        have : d * δ = m + d := by simp only [δ]; field_simp
        rw [this]; linarith
      obtain ⟨a, ha, hai, had⟩ := choose_weights (fun i => div_pos (hAp i) hδ) hsum
      refine ⟨a, 0, fun _ => b / d, δ, ha, by norm_num, fun i => ?_, ?_, fun i => ?_, had⟩
      · rw [hai]; field_simp [hδ.ne']; ring
      · rw [← Finset.sum_mul, ← add_mul, had]; field_simp [hd.ne']
      · rw [mul_zero, hCz i]
    · set m := -∑ i, A i
      have hm : 0 ≤ m := by
        simp only [m, neg_nonneg]; exact Finset.sum_nonpos fun i _ => (hAn i).le
      set δ : ℝ := -(m / d + 1)
      have hδ : δ < 0 := by simp only [δ]; have : 0 < m / d + 1 := by positivity
                            linarith
      have hsum : ∑ i, A i / δ < d := by
        rw [← Finset.sum_div, div_lt_iff_of_neg hδ]
        have : ∑ i, A i = -m := by simp [m]
        rw [this]
        have : d * δ = -(m + d) := by simp only [δ]; field_simp
        rw [this]; linarith
      obtain ⟨a, ha, hai, had⟩ := choose_weights (fun i => div_pos_of_neg_of_neg (hAn i) hδ)
        hsum
      refine ⟨a, 0, fun _ => b / d, δ, ha, by norm_num, fun i => ?_, ?_, fun i => ?_, had⟩
      · rw [hai]; field_simp [hδ.ne]; ring
      · rw [← Finset.sum_mul, ← add_mul, had]; field_simp [hd.ne']
      · rw [mul_zero, hCz i]
    · refine ⟨fun _ => d / (n + 1), 0, fun _ => b / d, 0, fun _ => by positivity, by norm_num,
        fun i => by simp [hA0 i], ?_, fun i => by simp [hCz i], ?_⟩
      · rw [← Finset.sum_mul, ← add_mul]
        simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
        field_simp
      · simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
        field_simp

/-- **The depth-one atoms are exactly the admissible linear-fractional atoms.** -/
theorem exists_atom1_iff (g : Cube n → ℝ) :
    (∃ (π : Fin (n + 1) → ℝ) (κ : ℝ) (ρ : Fin (n + 1) → ℝ) (δ : ℝ), ∀ x, atom1 π κ ρ δ x = g x) ↔
      ∃ (A : Fin n → ℝ) (b : ℝ) (C : Fin n → ℝ) (d : ℝ), Admissible A b C d ∧
        ∀ x, lfAtom A b C d x = g x := by
  constructor
  · rintro ⟨π, κ, ρ, δ, h⟩
    exact ⟨_, _, _, _, atom1_admissible π κ ρ δ, fun x => (atom1_eq_lfAtom π κ ρ δ x).symm.trans (h x)⟩
  · rintro ⟨A, b, C, d, hadm, h⟩
    obtain ⟨π, κ, ρ, δ, h'⟩ := exists_atom1_of_admissible hadm
    exact ⟨π, κ, ρ, δ, fun x => (h' x).trans (h x)⟩

/-! ## The one-layer score -/

lemma featPos_inj {r r' : Fin (n + 1)} : (featPos r : Feat n []) = featPos r' ↔ r = r' :=
  ⟨fun h => Sum.inl_injective h, fun h => h ▸ rfl⟩

lemma featBit_ne_featPos (r : Fin (n + 1)) : (featBit : Feat n []) ≠ featPos r := fun h => by
  cases h

/-- The base features at the query are the indicator of the query's own position. -/
lemma psi0_query (M : Mask n) (P : Prog n []) (x : Cube n) (p : Feat n []) :
    psi M [] P x (Fin.last n) p = if p = featPos (Fin.last n) then 1 else 0 := by
  rcases p with r | u
  · change (if r = Fin.last n then (1 : ℝ) else 0) = _
    rw [show (Sum.inl r : Feat n []) = featPos r from rfl]
    by_cases h : r = Fin.last n
    · subst h; simp
    · rw [if_neg h, if_neg fun h' => h (featPos_inj.mp h')]
  · change tokBit x (Fin.last n) = _
    rw [show (Sum.inr u : Feat n []) = featBit from rfl, if_neg (featBit_ne_featPos _),
      tokBit_last]

/-- The positional logits of atom `h` of a one-layer program. -/
def prog1Pi {H : ℕ} (P : Prog n [H]) (h : Fin H) (j : Fin (n + 1)) : ℝ :=
  P.1 h (featPos j) (featPos (Fin.last n))

/-- The bit gain of atom `h` of a one-layer program. -/
def prog1Kappa {H : ℕ} (P : Prog n [H]) (h : Fin H) : ℝ :=
  P.1 h featBit (featPos (Fin.last n))

lemma bil_psi0_query (M : Mask n) (P : Prog n []) (B : Matrix (Feat n []) (Feat n []) ℝ)
    (x : Cube n) (j : Fin (n + 1)) :
    bil B (psi M [] P x j) (psi M [] P x (Fin.last n))
      = B (featPos j) (featPos (Fin.last n)) + B featBit (featPos (Fin.last n)) * tokBit x j := by
  have hcol : B *ᵥ psi M [] P x (Fin.last n) = fun f => B f (featPos (Fin.last n)) := by
    funext f
    simp only [mulVec, dotProduct, psi0_query, mul_ite, mul_one, mul_zero, Finset.sum_ite_eq',
      Finset.mem_univ, if_true]
  rw [bil, hcol, dotProduct, sum_feat_nil]
  simp only [psi_featPos, psi_featBit, ite_mul, one_mul, zero_mul, Finset.sum_ite_eq',
    Finset.mem_univ, if_true]
  ring

lemma atomW_one (M : Mask n) {H : ℕ} (P : Prog n [H]) (h : Fin H) (x : Cube n) :
    atomW M P h x (Fin.last n)
      = TLT.softmax (fun j => prog1Pi P h j + prog1Kappa P h * tokBit x j) := by
  rw [atomW, attnW_query]
  congr 1
  funext j
  rw [bil_psi0_query, prog1Pi, prog1Kappa]

lemma sum_atom_one (M : Mask n) {H : ℕ} (P : Prog n [H]) (r : Feat n [H] → ℝ) (h : Fin H)
    (x : Cube n) :
    ∑ f : Feat n [], r (featAtom h f) * ∑ j, atomW M P h x (Fin.last n) j * psi M [] P.2 x j f
      = atom1 (prog1Pi P h) (prog1Kappa P h) (fun j => r (featAtom h (featPos j)))
          (r (featAtom h featBit)) x := by
  rw [sum_feat_nil, atom1, ← atomW_one]
  simp only [psi_featPos, psi_featBit, mul_ite, mul_one, mul_zero, Finset.sum_ite_eq,
    Finset.mem_univ, if_true]
  rw [Finset.mul_sum, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun j _ => ?_
  ring

/-- **The one-layer program score is a constant plus `H` depth-one atoms.** -/
lemma progScore_one (M : Mask n) {H : ℕ} (P : Prog n [H]) (r : Feat n [H] → ℝ) (c : ℝ)
    (x : Cube n) :
    progScore M [H] P r c x = (c + r (featKeep (featPos (Fin.last n)))) +
      ∑ h, atom1 (prog1Pi P h) (prog1Kappa P h) (fun j => r (featAtom h (featPos j)))
        (r (featAtom h featBit)) x := by
  unfold progScore
  rw [dotProduct, sum_feat_cons]
  simp only [psi_featKeep, psi_featAtom, psi0_query, mul_ite, mul_one, mul_zero,
    Finset.sum_ite_eq', Finset.mem_univ, if_true, sum_atom_one]
  ring

/-- Functions on the base feature index, by their values on positions and on the bit. -/
def baseElim (u : Fin (n + 1) → ℝ) (v : ℝ) : Feat n [] → ℝ := fun f => Sum.elim u (fun _ => v) f

@[simp] lemma baseElim_featPos (u : Fin (n + 1) → ℝ) (v : ℝ) (j : Fin (n + 1)) :
    baseElim u v (featPos j) = u j := rfl

@[simp] lemma baseElim_featBit (u : Fin (n + 1) → ℝ) (v : ℝ) : baseElim u v (featBit : Feat n []) = v :=
  rfl

/-- **Theorem 1 of arXiv 2610.25341, recovered as the `L = 1` case of the depth-`L` normal form.**
For `β ≠ 0` and any mask, `S` is the score of a one-layer model with `H` heads iff
`S = c + ∑_{h<H} (A_h·x + b_h)/(C_h·x + d_h)` with each atom admissible. -/
theorem scoreRealizable_one_iff {β : ℝ} (hβ : β ≠ 0) (M : Mask n) (H : ℕ) (S : Cube n → ℝ) :
    ScoreRealizable n β M [H] S ↔
      ∃ (c : ℝ) (A : Fin H → Fin n → ℝ) (b : Fin H → ℝ) (C : Fin H → Fin n → ℝ) (d : Fin H → ℝ),
        (∀ h, Admissible (A h) (b h) (C h) (d h)) ∧
        ∀ x, S x = c + ∑ h, lfAtom (A h) (b h) (C h) (d h) x := by
  rw [scoreRealizable_iff_prog hβ]
  constructor
  · rintro ⟨P, r, c, hS⟩
    refine ⟨c + r (featKeep (featPos (Fin.last n))), _, _, _, _,
      fun h => atom1_admissible (prog1Pi P h) (prog1Kappa P h)
        (fun j => r (featAtom h (featPos j))) (r (featAtom h featBit)), fun x => ?_⟩
    rw [hS x, progScore_one]
    simp only [atom1_eq_lfAtom]
  · rintro ⟨c, A, b, C, d, hadm, hS⟩
    choose π κ ρ δ hatom using fun h => exists_atom1_of_admissible (hadm h)
    let B : Fin H → Matrix (Feat n []) (Feat n []) ℝ := fun h f g =>
      if g = featPos (Fin.last n) then baseElim (π h) (κ h) f else 0
    let r : Feat n [H] → ℝ := fun p =>
      match (p : Option (Fin H) × Feat n []) with
      | (none, _) => 0
      | (some h, f) => baseElim (ρ h) (δ h) f
    refine ⟨(B, ()), r, c, fun x => ?_⟩
    rw [progScore_one, hS x]
    have h1 : r (featKeep (featPos (Fin.last n))) = 0 := rfl
    rw [h1, add_zero]
    congr 1
    refine Finset.sum_congr rfl fun h _ => ?_
    rw [← hatom h x]
    have hπ : prog1Pi (B, ()) h = π h := by
      funext j; simp [prog1Pi, B]
    have hκ : prog1Kappa (B, ()) h = κ h := by
      simp [prog1Kappa, B]
    have hρ : (fun j => r (featAtom h (featPos j))) = ρ h := rfl
    have hδ : r (featAtom h featBit) = δ h := rfl
    rw [hπ, hκ, hρ, hδ]

/-- **The forward half of Theorem 1 holds at each sharpness** (`β = 0` included): a one-layer
score with `H` heads is a constant plus `H` admissible linear-fractional atoms. -/
theorem ScoreRealizable.exists_lf_one {β : ℝ} {M : Mask n} {H : ℕ} {S : Cube n → ℝ}
    (h : ScoreRealizable n β M [H] S) :
    ∃ (c : ℝ) (A : Fin H → Fin n → ℝ) (b : Fin H → ℝ) (C : Fin H → Fin n → ℝ) (d : Fin H → ℝ),
      (∀ h, Admissible (A h) (b h) (C h) (d h)) ∧
      ∀ x, S x = c + ∑ h, lfAtom (A h) (b h) (C h) (d h) x := by
  obtain ⟨P, r, c, -, hS⟩ := h.exists_prog
  refine ⟨c + r (featKeep (featPos (Fin.last n))), _, _, _, _,
    fun h => atom1_admissible (prog1Pi P h) (prog1Kappa P h)
      (fun j => r (featAtom h (featPos j))) (r (featAtom h featBit)), fun x => ?_⟩
  rw [hS x, progScore_one]
  simp only [atom1_eq_lfAtom]

/-! ## `H*_1 = L_frac` -/

/-- **Linear-fractional complexity** `L_frac(f)`: the least number of admissible atoms whose sum plus a
constant represents `f` (`⊤` if none). -/
def Lfrac (f : Cube n → Bool) : ℕ∞ :=
  ⨅ (H : ℕ) (_ : ∃ (c : ℝ) (A : Fin H → Fin n → ℝ) (b : Fin H → ℝ) (C : Fin H → Fin n → ℝ)
      (d : Fin H → ℝ), (∀ h, Admissible (A h) (b h) (C h) (d h)) ∧
      Represents (fun x => c + ∑ h, lfAtom (A h) (b h) (C h) (d h) x) f), (H : ℕ∞)

/-- **`L_frac ≤ H*_1`** at each sharpness (`β = 0` included) and each mask. -/
theorem Lfrac_le_headPerLayer_one (β : ℝ) (M : Mask n) (f : Cube n → Bool) :
    Lfrac f ≤ headPerLayer β M 1 f := by
  refine le_iInf₂ fun H hH => ?_
  obtain ⟨S, hS, hr⟩ := hH
  rw [List.replicate_one] at hS
  obtain ⟨c, A, b, C, d, hadm, hSeq⟩ := hS.exists_lf_one
  refine iInf₂_le H ⟨c, A, b, C, d, hadm, fun x => ?_⟩
  show f x = true ↔ 0 < c + ∑ h, lfAtom (A h) (b h) (C h) (d h) x
  rw [← hSeq x]
  exact hr x

/-- **`H*_1 = L_frac`** at each nonzero sharpness and each mask. -/
theorem headPerLayer_one_eq_Lfrac {β : ℝ} (hβ : β ≠ 0) (M : Mask n) (f : Cube n → Bool) :
    headPerLayer β M 1 f = Lfrac f := by
  have key : ∀ H : ℕ, Realizable n β M (List.replicate 1 H) f ↔
      ∃ (c : ℝ) (A : Fin H → Fin n → ℝ) (b : Fin H → ℝ) (C : Fin H → Fin n → ℝ) (d : Fin H → ℝ),
        (∀ h, Admissible (A h) (b h) (C h) (d h)) ∧
        Represents (fun x => c + ∑ h, lfAtom (A h) (b h) (C h) (d h) x) f := by
    intro H
    rw [List.replicate_one]
    constructor
    · rintro ⟨S, hS, hr⟩
      obtain ⟨c, A, b, C, d, hadm, hSeq⟩ := (scoreRealizable_one_iff hβ M H S).mp hS
      refine ⟨c, A, b, C, d, hadm, fun x => ?_⟩
      show f x = true ↔ 0 < c + ∑ h, lfAtom (A h) (b h) (C h) (d h) x
      rw [← hSeq x]
      exact hr x
    · rintro ⟨c, A, b, C, d, hadm, hr⟩
      exact ⟨_, (scoreRealizable_one_iff hβ M H _).mpr ⟨c, A, b, C, d, hadm, fun x => rfl⟩, hr⟩
  apply le_antisymm
  · exact le_iInf₂ fun H hH => iInf₂_le H ((key H).mpr hH)
  · exact le_iInf₂ fun H hH => iInf₂_le H ((key H).mp hH)

end HeadDepth
