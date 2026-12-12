# Decisive numerical reproduction

The bounded runner executes four full all-token forwards and one small cross-implementation fixture.
It imports the three original received scripts byte-for-byte and does not invoke their sweep entry points.
The imported files and historical receipts remain unchanged.

## Reproduce

From the repository root, use the exact public proof export prepared for this supplement:

```sh
python3 research/uniform-parity/experiments/reproduce_decisive.py \
  --constant-width-source research/uniform-parity/proof/ConstantWidthLookup.lean \
  --model-source research/uniform-parity/proof/HeadDepth/Model.lean \
  --output /tmp/noumenal-decisive-reproduction
```

An existing Python with NumPy is required; the runner installs nothing.
It sets BLAS/OpenMP thread limits to one before importing NumPy, uses query blocks of 128 and applies a 120-second process timer.
It refuses to overwrite a completed result in the requested output directory.
The compact `experiments/demo_trace.json` is generated from that run, so rerun in a separate checkout if the reviewed demonstration payload must remain frozen.
The checked-in execution's original paths and command are recorded in `../checks/numerical/command.json`; those files have the same hashes as the portable proof export.

The selected inputs are:

| Family | Input | Arithmetic | Execution |
| --- | --- | --- | --- |
| Older RC4 matrix construction | n=8192, k=4096, prefix ones, parity labels | float32 and float64 | All tokens, both layers, full mask, β=1, λ=2 |
| New uniform construction | n=k=4096, all ones | float32 and float64 | All tokens, both layers, full mask, β=1 |
| Separate small fixture | `[1,0,1,1,0,1,0,0]` | float64 | Same uniform full forward, n=8, k=4 |

The checks do not repeat the received exhaustive small tests, long query-pruned sweeps, causal-mask runs or block-size experiments.
The saved `traces/*.npz` retain exact input bits, parity labels, eight matrices, final-query logits and weights, and the returned mean or reciprocal and projected query.
Every token output was evaluated, but non-query final states are not retained.
Top-two addresses are sorted by descending formed logit with ascending index as a deterministic tie-breaker.
Every tied maximum is recorded separately in `maximum_indices`.

## Source and entry-point adaptation

No original computation file was patched, so there is no path-diff against an adapted numerical program.
The new wrapper verifies source paths passed as arguments and calls the original `full_model` and `full_forward` functions.
The historical workspace paths in the received scripts are used only by their original `main` entry points, which this wrapper does not invoke.
Their exact hashes, the new wrapper hash and both verified Lean source hashes appear in `results.json`.
The uniform module continues to check its generic matrix evaluator's original SHA-256 before importing it.
The source-alignment report and final formal build receipts remain separate evidence.

The wrapper also uses the unchanged rational helper from `confirm_mechanism.py` to reconstruct the older case's top logits conditional on the locally returned bottom mean.
That check does not independently reconstruct the bottom-layer BLAS reduction, exponential evaluation or readout.
Disagreements would be recorded rather than made to match a different platform's reference.

## Artifact validation

```sh
python3 research/uniform-parity/experiments/validate_receipts.py
```

This reads the saved local artifacts, verifies hashes, exact inputs and dtype, top-two addresses and figure data, and checks all 112 matrix slots in the compact demonstration payload.
It performs no attention forward pass.
`demo_trace.json` separates `uniform_cases`, `older_rc4_cases` and the `small_fixture`.
Its architecture object contains coordinate labels, matrices, token/query/readout conventions and the material assumptions.
The browser's small-input implementation is a separate numerical program and should be labeled as such; it can compare its fixture with the saved float64 fixture without claiming bitwise equivalence for every platform or input.

## Interpretation

All displayed large-input observations are stored results of the local NumPy program, not browser-live inference.
The exact-real theorem is not a floating-point correctness theorem.
The fixed positional rule contains parity and has unbounded quadratic and cubic values.
The `ideal_cubic_reference` diagnostic omits the exponentially small contamination term when k<n and uses float64 arithmetic; it is not arbitrary-precision evaluation of the formal scalar score.
The decisive new case has k=n, so that contamination term is zero, but the diagnostic is still finite precision.
No training, population accuracy estimate, universal failure threshold or arbitrary-length float64 guarantee follows from these five selected forwards.
