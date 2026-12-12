# Decisive full all-token reproduction

The two requested float32 failures were reproduced locally with the supplied numerical programs unchanged.
Their float64 counterparts return the correct even-parity sign.
Four decisive full forwards and one separately labeled small fixture completed in 1.062 seconds, with a measured peak process RSS of 77.8 MiB.
This is an execution record, not an architecture speed benchmark.

## Local environment and scope

The run used Python 3.14.6, NumPy 2.5.1, Apple Accelerate framework 1.11, ARM64 macOS 26.5.2 and Darwin kernel 25.5.0.
Full configuration and SIMD/runtime information are in `environment.txt` and `results.json`.
The NumPy configuration identifies Accelerate but does not disclose an internal BLAS microkernel version.
OpenBLAS, OpenMP, MKL, Accelerate and NumExpr thread-limit environment variables were set to one before importing NumPy.
The actual worker count was not independently measured.

All five runs evaluate every token in both layers with a full mask, β=1 and query block size 128.
The old RC4 case additionally uses λ=2.
The eight Q/K/V/O matrices, row-max-subtracted softmax, dtype-specific sum and residual/readout operations are the received implementation's original NumPy operations.
Only the new bounded entry point chooses the cases and writes additional trace/provenance fields.
The 120-second timer did not fire.
No generators, long sweeps, training, GPU work or proof compilation were run by this numerical task.

## Decisive observations

All selected decisive inputs have even parity, requiring a negative raw score.
Positive raw scores below are errors, not positive evidence margins.

| Construction | Input | Dtype | Local raw score | Maximum count indices | Correct |
| --- | --- | --- | ---: | --- | --- |
| Older RC4 | n=8192, k=4096, prefix ones | float32 | +0.3330352306365967 | 4095, 4096, 4097 | No |
| Older RC4 | n=8192, k=4096, prefix ones | float64 | -0.5741968756372875 | 4096 | Yes |
| New uniform | n=k=4096, all ones | float32 | +0.9993293285369873 | 4095 | No |
| New uniform | n=k=4096, all ones | float64 | -0.9999876876326789 | 4096 | Yes |

The new uniform scores match the supplied full-mask reference observations exactly.
The old RC4 float32 reference had score +0.06304498016834259 and two maxima, 4096 and 4097.
The local program produces the same wrong parity classification with a different mean and three-way maximum.
The old float64 score differs from its supplied reference by approximately -1.25×10⁻⁹, retaining the correct classification and target maximum.
These platform differences remain visible in `reference_comparison`; the reference numbers were not imposed as required outputs.

## New construction: the attention maximum shifts

Count index j is zero-based, and its positional address is r=j+1.

| Dtype | Count index | Address r | Formed logit | Attention weight | Label |
| --- | ---: | ---: | ---: | ---: | ---: |
| float32 | 4095 | 4096 | 67,141,624 | 0.9996646642684937 | +1 |
| float32 | 4096, target | 4097 | 67,141,616 | 0.00033535013790242374 | -1 |
| float64 | 4096, target | 4097 | 67,141,636 | 0.9999938438163394 | -1 |
| float64 | 4095 | 4096 | 67,141,624.00195265 | 0.000006156183660522753 | +1 |

The locally returned float32 reciprocal is 0.00024408103490713984, implying count 4095.999999940381.
The float64 reciprocal is 0.000244081034903588, implying count 4096.
The actual float32 top attention concentrates on the wrong neighboring parity label.
These are full-network final-query traces, not substituted exact-count evaluations or arbitrary-precision certified kernel results.

## Older RC4 arithmetic check

The local float32 bottom mean is exactly 16383/32768, and its projected top query is `(16385, -2)`.
The original `confirm_mechanism.py` rational rounding helper reproduces all 8,193 locally formed top logits conditional on this recorded mean.
The maximum logit is 33,558,528 at indices 4095, 4096 and 4097.
Each receives attention weight 0.3332587778568268.
The top-two address list includes 4095 and 4096 using an explicit ascending-index tie-breaker; `maximum_indices` preserves the third tied maximum.
This conditional reconstruction does not independently check the BLAS accumulation that produced the mean or certify softmax and readout rounding.

## Small fixture and demonstration data

The separate n=8 fixture `[1,0,1,1,0,1,0,0]` has k=4 and returns float64 score -0.9999366560501148.
Its reciprocal is 0.2, projected query is `(12, -1.6)`, maximum is count index 4 and target attention weight is 0.9999683280250569.
The fixture's nine logits and weights are included in `experiments/demo_trace.json` for the browser implementation comparison.
It is one additional check, not part of the four decisive large cases or a new small-input sweep.

The demonstration payload includes the fixed uniform matrices, all 112 dense projection slots, ten nonzero entries, coordinate labels and token/query/readout rules.
Both matrix-byte hashes match the supplied uniform receipt.
All exact selected inputs, matrix arrays and final-query trace arrays are retained in five compressed NPZ artifacts with SHA-256 hashes.
`validation.json` records the consistency checks between these arrays, the numerical result and the compact UI payload.

## Limits and reproduction

The numerical evidence supports a precision limitation of the specified execution, while leaving the exact-real theorem intact.
The positional rule explicitly encodes parity and contains unbounded quadratic/cubic magnitudes.
The `ideal_cubic_reference` is a diagnostic that omits positive zero-key contamination when k<n; it is not an arbitrary-precision formal-score implementation.
The new decisive case has k=n, where that contamination term is zero.
No universal float32 failure length, learned generalization, task-independent encoding, population accuracy or arbitrary-length float64 guarantee is claimed.

The unchanged imported programs, source hashes, selected invocation and new wrapper hash are linked in `results.json` and `command.json`.
See `../../experiments/README.md` for the portable command using the public proof export.
The recorded execution initially verified identical source bytes in the frozen RC4 and recovered source locations; the later public export identity was checked without rerunning the forwards.
