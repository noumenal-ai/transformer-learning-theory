# Uniform scalar construction: verification status

Verified on 12 December 2026 in the newly prepared pinned Lean 4.31 environment.

## Checked scope

`UniformScalar.lean` imports the previously supplied `GaussianMargin.lean`. It proves the new reciprocal-count approximation bound, cubic score gap, concentration at the desired integer position, and signed margin greater than one half. The parity specialization uses the same alternating positional-label formula for every length.

The three reported declarations are:

- `UniformAttention.uniformLogit_gap`
- `UniformAttention.uniformTableScore_margin`
- `UniformAttention.uniformScalarScore_margin`

Each declaration depends only on `propext`, `Classical.choice`, and `Quot.sound`. No proof holes or new axioms are present in this source. The generic table theorem explicitly assumes all labels are ±1; it must not be described as learning an arbitrary unsupplied label table.

## Exact check

Command from the workspace root:

```sh
python3 research_next/check_formal_modules.py --strict UniformScalar
```

Successful check: `formal_checks/UniformScalar.attempt-003.json` and `.log`.

The compiler invocation uses Lean 4.31, two threads, and `-DwarningAsError=true`. Exit code was zero. The source did not change during the check. The prior attempt had already elaborated all proofs and failed strict mode only on two unnecessary tactic sequence operators; those operators were removed before the successful attempt.

Source SHA-256:

```text
a865b353bc38846fc402a556d22ed07fd635f2253a3c676c6a3f1b94f29cc02e
```

Compiled object SHA-256:

```text
a25f7e0f6f740f1e10e64e50f0154a4615fe301058fdaaca71c54bd155664bec
```

## Boundaries of this receipt

This receipt covers the exact-real scalar proof. It does not by itself certify the matrix implementation, numerical execution, historical novelty, learning behavior, or scientific significance. The matrix bridge has now also passed a separate strict check in `UniformModel.lean`, attempt 004. Its own receipt certifies the connection to the actual matrices; that check is not being folded into this scalar receipt. The positional features have unbounded polynomial magnitude, and native floating-point correctness at all lengths is not asserted.

The independent mathematical review derives the stronger margin greater than 4/5. The Lean theorem intentionally certifies the requested margin greater than 1/2; the stronger informal bound is not being substituted for the checked statement.
