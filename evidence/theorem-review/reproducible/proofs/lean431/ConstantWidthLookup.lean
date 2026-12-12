/-
New direct seven-coordinate realization of the recovered count-and-lookup witness.
Exact real arithmetic; target labels remain in n+1 positional entries.
The coefficients depend on n and beta. No finite-precision or priority claim.
-/
import HeadDepthMarginBridge
import Mathlib.LinearAlgebra.Matrix.Notation

noncomputable section
open Matrix Finset HeadDepth

namespace HeadDepthRefinement.ConstantWidth

lemma sum_fin7 (g : Fin 7 → ℝ) :
    ∑ i, g i = g 0 + (g 1 + (g 2 + (g 3 + (g 4 + (g 5 + g 6))))) := by
  simp [Fin.sum_univ_succ]

def emb (n : ℕ) (nu : Fin (n+1) → ℝ) : Embedding n (Fin 7) where
  tok b := ![bitR b, 0, 0, 0, 0, 0, 0]
  tokQ := 0
  pos j := ![0, 0, (j : ℝ), (j : ℝ)^2, nu j, 1, 0]

lemma emb_input {n : ℕ} (nu : Fin (n+1) → ℝ) (x : Cube n) (j : Fin (n+1)) :
    (emb n nu).input x j = ![tokBit x j, 0, (j : ℝ), (j : ℝ)^2, nu j, 1, 0] := by
  refine Fin.lastCases ?_ (fun i => ?_) j
  · ext c; fin_cases c <;> simp [emb]
  · ext c; fin_cases c <;> simp [emb]

def bottomHead : Head (Fin 7) (Fin 2) where
  WQ := 0
  WK := 0
  WV := !![1,0,0,0,0,0,0; 0,0,0,0,0,0,0]
  WO := !![0,0; 1,0; 0,0; 0,0; 0,0; 0,0; 0,0]

def bottomLayer : Layer (Fin 7) (Fin 2) := ⟨1, fun _ => bottomHead⟩

lemma bottom_out {n : ℕ} (beta : ℝ) (M : Mask n)
    (s : Fin (n+1) → Fin 7 → ℝ) (i : Fin (n+1)) :
    bottomHead.out beta M s i =
      ![0, ∑ j, attnW (M.vis i) (fun _ => 0) j * s j 0, 0,0,0,0,0] := by
  have hz : bottomHead.logit beta s i = (fun _ => 0) := by
    funext j
    simp [Head.logit, bottomHead]
  rw [Head.out, hz]
  ext c
  fin_cases c <;>
    simp [bottomHead, Matrix.mulVec, dotProduct,
      sum_fin7, Fin.sum_univ_two, Finset.sum_apply]

def meanAt {n : ℕ} (M : Mask n) (x : Cube n) (i : Fin (n+1)) : ℝ :=
  ∑ j, attnW (M.vis i) (fun _ => 0) j * tokBit x j

lemma bottom_apply {n : ℕ} (beta : ℝ) (M : Mask n)
    (nu : Fin (n+1) → ℝ) (x : Cube n) (i : Fin (n+1)) :
    bottomLayer.apply beta M ((emb n nu).input x) i =
      ![tokBit x i, meanAt M x i, (i : ℝ), (i : ℝ)^2, nu i, 1, 0] := by
  simp only [Layer.apply, bottomLayer]
  rw [bottom_out, emb_input]
  simp only [emb_input]
  ext c
  fin_cases c <;> simp [meanAt]

lemma mean_query {n : ℕ} (M : Mask n) (x : Cube n) :
    meanAt M x (Fin.last n) = (weight x : ℝ) / (n+1 : ℝ) := by
  unfold meanAt
  rw [attnW_query]
  simp only [TLT.softmax, Real.exp_zero, Finset.sum_const, Finset.card_univ,
    Fintype.card_fin, nsmul_eq_mul, mul_one]
  simp_rw [one_div, ← div_eq_inv_mul]
  rw [← Finset.sum_div, sum_tokBit_eq_weight]
  simp

def topHead (n : ℕ) (beta lam : ℝ) : Head (Fin 7) (Fin 2) where
  WQ := !![0, 2*lam*(n+1)/beta, 0,0,0,0,0;
            0,0,0,0,0,-lam/beta,0]
  WK := !![0,0,1,0,0,0,0; 0,0,0,1,0,0,0]
  WV := !![0,0,0,0,1,0,0; 0,0,0,0,0,0,0]
  WO := !![0,0; 0,0; 0,0; 0,0; 0,0; 0,0; 1,0]

def topLayer (n : ℕ) (beta lam : ℝ) : Layer (Fin 7) (Fin 2) :=
  ⟨1, fun _ => topHead n beta lam⟩

def witness (n : ℕ) (beta lam : ℝ) (nu : Fin (n+1) → ℝ) :
    Model n (Fin 7) (Fin 2) where
  emb := emb n nu
  layers := [topLayer n beta lam, bottomLayer]
  w := ![0,0,0,0,0,0,1]
  τ := 0

@[simp] lemma witness_profile (n : ℕ) (beta lam : ℝ) (nu : Fin (n+1) → ℝ) :
    (witness n beta lam nu).profile = [1,1] := rfl

lemma top_logit {n : ℕ} (beta lam : ℝ)
    (s : Fin (n+1) → Fin 7 → ℝ) (i j : Fin (n+1)) :
    (topHead n beta lam).logit beta s i j =
      beta * (s j 2 * ((2*lam*(n+1)/beta) * s i 1) +
        s j 3 * ((-lam/beta) * s i 5)) := by
  simp [Head.logit, topHead, Matrix.mulVec, dotProduct, sum_fin7, Fin.sum_univ_two]

lemma lookup_logit {n : ℕ} {beta : ℝ} (hbeta : beta ≠ 0) (lam : ℝ)
    (M : Mask n) (nu : Fin (n+1) → ℝ) (x : Cube n) (j : Fin (n+1)) :
    (topHead n beta lam).logit beta
      (bottomLayer.apply beta M ((emb n nu).input x)) (Fin.last n) j =
      lam * (2*(j : ℝ)*(weight x : ℝ) - (j : ℝ)^2) := by
  rw [top_logit]
  simp [bottom_apply, mean_query]
  have hn : (n : ℝ)+1 ≠ 0 := by positivity
  field_simp
  ring

lemma top_out {n : ℕ} (beta lam : ℝ) (M : Mask n)
    (s : Fin (n+1) → Fin 7 → ℝ) (i : Fin (n+1)) :
    (topHead n beta lam).out beta M s i =
      ![0,0,0,0,0,0, ∑ j, attnW (M.vis i)
        ((topHead n beta lam).logit beta s i) j * s j 4] := by
  ext c
  fin_cases c <;>
    simp [topHead, Head.out, Matrix.mulVec, dotProduct,
      sum_fin7, Fin.sum_univ_two, Finset.sum_apply]

lemma witness_score {n : ℕ} {beta : ℝ} (hbeta : beta ≠ 0) (lam : ℝ)
    (M : Mask n) (nu : Fin (n+1) → ℝ) (x : Cube n) :
    (witness n beta lam nu).score beta M x =
      ∑ j, TLT.softmax (fun j : Fin (n+1) =>
        lam * (2*(j : ℝ)*(weight x : ℝ) - (j : ℝ)^2)) j * nu j := by
  have hz : (topHead n beta lam).logit beta
      (bottomLayer.apply beta M ((emb n nu).input x)) (Fin.last n) =
      (fun j : Fin (n+1) => lam * (2*(j : ℝ)*(weight x : ℝ) - (j : ℝ)^2)) := by
    funext j
    exact lookup_logit hbeta lam M nu x j
  simp only [Model.score, witness, run_cons, run_nil]
  change ![0,0,0,0,0,0,1] ⬝ᵥ
    (topLayer n beta lam).apply beta M
      (bottomLayer.apply beta M ((emb n nu).input x)) (Fin.last n) - 0 = _
  rw [Layer.apply]
  simp only [topLayer]
  rw [top_out, hz, attnW_query]
  simp [bottom_apply, dotProduct, sum_fin7]

/-- The direct fixed-width model realizes the same scalar lookup score. -/
theorem witness_score_eq_raw {n : ℕ} {beta : ℝ} (hbeta : beta ≠ 0) (lam : ℝ)
    (M : Mask n) (nu : Fin (n+1) → ℝ) (x : Cube n) :
    (witness n beta lam nu).score beta M x =
      rawLookupScore ⟨weight x, Nat.lt_succ_of_le (weight_le x)⟩ lam nu := by
  rw [witness_score hbeta]
  unfold rawLookupScore
  rw [Finset.sum_div]
  refine sum_congr rfl fun j _ => ?_
  simp only [TLT.softmax]
  ring

/-- A length-independent signed margin, in the literal seven-coordinate model.
This theorem concerns real arithmetic and does not bound parameter norms. -/
theorem witness_margin_two {n : ℕ} {beta : ℝ} (hbeta : beta ≠ 0)
    (M : Mask n) (nu : Fin (n+1) → ℝ)
    (hnu : ∀ j, nu j = 1 ∨ nu j = -1) (x : Cube n) :
    (1/2 : ℝ) < nu ⟨weight x, Nat.lt_succ_of_le (weight_le x)⟩ *
      (witness n beta 2 nu).score beta M x := by
  rw [witness_score_eq_raw hbeta]
  exact rawLookupScore_margin_two _ nu hnu

/-- Every symmetric Boolean function has a two-layer, one-head-per-layer model
with residual dimension seven and head dimension two, and signed margin > 1/2.
The n+1 target-dependent labels are stored in the positional embedding.
Coefficients depend on n and on nonzero beta; no finite-precision claim. -/
theorem symmetric_model_seven {n : ℕ} {f : Cube n → Bool} {F : ℕ → Bool}
    (hf : IsSymm f F) {beta : ℝ} (hbeta : beta ≠ 0) (M : Mask n) :
    ∃ A : Model n (Fin 7) (Fin 2), A.profile = [1,1] ∧
      (∀ x, (1/2 : ℝ) < (if f x then 1 else -1) * A.score beta M x) ∧
      Represents (A.score beta M) f := by
  let nu : Fin (n+1) → ℝ := fun j => if F j then 1 else -1
  have hnu : ∀ j, nu j = 1 ∨ nu j = -1 := by
    intro j
    dsimp only [nu]
    split_ifs <;> simp
  have hm : ∀ x, (1/2 : ℝ) < (if f x then 1 else -1) *
      (witness n beta 2 nu).score beta M x := by
    intro x
    simpa only [nu, hf x] using witness_margin_two hbeta M nu hnu x
  refine ⟨witness n beta 2 nu, rfl, hm, ?_⟩
  intro x
  have hx := hm x
  cases hfx : f x <;> simp [hfx] at hx ⊢ <;> linarith

end HeadDepthRefinement.ConstantWidth

#check HeadDepthRefinement.ConstantWidth.symmetric_model_seven
#print axioms HeadDepthRefinement.ConstantWidth.witness_score_eq_raw
#print axioms HeadDepthRefinement.ConstantWidth.witness_margin_two
#print axioms HeadDepthRefinement.ConstantWidth.symmetric_model_seven
