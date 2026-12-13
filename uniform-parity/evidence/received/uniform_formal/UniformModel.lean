/-
Literal matrix realization of the uniform reciprocal-count/cubic-lookup construction.

The two heads, token embeddings, positional rule, readout and threshold do not
depend on the input length.  The positional rule includes a fixed alternating
parity feature and polynomially growing coordinates.  Arithmetic is exact real.
No MLP, layer normalization, finite-precision guarantee or historical novelty
claim is introduced here.  The module has passed fresh Lean 4.31.0 kernel checking
with warnings treated as errors; the corresponding receipts bind the source hash.
-/
import UniformScalar
import HeadDepth.Model
import Mathlib.LinearAlgebra.Matrix.Notation

noncomputable section
open Matrix Finset HeadDepth

namespace UniformAttention.MatrixModel

lemma sum_fin7 (g : Fin 7 → ℝ) :
    ∑ i, g i = g 0 + (g 1 + (g 2 + (g 3 + (g 4 + (g 5 + g 6))))) := by
  simp [Fin.sum_univ_succ]

/-- One globally fixed positional label rule. -/
def parityLabel (j : ℕ) : ℝ := if Odd j then 1 else -1

/-- One globally fixed positional map, including cubic growth and parity. -/
def position (j : ℕ) : Fin 7 → ℝ :=
  ![0, 0, ((j : ℝ)+1)^2, ((j : ℝ)+1)^3, parityLabel j, 0, 0]

/-- The bit-token embedding is independent of the length. -/
def token (b : Bool) : Fin 7 → ℝ := ![bitR b, 0, 0, 0, 0, 0, 0]

/-- The query is both a marked value and one member of the selected bit class. -/
def queryToken : Fin 7 → ℝ := ![1, 1, 0, 0, 0, 0, 0]

def embedding (n : ℕ) : Embedding n (Fin 7) where
  tok := token
  tokQ := queryToken
  pos j := position j.val

def queryMark {n : ℕ} : Fin (n+1) → ℝ :=
  Fin.lastCases (motive := fun _ => ℝ) 1 (fun _ => 0)

@[simp] lemma queryMark_last (n : ℕ) : queryMark (Fin.last n) = 1 := by
  simp [queryMark]

@[simp] lemma queryMark_castSucc {n : ℕ} (i : Fin n) : queryMark i.castSucc = 0 := by
  simp [queryMark]

def selectedBit {n : ℕ} (x : Cube n) (j : Fin (n+1)) : ℝ :=
  tokBit x j + queryMark j

@[simp] lemma selectedBit_last {n : ℕ} (x : Cube n) :
    selectedBit x (Fin.last n) = 1 := by simp [selectedBit]

@[simp] lemma selectedBit_castSucc {n : ℕ} (x : Cube n) (i : Fin n) :
    selectedBit x i.castSucc = bitR (x i) := by simp [selectedBit]

lemma embedding_input {n : ℕ} (x : Cube n) (j : Fin (n+1)) :
    (embedding n).input x j =
      ![selectedBit x j, queryMark j, ((j : ℝ)+1)^2,
        ((j : ℝ)+1)^3, parityLabel j.val, 0, 0] := by
  refine Fin.lastCases ?_ (fun i => ?_) j
  · ext c; fin_cases c <;> simp [embedding, queryToken, position]
  · ext c; fin_cases c <;> simp [embedding, token, queryToken, position]

/-- Fixed bottom matrices: Q=(8r²,0), K=(b,0), V=(q,0), write t. -/
def bottomHead : Head (Fin 7) (Fin 2) where
  WQ := !![0,0,8,0,0,0,0; 0,0,0,0,0,0,0]
  WK := !![1,0,0,0,0,0,0; 0,0,0,0,0,0,0]
  WV := !![0,1,0,0,0,0,0; 0,0,0,0,0,0,0]
  WO := !![0,0; 0,0; 0,0; 0,0; 0,0; 1,0; 0,0]

def bottomLayer : Layer (Fin 7) (Fin 2) := ⟨1, fun _ => bottomHead⟩

lemma bottom_logit {n : ℕ} (s : Fin (n+1) → Fin 7 → ℝ)
    (i j : Fin (n+1)) :
    bottomHead.logit 1 s i j = 8 * s i 2 * s j 0 := by
  simp [Head.logit, bottomHead, Matrix.mulVec, dotProduct, sum_fin7,
    Fin.sum_univ_two]
  ring

lemma bottom_out {n : ℕ} (M : Mask n) (s : Fin (n+1) → Fin 7 → ℝ)
    (i : Fin (n+1)) :
    bottomHead.out 1 M s i =
      ![0,0,0,0,0, ∑ j, attnW (M.vis i) (bottomHead.logit 1 s i) j * s j 1,0] := by
  ext c
  fin_cases c <;>
    simp [bottomHead, Head.out, Matrix.mulVec, dotProduct,
      sum_fin7, Fin.sum_univ_two, Finset.sum_apply]

def reciprocalAt {n : ℕ} (M : Mask n) (x : Cube n) (i : Fin (n+1)) : ℝ :=
  ∑ j, attnW (M.vis i)
    (fun j => 8 * ((i : ℝ)+1)^2 * selectedBit x j) j * queryMark j

lemma bottom_apply {n : ℕ} (M : Mask n) (x : Cube n) (i : Fin (n+1)) :
    bottomLayer.apply 1 M ((embedding n).input x) i =
      ![selectedBit x i, queryMark i, ((i : ℝ)+1)^2,
        ((i : ℝ)+1)^3, parityLabel i.val, reciprocalAt M x i, 0] := by
  have hz : bottomHead.logit 1 ((embedding n).input x) i =
      (fun j => 8 * ((i : ℝ)+1)^2 * selectedBit x j) := by
    funext j
    rw [bottom_logit]
    simp [embedding_input]
  simp only [Layer.apply, bottomLayer]
  rw [bottom_out, hz, embedding_input]
  simp only [embedding_input]
  ext c
  fin_cases c <;> simp [reciprocalAt]

lemma exp_bitR (L : ℝ) (b : Bool) :
    Real.exp (L * bitR b) = 1 + bitR b * (Real.exp L - 1) := by
  cases b <;> simp

lemma sum_exp_selectedBit {n : ℕ} (x : Cube n) (L : ℝ) :
    ∑ j : Fin (n+1), Real.exp (L * selectedBit x j) =
      ((weight x : ℝ)+1) * Real.exp L + ((n - weight x : ℕ) : ℝ) := by
  rw [Fin.sum_univ_castSucc]
  simp only [selectedBit_last, selectedBit_castSucc, mul_one]
  simp_rw [exp_bitR]
  rw [Finset.sum_add_distrib, ← Finset.sum_mul, sum_bitR_eq_weight]
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
    mul_one]
  rw [Nat.cast_sub (weight_le x)]
  ring

/-- The actual first head produces the stated reciprocal at the query. -/
theorem reciprocal_query {n : ℕ} (M : Mask n) (x : Cube n) :
    reciprocalAt M x (Fin.last n) = uniformReciprocal n (weight x) := by
  unfold reciprocalAt
  rw [attnW_query, Fin.sum_univ_castSucc]
  simp only [queryMark_castSucc, queryMark_last, mul_zero, Finset.sum_const_zero,
    zero_add, mul_one]
  unfold TLT.softmax
  rw [sum_exp_selectedBit]
  simp only [selectedBit_last, mul_one, Fin.val_last]
  unfold uniformReciprocal
  have he : Real.exp (8 * ((n : ℝ)+1)^2) ≠ 0 := Real.exp_ne_zero _
  have hd : ((weight x : ℝ)+1) * Real.exp (8 * ((n : ℝ)+1)^2) +
      ((n - weight x : ℕ) : ℝ) ≠ 0 := by positivity
  have hd' : (weight x : ℝ)+1 + ((n - weight x : ℕ) : ℝ) *
      Real.exp (-8 * ((n : ℝ)+1)^2) ≠ 0 := by positivity
  have hn : -8 * ((n : ℝ)+1)^2 = -(8 * ((n : ℝ)+1)^2) := by ring
  rw [hn, Real.exp_neg] at hd' ⊢
  field_simp

/-- Fixed top matrices: Q=(12q,-8t), K=(r²,r³), V=(nu,0), write out. -/
def topHead : Head (Fin 7) (Fin 2) where
  WQ := !![0,12,0,0,0,0,0; 0,0,0,0,0,-8,0]
  WK := !![0,0,1,0,0,0,0; 0,0,0,1,0,0,0]
  WV := !![0,0,0,0,1,0,0; 0,0,0,0,0,0,0]
  WO := !![0,0; 0,0; 0,0; 0,0; 0,0; 0,0; 1,0]

def topLayer : Layer (Fin 7) (Fin 2) := ⟨1, fun _ => topHead⟩

lemma top_logit {n : ℕ} (s : Fin (n+1) → Fin 7 → ℝ) (i j : Fin (n+1)) :
    topHead.logit 1 s i j = 12 * s i 1 * s j 2 - 8 * s i 5 * s j 3 := by
  simp [Head.logit, topHead, Matrix.mulVec, dotProduct, sum_fin7,
    Fin.sum_univ_two]
  ring

lemma lookup_logit {n : ℕ} (M : Mask n) (x : Cube n) (j : Fin (n+1)) :
    topHead.logit 1 (bottomLayer.apply 1 M ((embedding n).input x))
      (Fin.last n) j = uniformLogit n (weight x) j := by
  rw [top_logit]
  simp [bottom_apply, reciprocal_query, uniformLogit]

lemma top_out {n : ℕ} (M : Mask n) (s : Fin (n+1) → Fin 7 → ℝ)
    (i : Fin (n+1)) :
    topHead.out 1 M s i =
      ![0,0,0,0,0,0, ∑ j, attnW (M.vis i) (topHead.logit 1 s i) j * s j 4] := by
  ext c
  fin_cases c <;>
    simp [topHead, Head.out, Matrix.mulVec, dotProduct,
      sum_fin7, Fin.sum_univ_two, Finset.sum_apply]

/-- Only the finite restriction of the fixed positional map depends on n. -/
def witness (n : ℕ) : Model n (Fin 7) (Fin 2) where
  emb := embedding n
  layers := [topLayer, bottomLayer]
  w := ![0,0,0,0,0,0,1]
  τ := 0

@[simp] lemma witness_profile (n : ℕ) : (witness n).profile = [1,1] := rfl

/-- The layers are literally the same at every input length. -/
theorem witness_layers_uniform (n m : ℕ) : (witness n).layers = (witness m).layers := rfl

theorem witness_score_softmax {n : ℕ} (M : Mask n) (x : Cube n) :
    (witness n).score 1 M x =
      ∑ j : Fin (n+1), TLT.softmax (uniformLogit n (weight x)) j * parityLabel j.val := by
  have hz : topHead.logit 1 (bottomLayer.apply 1 M ((embedding n).input x))
      (Fin.last n) = uniformLogit n (weight x) := by
    funext j
    exact lookup_logit M x j
  simp only [Model.score, witness, run_cons, run_nil]
  change ![0,0,0,0,0,0,1] ⬝ᵥ
    topLayer.apply 1 M (bottomLayer.apply 1 M ((embedding n).input x)) (Fin.last n)
      - 0 = _
  rw [Layer.apply]
  simp only [topLayer]
  rw [top_out, hz, attnW_query]
  simp [bottom_apply, dotProduct, sum_fin7]

/-- Actual matrix execution equals the scalar score analyzed independently. -/
theorem witness_score {n : ℕ} (M : Mask n) (x : Cube n) :
    (witness n).score 1 M x = uniformScalarScore n (weight x) := by
  rw [witness_score_softmax]
  unfold uniformScalarScore uniformTableScore
  rw [Finset.sum_div]
  refine Finset.sum_congr rfl fun j _ => ?_
  simp only [TLT.softmax, parityLabel]
  ring

theorem witness_margin {n : ℕ} (M : Mask n) (x : Cube n) :
    (1/2 : ℝ) < (if Odd (weight x) then (1 : ℝ) else -1) *
      (witness n).score 1 M x := by
  rw [witness_score]
  exact uniformScalarScore_margin (weight_le x)

/-- A fixed two-layer attention-only family represents parity at every length. -/
theorem witness_represents (n : ℕ) (M : Mask n) :
    Represents ((witness n).score 1 M) (fun x => decide (Odd (weight x))) := by
  intro x
  have hm := witness_margin M x
  by_cases ho : Odd (weight x)
  · simp [ho] at hm ⊢
    linarith
  · simp [ho] at hm ⊢
    linarith

/-- In particular, full and causal masks have exactly the same query score. -/
theorem witness_mask_independent {n : ℕ} (M₁ M₂ : Mask n) (x : Cube n) :
    (witness n).score 1 M₁ x = (witness n).score 1 M₂ x := by
  rw [witness_score, witness_score]

end UniformAttention.MatrixModel

#print axioms UniformAttention.MatrixModel.reciprocal_query
#print axioms UniformAttention.MatrixModel.witness_score
#print axioms UniformAttention.MatrixModel.witness_margin
#print axioms UniformAttention.MatrixModel.witness_represents
