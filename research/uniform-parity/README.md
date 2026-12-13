# Uniform attention parity: research supplement

This supplement presents the fixed-layer exact-real parity construction, its selected Lean proof export and the recorded numerical precision boundary.
It preserves the reviewed research snapshot `17bf29d` and the published RC4 evidence.
Publication-facing copy and routes are separate from the frozen source snapshot offered below.

- [Public supplement](https://noumenal-ai.github.io/transformer-learning-theory/uniform-parity/).
- [Interactive demonstration](https://noumenal-ai.github.io/transformer-learning-theory/uniform-parity/demo/).
- [Minimal proof ZIP](https://noumenal-ai.github.io/transformer-learning-theory/uniform-parity/downloads/Noumenal_Uniform_Parity_Minimal_Proof.zip): the exact reviewed six-module export, with its successful standalone check and source hashes.
- [Complete research ZIP](https://noumenal-ai.github.io/transformer-learning-theory/uniform-parity/downloads/Noumenal_Uniform_Research_Supplement.zip): the reviewed source snapshot `17bf29d`, including historical local-review labels and receipts; this is not a snapshot of the current deployment.
- [Literal matrix theorem source](https://noumenal-ai.github.io/transformer-learning-theory/uniform-parity/proof/UniformModel.lean) and [bounded numerical reproduction code](https://noumenal-ai.github.io/transformer-learning-theory/uniform-parity/experiments/reproduce_decisive.py).

Start with the [contribution paragraph](docs/CONTRIBUTION.md), [exact statement and evidence status](docs/STATEMENT_AND_SCOPE.md), and [matched prior-work table](docs/PRIOR_WORK_COMPARISON.md).
The selected judgment is a defensible new simultaneous resource statement within the focused comparison, with historical priority unresolved.
The [publication post and 60-second script](docs/POST_AND_VIDEO_SCRIPT.md) explain the capability theorem and its measured precision boundary together.

## Open the demonstration

[Open the public demonstration](https://noumenal-ai.github.io/transformer-learning-theory/uniform-parity/demo/).
To run it locally from this directory:

```sh
python3 -m http.server 8003 --bind 127.0.0.1
```

Then visit <http://127.0.0.1:8003/demo/>.
Serve the whole supplement so proof, report and evidence links resolve.
The browser executes small inputs with its separate binary64 engine and replays the saved large-input NumPy results with explicit labels.
It never executes the large counterexample in the browser.

## Reproduce the proof

With Python 3, Git and Lean 4.31.0 available:

```sh
cd proof
python3 reproduce.py
```

The default target freshly compiles the six-module upper-theorem closure using pinned public dependencies.
`python3 reproduce.py --comparison` includes all thirteen exported project modules and the credited lower-bound comparison.
No private source archive is required.
The [proof README](proof/README.md) documents prerequisites, all conventions, optional cache paths, source credit and exact pins.
The [fresh local check summary](checks/formal/README.md) links successful logs and hashes and documents the interrupted public-network setup attempts separately.
Both targets passed using the isolated complete exact-pinned public cache; a successful cold-network setup is not claimed.
The six-module standalone export was also freshly compiled after adapting the helper to its narrower inventory.
`python3 proof/export_minimal.py --destination /tmp/noumenal-minimal-proof --check-run checks/formal/minimal-export-fresh` creates that smaller proof-only package from this directory, including successful logs and exact source hashes.

## Reproduce numerical evidence and UI checks

The [numerical instructions](experiments/README.md) give a bounded CPU command for the four decisive full-network forwards and one small cross-implementation fixture.
The original numerical programs are imported unchanged; no long sweep, training or paid compute is needed.
The [local report](checks/numerical/NUMERICAL_REPRODUCTION.md) records NumPy, BLAS, kernel environment, thread settings, both highest addresses and the older RC4 platform difference.

The [demo checks](checks/demo/README.md) provide commands for finite engine enumeration, NumPy fixture comparison and browser interaction/layout/evidence-link checks.
These checks validate the numerical implementation and presentation within their finite scope, not the all-length theorem.

## Source preservation

The original research ZIP has SHA-256 `ce943aa35ab0d2423aaf4540330b6a4753c1ac42315670b24b731029f2b8ec6e`.
It is retained at [evidence/Noumenal_Research_Package.zip](evidence/Noumenal_Research_Package.zip), with all 93 received files preserved under `evidence/received/`.
[IMPORT_RECEIPT.json](evidence/IMPORT_RECEIPT.json) records safe extraction and the 92-entry supplied content-manifest check.
Historical failed and successful attempts remain distinguishable; only final successful receipts support check claims.
The [proof source manifest](proof/SOURCE_MANIFEST.json) binds the exact original, RC4 refinement and new theorem bytes to their source revisions and archives.
Public dependency caches, private source archives and compiled theorem objects are excluded from the review package.

## Open scientific questions

The three scientific questions are equivalent prior work, weaker positional assumptions and a finite-precision guarantee.
They are stated precisely in [the scope document](docs/STATEMENT_AND_SCOPE.md).
The public proof and demonstration keep these questions distinct from the completed selected checks.
Journal review is not a condition of access to this supplement.
