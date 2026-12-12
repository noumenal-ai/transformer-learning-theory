# Portable one-case checker: path-only adaptation

The archived `check_one_gaussian_failure.py` remains unchanged, with SHA-256:

`e68ae5fadece372e0d8a534f3befe77914ce15f435b040057f7fc6747509b5b0`.

The portable copy removes the fixed workspace root and adds four required arguments:

- `--source-file`: the prepared original `HeadDepth/Symmetric.lean`.
- `--diagnostic-script`: the reviewed `gaussian_lookup_diagnostics.py` copy.
- `--diagnostic-results`: the JSON produced by that diagnostic.
- `--output`: the requested independent-review JSON destination.

Hashing and JSON-reading paths are bound to those arguments. The requested output parent directory is created if necessary. No numerical constants, formulas, operation order, case selection, comparisons, assertions, or tolerance values were changed.

The ASTs of `round32`, `rational`, `encoded`, and `digest` were compared and are identical. The entire 65-line numerical calculation block in `main`, from the fixed n/k/lambda assignment through the high-precision stable-reference bound, is byte-identical. The machine-readable adaptation record records these checks and both script hashes. The remaining differences are the argument parsing and path bindings described above; the archive's existing script/result hashes were not replaced.

The standalone portable command is:

```bash
python3 check_one_gaussian_failure_portable.py \
  --source-file /prepared/lean431/transformer-program/head-depth/HeadDepth/Symmetric.lean \
  --diagnostic-script /bundle/experiments/gaussian_lookup_diagnostics.py \
  --diagnostic-results /results/gaussian_lookup_results.json \
  --output /results/independent_gaussian_review.json
```

This is still a single-case reduced-equation audit, not a trained network, full forward pass, or certified NumPy/GPU kernel.
