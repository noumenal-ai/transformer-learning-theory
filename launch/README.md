# Noumenal launch candidate

Prepared 12 December 2026 for a near-term public research release.
Publication and journal review are separate from this local checkpoint.

## Central decision

Lead with the independently reproduced finite-round query demonstration.
The exact comparison is fourth-pass longest reach 5 under the original rules versus 16 after adding an explicit composition rule and 100 empty workspace entries, with six rounds per pass.
Present this as a symbolic illustration with changed program and resources.
Do not use unreproduced LLM outcomes, a universal reasoning ceiling, or an unverified new theorem as the central result.
The working title remains **The Limits of Thinking Longer**, immediately scoped by the page's symbolic-program description.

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
The full-project proof build is not a gate for this scoped symbolic release because the page does not depend on its theorem claims.
A later theory-centered release needs the exact customized dependency closure and declaration-level checks.

After review and a clean source commit, freeze the candidate with:

```sh
python3 scripts/prepare-launch-publication.py prepare
```

That command only prepares a local archive and checksums.
Publication is a separate explicit subcommand that requires the reviewed archive hash and a chosen company destination.
Do not create the same-name company repository until choosing transfer versus independent copy.
