# RC2 independent review

**12 December 2026 · Noumenal AI**

## Decision

**The selected formal result and both demonstrations pass this independent review at their stated scopes.** The formal subset was freshly rebuilt in a separate Linux environment; this conclusion is supported by new execution, source comparison, archive verification and demonstration reruns.

Before the public release, correct one explanatory sentence and finalize the production status and social-sharing metadata. These are bounded release changes. They do not require a new experiment, a different theorem, a broad rewrite, or journal acceptance. Preserve the frozen RC2 archive and create a new candidate for the changed page.

This review supports the scoped public research-artifact release. It does not establish historical originality, certify the full transformer execution library, or predict acceptance at JMLR or Nature Machine Intelligence.

## Artifacts reviewed

| Item | Exact identifier |
| --- | --- |
| Frozen site archive | `site.tar.gz` |
| Frozen archive SHA-256 | `0b508b77b99707bdbb48274d7a0c1d2b68ed62700c469045f764408dbb91eda9` |
| Compact proof-review ZIP SHA-256 | `db4994da40c9f06a077e6d0c61b8cf96566e188d3852449349c92e8fc2447eb4` |
| Reported local launch source commit | `69eda9ed88afdf2961865664cab7b75c4cbb780d` |
| Independently inspected original source commit | `a8f9406f50220faa43eb70f73d4c3be00c098bec` |
| Independently inspected published base | `c91df02f609199f8a1d32637d73771c8b63d4afa` |

The compact ZIP, separate candidate metadata and complete site archive agree. The uploaded originals were not modified. No repository was created, transferred or pushed, and no page was published during this review.

## 1. Fresh proof rebuild: passed

The official Lean 4.29.0 Linux toolchain was used in a new workspace. It reports compiler commit `98dc76e3c0a9b856c9b98726b713fb04fab16740`. Mathlib remains pinned to `8a178386ffc0f5fef0b77738bb5449d50efeea95`; all nine resolved dependency revisions match the supplied manifest.

The proof sources were copied from the uploaded package without editing them. Public dependency caches were downloaded, then the selected local modules and `Audit` were built sequentially with two compiler threads. The build passed in **112.40 seconds** after dependency setup. A separate direct `lake env lean -j2 Audit.lean` invocation passed in **5.44 seconds**.

All six declarations produced the intended signatures and exactly these foundational axioms:

```text
propext
Classical.choice
Quot.sound
```

The declarations checked were:

- `TLT.TemperedDesignLaw.polyDepthGrade_ssubset_succ`
- `TLT.TemperedDesignLaw.polyDepthGrade_succ_subset`
- `TLT.TemperedDesignLaw.polyTentRouteFn_mem_grade`
- `TLT.TemperedDesignLaw.polyTentRouteFn_not_mem_grade`
- `TLT.TemperedDesignLaw.polyRoute_alternations_le`
- `TLT.TemperedDesignLaw.polyTentRoute_alternations_eq`

The fresh printed theorem signatures, axiom lists and model definitions are identical to the supplied report after excluding the environment-specific command line. All package Lean source files, including the Lake configuration, remained byte-identical during the rebuild. The selected reports contain neither `sorryAx` nor custom axioms.

This was CPU work using public dependencies. No user Azure resources were provisioned and no paid model APIs were called. The original TorchLean-dependent import closure was not rebuilt. The result is a fresh execution of the extracted proof package, not an independent implementation of Lean's kernel or a reconstruction of every foundational dependency from source.

Evidence: `fresh_lean/FRESH_CHECK_RESULT.json`, `fresh_lean/build.log`, `fresh_lean/report.log`, stage receipts and the toolchain receipt in the accompanying audit ZIP.

## 2. Extraction fidelity: passed

The extracted files were compared against actual Git objects at the pinned original source commit, independently of the supplied extraction claims:

- Nine hierarchy modules are byte-identical.
- `MuxHierarchy.lean` changes only two broad imports to `LaunchSupport`; its remaining declaration, definition and proof bytes match.
- `MuxDepthLadder.lean` removes one surplus final blank line after the final namespace command.
- Both support blocks are exact original byte slices, retaining their names, namespaces and required noncomputable context.
- The package retains `autoImplicit := false`.

No changed theorem statement, substituted definition, weakened proof, additional ordinary hypothesis, custom axiom or admitted proof was found. The source map's recorded original and generated hashes all match.

This addresses a central risk of extracted verification: the checked theorem is the intended result under the intended definitions, rather than an easier replacement. The unchanged selected statements do not depend on substituting a different TorchLean revision.

Evidence: `source_review/source_identity_independent.json` and `source_review/review.json`.

## 3. What the theorem establishes

Write the fixed branch count as `q = d + 1`, with `q ≥ 2`. The theorem establishes a strict inclusion between successive exact-real function classes:

```text
H(q, L) is a proper subset of H(q, L + 1), for every natural depth L.
```

The definitions fix a one-dimensional real state, `q` available affine branches per layer, least-index argmax tie handling and a binary affine readout. The gate scores share a quadratic term that cancels in comparisons. The index controls branch count; it is not a theorem for arbitrary degree-d polynomial routers.

The constructive witness repeats a particular tent-fold layer. At the next depth it produces more changes of output label on an ordered rational grid than any member of the preceding class can produce. Identity padding supplies inclusion of the preceding class, completing strict inclusion.

The exclusion quantifies over all parameter choices in that defined shallower class. It therefore establishes more than the failure of one trained model. It concerns exact representability; adding a layer also adds computation. It does not establish an approximation lower bound, training success, a finite-precision guarantee, or a theorem equating an autoregressive reasoning token with one layer of this routing model. Here “constructive” refers to supplying an explicit witness; the development uses standard classical foundations.

The existing page and assessment explain these boundaries well. Historical novelty remains open, as they correctly state. Depth separation and repeated folding have established precedents; the journal task is to identify the exact mathematical or formalization contribution relative to them.

Original declaration: https://github.com/Zetetic-Dhruv/transformer-learning-theory/blob/a8f9406f50220faa43eb70f73d4c3be00c098bec/TLT_Proofs/TemperedDesignLaw/PolyDepthSeparation.lean#L1270

Relevant primary predecessor: https://proceedings.mlr.press/v49/telgarsky16.html

## 4. Frozen archive and preservation: passed

The archive digest matches both copies of the candidate metadata. Its **5,327 files** match the reported count. Every one of the **5,326 manifest entries** matches the actual archived bytes; the manifest itself is the expected single file outside its own hash list.

Every original published Git blob was compared with the frozen release:

- **5,213 files** survive byte-for-byte at their original routes.
- The old root landing page survives unchanged at `original-index.html`.
- Thus all **5,214 original published files** are retained in total.
- Original license and citation metadata are unchanged.

All compact ZIP checksums pass. Its assessment, claim ledger, provenance and proof archive match the full frozen site's copies. All **21 files** inside the downloadable proof archive match the loose public proof-package files. The provenance artifact hashes and sizes match their corresponding release bytes.

Evidence: `archive_review/artifact_integrity.json`.

## 5. Demonstrations: independently reproduced

### Ancestor-query interpreter

Two complete reruns matched the frozen JSON byte-for-byte. The verifier checked the results independently of the interpreter's own correctness checker. Each run contained **2,967 returned answer instances**, with zero false answers. These are answer instances with repetitions, not independent neural trials or 2,967 distinct problems.

| Configuration | Longest link after passes 1–4 |
| --- | --- |
| Original rules | 2, 3, 4, 5 |
| Original rules + 1,000 entries | 2, 3, 4, 5 |
| Added composition rule | 2, 4, 8, 14 |
| Composition rule + 100 entries | 2, 4, 8, 16 |
| Composition rule + 1,000 entries | 2, 4, 8, 16 |

Four deliberately corrupted conditions were rejected: a backward answer, a wrong longest reach, a missing condition and an incorrect slot count. Output SHA-256: `36a11272b97e94a80f22298cc1cb4ea442615263547f953625b8b6ca6eb45ffa`.

The page correctly states that the program/rules and resources change and that this is a recorded symbolic replay. The extra entries alone preserve longest reach while increasing answer breadth; that correction remains visible.

### Formal witness illustration

All six branch-count/depth combinations reproduced exactly. The checks cover **59 rational grid points**, **53 rational midpoints**, the finite change counts `2, 4, 8` and `3, 9, 27`, and four rejected corruptions. Output SHA-256: `f792ac52d311313b344714858cfb6dd9e3f5a9b41da176c3802a1172058b3142`.

The data are calculated with exact rational arithmetic. JavaScript converts the recorded rational coordinates for drawing the SVG; it does not claim to prove the universal separation in the browser. The page assigns the all-depth statement to Lean, which is correct.

## 6. Changes before publication

### One scientific copy correction

The current sentence can read as a statement about arbitrary layers in the family:

> Composing those layers produces an iterated tent function; a threshold reads out a binary route.

Use this exact replacement in the page and sentence-ledger row Q05.2:

> The witness composes specifically chosen layers into an iterated tent function; a threshold reads out a binary route.

The accompanying patch changes only these two occurrences. It passed `git apply --check` against a staging copy of the reviewed files. It has not been applied to the user's working repository or to the frozen archive.

### Production status and social sharing

The candidate still says `LOCAL RC2` and `Publication pending review`. At actual publication, finalize those labels while retaining the accurate manuscript-status label `RESEARCH DRAFT`.

The social image is **1200 × 630**. The current page uses a relative `og:image` and has no `og:url` or canonical link. Configure the chosen public base URL, add canonical and `og:url`, use absolute social-image URLs, and declare the image dimensions and alt text. The Open Graph specification identifies `og:url` as one of its four required basic properties: https://ogp.me/

These are production finalization tasks, not defects in the theorem or numerical evidence. Keep the headline and current scientific scope. Prepare a new immutable candidate because the page bytes will change.

## 7. Verification boundaries and next action

The upload does not include the unpublished local launch Git commit object/history or the deployment/build scripts. The frozen payload, referenced upstream source and preserved original files were independently verified. The clean-checkout assertion and the reported 16 pipeline tests were not independently recreated from this upload. The earlier live-browser review exercised both demonstrations; this archive review did not repeat all 17 reported browser-check groups.

The broader execution library, reported E1–E8 model examples and journal novelty case remain separate work. The public page already distinguishes their status. This review supplies no universal guarantee about deployed LLMs and no journal endorsement.

Use the accompanying `RC2_Next_Codex_Task.md` to make the copy correction, finalize production metadata, retain the new review evidence and prepare the company release with an exact new commit/archive hash. The recommended company destination is `noumenal-ai/transformer-learning-theory`, using a history-preserving company copy; availability and permissions must be checked at the eventual action. Publication should use the existing separate frozen-archive path and normal pushes.

The scientific scope is ready for a public artifact release after these small finalizations. The next journal task is a focused contribution comparison, pursued alongside launch rather than as a new launch gate.
