# Reviewed RC3 checkpoint

RC3 continues the existing `launch/noumenal` checkout and preserves the frozen RC2 archive.
The independent review is retained byte for byte under `evidence/independent-rc2-review/`.
See [the RC3 release record](evidence/RC3_RELEASE.md) for the exact correction, review scope and production metadata.
The earlier [RC2 checkpoint](CHECKPOINT.md) remains unchanged.

## Destination and status

Use an independent company copy at `noumenal-ai/transformer-learning-theory`.
Use `https://noumenal-ai.github.io/transformer-learning-theory/` for GitHub Pages, with the root of `gh-pages` as the publishing source.
Push the reviewed launch source as company `main`, retain the original upstream main as `archive/upstream-main`, and preserve the remaining source branches and any tags.
The deployment commit must descend from published base `c91df02f609199f8a1d32637d73771c8b63d4afa` and contain the verified frozen archive's bytes.
Use the existing explicit `publish` subcommand with the new archive SHA-256.
Repository creation, source pushes, deployment and Pages configuration remain separate actions.
The final candidate-specific command sheet is delivered alongside the frozen archive.

## Local workflow

The build reads `site/release-config.json` and renders the public base URL and release date into the static page.
The same configuration is included in the release manifest and candidate metadata.
The configured date is 12 December 2026; freeze a new candidate if publication happens on a different date.

```sh
python3 scripts/build-launch.py
python3 scripts/preview-launch.py --port 8001 --base-path /transformer-learning-theory/
python3 -m unittest discover -s scripts/tests -p 'test_launch_pipeline.py' -v
python3 scripts/prepare-launch-publication.py prepare
```

The preparation command requires a clean committed checkout and refuses to overwrite an existing candidate.
New check receipts are under `evidence/rc3-checks/`; original proof, demo and browser results remain unchanged.
A payload comparison against RC2 must explain every changed or added file and confirm no deleted files, no changed proof or demonstration bytes, all 5,213 preserved original routes and the unchanged old landing at `original-index.html`.
The root page and Q05.2 are the only scientific wording changes.
Additional payload changes are production metadata, independent review evidence and regenerated release metadata.
Journal review, the broader TorchLean closure and future novelty work do not gate this scoped launch.
