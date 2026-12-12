/-
Copyright (c) 2026 Dhruv Gupta. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Dhruv Gupta
-/
import TLT_Proofs.Bridge.Lipschitz.AttentionLipschitzOnBall
import Mathlib.Data.Matrix.Mul
import Mathlib.Data.ENat.Lattice

/-!
# Attention-only transformers on the Boolean cube, at depth `L`

The model of Viswanathan, Dimitrov, Rocca and Sirikonda (*Formally Verified Autoresearch for
Analyzing the Expressivity of Multi-Head Attention*, arXiv 2610.25341), extended along the depth
axis. An input `x ∈ {0,1}^n` is followed by a query token; the sequence positions are
`Fin (n + 1)`, the query is `Fin.last n`, and the query is also the readout position.

* **Embeddings** are additive: position `j < n` carries `e_{x_j} + p_j`, the query carries
  `e_q + p_q` (`Embedding.input`).
* **A head** has query/key/value projections `W_Q, W_K, W_V : ℝ^{κ×ι}` and an output projection
  `W_O : ℝ^{ι×κ}`; at sharpness `β` the logit of key `j` for query `i` is
  `β · ⟨W_K h_j, W_Q h_i⟩`, the weights are the real softmax over the positions visible to `i`
  (`attnW`), and the head returns `W_O ∑_j a_{ij} W_V h_j` (`Head.out`).
* **A layer** is a finite family of heads added to the residual stream (`Layer.apply`); there is
  no MLP and no normalization.
* **A model** is an embedding, a list of layers, a readout vector `w` and a threshold `τ`; its
  score is `⟨w, h_q^{(L)}(x)⟩ − τ` and it represents `f` when `f x = 1 ↔ score x > 0`.

The residual coordinates `ι` (the paper's `d_model`) and head coordinates `κ` (the paper's
`d_head`) are arbitrary finite types, and realizability quantifies over all of them, so head
complexity is a minimum over all dimensions as in the paper. At one layer, sharpness `1` and any
mask, `Model.score` is the paper's score verbatim (`score_singleLayer`); the paper's remark that full
attention and a causal mask expose the query to the same positions is the field
`Mask.query_sees`, and the depth-`L` theory is proved for each mask with that property
(full attention `Mask.full` and causal attention `Mask.causal` included).

## Layer lists

`Model.layers` lists the layers **top first**: `run (Λ :: Λs) = Λ ∘ run Λs`, so the head of the
list is the last layer applied. The *profile* of a model is the list of head counts in the same
order.

## Head complexity: per layer and in total

* `headPerLayer β M L f` (`H*_L`): the least `H` such that some depth-`L` model with exactly `H`
  heads in each layer represents `f`. This is the measure the paper's one-layer `H*` generalizes:
  at depth one the two measures coincide, and `H*_L` is the width of a uniform stack, the
  architectural parameter that is set per layer in practice.
* `headTotal β M L f`: the least total number of heads over depth-`L` models with an arbitrary
  per-layer allocation.

Both are infima in `ℕ∞` (`⊤` when no model of that depth represents `f`). Their relation is
`H*_L ≤ H^tot_L ≤ L · H*_L` (`headPerLayer_le_headTotal`, `headTotal_le_mul_headPerLayer`).

## Corpus binding

The attention weights at a position that sees each key are `TLT.softmax` (`attnW_of_forall`), and
a head with coordinate head space `Fin d` is TLT's single-query attention `TLT.attnVec` of the
scaled scores `TLT.attnScores β⁻¹` (`Head.out_eq_attnVec`), the primitive of the corpus's
attention Lipschitz analysis.
-/

open Matrix

noncomputable section

namespace HeadDepth

/-! ## Inputs -/

/-- The Boolean cube `{0,1}^n`. -/
abbrev Cube (n : ℕ) : Type := Fin n → Bool

/-- The real value `0` or `1` of a bit. -/
def bitR (b : Bool) : ℝ := if b then 1 else 0

@[simp] lemma bitR_true : bitR true = 1 := rfl
@[simp] lemma bitR_false : bitR false = 0 := rfl

lemma bitR_mul_self (b : Bool) : bitR b * bitR b = bitR b := by cases b <;> simp

lemma bitR_nonneg (b : Bool) : 0 ≤ bitR b := by cases b <;> simp

/-- The token bit at a sequence position: `x_i` at position `i < n`, and `0` at the query. -/
def tokBit {n : ℕ} (x : Cube n) : Fin (n + 1) → ℝ :=
  Fin.lastCases (motive := fun _ => ℝ) 0 (fun i => bitR (x i))

@[simp] lemma tokBit_last {n : ℕ} (x : Cube n) : tokBit x (Fin.last n) = 0 := by
  simp [tokBit]

@[simp] lemma tokBit_castSucc {n : ℕ} (x : Cube n) (i : Fin n) :
    tokBit x i.castSucc = bitR (x i) := by
  simp [tokBit]

/-- The Hamming weight `|x|`. -/
def weight {n : ℕ} (x : Cube n) : ℕ := (Finset.univ.filter fun i => x i = true).card

lemma sum_bitR_eq_weight {n : ℕ} (x : Cube n) : ∑ i, bitR (x i) = (weight x : ℝ) := by
  rw [weight, Finset.card_filter, Nat.cast_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  cases x i <;> simp

lemma sum_tokBit_eq_weight {n : ℕ} (x : Cube n) : ∑ j, tokBit x j = (weight x : ℝ) := by
  rw [Fin.sum_univ_castSucc, tokBit_last, add_zero, ← sum_bitR_eq_weight]
  simp

lemma weight_le {n : ℕ} (x : Cube n) : weight x ≤ n := by
  unfold weight
  calc _ ≤ (Finset.univ : Finset (Fin n)).card := Finset.card_filter_le _ _
    _ = n := by simp

/-! ## Attention masks -/

/-- An attention mask on the `n + 1` positions: `vis i j` says that query position `i` may attend
to key position `j`. The readout (query) position sees each position, as in the paper's
one-layer model. -/
structure Mask (n : ℕ) where
  /-- `vis i j`: position `i` attends to position `j`. -/
  vis : Fin (n + 1) → Fin (n + 1) → Bool
  /-- The readout position sees each position. -/
  query_sees : ∀ j, vis (Fin.last n) j = true

/-- Full (bidirectional) attention. -/
def Mask.full (n : ℕ) : Mask n := ⟨fun _ _ => true, fun _ => rfl⟩

/-- Causal attention: position `i` attends to the positions `j ≤ i`; the query is last. -/
def Mask.causal (n : ℕ) : Mask n :=
  ⟨fun i j => decide (j ≤ i), fun j => by simp [Fin.le_last]⟩

/-- The masked real softmax: the weight that a query with visible set `v` puts on key `j`, given
the logits `z`. -/
def attnW {N : ℕ} (v : Fin N → Bool) (z : Fin N → ℝ) (j : Fin N) : ℝ :=
  if v j then Real.exp (z j) / ∑ r, (if v r then Real.exp (z r) else 0) else 0

/-- At a position that sees each key, the masked weights are the corpus softmax `TLT.softmax`. -/
lemma attnW_of_forall {N : ℕ} {v : Fin N → Bool} (hv : ∀ j, v j = true) (z : Fin N → ℝ) :
    attnW v z = TLT.softmax z := by
  funext j
  simp [attnW, TLT.softmax, hv]

lemma attnW_query {n : ℕ} (M : Mask n) (z : Fin (n + 1) → ℝ) :
    attnW (M.vis (Fin.last n)) z = TLT.softmax z :=
  attnW_of_forall M.query_sees z

/-! ## Heads, layers, models -/

/-- An attention head: query, key and value projections `ι → κ` and an output projection
`κ → ι` (as matrices; `κ` is the head space). -/
structure Head (ι κ : Type) where
  /-- Query projection. -/
  WQ : Matrix κ ι ℝ
  /-- Key projection. -/
  WK : Matrix κ ι ℝ
  /-- Value projection. -/
  WV : Matrix κ ι ℝ
  /-- Output projection. -/
  WO : Matrix ι κ ℝ

/-- A layer: `H` heads acting in parallel on the residual stream. -/
structure Layer (ι κ : Type) where
  /-- The number of heads. -/
  H : ℕ
  /-- The heads. -/
  head : Fin H → Head ι κ

/-- Additive token and positional embeddings: `e_0, e_1` for the bits, `e_q` for the query token,
and one positional vector per position. -/
structure Embedding (n : ℕ) (ι : Type) where
  /-- Token embedding of a bit. -/
  tok : Bool → ι → ℝ
  /-- Token embedding of the query token. -/
  tokQ : ι → ℝ
  /-- Positional embeddings. -/
  pos : Fin (n + 1) → ι → ℝ

/-- The embedded input sequence: `e_{x_j} + p_j` at bit positions and `e_q + p_q` at the query. -/
def Embedding.input {n : ℕ} {ι : Type} (E : Embedding n ι) (x : Cube n) (j : Fin (n + 1)) :
    ι → ℝ :=
  Fin.lastCases (motive := fun _ => ι → ℝ) E.tokQ (fun i => E.tok (x i)) j + E.pos j

@[simp] lemma Embedding.input_last {n : ℕ} {ι : Type} (E : Embedding n ι) (x : Cube n) :
    E.input x (Fin.last n) = E.tokQ + E.pos (Fin.last n) := by
  simp [Embedding.input]

@[simp] lemma Embedding.input_castSucc {n : ℕ} {ι : Type} (E : Embedding n ι) (x : Cube n)
    (i : Fin n) : E.input x i.castSucc = E.tok (x i) + E.pos i.castSucc := by
  simp [Embedding.input]

variable {n : ℕ} {ι κ : Type} [Fintype ι] [Fintype κ]

/-- The logit of key `j` for query `i` at sharpness `β`: `β · ⟨W_K h_j, W_Q h_i⟩`. -/
def Head.logit (A : Head ι κ) (β : ℝ) (s : Fin (n + 1) → ι → ℝ) (i j : Fin (n + 1)) : ℝ :=
  β * ((A.WK *ᵥ s j) ⬝ᵥ (A.WQ *ᵥ s i))

/-- The output of a head at position `i`: `W_O ∑_j a_{ij} W_V h_j`, with `a_{i·}` the masked
softmax of the logits. -/
def Head.out (A : Head ι κ) (β : ℝ) (M : Mask n) (s : Fin (n + 1) → ι → ℝ) (i : Fin (n + 1)) :
    ι → ℝ :=
  A.WO *ᵥ ∑ j, attnW (M.vis i) (A.logit β s i) j • (A.WV *ᵥ s j)

/-- A layer with its residual connection: `h_i ↦ h_i + ∑_h head_h(h)_i`. -/
def Layer.apply (Λ : Layer ι κ) (β : ℝ) (M : Mask n) (s : Fin (n + 1) → ι → ℝ) :
    Fin (n + 1) → ι → ℝ :=
  fun i => s i + ∑ h, (Λ.head h).out β M s i

/-- Run a stack of layers, listed top first. -/
def run (β : ℝ) (M : Mask n) : List (Layer ι κ) → (Fin (n + 1) → ι → ℝ) → Fin (n + 1) → ι → ℝ
  | [], s => s
  | Λ :: Λs, s => Λ.apply β M (run β M Λs s)

@[simp] lemma run_nil (β : ℝ) (M : Mask n) (s : Fin (n + 1) → ι → ℝ) :
    run β M ([] : List (Layer ι κ)) s = s := rfl

@[simp] lemma run_cons (β : ℝ) (M : Mask n) (Λ : Layer ι κ) (Λs : List (Layer ι κ))
    (s : Fin (n + 1) → ι → ℝ) : run β M (Λ :: Λs) s = Λ.apply β M (run β M Λs s) := rfl

/-- A depth-`L` attention-only transformer with query-token readout and a linear threshold. -/
structure Model (n : ℕ) (ι κ : Type) where
  /-- Token and positional embeddings. -/
  emb : Embedding n ι
  /-- The layers, top first. -/
  layers : List (Layer ι κ)
  /-- Readout vector. -/
  w : ι → ℝ
  /-- Threshold. -/
  τ : ℝ

/-- The score `⟨w, h_q^{(L)}(x)⟩ − τ` read at the query position. -/
def Model.score (A : Model n ι κ) (β : ℝ) (M : Mask n) (x : Cube n) : ℝ :=
  A.w ⬝ᵥ run β M A.layers (A.emb.input x) (Fin.last n) - A.τ

/-- The head counts of the layers, top first. -/
def Model.profile (A : Model n ι κ) : List ℕ := A.layers.map Layer.H

/-- **The paper's one-layer score, verbatim.** For a single layer, the score is
`⟨w, u_q + ∑_h W_O^h ∑_j a_j^h W_V^h u_j⟩ − τ` with `a^h` the softmax of
`β·⟨W_K^h u_j, W_Q^h u_q⟩` over all positions (the query sees each position); at `β = 1` this is the
model of arXiv 2610.25341, §2. -/
lemma score_singleLayer (E : Embedding n ι) (Λ : Layer ι κ) (w : ι → ℝ) (τ β : ℝ) (M : Mask n)
    (x : Cube n) :
    (Model.mk E [Λ] w τ).score β M x
      = w ⬝ᵥ (E.input x (Fin.last n) + ∑ h, (Λ.head h).WO *ᵥ
          ∑ j, TLT.softmax (fun j => β * (((Λ.head h).WK *ᵥ E.input x j) ⬝ᵥ
              ((Λ.head h).WQ *ᵥ E.input x (Fin.last n)))) j
            • ((Λ.head h).WV *ᵥ E.input x j)) - τ := by
  simp only [Model.score, run_cons, run_nil, Layer.apply, Head.out, attnW_query]
  rfl

/-- **Corpus binding.** A head whose head space is `Fin d`, read at a position that sees each key,
is the output projection of TLT's single-query attention `TLT.attnVec` applied to the scaled scores
`TLT.attnScores β⁻¹` of the projected query and keys. -/
lemma Head.out_eq_attnVec {d : ℕ} (A : Head ι (Fin d)) (β : ℝ) (M : Mask n)
    (s : Fin (n + 1) → ι → ℝ) (i : Fin (n + 1)) (hi : ∀ j, M.vis i j = true) :
    A.out β M s i = A.WO *ᵥ TLT.attnVec (TLT.attnScores β⁻¹ (A.WQ *ᵥ s i) (fun j => A.WK *ᵥ s j))
      (fun j => A.WV *ᵥ s j) := by
  have hlog : A.logit β s i = TLT.attnScores β⁻¹ (A.WQ *ᵥ s i) (fun j => A.WK *ᵥ s j) := by
    funext j
    simp only [Head.logit, TLT.attnScores, dotProduct, div_inv_eq_mul]
    rw [mul_comm β]
    congr 1
    exact Finset.sum_congr rfl fun e _ => mul_comm _ _
  rw [Head.out, attnW_of_forall hi, hlog, TLT.attnVec_eq_sum_smul]

/-! ## Realizability and head complexity -/

/-- `S` is the score function of some model with head profile `hs` (top first), at sharpness `β`
and mask `M`, with arbitrary finite residual and head dimensions. -/
def ScoreRealizable (n : ℕ) (β : ℝ) (M : Mask n) (hs : List ℕ) (S : Cube n → ℝ) : Prop :=
  ∃ (ι κ : Type) (_ : Fintype ι) (_ : Fintype κ) (A : Model n ι κ),
    A.profile = hs ∧ ∀ x, A.score β M x = S x

/-- A score function `S` represents `f` exactly: `f x = 1 ↔ S x > 0` (strict, as in the paper). -/
def Represents {n : ℕ} (S : Cube n → ℝ) (f : Cube n → Bool) : Prop :=
  ∀ x, f x = true ↔ 0 < S x

/-- `f` is represented by some model with head profile `hs`. -/
def Realizable (n : ℕ) (β : ℝ) (M : Mask n) (hs : List ℕ) (f : Cube n → Bool) : Prop :=
  ∃ S, ScoreRealizable n β M hs S ∧ Represents S f

/-- **Head complexity per layer, `H*_L(f)`**: the least `H` such that a depth-`L` model with `H`
heads in each layer represents `f` (`⊤` if none does). -/
def headPerLayer (β : ℝ) (M : Mask n) (L : ℕ) (f : Cube n → Bool) : ℕ∞ :=
  ⨅ (H : ℕ) (_ : Realizable n β M (List.replicate L H) f), (H : ℕ∞)

/-- **Total head complexity, `H^tot_L(f)`**: the least total head count of a depth-`L` model
representing `f`, over all allocations of heads to layers (`⊤` if none). -/
def headTotal (β : ℝ) (M : Mask n) (L : ℕ) (f : Cube n → Bool) : ℕ∞ :=
  ⨅ (hs : List ℕ) (_ : hs.length = L ∧ Realizable n β M hs f), (hs.sum : ℕ∞)

lemma headPerLayer_le {β : ℝ} {M : Mask n} {L H : ℕ} {f : Cube n → Bool}
    (h : Realizable n β M (List.replicate L H) f) : headPerLayer β M L f ≤ H :=
  iInf₂_le H h

lemma le_headPerLayer {β : ℝ} {M : Mask n} {L : ℕ} {f : Cube n → Bool} {m : ℕ∞}
    (h : ∀ H : ℕ, Realizable n β M (List.replicate L H) f → m ≤ H) : m ≤ headPerLayer β M L f :=
  le_iInf₂ h

lemma headTotal_le {β : ℝ} {M : Mask n} {L : ℕ} {f : Cube n → Bool} {hs : List ℕ}
    (hl : hs.length = L) (h : Realizable n β M hs f) : headTotal β M L f ≤ hs.sum :=
  iInf₂_le hs ⟨hl, h⟩

lemma le_headTotal {β : ℝ} {M : Mask n} {L : ℕ} {f : Cube n → Bool} {m : ℕ∞}
    (h : ∀ hs : List ℕ, hs.length = L → Realizable n β M hs f → m ≤ hs.sum) :
    m ≤ headTotal β M L f :=
  le_iInf₂ fun hs hh => h hs hh.1 hh.2

/-! ## Inert layers and heads -/

/-- The head with all projections zero. -/
def Head.zero : Head ι κ := ⟨0, 0, 0, 0⟩

@[simp] lemma Head.zero_out (β : ℝ) (M : Mask n) (s : Fin (n + 1) → ι → ℝ) (i : Fin (n + 1)) :
    (Head.zero : Head ι κ).out β M s i = 0 := by
  simp [Head.out, Head.zero]

/-- A layer of `H` zero heads. -/
def Layer.zero (H : ℕ) : Layer ι κ := ⟨H, fun _ => Head.zero⟩

@[simp] lemma Layer.zero_apply (H : ℕ) (β : ℝ) (M : Mask n) (s : Fin (n + 1) → ι → ℝ) :
    (Layer.zero H : Layer ι κ).apply β M s = s := by
  funext i
  simp [Layer.apply, Layer.zero]

/-- A layer without heads is the identity. -/
lemma Layer.apply_of_H_eq_zero (Λ : Layer ι κ) (hΛ : Λ.H = 0) (β : ℝ) (M : Mask n)
    (s : Fin (n + 1) → ι → ℝ) : Λ.apply β M s = s := by
  funext i
  have : ∑ h, (Λ.head h).out β M s i = 0 :=
    Finset.sum_eq_zero fun h _ => absurd h.2 (by omega)
  simp [Layer.apply, this]

/-- Pad a layer with `m` zero heads. -/
def Layer.pad (Λ : Layer ι κ) (m : ℕ) : Layer ι κ :=
  ⟨Λ.H + m, Fin.addCases Λ.head fun _ => Head.zero⟩

omit [Fintype ι] [Fintype κ] in
@[simp] lemma Layer.pad_H (Λ : Layer ι κ) (m : ℕ) : (Λ.pad m).H = Λ.H + m := rfl

@[simp] lemma Layer.pad_apply (Λ : Layer ι κ) (m : ℕ) (β : ℝ) (M : Mask n)
    (s : Fin (n + 1) → ι → ℝ) : (Λ.pad m).apply β M s = Λ.apply β M s := by
  funext i
  show s i + ∑ h : Fin (Λ.H + m),
      (Fin.addCases Λ.head (fun _ => Head.zero) h : Head ι κ).out β M s i = _
  rw [Fin.sum_univ_add]
  simp [Layer.apply]

/-- Removing the layers without heads does not change the run. -/
lemma run_filter (β : ℝ) (M : Mask n) (Λs : List (Layer ι κ)) (s : Fin (n + 1) → ι → ℝ) :
    run β M (Λs.filter fun Λ => Λ.H ≠ 0) s = run β M Λs s := by
  induction Λs with
  | nil => rfl
  | cons Λ Λs ih =>
      by_cases hΛ : Λ.H = 0
      · rw [List.filter_cons_of_neg (by simpa using hΛ), ih, run_cons,
          Layer.apply_of_H_eq_zero Λ hΛ]
      · rw [List.filter_cons_of_pos (by simpa using hΛ), run_cons, run_cons, ih]

/-! ## Moves on realizability -/

/-- A model whose layers all lack heads has a constant score. -/
lemma Model.score_const_of_profile (A : Model n ι κ) (hA : ∀ h ∈ A.profile, h = 0) (β : ℝ)
    (M : Mask n) (x y : Cube n) : A.score β M x = A.score β M y := by
  have hrun : ∀ (Λs : List (Layer ι κ)), (∀ h ∈ Λs.map Layer.H, h = 0) →
      ∀ s : Fin (n + 1) → ι → ℝ, run β M Λs s = s := by
    intro Λs
    induction Λs with
    | nil => intro _ s; rfl
    | cons Λ Λs ih =>
        intro hΛs s
        have h0 : Λ.H = 0 := hΛs _ (List.mem_cons_self ..)
        rw [run_cons, ih (fun h hh => hΛs h (List.mem_cons_of_mem _ hh)),
          Layer.apply_of_H_eq_zero Λ h0]
  simp only [Model.score, hrun A.layers hA, Embedding.input_last]

/-- Prepending (on top) a layer of `H` zero heads preserves score realizability. -/
lemma ScoreRealizable.cons_zero {β : ℝ} {M : Mask n} {hs : List ℕ} {S : Cube n → ℝ}
    (h : ScoreRealizable n β M hs S) (H : ℕ) : ScoreRealizable n β M (H :: hs) S := by
  obtain ⟨ι, κ, _, _, A, hp, hS⟩ := h
  refine ⟨ι, κ, inferInstance, inferInstance, ⟨A.emb, Layer.zero H :: A.layers, A.w, A.τ⟩,
    ?_, fun x => ?_⟩
  · simp [Model.profile, ← hp, Layer.zero]
  · rw [← hS x]
    simp [Model.score]

lemma Realizable.cons_zero {β : ℝ} {M : Mask n} {hs : List ℕ} {f : Cube n → Bool}
    (h : Realizable n β M hs f) (H : ℕ) : Realizable n β M (H :: hs) f := by
  obtain ⟨S, hS, hr⟩ := h
  exact ⟨S, hS.cons_zero H, hr⟩

/-- Padding each layer with zero heads preserves score realizability: if the profile `hs'` is
pointwise at least `hs`, each score realizable with `hs` is realizable with `hs'`. -/
lemma ScoreRealizable.pad {β : ℝ} {M : Mask n} {hs hs' : List ℕ} {S : Cube n → ℝ}
    (h : ScoreRealizable n β M hs S) (hle : List.Forall₂ (· ≤ ·) hs hs') :
    ScoreRealizable n β M hs' S := by
  obtain ⟨ι, κ, _, _, A, hp, hS⟩ := h
  -- pad the layers one by one
  have key : ∀ (Λs : List (Layer ι κ)) (hs' : List ℕ),
      List.Forall₂ (· ≤ ·) (Λs.map Layer.H) hs' →
      ∃ Λs' : List (Layer ι κ), Λs'.map Layer.H = hs' ∧
        ∀ s : Fin (n + 1) → ι → ℝ, run β M Λs' s = run β M Λs s := by
    intro Λs
    induction Λs with
    | nil =>
        intro hs' h
        rw [List.map_nil, List.forall₂_nil_left_iff] at h
        exact ⟨[], by simp [h], fun _ => rfl⟩
    | cons Λ Λs ih =>
        intro hs' h
        rw [List.map_cons] at h
        obtain ⟨b, l, hb, hl, rfl⟩ := List.forall₂_cons_left_iff.mp h
        obtain ⟨Λs', hΛs', hrun⟩ := ih l hl
        refine ⟨Λ.pad (b - Λ.H) :: Λs', ?_, fun s => ?_⟩
        · simp only [List.map_cons, Layer.pad_H, hΛs']
          congr 1
          omega
        · rw [run_cons, run_cons, Layer.pad_apply, hrun]
  obtain ⟨Λs', hΛs', hrun⟩ := key A.layers hs' (by rw [← hp] at hle; exact hle)
  exact ⟨ι, κ, inferInstance, inferInstance, ⟨A.emb, Λs', A.w, A.τ⟩, hΛs', fun x => by
    rw [← hS x]; simp only [Model.score, hrun]⟩

lemma Realizable.pad {β : ℝ} {M : Mask n} {hs hs' : List ℕ} {f : Cube n → Bool}
    (h : Realizable n β M hs f) (hle : List.Forall₂ (· ≤ ·) hs hs') : Realizable n β M hs' f := by
  obtain ⟨S, hS, hr⟩ := h
  exact ⟨S, hS.pad hle, hr⟩

/-- Deleting the layers without heads preserves score realizability. -/
lemma ScoreRealizable.filter {β : ℝ} {M : Mask n} {hs : List ℕ} {S : Cube n → ℝ}
    (h : ScoreRealizable n β M hs S) : ScoreRealizable n β M (hs.filter fun k => k ≠ 0) S := by
  obtain ⟨ι, κ, _, _, A, hp, hS⟩ := h
  refine ⟨ι, κ, inferInstance, inferInstance,
    ⟨A.emb, A.layers.filter fun Λ => Λ.H ≠ 0, A.w, A.τ⟩, ?_, fun x => ?_⟩
  · rw [Model.profile, ← hp, Model.profile, List.filter_map]
    rfl
  · rw [← hS x]
    simp only [Model.score, run_filter]

lemma Realizable.filter {β : ℝ} {M : Mask n} {hs : List ℕ} {f : Cube n → Bool}
    (h : Realizable n β M hs f) : Realizable n β M (hs.filter fun k => k ≠ 0) f := by
  obtain ⟨S, hS, hr⟩ := h
  exact ⟨S, hS.filter, hr⟩

/-- Constant functions are realizable with each head profile (zero heads, constant readout). -/
lemma realizable_const (β : ℝ) (M : Mask n) (hs : List ℕ) (b : Bool) :
    Realizable n β M hs (fun _ => b) := by
  refine ⟨fun _ => if b then 1 else -1, ?_, fun x => by cases b <;> simp⟩
  refine ⟨Unit, Unit, inferInstance, inferInstance,
    ⟨⟨fun _ _ => 0, fun _ => 0, fun _ _ => 0⟩, hs.map Layer.zero, 0,
      if b then -1 else 1⟩, ?_, fun x => ?_⟩
  · simp [Model.profile, Function.comp_def, Layer.zero]
  · cases b <;> simp [Model.score]

/-- A function represented by a model whose layers all lack heads is constant. -/
lemma Realizable.const_of_profile {β : ℝ} {M : Mask n} {hs : List ℕ} {f : Cube n → Bool}
    (h : Realizable n β M hs f) (hz : ∀ k ∈ hs, k = 0) (x y : Cube n) : f x = f y := by
  obtain ⟨S, ⟨ι, κ, _, _, A, hp, hS⟩, hr⟩ := h
  have hxy : S x = S y := by
    rw [← hS x, ← hS y]
    exact A.score_const_of_profile (hp ▸ hz) β M x y
  have hx := hr x
  have hy := hr y
  rw [hxy] at hx
  exact Bool.eq_iff_iff.mpr (hx.trans hy.symm)

/-! ## Monotonicity in depth and width; the two measures -/

lemma replicate_forall₂_le {L H H' : ℕ} (h : H ≤ H') :
    List.Forall₂ (· ≤ ·) (List.replicate L H) (List.replicate L H') := by
  induction L with
  | zero => exact List.Forall₂.nil
  | succ L ih => exact List.Forall₂.cons h ih

/-- **Width monotonicity.** More heads per layer do not hurt. -/
lemma Realizable.mono_width {β : ℝ} {M : Mask n} {L H H' : ℕ} {f : Cube n → Bool}
    (h : Realizable n β M (List.replicate L H) f) (hH : H ≤ H') :
    Realizable n β M (List.replicate L H') f :=
  h.pad (replicate_forall₂_le hH)

/-- **Depth monotonicity of realizability.** A depth-`L` model with `H` heads per layer is a
depth-`(L+1)` model with `H` heads per layer (an inert layer on top). -/
lemma Realizable.succ_depth {β : ℝ} {M : Mask n} {L H : ℕ} {f : Cube n → Bool}
    (h : Realizable n β M (List.replicate L H) f) :
    Realizable n β M (List.replicate (L + 1) H) f := by
  rw [List.replicate_succ]
  exact h.cons_zero H

/-- **`H*_{L+1}(f) ≤ H*_L(f)`** for all `f`, `L`, `β`, masks. -/
theorem headPerLayer_succ_le (β : ℝ) (M : Mask n) (L : ℕ) (f : Cube n → Bool) :
    headPerLayer β M (L + 1) f ≤ headPerLayer β M L f :=
  le_headPerLayer fun _ hH => headPerLayer_le hH.succ_depth

/-- **`H^tot_{L+1}(f) ≤ H^tot_L(f)`** (an inert layer with no heads on top). -/
theorem headTotal_succ_le (β : ℝ) (M : Mask n) (L : ℕ) (f : Cube n → Bool) :
    headTotal β M (L + 1) f ≤ headTotal β M L f :=
  le_headTotal fun hs hl hr => by
    have := headTotal_le (L := L + 1) (by simp [hl]) (hr.cons_zero 0)
    simpa using this

lemma forall₂_le_replicate (hs : List ℕ) (T : ℕ) (h : ∀ k ∈ hs, k ≤ T) :
    List.Forall₂ (· ≤ ·) hs (List.replicate hs.length T) := by
  induction hs with
  | nil => exact List.Forall₂.nil
  | cons k hs ih =>
      rw [List.length_cons, List.replicate_succ]
      exact List.Forall₂.cons (h k (List.mem_cons_self ..))
        (ih fun j hj => h j (List.mem_cons_of_mem _ hj))

/-- **`H*_L ≤ H^tot_L`**: pad each layer up to the total head count. -/
theorem headPerLayer_le_headTotal (β : ℝ) (M : Mask n) (L : ℕ) (f : Cube n → Bool) :
    headPerLayer β M L f ≤ headTotal β M L f := by
  refine le_headTotal fun hs hl hr => headPerLayer_le ?_
  subst hl
  exact hr.pad (forall₂_le_replicate hs hs.sum fun k hk => List.le_sum_of_mem hk)

/-- **`H^tot_L ≤ L · H*_L`** for `L ≠ 0`: a uniform stack with `H` heads per layer has `L·H`
heads. (At `L = 0` both measures are `0` or `⊤` and coincide, `headTotal_zero`; the product form
fails there only because `0 · ⊤ = 0` in `ℕ∞`.) -/
theorem headTotal_le_mul_headPerLayer (β : ℝ) (M : Mask n) {L : ℕ} (hL : L ≠ 0)
    (f : Cube n → Bool) : headTotal β M L f ≤ L * headPerLayer β M L f := by
  have hL' : (L : ℕ∞) ≠ 0 := by exact_mod_cast hL
  rw [headPerLayer, ENat.mul_iInf_of_ne hL']
  refine le_iInf fun H => ?_
  rw [ENat.mul_iInf_of_ne hL']
  refine le_iInf fun hH => ?_
  have := headTotal_le List.length_replicate hH
  simpa [List.sum_replicate, nsmul_eq_mul] using this

/-- At depth `0` the two measures coincide. -/
theorem headTotal_zero (β : ℝ) (M : Mask n) (f : Cube n → Bool) :
    headTotal β M 0 f = headPerLayer β M 0 f := by
  refine le_antisymm ?_ (headPerLayer_le_headTotal β M 0 f)
  refine le_headPerLayer fun H hH => ?_
  have := headTotal_le (L := 0) (hs := []) rfl (by simpa using hH)
  exact this.trans (by simp)

end HeadDepth
