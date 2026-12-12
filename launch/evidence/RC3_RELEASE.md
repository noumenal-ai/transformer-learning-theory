# RC3 release preparation

Prepared on 12 December 2026 for the existing Noumenal launch project.
This candidate incorporates the [independent RC2 review](independent-rc2-review/RC2_Independent_Review.md) and its [next-task document](independent-rc2-review/RC2_Next_Codex_Task.md).
The review is a separate execution and source audit, not a journal endorsement.
Journal selection and novelty analysis remain parallel work.

## Reviewed baseline

The reviewed source is `69eda9ed88afdf2961865664cab7b75c4cbb780d`.
The unchanged frozen RC2 archive has SHA-256 `0b508b77b99707bdbb48274d7a0c1d2b68ed62700c469045f764408dbb91eda9`.
The selected proof package has SHA-256 `b11ba623fdf74c91111338a1d063cf572d68f2791eeb719be4cba68564cd1d44`.
The ancestor-query output has SHA-256 `36a11272b97e94a80f22298cc1cb4ea442615263547f953625b8b6ca6eb45ffa`.
The finite formal-witness output has SHA-256 `f792ac52d311313b344714858cfb6dd9e3f5a9b41da176c3802a1172058b3142`.
These proof and demonstration bytes are retained in RC3.
The original RC2 logs, assessment, claim ledger and provenance remain historical evidence with their original identities.

## Independent execution

The supplied review records a fresh Lean 4.29.0 build in a separate Linux environment, using compiler commit `98dc76e3c0a9b856c9b98726b713fb04fab16740` and Mathlib `8a178386ffc0f5fef0b77738bb5449d50efeea95`.
The selected build passed in 112.40 seconds, and the direct report passed in 5.44 seconds after dependency setup.
The six signatures and axiom lists matched the RC2 report, with only `propext`, `Classical.choice` and `Quot.sound`.
The supplied records also report extraction identity, preserved publication bytes and independently reproduced demonstrations.
See the [fresh-check result](independent-rc2-review/fresh_lean/FRESH_CHECK_RESULT.json), [source review](independent-rc2-review/source_review/review.json), [archive review](independent-rc2-review/archive_review/artifact_integrity.json) and [import receipt](independent-rc2-review/IMPORT_RECEIPT.json).
Those executions belong to the independent RC2 review; RC3 preparation does not represent them as a new local scientific run.
The full TorchLean-dependent library, historical novelty and general claims about deployed LLMs remain outside this verification scope.

## Bounded changes

The page and sentence-ledger row Q05.2 now read:

> The witness composes specifically chosen layers into an iterated tent function; a threshold reads out a binary route.

The headline, scientific scope, author credit, theorem sources and demonstrations remain unchanged.
The existing page layout gains a link to this review record in its evidence list.
The production page retains `RESEARCH DRAFT`, uses `PUBLIC RELEASE`, and states: "Research draft · Selected proof subset rechecked · Evidence and scope available."
The configured release date is 12 December 2026.

The build derives canonical, Open Graph and Twitter image URLs from [release-config.json](../release-config.json).
The configured destination is [Noumenal's project Pages URL](https://noumenal-ai.github.io/transformer-learning-theory/).
The unchanged social image is a 1200 × 630 PNG; both image descriptions use a plain hyphen in accordance with the repository writing preference.
The title, descriptions and large-image card are preserved.

## Publication boundary

The company destination is `noumenal-ai/transformer-learning-theory`, as an independent history-preserving company copy.
The original personal repository and site remain intact.
The source commit in the enclosing `release-manifest.json` identifies this candidate, and the separate `candidate.json` identifies the exact frozen archive hash.
Candidate preparation does not publish the page or create a remote repository.
The production labels describe the payload prepared for publication; the candidate record continues to say "Prepared locally; not published" until a separate deployment occurs.
If the actual publication date differs, update the configured date, commit and freeze a new candidate before publishing.
If the public host changes, update the configured base URL and freeze again.
The publication action must consume the reviewed frozen archive and use normal pushes with the preserved deployment ancestry.
Do not use the historical force-push documentation script.

## Focused checks

The RC3 checks are retained in `rc3-checks/`, separately from the original RC2 results.
They cover the sentence correction, production metadata at the company project path, configuration-derived URLs, preserved scientific payloads and the existing release/preservation gates.
No new proof development, neural evaluation, GPU work or model API call is needed for these bounded changes.
