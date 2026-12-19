module

public import TreeOfBlobs.Defs
public import Phylogenetics.NMSC.DisplayedTreeModel
public import PhyloNetwork.Level1Blobs
public import Ectoblob.Resolving.Remark33
public import Ectoblob.Evidence.Remark52
public import PhyloNetwork.External.SolisLemus2016.Network

/-!
# ECToBlob Remark 3.3: "no anomalous quartets" has to be strict

Remark 3.3 says that the NMSC with independent or correlated inheritance satisfies (3.1) "provided the network has no
anomalous quartets and that cut edges (which are necessarily tree edges) have positive lengths [8]". Definition 2 of
[8] (Ané, Fogg, Allman, Baños, Rhodes 2024) calls a 4-taxon binary network of class 1 anomalous if `P(T₁ | N) < 1/3`.
This file gives a network on four taxa with a 3₂-cycle, at valid parameters with a cut edge of positive length, with
`p_ab|cd = p_ac|bd = p_ad|bc = 1/3`. It is not anomalous in that sense, (3.1) fails, and so does the conclusion of
Theorem 3.1: all three binary trees are optimal.

The claim holds with the definition of TINNiK ([5] of the paper, TINNiK's text, line 144): "An anomalous
quartet {a,b,c,d} is one whose CF is ab|cd cut of the form (p, q, q) with q ≥ 1/3", for which `q = 1/3` is anomalous. The
paper's use agrees with it: "the inequality uses the no-anomalous quartets assumption" (line 722, of the strict (5.2)), and
without it "the correct quartet topology need not be indicated by the largest entry of the expected CF" (lines 1459-1460).
So does Definition 1 of TOB-QMC, with strict inequalities. The Lean definitions `TreeOfBlobs.IsTQuartetNonanomalous` and
`NoAnomalousQuartets` are of this kind.

## The network

The network is lean4-phylo-network's `External.SolisLemus2016.cycleNet`, the network of Fig. 1 of Solís-Lemus, Yang,
Ané 2016: the root `r` has children `x`, `y`; `x` has children `h` and the taxon `c`; `y` has children `h` and the taxon
`d`; the reticulation `h` has one child `u`, by the cut edge `cut`; and `u` has children `a`, `b`. It is binary. Its
semidirected form is the 3₂-cycle of Figure 3 of [8], whose tree edge has length `s₀ = s₁ + s₂` here. Its concordance
factor of `ab|cd`, for all valid parameters and all `ρ`, is `External.SolisLemus2016.nmscCF_cycleNet_abcd`, as in
Example 1 of [8]: `(1 - e^{-t}) + e^{-t} (P₁ (1 - 2/3 e^{-ℓ₁}) + P₂ (1 - 2/3 e^{-ℓ₂}) + 2/3 Q e^{-(s₁ + s₂)})`, with
`P_j = γ_j ((1 - ρ) γ_j + ρ)` and `Q = (1 - ρ) γ₁ γ₂`.

## Main results

* `isMetric_tieMetric`, `nmscCF_tieMetric`: at the parameters `tieMetric`, with hybrid arcs of length `0` and
  `t = log (1 + (1 - ρ) γ₁ γ₂ (1 - e^{-(s₁ + s₂)}))`, all three concordance factors are `1/3`, for any `0 ≤ ρ < 1`.
* `remark3_3_strict`: the counterexample to the non-strict reading.
-/

@[expose] public noncomputable section

open Phylogenetics Phylogenetics.RootedNetwork Phylogenetics.NMSC Finset Filter Topology
open Ectoblob.Remark52 Phylogenetics.NMSC.Chain External.SolisLemus2016
open scoped Classical

namespace Ectoblob.Remark33Counterexample

/-! ### The point where all three concordance factors are `1/3` -/

section Tie

variable {ρ γ s₁ s₂ : ℝ}

/-- The parameters of the tie: length `0` on the hybrid arcs, `s₁`, `s₂` on the arcs from the root, and on the cut
edge the length where the concordance factor of `ab|cd` is `1/3`. -/
def tieMetric (ρ γ s₁ s₂ : ℝ) : MetricData E₃ where
  length := fun
    | .rx => s₁
    | .ry => s₂
    | .hx => 0
    | .hy => 0
    | .cut => Real.log (1 + (1 - ρ) * γ * (1 - γ) * (1 - Real.exp (-(s₁ + s₂))))
    | _ => 1
  inheritance := fun
    | .hx => γ
    | .hy => 1 - γ
    | _ => 1

/-- The quantity `(1 - ρ) γ₁ γ₂ (1 - e^{-s₀})`, which makes the cut edge positive. -/
theorem tie_pos (hρ₁ : ρ < 1) (hγ₀ : 0 < γ) (hγ₁ : γ < 1) (hs₁ : 0 < s₁) (hs₂ : 0 < s₂) :
    0 < (1 - ρ) * γ * (1 - γ) * (1 - Real.exp (-(s₁ + s₂))) := by
  have h : Real.exp (-(s₁ + s₂)) < 1 := Real.exp_lt_one_iff.2 (by linarith)
  have h₁ : 0 < 1 - ρ := by linarith
  have h₂ : 0 < 1 - γ := by linarith
  have h₃ : 0 < 1 - Real.exp (-(s₁ + s₂)) := by linarith
  positivity

/-- **The parameters of the tie are valid.** -/
theorem isMetric_tieMetric (hρ₁ : ρ < 1) (hγ₀ : 0 < γ) (hγ₁ : γ < 1) (hs₁ : 0 < s₁) (hs₂ : 0 < s₂) :
    cycleNet.IsMetric (tieMetric ρ γ s₁ s₂) := by
  have hcut : 0 < Real.log (1 + (1 - ρ) * γ * (1 - γ) * (1 - Real.exp (-(s₁ + s₂)))) :=
    Real.log_pos (by linarith [tie_pos hρ₁ hγ₀ hγ₁ hs₁ hs₂])
  have hnt : ∀ f, cycleNet.IsTreeArc f → f ≠ .hx ∧ f ≠ .hy := by
    rintro f hf
    unfold RootedNetwork.IsTreeArc at hf
    rw [indegree_cycleNet] at hf
    constructor <;> rintro rfl <;> exact absurd hf (by decide)
  have hth : ∀ f, cycleNet.IsHybridArc f → f = .hx ∨ f = .hy := by
    rintro f hf
    unfold RootedNetwork.IsHybridArc at hf
    rw [indegree_cycleNet] at hf
    revert hf
    cases f <;> decide
  refine ⟨fun f hf => ?_, fun f hf => ?_, fun f hf => ?_, fun f hf => ?_, fun v hv => ?_⟩
  · obtain ⟨h₁, h₂⟩ := hnt f hf
    cases f
    · exact hs₁
    · exact hs₂
    · exact absurd rfl h₁
    · exact absurd rfl h₂
    · exact one_pos
    · exact one_pos
    · exact hcut
    · exact one_pos
    · exact one_pos
  · rcases hth f hf with rfl | rfl <;> exact le_rfl
  · obtain ⟨h₁, h₂⟩ := hnt f hf
    cases f <;> first | rfl | exact absurd rfl h₁ | exact absurd rfl h₂
  · rcases hth f hf with rfl | rfl
    · exact hγ₀
    · exact sub_pos.2 hγ₁
  · rw [indegree_cycleNet] at hv
    have hvh : v = .h := by
      revert hv
      cases v <;> decide
    subst hvh
    rw [sum_ite_target_pair _ (v := V₃.h) (k₁ := E₃.hx) (k₂ := E₃.hy) rfl rfl (by decide) target_h]
    change γ + (1 - γ) = 1
    ring

/-- **At the parameters of the tie, the concordance factor of `ab|cd` is `1/3`.** -/
theorem nmscCF_tieMetric_abcd (hρ₀ : 0 ≤ ρ) (hρ₁ : ρ < 1) (hγ₀ : 0 < γ) (hγ₁ : γ < 1) (hs₁ : 0 < s₁) (hs₂ : 0 < s₂) :
    nmscCF cycleNet (tieMetric ρ γ s₁ s₂) ρ abcd = 1 / 3 := by
  rw [nmscCF_cycleNet_abcd (isMetric_tieMetric hρ₁ hγ₀ hγ₁ hs₁ hs₂) ⟨hρ₀, hρ₁.le⟩]
  set Q := (1 - ρ) * γ * (1 - γ) * (1 - Real.exp (-(s₁ + s₂))) with hQ
  have hQp : 0 < Q := tie_pos hρ₁ hγ₀ hγ₁ hs₁ hs₂
  have h1Q : 0 < 1 + Q := by linarith
  have hcut : Real.exp (-(tieMetric ρ γ s₁ s₂).length .cut) = (1 + Q)⁻¹ := by
    change Real.exp (-Real.log (1 + Q)) = _
    rw [Real.exp_neg, Real.exp_log h1Q]
  have hx : Real.exp (-(tieMetric ρ γ s₁ s₂).length .hx) = 1 := by
    change Real.exp (-0) = 1
    simp
  have hy : Real.exp (-(tieMetric ρ γ s₁ s₂).length .hy) = 1 := by
    change Real.exp (-0) = 1
    simp
  have hee : Real.exp (-(tieMetric ρ γ s₁ s₂).length .rx) * Real.exp (-(tieMetric ρ γ s₁ s₂).length .ry) =
      Real.exp (-(s₁ + s₂)) := by
    change Real.exp (-s₁) * Real.exp (-s₂) = _
    rw [← Real.exp_add]
    congr 1
    ring
  have hγx : (tieMetric ρ γ s₁ s₂).inheritance .hx = γ := rfl
  have hγy : (tieMetric ρ γ s₁ s₂).inheritance .hy = 1 - γ := rfl
  rw [hcut, hx, hy, hee, hγx, hγy]
  field_simp
  rw [hQ]
  ring

/-- **At the parameters of the tie, all three concordance factors are `1/3`.** -/
theorem nmscCF_tieMetric (hρ₀ : 0 ≤ ρ) (hρ₁ : ρ < 1) (hγ₀ : 0 < γ) (hγ₁ : γ < 1) (hs₁ : 0 < s₁) (hs₂ : 0 < s₂)
    (r : QuartetTree (Fin 4)) : nmscCF cycleNet (tieMetric ρ γ s₁ s₂) ρ r = 1 / 3 := by
  by_cases hr : r = abcd
  · rw [hr]
    exact nmscCF_tieMetric_abcd hρ₀ hρ₁ hγ₀ hγ₁ hs₁ hs₂
  · have hm : r ∈ abcd.alternatives := QuartetTree.mem_alternatives.2
      ⟨by rw [QuartetTree.taxa_eq_univ (Fintype.card_fin 4), QuartetTree.taxa_eq_univ (Fintype.card_fin 4)], hr⟩
    rw [nmscCF_alternative_eq isPhylogenetic_cycleNet (isMetric_tieMetric hρ₁ hγ₀ hγ₁ hs₁ hs₂).isWeakMetric
      ⟨hρ₀, hρ₁.le⟩ inducedCutSplit_abcd hm, nmscCF_tieMetric_abcd hρ₀ hρ₁ hγ₀ hγ₁ hs₁ hs₂]
    norm_num

end Tie

/-! ### All the binary trees tie -/

section Trees

/-- The rooted tree on `Fin 4` with the root split `P | Pᶜ`. -/
def quartetHierarchy (P : Finset (Fin 4)) : Finset (Finset (Fin 4)) :=
  {univ, {0}, {1}, {2}, {3}, P, Pᶜ}

theorem isBinaryTree_quartet {P : Finset (Fin 4)} (hP : P = {0, 1} ∨ P = {0, 2} ∨ P = {0, 3}) :
    IsBinaryTree (unroot (quartetHierarchy P)) := by
  refine ⟨_, ?_, rfl, ?_⟩
  · unfold IsHierarchy quartetHierarchy
    rcases hP with rfl | rfl | rfl <;> decide
  · unfold quartetHierarchy
    rcases hP with rfl | rfl | rfl <;> decide

theorem displays_quartet {P : Finset (Fin 4)} (hP : P = {0, 1} ∨ P = {0, 2} ∨ P = {0, 3})
    {s : QuartetTree (Fin 4)} (hs : P ∈ s.val) : Displays (unroot (quartetHierarchy P)) s := by
  refine ⟨P, ?_, ?_⟩
  · refine mem_unroot.2 (Or.inl ⟨?_, ?_⟩)
    · simp [quartetHierarchy]
    · rcases hP with rfl | rfl | rfl <;> decide
  · rw [QuartetTree.taxa_eq_univ (Fintype.card_fin 4), inter_univ]
    exact hs

/-- When all weights are `1/3`, a tree has score at most `1/3`, the score of one displaying a quartet tree. -/
theorem quartetScore_of_third {p : QuartetTree (Fin 4) → ℝ} (hp : ∀ r, p r = 1 / 3) {T : Finset (Finset (Fin 4))}
    (hT : IsUnrootedTree T) :
    quartetSupport p T ≤ 1 / 3 ∧ ∀ s, Displays T s → quartetSupport p T = 1 / 3 := by
  have hval : ∀ s, Displays T s → quartetSupport p T = 1 / 3 := by
    intro s hs
    unfold quartetSupport
    rw [Finset.sum_eq_single s]
    · rw [ite_eq_left hs, hp]
    · intro r _ hne
      exact ite_eq_right fun hd => hne (hT.displays_unique hd hs (by rw [QuartetTree.taxa_eq_univ (Fintype.card_fin 4), QuartetTree.taxa_eq_univ (Fintype.card_fin 4)]))
    · exact fun h => absurd (mem_univ _) h
  refine ⟨?_, hval⟩
  by_cases hex : ∃ s, Displays T s
  · obtain ⟨s, hs⟩ := hex
    exact (hval s hs).le
  · push Not at hex
    unfold quartetSupport
    rw [Finset.sum_eq_zero fun s _ => ite_eq_right (hex s)]
    norm_num

end Trees

/-- **Remark 3.3 needs the strict reading of "no anomalous quartets"** (`ecto:rem3_3`). For any `0 ≤ ρ < 1`, `0 < γ < 1`,
`s₁, s₂ > 0`, the binary network `cycleNet` at the valid parameters `tieMetric ρ γ s₁ s₂` has a cut edge, of positive
length, separating `a, b` from `c, d`, and all three concordance factors are `1/3`. So

* it has no anomaly in the sense of Definition 2 of [8], `P(T₁ | N) < 1/3`: the concordance factor of `ab|cd` is `1/3`,
  and so Definition 1 of [8] is not met either, no displayed tree being less probable than another tree;
* equation (3.1) fails for `ab|cd`;
* the conclusion of Theorem 3.1 fails: the binary tree `ac|bd` maximizes the score, as all three binary trees do, and
  it is not a resolution of the tree of blobs. -/
theorem remark3_3_strict {ρ γ s₁ s₂ : ℝ} (hρ₀ : 0 ≤ ρ) (hρ₁ : ρ < 1) (hγ₀ : 0 < γ) (hγ₁ : γ < 1) (hs₁ : 0 < s₁)
    (hs₂ : 0 < s₂) :
    cycleNet.IsPhylogenetic ∧ cycleNet.IsBinary ∧ cycleNet.IsMetric (tieMetric ρ γ s₁ s₂) ∧
      cycleNet.graph.underlying.IsBridge .cut ∧ 0 < (tieMetric ρ γ s₁ s₂).length .cut ∧
      Displays (treeOfBlobs cycleNet) abcd ∧
      (∀ r, nmscCF cycleNet (tieMetric ρ γ s₁ s₂) ρ r = 1 / 3) ∧
      ¬ nmscCF cycleNet (tieMetric ρ γ s₁ s₂) ρ abcd < 1 / 3 ∧
      ¬ TreeOfBlobs.IsTQuartetNonanomalous cycleNet (nmscCF cycleNet (tieMetric ρ γ s₁ s₂) ρ) ∧
      (∀ P, (P = {0, 1} ∨ P = {0, 2} ∨ P = {0, 3}) → IsBinaryTree (unroot (quartetHierarchy P)) ∧
        ∀ T', IsUnrootedTree T' → quartetSupport (nmscCF cycleNet (tieMetric ρ γ s₁ s₂) ρ) T' ≤
          quartetSupport (nmscCF cycleNet (tieMetric ρ γ s₁ s₂) ρ) (unroot (quartetHierarchy P))) ∧
      ∃ T, IsBinaryTree T ∧ IsUnrootedTree T ∧
        (∀ T', IsUnrootedTree T' → quartetSupport (nmscCF cycleNet (tieMetric ρ γ s₁ s₂) ρ) T' ≤
          quartetSupport (nmscCF cycleNet (tieMetric ρ γ s₁ s₂) ρ) T) ∧ ¬ treeOfBlobs cycleNet ⊆ T := by
  have hθ := isMetric_tieMetric hρ₁ hγ₀ hγ₁ hs₁ hs₂
  have hp := nmscCF_tieMetric hρ₀ hρ₁ hγ₀ hγ₁ hs₁ hs₂
  have hU : ∀ {P : Finset (Fin 4)}, (P = {0, 1} ∨ P = {0, 2} ∨ P = {0, 3}) → IsUnrootedTree (unroot (quartetHierarchy P)) :=
    fun hP => by
      obtain ⟨H, hH, hu, -⟩ := isBinaryTree_quartet hP
      exact ⟨H, hH, hu⟩
  have hmem : ∀ {P : Finset (Fin 4)}, (P = {0, 1} ∨ P = {0, 2} ∨ P = {0, 3}) →
      ∃ s : QuartetTree (Fin 4), P ∈ s.val := by
    rintro P (rfl | rfl | rfl)
    · exact ⟨abcd, by decide⟩
    · exact ⟨acbd, by decide⟩
    · exact ⟨adbc, by decide⟩
  have hmax : ∀ {P : Finset (Fin 4)}, (P = {0, 1} ∨ P = {0, 2} ∨ P = {0, 3}) → ∀ T', IsUnrootedTree T' →
      quartetSupport (nmscCF cycleNet (tieMetric ρ γ s₁ s₂) ρ) T' ≤
        quartetSupport (nmscCF cycleNet (tieMetric ρ γ s₁ s₂) ρ) (unroot (quartetHierarchy P)) := by
    intro P hP T' hT'
    obtain ⟨s, hs⟩ := hmem hP
    rw [(quartetScore_of_third hp (hU hP)).2 s (displays_quartet hP hs)]
    exact (quartetScore_of_third hp hT').1
  refine ⟨isPhylogenetic_cycleNet, isBinary_cycleNet, hθ, isBridge_cut,
    hθ.1 .cut (isTreeArc_of_isBridge isPhylogenetic_cycleNet isBridge_cut), displays_treeOfBlobs_abcd, hp, ?_, ?_,
    fun P hP => ⟨isBinaryTree_quartet hP, hmax hP⟩, _, isBinaryTree_quartet (P := {0, 2}) (Or.inr (Or.inl rfl)),
    hU (Or.inr (Or.inl rfl)), hmax (Or.inr (Or.inl rfl)), fun hsub => ?_⟩
  · rw [hp]
    norm_num
  · intro hano
    have hm : acbd ∈ abcd.alternatives := QuartetTree.mem_alternatives.2
      ⟨by rw [QuartetTree.taxa_eq_univ (Fintype.card_fin 4), QuartetTree.taxa_eq_univ (Fintype.card_fin 4)], by decide⟩
    have := hano abcd displays_treeOfBlobs_abcd acbd hm
    rw [hp, hp] at this
    exact lt_irrefl _ this
  · have h₁ : Displays (unroot (quartetHierarchy {0, 2})) abcd := displays_treeOfBlobs_abcd.mono hsub
    have h₂ : Displays (unroot (quartetHierarchy {0, 2})) acbd :=
      displays_quartet (Or.inr (Or.inl rfl)) (by decide)
    have := (hU (Or.inr (Or.inl rfl))).displays_unique h₁ h₂ (by rw [QuartetTree.taxa_eq_univ (Fintype.card_fin 4), QuartetTree.taxa_eq_univ (Fintype.card_fin 4)])
    exact absurd this (by decide)

end Ectoblob.Remark33Counterexample
