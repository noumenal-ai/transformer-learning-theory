# Exact rational depth witness

This asset evaluates the specific tent-map construction defined in the pinned repository source.
It is a finite executable illustration of the witness, not a Python proof of the universal depth-separation theorem.

## Reproduce

From the repository root:

```sh
python3 launch/demo/depth_witness.py --check
```

To regenerate the saved data after an intentional source change:

```sh
python3 launch/demo/depth_witness.py
```

The code uses only Python's standard library and exact `fractions.Fraction` arithmetic.
The source implementation uses `polyLap`, `polyLapIndex`, and `polyTentMap` from [PolyDepthSeparation.lean at the audited revision](https://github.com/Zetetic-Dhruv/transformer-learning-theory/blob/a8f9406f50220faa43eb70f73d4c3be00c098bec/TLT_Proofs/TemperedDesignLaw/PolyDepthSeparation.lean#L704).
The route convention follows `polyTentRoute_eq`: route zero at output greater than or equal to one half, including ties, and route one otherwise.

## Checked finite cases

| Arity `k` | Witness depth `N` | Observed changes on the grid | Source bound for depth `N - 1` |
| ---: | ---: | ---: | ---: |
| 2 | 1 | 2 | 1 |
| 2 | 2 | 4 | 3 |
| 2 | 3 | 8 | 7 |
| 3 | 1 | 3 | 2 |
| 3 | 2 | 9 | 8 |
| 3 | 3 | 27 | 26 |

The first three columns are computed by the Python program.
The last column transcribes the source theorem `polyRoute_alternations_le`; its universal claim about all shallower members is not established by enumerating this witness.
The exact theorem and dependency-check status belong in the [formal audit](../FORMAL_AUDIT.md).

The implementation repeatedly applies the clamped-lap map, rather than drawing the parity pattern directly.
A separate check verifies all 59 breakpoint values against the independent parity identity `y = j mod 2` on `x = j / k^N`.
The route bits must equal `1 - (j mod 2)`, and adjacent route changes must total `k^N`.
The program also evaluates 53 exact midpoints, checks value one half and the least-index tie result, and confirms consistency with interpolation between their adjacent endpoints.
Those finite midpoint checks do not themselves prove an interpolation theorem at every real input.

Generation and a separate exact-output reproduction passed.
Four corrupted records were rejected: a wrong grid output, a wrong route bit, a wrong midpoint, and a wrong route-change count.
See [generation.json](generation.json) and [verification.json](verification.json).

The data file labels the source theorem separately from computed measurements and records the audited source revision.
The depicted family is a specified one-dimensional routing cascade; it is not an arbitrary trained transformer or an empirical test of mathematical discovery.
Repeated folding and depth amplification have established prior art, including Telgarsky (2016) and Montúfar et al. (2014), linked in the data and in [the capability-context note](../CAPABILITY_CONTEXT.md).
