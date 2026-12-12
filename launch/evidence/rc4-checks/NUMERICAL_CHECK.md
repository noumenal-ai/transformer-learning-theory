# RC4 numerical receipt validation and selected CPU rerun

Checked 12 December 2026.
The supplied main sweep was validated as recorded evidence; it was not rerun during this integration.
The selected independent arithmetic checker was inspected and executed locally with existing Python 3.14.6 and NumPy 2.5.1, with BLAS and OpenMP thread counts set to one.
The supplied numerical run used NumPy 2.3.5.
No package installation, GPU, training, paid service, or matrix-network execution was used.

## Supplied main sweep

`numerical-validation.json` records eight passing receipt checks.
All 2,568 unique conditions match the declared input lengths, selected counts, bit arrangements, coefficient choices, precision modes and two arithmetic programs.
All 88 summary groups agree with the condition rows.
The 43,690 reported exhaustive small input/profile pairs have the expected counts for input lengths zero through seven, and their recorded minimum signed scores exceed one half.
These are receipt consistency checks, not a second execution of those pairs.

There are 36 recorded adversarial-readout failures, all in the staged float32 source program.
Nine occur in each of four groups: input length 16,384 with coefficient 2 or 16,385, and input length 65,536 with coefficient 2 or 65,537.
The counts describe the selected experiment only and are not a population accuracy estimate.
No reported failures occur in the centered-control rows, which evaluate a different floating-point program.

At input length 16,384, count 8,192, coefficient 2 and the prefix arrangement, the supplied staged program records four tied maxima and adversarial readout `-0.5000419616699219`.
That coefficient-2 observation belongs to the main sweep and was not independently reconstructed here.

## Independently reconstructed case

The fresh run uses input length 16,384, count 8,192, coefficient 16,385, prefix arrangement and float32.
All 16,385 formed logits match exact rational binary32 rounding with nearest-even ties for the specified operation order.
The maximum is `1,099,578,736,640` at positions 8,190 through 8,194.
The next lower logit is 131,072 below it.
The stored bottom mean is exactly `16383/32768`; its exact effective count is `8192 - 1/32768`, even though the subsequent float32 reconstructed count rounds to 8,192.

The observed adversarial readout is `-0.6000000238418579`.
Exact real softmax applied to the already rounded logits gives the correct position strictly less than one fifth of the mass because five maxima tie and all other exponential terms are positive.
The valid label profile positive only at the correct count therefore has signed score strictly below `-3/5` even before choosing a floating-point exponential implementation.
This is a failure of the staged numerical realization, not a contradiction of the exact-real theorem.

Every numerical field in the fresh independent receipt agrees with the supplied independent receipt.
The differing fields are the NumPy version and the hash of the portable checker.
The portable checker's four numerical helper ASTs and complete 65-line numerical calculation block match the archival checker, with only path plumbing adapted.
The archival script and receipts remain unchanged.

## Source and figure identity

The reduced equations correspond to `HeadDepth/Symmetric.lean` at source revision `54ab74cfc5c3b905f36efe60740b3f5531fe7d42`.
Its checked SHA-256 is `7383d01bbae5ddabb612257551af9044d534b4bb91aff7606eacd44027b40c4a`.
The diagnostic implementation SHA-256 is `110fa1e343c91d57bc8d526442817e6b3b7c11335ef2b26377cec602b6adfc80`.
The supplied main result SHA-256 is `f127124ec5a52a2627474ca3a0f81e4fe541c14edda075d8de75ee4f85de1876`.
All nine plotted ideal and formed logit differences were checked against the supplied independent receipt and its recorded source hash.

## Practical limits

These diagnostics evaluate reduced equations and explicit arithmetic staging.
They do not execute the new seven-coordinate, head-dimension-two matrix realization, whose arithmetic order may differ.
The centered control also changes the floating-point program and is not a proved finite-precision repair.
The exact rounding check covers parameter/logit stages, not a general proof of NumPy reduction, exponential or normalization kernels.
The displayed centered reference values of one reflect floating-point underflow of positive real tails.
No empirical LLM or learned-generalization claim follows from these checks.

Receipts: `independent-gaussian-command.json`, `independent-gaussian-rerun.log`, `independent-gaussian-rerun.json` and `numerical-validation.json`.
`validate-numerical-receipts.py` accepts the received bundle, prepared source file and local rerun as explicit path arguments.
