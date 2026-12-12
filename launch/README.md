# Noumenal launch candidate

Prepared 12 December 2026 for a near-term public research release.
Publication and journal review are separate from this local checkpoint.

The current checkpoint is [reviewed RC3](RC3_CHECKPOINT.md), continuing the RC2 scientific payload with the independent review's sentence correction and production metadata.
The selected destination is an independent company copy at `noumenal-ai/transformer-learning-theory`, with Pages at `https://noumenal-ai.github.io/transformer-learning-theory/`.
Publication remains a separate action on the exact frozen archive.

## Central decision

Treat Transformer Learning Theory and Presentation and Query as first-class scientific assets with separate evidence paths.
Lead with constructive capability: **What can thinking build?**
The strongest formal-result candidate is the strict all-depth hierarchy for a defined routed affine-branch family, with an explicit iterated tent witness.
Its exact scope, closest prior work and current extracted-subset verification status are recorded in `evidence/FORMAL_RESULT_ASSESSMENT.md`.
This is a candidate model-specific formal contribution; the general benefit of depth and the tent-map method are established ideas, so no world-first claim is made.

Alongside it, retain the independently reproduced finite-round query demonstration.
Its fourth-pass longest reach is 5 under the original rules versus 16 after adding an explicit composition rule and 100 empty workspace entries, with six rounds per pass.
Show the program and resource changes directly.
Published LLM-guided mathematical discoveries motivate a capability-centered opening; the page does not claim that this routing theorem explains those discoveries or arbitrary deployed LLMs.
The earlier limits-led preview is preserved in local commit `5a40e85`.

## Preview

```sh
python3 scripts/build-launch.py
python3 scripts/preview-launch.py --port 8000
```

Open http://127.0.0.1:8000/.
The preview is static HTML, CSS and browser JavaScript.
The build exports the pinned published tree and overlays the launch page and evidence.
It preserves existing article and documentation paths without running Lean, downloading proof dependencies or publishing.

## Source ownership

- `site/`: launch page, replay controls and social image.
- `demo/`: unchanged supplied interpreter and full trace, plus independent verifier and generated summary.
- `formal-subset/`: source-mapped isolated dependency subset for the selected hierarchy, with original proof bodies retained.
- `source/`: unchanged supplied PDF.
- `preserved/`: byte-for-byte recovered published HTML and original landing page.
- `evidence/`: public claim ledger, provenance, reproduction instructions, source audits and limitations.
- `../scripts/`: separate build, preview, candidate preparation and explicit publication tools.

Keep `LICENSE`, `CITATION.cff`, author credit and upstream Git history intact.
Hosting under `noumenal-ai` does not change scientific authorship.
Do not edit generated proof documentation or the original article in place.
The original root landing remains available as `original-index.html` in the preview.

## Reproduction and release

See [reproduction instructions](evidence/REPRODUCE.md), [page claims](evidence/PAGE_CLAIMS.csv), [provenance](evidence/PROVENANCE.json), and [deployment plan](evidence/DEPLOYMENT.md).
The full-project proof build remains separate from verification of the selected extracted hierarchy subset and the symbolic demonstration.
Claims about the wider literal-transformer certificate still need the exact customized dependency closure and declaration-level checks.

After review and a clean source commit, freeze the candidate with:

```sh
python3 scripts/prepare-launch-publication.py prepare
```

That command only prepares a local archive and checksums.
Publication is a separate explicit subcommand that requires the reviewed archive hash and a chosen company destination.
The independent-copy route is selected; recheck company destination availability and access before the separate creation and publication action.
