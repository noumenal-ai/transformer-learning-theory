# Next Codex task: finish the reviewed release

Continue the existing Noumenal launch checkout and preserve the frozen RC2 archive. Do not restart the project.

The reviewed RC2 source identifier is `69eda9ed88afdf2961865664cab7b75c4cbb780d`; its site archive SHA-256 is `0b508b77b99707bdbb48274d7a0c1d2b68ed62700c469045f764408dbb91eda9`. The accompanying independent review records what was checked. The remaining changes are a precise explanatory sentence and production metadata, followed by normal release preparation.

## 1. Apply the scientific copy correction

In the launch page and Q05.2 of `launch/evidence/PAGE_CLAIMS.csv`, replace:

> Composing those layers produces an iterated tent function; a threshold reads out a binary route.

with:

> The witness composes specifically chosen layers into an iterated tent function; a threshold reads out a binary route.

The supplied `RC2_Copy_Correction.patch` applies to `launch/index.html` and the sentence ledger. Check it before applying. If source layout has changed, make the same exact sentence correction in the corresponding source, preserving unrelated work. The issue is that arbitrary members of the routing family need not be tent maps.

Retain the headline, layout, exact theorem scope, author credit, prior-work attribution, proof source and demo data. No new experiment or proof development is required for this sentence correction.

## 2. Finalize production status and sharing metadata

Use `noumenal-ai/transformer-learning-theory` as the proposed company repository, with independent company hosting that preserves Git ancestry and leaves the original personal repository/site intact. Recheck the destination through the authenticated account before any creation or push. If it already exists, inspect it and preserve its work; do not overwrite it or change ownership automatically.

For GitHub Pages at `https://noumenal-ai.github.io/transformer-learning-theory/`, configure this as the production base URL. If the chosen host changes, derive the following values from that configured URL rather than leaving stale constants:

- Canonical link and `og:url`: the final public page URL.
- `og:image` and `twitter:image`: the absolute public URL of `social-preview.png`.
- Image width and height: `1200` and `630`; type: `image/png`.
- Image alt text: `What can thinking build? Transformer Learning Theory and Presentation and Query — Noumenal research.`

Keep the existing title, descriptions and large-image card. Preserve `RESEARCH DRAFT` as the manuscript-status label. For the actual public release, replace `LOCAL RC2` with `PUBLIC RELEASE`, use the actual release date, and replace the footer's local/unpublished status with:

> Research draft · Selected proof subset rechecked · Evidence and scope available.

Keep the original RC2 evidence records identified as RC2. Do not relabel their historical results as if they came from a changed experiment.

## 3. Record the review and freeze the revised candidate

Read the independent review and its machine-readable records. Retain the existing local check logs. If incorporating the new review into public evidence, identify the separate environment and exact proof-package/source hashes; it is an independent execution and source audit, not a journal endorsement.

Run the existing sentence-mapping and release/preservation gates needed for these changes. Check the final public-base-path configuration and social metadata. The proof source, proof package, demonstration source and numerical result files should retain their reviewed hashes; no fresh GPU work or broad evaluation is required. Do not repeat all scientific tests merely because editorial metadata changed.

Commit the source changes and prepare a new immutable candidate using the existing release preparation command. RC2's archive hash must not be reused for changed bytes. Verify the new manifest and compare its payload against RC2: every changed or added file must be explained by the sentence correction, production metadata, review evidence, or regenerated release metadata. Preserve all 5,213 original routes and the old landing page at `original-index.html`.

## 4. Make the company release concrete

Prepare the exact commands for a company copy and GitHub Pages configuration. Preserve the original authorship, license, branches/tags needed to retain source history, and the reviewed deployment ancestry. Use normal pushes. The reviewed launch source should be the company repository's main development branch; the deployment should use the separate frozen-archive publication path.

Return the new source commit, full archive SHA-256, concise payload diff, verification results, proposed public URL and exact repository/Pages actions. The next publication action must be tied to those concrete values. Do not use the old force-push documentation deployment script.

Journal selection and novelty analysis continue in parallel. Neither journal acceptance nor recovery of the full TorchLean execution closure is a prerequisite for the precisely scoped release already reviewed.
