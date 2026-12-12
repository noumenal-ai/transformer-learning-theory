# Reproduce this release candidate

This release uses local CPU computation only.
The browser shows a replay of the saved Python results.
It does not contact a model API.

## From the history-preserving launch checkout

```sh
python3 launch/demo/verify_demo.py
python3 scripts/build-launch.py
python3 scripts/preview-launch.py --port 8000
```

Open http://127.0.0.1:8000/.
Python 3.10 or later is sufficient for the demo and static build; there are no Python package dependencies.
The source checkout must include the pinned published Git object `c91df02f609199f8a1d32637d73771c8b63d4afa`.
The static build preserves the article and API documentation from that object without invoking Lean or doc-gen.

The independent verifier runs the interpreter twice, requires byte-identical output, and checks all returned pairs with a separate chain-order oracle.
All 2,967 checked instances must be true; these include repeated answers across passes and conditions.
A finite pass is not asserted to return every true ancestor pair.

## From downloaded demonstration files

Download [the interpreter](../demo/ancestor_query_demo.py) and run:

```sh
python3 ancestor_query_demo.py --output /tmp/ancestor-query.json
```

Compare the resulting JSON with [the complete saved output](../demo/ancestor_query_results.json).
Its expected SHA-256 is `36a11272b97e94a80f22298cc1cb4ea442615263547f953625b8b6ca6eb45ffa`.
For the independent checker, download [verify_demo.py](../demo/verify_demo.py), the interpreter and the saved output to the same directory, then run `python3 verify_demo.py`.
Read [translation choices](../demo/README.md) alongside these results.
The original Common Lisp program was not executed in this session.

## Website and release checks

```sh
python3 -m unittest discover -s scripts/tests -p 'test_launch_pipeline.py' -v
node --check launch/site/demo.js
node scripts/tests/launch-browser.mjs
```

The browser check requires Playwright and a Chromium installation, with the preview running.
Its source documents environment overrides for the locally bundled runtime.
These are developer checks, not requirements for using the static page or running the demonstration.

## Constructed depth witness

```sh
python3 launch/demo/depth_witness.py --check
python3 launch/evidence/formal-checks/tent_display_check.py
```

The first checks six finite exact-rational instances against a parity oracle, including midpoint and threshold tie cases.
The second independently evaluates the literal gate scores and compares them with the piecewise fold.
These checks validate the finite visualization; they do not replace the universally quantified Lean theorem.

## Formal checks

The selected hierarchy has an isolated dependency subset with source mapping at `launch/formal-subset/`.
See [the formal-result assessment](FORMAL_RESULT_ASSESSMENT.md) and [subset instructions](../formal-subset/README.md) for the exact command and observed outcome.
The subset retains original definitions, statements and proof bodies while isolating two support blocks from broader imports.
It must not be described as a successful build of the entire original project.


See [the formal source audit](FORMAL_AUDIT.md) for exact available source, selected hypotheses, dependency gaps and checks not run.
The demonstration does not depend on those formal claims.
No successful full-project Lean build is claimed.
The selected subset passed its pinned Lean build and direct axiom report.
[RESULT.json](formal-subset-checks/RESULT.json) records all six declarations, their standard-only axioms, exact pins and scope.
[The complete report](formal-subset-checks/report.log) prints actual signatures and definitions.

## Publication is separate

The build and preview commands have no remote write operation.
After committing the reviewed source, `python3 scripts/prepare-launch-publication.py prepare` freezes a checksum-addressed local release archive.
See [the deployment plan](DEPLOYMENT.md) for the distinct, explicit publication action.
Do not use the historical `scripts/build-and-deploy-docs.sh` for this release; its default path force-replaces the publication branch.
