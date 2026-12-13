/-
Copyright (c) 2026 Dhruv Gupta. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Dhruv Gupta
-/
import HeadDepth.Model

/-!
# The canonical atom grammar at depth `L` (the depth-`L` normal form)

The one-layer normal form of arXiv 2610.25341 (Theorem 1) says that each head contributes one
linear-fractional atom and that any `H` atoms are realized jointly by `H` heads. This file proves
the depth-`L` normal form: **a score is realizable by a depth-`L` model with head profile `hs` if and
only if it is a constant plus a linear readout of the query's features in the canonical atom
grammar with profile `hs`** (`scoreRealizable_iff_prog`).

## The grammar

* **Base features** (`Feat0`, `psi0`): at position `j`, the one-hot indicators of the position and
  the token bit (`x_j` at bit positions, `0` at the query).
* **An atom** at a layer is a bilinear form `B` on the current feature space. At position `i` it
  returns the attention average, over the positions `j` visible to `i`, of the *whole* current
  feature vector at `j`, with weights the masked softmax of `ψ_j ⬝ᵥ B ψ_i`.
* **A layer of size `H`** appends `H` such averages to the feature vector:
  `Feat (H :: hs) = Option (Fin H) × Feat hs`, where `(none, f)` keeps feature `f` and `(some h, f)`
  is the `h`-th atom's average of feature `f` (`psi`).
* **A program** (`Prog`) is one family of bilinear forms per layer; its score is
  `r ⬝ᵥ ψ_q + c` for a readout `r` and constant `c`.

Feature indices are virtual-head paths: a feature at depth `L` records, layer by layer, which
head (if any) averaged it, then a base feature. The grammar has no embeddings, no value or output
projections and no dimensions: the theorem says these carry no expressive power beyond the
bilinear query–key forms on canonical features and a final linear readout. Value projections are
absorbed because each atom averages the full feature vector; embeddings because the base
features are canonical; dimensions because the residual stream of the realizing model is the
feature space itself.

## Results

* `exists_prog_of_layers`: each stack of layers, at each sharpness `β`, has its residual stream
  equal to a fixed linear image of grammar features (forward direction, with the bilinear forms
  `β · (W_K C)ᵀ (W_Q C)`).
* `exists_layers_of_prog`: each program is realized exactly, on any injectively indexed residual
  stream, by a model with the same profile (converse, `β ≠ 0`).
* `scoreRealizable_iff_prog`: the normal form.
* `scoreRealizable_congr_beta`, `realizable_congr_beta`, `headPerLayer_congr_beta`,
  `headTotal_congr_beta`: the realizable classes, hence both head complexities, are the same at all
  nonzero sharpnesses.
* `ScoreRealizable.isAffine_of_beta_zero`: at `β = 0` each realizable score is an affine function
  of the bits, at all depths and widths.

The one-layer specialization, with atoms in closed linear-fractional form, is
`HeadDepth.LinearFractional`.
-/

open Matrix

noncomputable section

namespace HeadDepth

variable {n : ℕ}

/-! ## Features -/

/-- Base feature indices: one-hot position indicators and the token bit. -/
abbrev Feat0 (n : ℕ) : Type := Fin (n + 1) ⊕ Unit

/-- Base features at position `j`: the indicator of `j` and the token bit of `j`. -/
def psi0 (x : Cube n) (j : Fin (n + 1)) : Feat0 n → ℝ
  | Sum.inl r => if r = j then 1 else 0
  | Sum.inr _ => tokBit x j

/-- Feature indices after the layers with head counts `hs` (top first): virtual-head paths. -/
def Feat (n : ℕ) : List ℕ → Type
  | [] => Feat0 n
  | H :: hs => Option (Fin H) × Feat n hs

instance instFintypeFeat : (hs : List ℕ) → Fintype (Feat n hs)
  | [] => (inferInstance : Fintype (Feat0 n))
  | H :: hs => letI := instFintypeFeat hs; (inferInstance : Fintype (Option (Fin H) × Feat n hs))

instance instDecidableEqFeat : (hs : List ℕ) → DecidableEq (Feat n hs)
  | [] => (inferInstance : DecidableEq (Feat0 n))
  | H :: hs => letI := instDecidableEqFeat hs
      (inferInstance : DecidableEq (Option (Fin H) × Feat n hs))

/-- The base feature "position `r`". -/
def featPos (r : Fin (n + 1)) : Feat n [] := Sum.inl r

/-- The base feature "token bit". -/
def featBit : Feat n [] := Sum.inr ()

/-- The feature `f` kept through a layer with `H` atoms. -/
def featKeep {H : ℕ} {hs : List ℕ} (f : Feat n hs) : Feat n (H :: hs) :=
  ((none, f) : Option (Fin H) × Feat n hs)

/-- The average of feature `f` under atom `h` of a layer. -/
def featAtom {H : ℕ} {hs : List ℕ} (h : Fin H) (f : Feat n hs) : Feat n (H :: hs) :=
  ((some h, f) : Option (Fin H) × Feat n hs)

lemma featKeep_injective {H : ℕ} {hs : List ℕ} :
    Function.Injective (featKeep : Feat n hs → Feat n (H :: hs)) := fun f g hfg => by
  have : ((none, f) : Option (Fin H) × Feat n hs) = (none, g) := hfg
  exact (Prod.mk.inj this).2

/-- Sums over the base feature index. -/
lemma sum_feat_nil (g : Feat n [] → ℝ) :
    ∑ p, g p = ∑ r, g (featPos r) + g featBit := by
  change ∑ p : Fin (n + 1) ⊕ Unit, g p = _
  rw [Fintype.sum_sum_type]
  simp [featPos, featBit]

/-- Sums over a layer's feature index split into kept features and the atoms' averages. -/
lemma sum_feat_cons {H : ℕ} {hs : List ℕ} (g : Feat n (H :: hs) → ℝ) :
    ∑ p, g p = ∑ f : Feat n hs, g (featKeep f) + ∑ h : Fin H, ∑ f : Feat n hs, g (featAtom h f) := by
  change ∑ p : Option (Fin H) × Feat n hs, g p = _
  rw [Fintype.sum_prod_type, Fintype.sum_option]
  rfl

/-- A program: one family of bilinear query–key forms per layer (top first). -/
def Prog (n : ℕ) : List ℕ → Type
  | [] => PUnit
  | H :: hs => (Fin H → Matrix (Feat n hs) (Feat n hs) ℝ) × Prog n hs

/-- The bilinear score `u ⬝ᵥ B v` of a key feature vector `u` against a query feature vector `v`. -/
def bil {F : Type} [Fintype F] (B : Matrix F F ℝ) (u v : F → ℝ) : ℝ := u ⬝ᵥ (B *ᵥ v)

/-- The feature vector of a program at position `i` on input `x`. -/
def psi (M : Mask n) : (hs : List ℕ) → Prog n hs → Cube n → Fin (n + 1) → Feat n hs → ℝ
  | [], _, x, i => psi0 x i
  | H :: hs, P, x, i => fun p =>
      match (p : Option (Fin H) × Feat n hs) with
      | (none, f) => psi M hs P.2 x i f
      | (some h, f) =>
          ∑ j, attnW (M.vis i) (fun j => bil (P.1 h) (psi M hs P.2 x j) (psi M hs P.2 x i)) j *
            psi M hs P.2 x j f

/-- The attention weights of atom `h` of the top layer of a program, at query position `i`. -/
def atomW (M : Mask n) {H : ℕ} {hs : List ℕ} (P : Prog n (H :: hs)) (h : Fin H) (x : Cube n)
    (i : Fin (n + 1)) : Fin (n + 1) → ℝ :=
  attnW (M.vis i) (fun j => bil (P.1 h) (psi M hs P.2 x j) (psi M hs P.2 x i))

@[simp] lemma psi_featPos (M : Mask n) (P : Prog n []) (x : Cube n) (i r : Fin (n + 1)) :
    psi M [] P x i (featPos r) = if r = i then 1 else 0 := rfl

@[simp] lemma psi_featBit (M : Mask n) (P : Prog n []) (x : Cube n) (i : Fin (n + 1)) :
    psi M [] P x i featBit = tokBit x i := rfl

@[simp] lemma psi_featKeep (M : Mask n) {H : ℕ} {hs : List ℕ} (P : Prog n (H :: hs)) (x : Cube n)
    (i : Fin (n + 1)) (f : Feat n hs) :
    psi M (H :: hs) P x i (featKeep f) = psi M hs P.2 x i f := rfl

@[simp] lemma psi_featAtom (M : Mask n) {H : ℕ} {hs : List ℕ} (P : Prog n (H :: hs)) (h : Fin H)
    (x : Cube n) (i : Fin (n + 1)) (f : Feat n hs) :
    psi M (H :: hs) P x i (featAtom h f) = ∑ j, atomW M P h x i j * psi M hs P.2 x j f := rfl

/-- The score of a program with readout `r` and constant `c`. -/
def progScore (M : Mask n) (hs : List ℕ) (P : Prog n hs) (r : Feat n hs → ℝ) (c : ℝ)
    (x : Cube n) : ℝ :=
  r ⬝ᵥ psi M hs P x (Fin.last n) + c

/-! ## Linear-algebra helpers -/

lemma mulVec_dotProduct_eq {m k : Type} [Fintype m] [Fintype k] (A : Matrix m k ℝ) (u : k → ℝ)
    (w : m → ℝ) : (A *ᵥ u) ⬝ᵥ w = u ⬝ᵥ (Aᵀ *ᵥ w) := by
  rw [dotProduct_comm, dotProduct_mulVec, mulVec_transpose, dotProduct_comm]

/-- Indicator matrix of a map `e : F → T`: column `f` is the basis vector at `e f`. -/
def indMat {F T : Type} [DecidableEq T] (e : F → T) : Matrix T F ℝ :=
  fun t f => if e f = t then 1 else 0

lemma indMat_mulVec_apply {F T : Type} [Fintype F] [DecidableEq T] (e : F → T) (v : F → ℝ)
    (t : T) : (indMat e *ᵥ v) t = ∑ f, if e f = t then v f else 0 := by
  simp only [mulVec, dotProduct, indMat, ite_mul, one_mul, zero_mul]

lemma indMat_transpose_mul_self {F T : Type} [Fintype T] [DecidableEq F] [DecidableEq T]
    {e : F → T} (he : Function.Injective e) : (indMat e)ᵀ * indMat e = 1 := by
  ext f g
  rw [mul_apply, Matrix.one_apply]
  simp only [transpose_apply, indMat, ite_mul, one_mul, zero_mul]
  rw [Finset.sum_ite_eq]
  simp only [Finset.mem_univ, if_true]
  by_cases hfg : f = g
  · simp [hfg]
  · rw [if_neg hfg, if_neg (fun h => hfg (he h).symm)]

lemma indMat_transpose_mulVec_mulVec {F T : Type} [Fintype F] [Fintype T] [DecidableEq F]
    [DecidableEq T] {e : F → T} (he : Function.Injective e) (v : F → ℝ) :
    (indMat e)ᵀ *ᵥ (indMat e *ᵥ v) = v := by
  rw [mulVec_mulVec, indMat_transpose_mul_self he, one_mulVec]

lemma indMat_id {F : Type} [DecidableEq F] : indMat (id : F → F) = (1 : Matrix F F ℝ) := by
  ext t f
  change (if f = t then (1 : ℝ) else 0) = (1 : Matrix F F ℝ) t f
  rw [Matrix.one_apply]
  by_cases h : f = t
  · subst h; simp
  · rw [if_neg h, if_neg (Ne.symm h)]

lemma indMat_id_mulVec {F : Type} [Fintype F] [DecidableEq F] (v : F → ℝ) :
    indMat (id : F → F) *ᵥ v = v := by
  rw [indMat_id, one_mulVec]

/-! ## Forward direction: models are programs -/

/-- The embedding matrix: column `inl r` is the constant part of position `r`'s embedding, column
`inr ()` is `e_1 − e_0`. -/
def embMat {ι : Type} (E : Embedding n ι) : Matrix ι (Feat0 n) ℝ := fun c f =>
  match f with
  | Sum.inl r => Fin.lastCases (motive := fun _ => ℝ) (E.tokQ c) (fun _ => E.tok false c) r
      + E.pos r c
  | Sum.inr _ => E.tok true c - E.tok false c

lemma embMat_mulVec {ι : Type} [Fintype ι] (E : Embedding n ι) (x : Cube n) (j : Fin (n + 1)) :
    embMat E *ᵥ psi0 x j = E.input x j := by
  funext c
  simp only [mulVec, dotProduct, Fintype.sum_sum_type, embMat, psi0, mul_ite, mul_one, mul_zero,
    Finset.sum_ite_eq', Finset.mem_univ, if_true, Finset.univ_unique, Finset.sum_singleton]
  induction j using Fin.lastCases with
  | last => simp [Embedding.input]
  | cast i =>
      simp only [Fin.lastCases_castSucc, tokBit_castSucc, Embedding.input_castSucc, Pi.add_apply]
      cases x i
      · simp
      · simp only [bitR_true, mul_one]
        ring

variable {ι κ : Type} [Fintype ι] [Fintype κ]

/-- Programs whose bilinear forms all vanish (the `β = 0` regime). -/
def Prog.AllZero : (hs : List ℕ) → Prog n hs → Prop
  | [], _ => True
  | _ :: hs, P => (∀ h, P.1 h = 0) ∧ Prog.AllZero hs P.2

/-- **Forward direction.** For each embedding and each stack of layers at each sharpness `β`,
there is a program with the same profile and a single matrix `C` (shared by all positions and
inputs) with `h_i^{(L)}(x) = C ψ_i(x)`. The program's forms are `β · (W_K C)ᵀ (W_Q C)`, so they
all vanish at `β = 0`. -/
theorem exists_prog_of_layers (β : ℝ) (M : Mask n) (E : Embedding n ι) :
    ∀ (Λs : List (Layer ι κ)) (hs : List ℕ), Λs.map Layer.H = hs →
      ∃ (P : Prog n hs) (C : Matrix ι (Feat n hs) ℝ), (β = 0 → Prog.AllZero hs P) ∧
        ∀ x i, run β M Λs (E.input x) i = C *ᵥ psi M hs P x i
  | [], hs, hh => by
      rw [List.map_nil] at hh
      subst hh
      exact ⟨PUnit.unit, embMat E, fun _ => trivial, fun x i => (embMat_mulVec E x i).symm⟩
  | Λ :: Λs, hs, hh => by
      rw [List.map_cons] at hh
      subst hh
      obtain ⟨P, C, hz, hC⟩ := exists_prog_of_layers β M E Λs _ rfl
      let B : Fin Λ.H → Matrix (Feat n (Λs.map Layer.H)) (Feat n (Λs.map Layer.H)) ℝ :=
        fun h => β • (((Λ.head h).WK * C)ᵀ * ((Λ.head h).WQ * C))
      let C' : Matrix ι (Feat n (Λ.H :: Λs.map Layer.H)) ℝ := fun c p =>
        match (p : Option (Fin Λ.H) × Feat n (Λs.map Layer.H)) with
        | (none, f) => C c f
        | (some h, f) => ((Λ.head h).WO * ((Λ.head h).WV * C)) c f
      refine ⟨(B, P), C', fun h0 => ⟨fun h => by simp [B, h0], hz h0⟩, fun x i => ?_⟩
      have hs : run β M Λs (E.input x) = fun j => C *ᵥ psi M (Λs.map Layer.H) P x j :=
        funext fun j => hC x j
      -- the model's logits are the program's bilinear scores
      have hlog : ∀ h : Fin Λ.H, (Λ.head h).logit β (run β M Λs (E.input x)) i
          = fun j => bil (B h) (psi M _ P x j) (psi M _ P x i) := by
        intro h
        funext j
        rw [hs]
        simp only [Head.logit, bil, B, mulVec_mulVec, smul_mulVec, dotProduct_smul, smul_eq_mul]
        rw [mulVec_dotProduct_eq, mulVec_mulVec]
      funext c
      rw [run_cons, Layer.apply, Pi.add_apply, hC x i, Finset.sum_apply]
      conv_rhs => rw [mulVec, dotProduct, sum_feat_cons]
      congr 1
      refine Finset.sum_congr rfl fun h _ => ?_
      have hsum : ∑ j, attnW (M.vis i) ((Λ.head h).logit β (run β M Λs (E.input x)) i) j •
            ((Λ.head h).WV *ᵥ run β M Λs (E.input x) j)
          = ((Λ.head h).WV * C) *ᵥ ∑ j, atomW M (B, P) h x i j • psi M _ P x j := by
        rw [mulVec_sum, hlog h]
        refine Finset.sum_congr rfl fun j _ => ?_
        rw [mulVec_smul, hs, mulVec_mulVec]
        rfl
      rw [Head.out, hsum, mulVec_mulVec, mulVec, dotProduct]
      refine Finset.sum_congr rfl fun f _ => ?_
      simp only [C', featAtom, Finset.sum_apply, Pi.smul_apply, smul_eq_mul]
      rfl

/-- **The forward normal form.** Each realizable score is a program score with the same profile
(at each sharpness, `β = 0` included, where the program's forms vanish). -/
theorem ScoreRealizable.exists_prog {β : ℝ} {M : Mask n} {hs : List ℕ} {S : Cube n → ℝ}
    (h : ScoreRealizable n β M hs S) :
    ∃ (P : Prog n hs) (r : Feat n hs → ℝ) (c : ℝ), (β = 0 → Prog.AllZero hs P) ∧
      ∀ x, S x = progScore M hs P r c x := by
  obtain ⟨ι, κ, _, _, A, hp, hS⟩ := h
  obtain ⟨P, C, hz, hC⟩ := exists_prog_of_layers β M A.emb A.layers hs hp
  refine ⟨P, A.w ᵥ* C, -A.τ, hz, fun x => ?_⟩
  rw [← hS x, Model.score, progScore, hC x (Fin.last n), dotProduct_mulVec]
  ring

/-! ## Converse: programs are models -/

/-- **Converse.** For `β ≠ 0`, each program is realized exactly by a model with the same profile on
any residual stream `T` into which the features inject (`e`): the residual stream at each depth
and position is the injected feature vector. Each head has query `β⁻¹ · I_e B I_eᵀ`, key and value
the identity, and output `I_{e(some h, ·)} I_eᵀ`. -/
theorem exists_layers_of_prog {β : ℝ} (hβ : β ≠ 0) (M : Mask n) :
    ∀ (hs : List ℕ) (P : Prog n hs) (T : Type) [Fintype T] [DecidableEq T] (e : Feat n hs → T),
      Function.Injective e → ∃ (E : Embedding n T) (Λs : List (Layer T T)),
        Λs.map Layer.H = hs ∧ ∀ x i, run β M Λs (E.input x) i = indMat e *ᵥ psi M hs P x i
  | [], _, T, _, _, e, _ => by
      refine ⟨⟨fun b => bitR b • fun t => if e featBit = t then 1 else 0, 0,
        fun r t => if e (featPos r) = t then 1 else 0⟩, [], rfl, fun x i => ?_⟩
      funext t
      rw [run_nil, indMat_mulVec_apply, sum_feat_nil]
      simp only [psi_featPos, psi_featBit]
      have hsum : ∑ r : Fin (n + 1), (if e (featPos r) = t then (if r = i then (1 : ℝ) else 0)
          else 0) = if e (featPos i) = t then 1 else 0 := by
        rw [Finset.sum_eq_single i]
        · simp
        · intro r _ hr; simp [hr]
        · simp
      rw [hsum]
      induction i using Fin.lastCases with
      | last => simp [Embedding.input]
      | cast i =>
          simp only [Embedding.input_castSucc, Pi.add_apply, Pi.smul_apply, smul_eq_mul,
            tokBit_castSucc]
          by_cases h1 : e (featPos i.castSucc) = t <;> by_cases h2 : e featBit = t <;>
            simp [h1, h2, add_comm]
  | H :: hs, P, T, _, _, e, he => by
      let e' : Feat n hs → T := fun f => e (featKeep f)
      have he' : Function.Injective e' := he.comp featKeep_injective
      obtain ⟨E, Λs, hΛs, hrun⟩ := exists_layers_of_prog hβ M hs P.2 T e' he'
      let eh : Fin H → Feat n hs → T := fun h f => e (featAtom h f)
      let Λ : Layer T T := ⟨H, fun h =>
        ⟨β⁻¹ • (indMat e' * P.1 h * (indMat e')ᵀ), 1, 1, indMat (eh h) * (indMat e')ᵀ⟩⟩
      refine ⟨E, Λ :: Λs, by simp [hΛs, Λ], fun x i => ?_⟩
      have hs' : run β M Λs (E.input x) = fun j => indMat e' *ᵥ psi M hs P.2 x j :=
        funext fun j => hrun x j
      have hlog : ∀ h : Fin H, (Λ.head h).logit β (run β M Λs (E.input x)) i
          = fun j => bil (P.1 h) (psi M hs P.2 x j) (psi M hs P.2 x i) := by
        intro h
        funext j
        rw [hs']
        simp only [Head.logit, Λ, one_mulVec, smul_mulVec, dotProduct_smul, smul_eq_mul, bil]
        rw [← mulVec_mulVec, ← mulVec_mulVec, indMat_transpose_mulVec_mulVec he',
          mulVec_dotProduct_eq, indMat_transpose_mulVec_mulVec he', ← mul_assoc,
          mul_inv_cancel₀ hβ, one_mul]
      funext t
      rw [run_cons, Layer.apply, Pi.add_apply, hrun x i, Finset.sum_apply]
      conv_rhs => rw [indMat_mulVec_apply, sum_feat_cons]
      rw [indMat_mulVec_apply]
      congr 1
      refine Finset.sum_congr rfl fun h _ => ?_
      have hval : ∑ j, attnW (M.vis i) ((Λ.head h).logit β (run β M Λs (E.input x)) i) j •
            ((Λ.head h).WV *ᵥ run β M Λs (E.input x) j)
          = indMat e' *ᵥ ∑ j, atomW M P h x i j • psi M hs P.2 x j := by
        rw [mulVec_sum, hlog h]
        refine Finset.sum_congr rfl fun j _ => ?_
        rw [hs']
        simp only [Λ, one_mulVec, mulVec_smul, atomW]
      rw [Head.out, hval]
      change ((indMat (eh h) * (indMat e')ᵀ) *ᵥ _) t = _
      rw [← mulVec_mulVec, indMat_transpose_mulVec_mulVec he', indMat_mulVec_apply]
      refine Finset.sum_congr rfl fun f _ => ?_
      simp only [eh, psi_featAtom, Finset.sum_apply, Pi.smul_apply, smul_eq_mul]

/-! ## The normal form -/

/-- **The depth-`L` normal form (H2).** For each nonzero sharpness `β`, mask `M`, head profile `hs`
(of any length `L`) and score `S`: `S` is the score of a model with profile `hs` if and only if
`S = r ⬝ᵥ ψ_q + c` for a program of the canonical atom grammar with profile `hs`, a readout `r` and a
constant `c`. With `hs = replicate L H` this is "`H` heads per layer at depth `L`" ⟺ "`H` atoms per
level at depth `L`"; at `hs = [H]` it is the paper's Theorem 1 (`HeadDepth.LinearFractional`). -/
theorem scoreRealizable_iff_prog {β : ℝ} (hβ : β ≠ 0) (M : Mask n) (hs : List ℕ)
    (S : Cube n → ℝ) :
    ScoreRealizable n β M hs S ↔
      ∃ (P : Prog n hs) (r : Feat n hs → ℝ) (c : ℝ), ∀ x, S x = progScore M hs P r c x := by
  constructor
  · intro h
    obtain ⟨P, r, c, -, hS⟩ := h.exists_prog
    exact ⟨P, r, c, hS⟩
  · rintro ⟨P, r, c, hS⟩
    obtain ⟨E, Λs, hΛs, hrun⟩ := exists_layers_of_prog hβ M hs P (Feat n hs) id
      Function.injective_id
    refine ⟨Feat n hs, Feat n hs, inferInstance, inferInstance, ⟨E, Λs, r, -c⟩, hΛs,
      fun x => ?_⟩
    rw [hS x, Model.score, progScore, hrun x (Fin.last n), indMat_id_mulVec]
    ring

/-- **Sharpness invariance.** All nonzero sharpnesses realize the same scores. -/
theorem scoreRealizable_congr_beta {β β' : ℝ} (hβ : β ≠ 0) (hβ' : β' ≠ 0) (M : Mask n)
    (hs : List ℕ) (S : Cube n → ℝ) :
    ScoreRealizable n β M hs S ↔ ScoreRealizable n β' M hs S := by
  rw [scoreRealizable_iff_prog hβ, scoreRealizable_iff_prog hβ']

theorem realizable_congr_beta {β β' : ℝ} (hβ : β ≠ 0) (hβ' : β' ≠ 0) (M : Mask n)
    (hs : List ℕ) (f : Cube n → Bool) : Realizable n β M hs f ↔ Realizable n β' M hs f := by
  simp only [Realizable, scoreRealizable_congr_beta hβ hβ' M hs]

/-- `H*_L` does not depend on the sharpness `β ≠ 0`. -/
theorem headPerLayer_congr_beta {β β' : ℝ} (hβ : β ≠ 0) (hβ' : β' ≠ 0) (M : Mask n) (L : ℕ)
    (f : Cube n → Bool) : headPerLayer β M L f = headPerLayer β' M L f := by
  simp only [headPerLayer, realizable_congr_beta hβ hβ' M]

/-- `H^tot_L` does not depend on the sharpness `β ≠ 0`. -/
theorem headTotal_congr_beta {β β' : ℝ} (hβ : β ≠ 0) (hβ' : β' ≠ 0) (M : Mask n) (L : ℕ)
    (f : Cube n → Bool) : headTotal β M L f = headTotal β' M L f := by
  simp only [headTotal, realizable_congr_beta hβ hβ' M]

/-! ## Zero sharpness -/

/-- A function on the cube is affine in the bits. -/
def IsAffine (g : Cube n → ℝ) : Prop :=
  ∃ (a : Fin n → ℝ) (c : ℝ), ∀ x, g x = c + ∑ k, a k * bitR (x k)

lemma IsAffine.const (c : ℝ) : IsAffine (fun _ : Cube n => c) :=
  ⟨0, c, fun _ => by simp⟩

lemma IsAffine.add {g g' : Cube n → ℝ} (hg : IsAffine g) (hg' : IsAffine g') :
    IsAffine (fun x => g x + g' x) := by
  obtain ⟨a, c, h⟩ := hg
  obtain ⟨a', c', h'⟩ := hg'
  refine ⟨a + a', c + c', fun x => ?_⟩
  show g x + g' x = _
  rw [h x, h' x]
  simp only [Pi.add_apply, add_mul, Finset.sum_add_distrib]
  ring

lemma IsAffine.smul {g : Cube n → ℝ} (hg : IsAffine g) (t : ℝ) : IsAffine (fun x => t * g x) := by
  obtain ⟨a, c, h⟩ := hg
  refine ⟨t • a, t * c, fun x => ?_⟩
  show t * g x = _
  rw [h x, mul_add, Finset.mul_sum]
  simp only [Pi.smul_apply, smul_eq_mul, mul_assoc]

lemma IsAffine.sum {ι' : Type} (s : Finset ι') {g : ι' → Cube n → ℝ}
    (hg : ∀ i ∈ s, IsAffine (g i)) : IsAffine (fun x => ∑ i ∈ s, g i x) := by
  classical
  induction s using Finset.induction_on with
  | empty => simpa using IsAffine.const (n := n) 0
  | insert a s ha ih =>
      simp only [Finset.sum_insert ha]
      exact (hg a (Finset.mem_insert_self a s)).add
        (ih fun i hi => hg i (Finset.mem_insert_of_mem hi))

lemma isAffine_tokBit (j : Fin (n + 1)) : IsAffine (fun x : Cube n => tokBit x j) := by
  induction j using Fin.lastCases with
  | last => simpa using IsAffine.const (n := n) 0
  | cast i =>
      refine ⟨Pi.single i 1, 0, fun x => ?_⟩
      simp [Pi.single_apply]

/-- With all forms zero, each feature is affine in the bits (the attention weights are constant). -/
lemma isAffine_psi_of_allZero (M : Mask n) :
    ∀ (hs : List ℕ) (P : Prog n hs), Prog.AllZero hs P →
      ∀ (i : Fin (n + 1)) (p : Feat n hs), IsAffine (fun x => psi M hs P x i p)
  | [], _, _, i, p => by
      match p with
      | Sum.inl r =>
          exact ⟨0, if r = i then 1 else 0, fun x => by simp [psi, psi0]⟩
      | Sum.inr _ => exact isAffine_tokBit i
  | H :: hs, P, hP, i, p => by
      match p with
      | (none, f) => exact isAffine_psi_of_allZero M hs P.2 hP.2 i f
      | (some h, f) =>
          have hw : ∀ x j, atomW M P h x i j = attnW (M.vis i) (fun _ => 0) j := by
            intro x j
            simp [atomW, bil, hP.1 h]
          change IsAffine fun x => psi M (H :: hs) P x i (featAtom h f)
          simp only [psi_featAtom, hw]
          exact IsAffine.sum _ fun j _ =>
            (isAffine_psi_of_allZero M hs P.2 hP.2 j f).smul _

/-- **Zero sharpness.** At `β = 0` each realizable score is an affine function of the bits, for
each mask, depth and head profile: uniform attention computes only averages. -/
theorem ScoreRealizable.isAffine_of_beta_zero {M : Mask n} {hs : List ℕ} {S : Cube n → ℝ}
    (h : ScoreRealizable n 0 M hs S) : IsAffine S := by
  obtain ⟨P, r, c, hz, hS⟩ := h.exists_prog
  have hP := hz rfl
  have : IsAffine (fun x => progScore M hs P r c x) := by
    simp only [progScore, dotProduct]
    exact (IsAffine.sum _ fun p _ =>
      ((isAffine_psi_of_allZero M hs P hP (Fin.last n) p).smul (r p))).add (IsAffine.const c)
  obtain ⟨a, c', h'⟩ := this
  exact ⟨a, c', fun x => (hS x).trans (h' x)⟩

end HeadDepth
