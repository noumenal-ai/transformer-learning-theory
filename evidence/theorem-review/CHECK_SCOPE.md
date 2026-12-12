# Theorem review: check scope and source access

Checked locally on 12 December 2026 for the research integration candidate.
The supplied review archive and all 313 member files are retained byte-for-byte.
`SHA256SUMS` is the original review manifest and covers its original 312 other members.
The additional `IMPORT_RECEIPT.json`, this scope file and the retained ZIP are integration records outside that original manifest.

## Local verification performed

The [import receipt](IMPORT_RECEIPT.json) records the review ZIP identity, private source ZIP identity, file counts and exact source/log hashes.
The review ZIP SHA-256 is `6d0ec0bed072ea8455cd4568257dfbe413db93bec83964928e96fe3f87092174`.
The original private source ZIP SHA-256 is `065717835712b38fc2d9b359386bf681509ecfb69f3f314e90e23d348664f538`.
All 1,330 exported source/configuration records matched their recorded sizes, SHA-256 hashes and Git blob identities.
All 1,345 source-archive manifest entries and 1,346 checksum entries passed.
These are content checks, not independent authentication of repository ownership or remote execution.

After inspecting [the portable helper](reproducible/reproduce.py), its current `prepare` stage passed locally.
It prepared 233 original Lean 4.31 files and 12 original Lean 4.29 files in a private work directory.
All 245 source files and six scoped configuration files were independently rehashed against the archive and plan.
All ten proof, audit and diagnostic payload hashes matched their separate payload manifest.
This preparation ran no Lean build, dependency fetch, installer, numerical experiment or paid service.
The original source archive and source repositories were not changed.

## Successful supplied execution records

The [verification summary](verification_summary.json) describes execution in a separate Linux review workspace.
This integration independently checked the successful receipts and their actual logs, rather than inferring success from audit filenames.

| Supplied check | Verified evidence | Scope |
| --- | --- | --- |
| 222 original Lean 4.31 modules | [Build result](original_build_logs/lean431/result.json) and every selected module log | Selected internal import closures under a scoped package configuration. |
| 12 original Lean 4.29 modules | [Build result](original_build_logs/lean429/result.json) and every selected module log | Two historical custom bridges and their NN dependencies. |
| 56 unique declaration axiom reports | Eight successful receipt/log/source-hash groups listed in the import receipt | Only `propext`, `Classical.choice` and `Quot.sound`, where required. |
| Four new downstream proof files | Exact supplied sources below and their successful hash-matched receipts | Review-time refinements, with original imported theorem bodies unchanged. |

The two source revisions and toolchains remain separate.
The internal revision is `54ab74cfc5c3b905f36efe60740b3f5531fe7d42`, using Lean 4.31.0 and Mathlib `fabf563a7c95a166b8d7b6efca11c8b4dc9d911f`.
The historical TorchLean revision is `896f651255b0465c25cf4446e081139b9f98f571`, using Lean 4.29.0 and Mathlib `8a178386ffc0f5fef0b77738bb5449d50efeea95`.
The historical SoftmaxVecCoordReadStaged build log contains preserved unused-simp-argument warnings and a successful exit.
No zero-warning claim is made for that historical record.
No fresh local rerun of these proof builds was performed during this import.
The portable helper's complete build workflow has not acquired an end-to-end success claim merely because preparation passed.

## Four new proof imports

The supplied directory name `reproducible/proofs/lean431/` is preserved so existing proof imports, hashes and audit links remain valid.

| New source | Checked result | Supplied execution log |
| --- | --- | --- |
| [GaussianMargin.lean](reproducible/proofs/lean431/GaussianMargin.lean) | Uniform exact-real Gaussian-tail and signed-margin bounds at coefficient two. | [Gaussian margin log](audit_reports/heads/GaussianMargin.check.log) |
| [HeadDepthMarginBridge.lean](reproducible/proofs/lean431/HeadDepthMarginBridge.lean) | Connects that margin to the unchanged recovered attention-program/model interface. | [Model bridge log](audit_reports/heads/HeadDepthMarginBridge.check.log) |
| [ConstantWidthLookup.lean](reproducible/proofs/lean431/ConstantWidthLookup.lean) | Actual seven-coordinate, head-dimension-two model with profile `[1,1]` and signed margin greater than one half. | [Constant-width log](audit_reports/heads/ConstantWidthLookup.check.log) |
| [MixedExchange.lean](reproducible/proofs/lean431/MixedExchange.lean) | Explicit mixed-budget specialization with attainment and observable-descent bounds. | [Mixed exchange log](audit_reports/exchange/mixed-check.log) |

The attention model uses exact real arithmetic and masks whose final query sees every position.
Its nonzero sharpness is absorbed into length-dependent weights.
Seven is a sufficient residual dimension, not a proved minimum.
The construction retains `n+1` target-dependent positional labels, growing positional values and unrestricted real parameter magnitudes.
The supplied numerical stress test concerns reduced equations with a specified operation order, not a full execution of these new matrices.
The mixed-budget theorem allows the coupled block's update algebra to change; it is not a consequence of jointly reading unchanged independently updated coordinates.
The finite model-store characterization retains its nested premises and does not provide a universal computable stopping detector.
Historical novelty, learning guarantees and broader implementation claims remain outside these checks.

## Public/private source boundary

This review payload contains the new proofs, audit drivers, source mappings, scoped configurations, execution records and numerical diagnostics.
It does not contain the original private source ZIP or the prepared original source trees.
Full proof reproduction therefore requires authorized access to the exact private archive identified above.
The new proof files and public dependency pins alone are insufficient for a standalone build of the recovered original theorems.
Source publication or a self-contained public proof export is a separate decision.
The original supplied documents and logs retain their wording, source locators and environment paths as historical evidence.
Any public-facing summary must preserve the separate-environment label and these source-access limits.
