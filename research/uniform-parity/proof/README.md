# Public uniform-parity proof subset

This directory contains every project source needed to check the uniform parity upper theorem using public Lean and Mathlib dependencies.
It does not require the private source ZIP or a private repository checkout.
All thirteen imported theorem files preserve their source bytes, including original copyright and attribution headers.
`SOURCE_MANIFEST.json` records their hashes, origins and exact revisions.

## Reproduce

With Python 3, Git and Lean 4.31.0 available, run this command from this directory:

```sh
python3 reproduce.py
```

The script resolves Lean from `PATH` or an existing elan installation, fetches pinned public dependencies, obtains the relevant public Mathlib cache, freshly compiles the six project modules needed for the uniform upper theorem, and prints theorem signatures, definitions and axiom dependencies through `AuditUniform.lean`.
It schedules compilers sequentially with two threads each.
It treats warnings as errors in the three refinement/new sources used by this target and in the reporting module.
The unchanged historical modules retain their existing warning policy.
No GPU or paid service is used.

Use `--lean-bin /path/to/lean-4.31.0/bin` if Lean is not on your executable path.
On Ayush's macOS setup, elan is managed by mise; installing a new development CLI should follow that policy rather than adding an unmanaged binary.
The toolchain and all public dependency revisions are pinned by `lean-toolchain` and `lake-manifest.json`.
Mathlib is `fabf563a7c95a166b8d7b6efca11c8b4dc9d911f`.
The initial public dependency cache download needs network access and several gigabytes of disk space.

The optional broader comparison checks all thirteen included project modules and `AuditComparison.lean`:

```sh
python3 reproduce.py --comparison
```

`--cached-packages /path/to/.lake/packages` uses an existing dependency cache without writing into it, after checking each package's revision and tracked source status.
This cache must contain the requested Mathlib compiled dependencies.
The default path can populate missing cache entries in this package's own ignored `.lake` directory.
`--verify-only` checks all thirteen included source hashes and both declared project dependency closures without compiling.
Each compilation run writes complete logs and JSON receipts into a new timestamped directory under `../checks/formal`; `--checks-dir` can select another new directory.
Fresh compiled objects stay under ignored `.lake/fresh-*`, so an earlier theorem object cannot satisfy a later source check.

## Two different scopes

The minimal uniform upper theorem closure contains six project modules, in addition to the pinned public Mathlib dependency closure:

1. `TLT_Proofs.Bridge.Lipschitz.SoftmaxJacobian`
2. `TLT_Proofs.Bridge.Lipschitz.AttentionLipschitzOnBall`
3. `HeadDepth.Model`
4. `GaussianMargin`
5. `UniformScalar`
6. `UniformModel`

The optional thirteen-module comparison adds `HeadDepth.Grammar`, `HeadDepth.LinearFractional`, `HeadDepth.ThresholdDegree`, `HeadDepth.Symmetric`, `HeadDepth.DepthAxis`, `HeadDepthMarginBridge` and `ConstantWidthLookup`.
Those seven files support the credited one-layer lower-bound comparison and the earlier RC4 construction.
They are not dependencies of the new uniform upper theorem.
The two `Audit*.lean` files only report existing declarations and definitions; they add no mathematical theorem.
Neither target builds the full historical library or TorchLean.

## Export only the six-module theorem

The supplement keeps its optional comparison sources, while `export_minimal.py` creates a smaller standalone directory outside this repository:

```sh
python3 export_minimal.py --destination /absolute/path/to/new-uniform-proof-export
```

The export contains the six exact theorem modules, `AuditUniform.lean`, the public dependency pins, license, credits, reproduction script, a subset source manifest and the byte-identical successful minimal check logs.
Its documentation and evidence links resolve entirely inside the export.
Its reproduction script verifies only the included six theorem files and rejects the absent comparison target explicitly.
The export receipt distinguishes the new packaging manifest and runner hash from the unchanged historical check receipt.
The helper validates source identity and packaging without rebuilding theorem objects or claiming a new proof check.
It creates no archive; the resulting directory can be zipped separately for review or publication.

## Exact statement and model conventions

`UniformAttention.MatrixModel.witness_represents` proves parity for every natural input length, including zero, and every Boolean input in `HeadDepth.Model`.
`witness_margin` proves a signed score strictly greater than `1/2` at sharpness `β = 1`.
`witness_score` connects the actual attention matrix execution to the scalar score analyzed in `UniformScalar.lean`.
`witness_layers_uniform` says the two-layer list is literally equal at every pair of input lengths.
The fixed pair contains two different layers, not one layer with tied weights.
`witness_profile` gives one head in each layer, with seven residual coordinates and two head coordinates.

There are `n` bit tokens followed by one distinguished query token at position `n`.
Bit tokens embed as `[bit, 0, 0, 0, 0, 0, 0]` and the query as `[1, 1, 0, 0, 0, 0, 0]`.
For zero-based position `j`, the common positional map is `[0, 0, (j+1)^2, (j+1)^3, sign(j), 0, 0]`, where `sign(j)` is positive for odd `j` and negative otherwise.
This is one length-independent formula with task-relevant alternating structure and unbounded polynomial coordinates.
It is not a claim about task-independent or bounded positional encodings.

The bottom head has `Q=(8r²,0)`, `K=(bit,0)`, `V=(query_marker,0)` and writes the reciprocal coordinate.
At the query it produces exactly `1 / (k+1 + (n-k) exp(-8(n+1)^2))`, where `k` counts input ones and `r=j+1`.
The top head has `Q=(12 query_marker,-8 reciprocal)`, `K=(r²,r³)` and reads the alternating positional sign.
Its logit is `12r² - 8 reciprocal r³`.
Residual addition preserves the necessary input coordinates; a fixed linear readout selects the output coordinate with threshold zero.
There is no MLP or layer normalization in this model.
The model stores layers top first, so `[topLayer, bottomLayer]` executes the bottom layer first.

Every allowed `Mask n` must let the final query attend to every position, including itself.
Full and causal masks meet this condition.
`witness_mask_independent` proves equal query scores for any two masks satisfying that model condition.
It does not concern masks that hide inputs from the query.

The proofs use exact real arithmetic and exact softmax.
They do not certify IEEE floating-point execution, training, numerical stability at every length, minimal width, novelty, or the capabilities of a general pretrained language model.
The generic scalar table theorem assumes supplied labels are all `+1` or `-1`; it is not a learned-label theorem.
The optional one-layer lower bound is credited prior work in the stated additive-position, linear-readout model.
The combined fixed-head-budget consequence is a mathematical deduction from the existing lower bound and the new upper witness, rather than a new wrapper theorem added here.

## Provenance and verification records

Eight original modules are exact exports from source revision `54ab74cfc5c3b905f36efe60740b3f5531fe7d42`.
Three refinement modules are exact copies from the frozen RC4 release at `3c51b56924c066da1188bb25447e2a9c73b42a62`.
The two new uniform sources are exact copies from the received research packet.
Their imported Linux receipts remain historical evidence in the received packet, separate from the fresh local checks performed during this integration.
The original source ZIP is identified by hash for provenance but is not included or needed for reproduction.
Only the eight authorized original source files were exported; no unrelated private source content is present.

The source license and credits are preserved in [LICENSE](LICENSE) and [CREDITS.md](CREDITS.md).
The fresh check record is described in [the local formal-check summary](../checks/formal/README.md).
