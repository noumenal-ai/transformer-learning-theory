/-
Copyright (c) 2026 Dhruv Gupta. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Dhruv Gupta
-/
import Mathlib.Analysis.Convex.Topology
import Mathlib.LinearAlgebra.Dimension.Finrank
import Mathlib.Tactic

open Classical
open Set

/-- Predicate: `i` is the least index among maximizers of `v`. -/
def isLeastArgmax {k : ℕ} (v : Fin k → ℝ) (i : Fin k) : Prop :=
  (∀ j, v j ≤ v i) ∧ (∀ j, j < i → v j < v i)

/-- The least index among maximizers of `v` (deterministic tie-breaking). -/
noncomputable def leastArgmax {k : ℕ} (v : Fin k → ℝ) (hk : 0 < k) : Fin k :=
  (Finset.univ.filter (fun i => ∀ j, v j ≤ v i)).min' (by
    have hne : (Finset.univ : Finset (Fin k)).Nonempty := ⟨⟨0, hk⟩, Finset.mem_univ _⟩
    obtain ⟨m, _, hm⟩ := Finset.exists_max_image Finset.univ v hne
    exact ⟨m, Finset.mem_filter.mpr ⟨Finset.mem_univ _, fun j => hm j (Finset.mem_univ _)⟩⟩)

theorem leastArgmax_mem_maximizers {k : ℕ} (v : Fin k → ℝ) (hk : 0 < k) :
    leastArgmax v hk ∈ Finset.univ.filter (fun i => ∀ j, v j ≤ v i) :=
  Finset.min'_mem _ _

theorem leastArgmax_is_maximizer {k : ℕ} (v : Fin k → ℝ) (hk : 0 < k) :
    ∀ j, v j ≤ v (leastArgmax v hk) :=
  (Finset.mem_filter.mp (leastArgmax_mem_maximizers v hk)).2

theorem leastArgmax_is_least {k : ℕ} (v : Fin k → ℝ) (hk : 0 < k)
    (j : Fin k) (hj : j < leastArgmax v hk) :
    v j < v (leastArgmax v hk) := by
  by_contra hge; push Not at hge
  have hj_max : ∀ l, v l ≤ v j := fun l => le_trans (leastArgmax_is_maximizer v hk l) hge
  have hj_mem : j ∈ Finset.univ.filter (fun i => ∀ l, v l ≤ v i) :=
    Finset.mem_filter.mpr ⟨Finset.mem_univ _, hj_max⟩
  exact absurd (Finset.min'_le _ _ hj_mem) (not_le.mpr hj)

theorem leastArgmax_spec {k : ℕ} (v : Fin k → ℝ) (hk : 0 < k) :
    isLeastArgmax v (leastArgmax v hk) :=
  ⟨leastArgmax_is_maximizer v hk, leastArgmax_is_least v hk⟩

theorem isLeastArgmax_unique {k : ℕ} (v : Fin k → ℝ) (i j : Fin k)
    (hi : isLeastArgmax v i) (hj : isLeastArgmax v j) : i = j := by
  by_contra hne
  rcases lt_or_gt_of_ne hne with hij | hji
  · linarith [hj.2 i hij, hi.1 j]
  · linarith [hi.2 j hji, hj.1 i]


noncomputable section

namespace TLT.TemperedDesignLaw

/-- The `d`-dimensional span of the coordinate functionals on `Fin d → ℝ`. The attention score
differences live here, since `⟨x, Kⱼ − Kᵢ⟩` is linear in `x`. -/
def coordSpan (d : ℕ) : Submodule ℝ ((Fin d → ℝ) → ℝ) :=
  Submodule.span ℝ (Set.range (fun l : Fin d => (fun x : Fin d → ℝ => x l)))

instance coordSpan_finiteDim (d : ℕ) : FiniteDimensional ℝ (coordSpan d) := by
  unfold coordSpan
  exact FiniteDimensional.span_of_finite ℝ (Set.finite_range _)


end TLT.TemperedDesignLaw
