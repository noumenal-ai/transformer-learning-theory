# Reproduce the selected source checks and review artifacts

This helper reconstructs the audited source subsets from the supplied original ZIP, preserves their separate Lean versions and scoped options, and checks the added proofs and audit drivers afterward. Original theorem/module source files are **not redistributed in this helper directory**. No original proof is regenerated or rewritten.

The required input is `Next_Theorem_Sources.zip`, with SHA-256:

```
065717835712b38fc2d9b359386bf681509ecfb69f3f314e90e23d348664f538
```

## Required files and installed tools

The complete reproduction directory has this layout. The final bundle assembler supplies the proof/audit files and main diagnostic from their reviewed copies, then creates `payload_manifest.json` as described below.

```
reproducible/
  reproduce.py
  README.md
  payload_manifest.json
  config/lean431/{lakefile.lean,lake-manifest.json,lean-toolchain}
  config/lean429/{lakefile.lean,lake-manifest.json,lean-toolchain}
  metadata/{source_mapping431.json,source_mapping429.json,reproduction_plan.json}
  proofs/lean431/{GaussianMargin,HeadDepthMarginBridge,ConstantWidthLookup,MixedExchange}.lean
  audits/lean431/{AuditHeadDepth,AuditExchange,AuditModelStore}.lean
  audits/lean429/HistoricalAudit.lean
  experiments/gaussian_lookup_diagnostics.py
  experiments/check_one_gaussian_failure_portable.py
  experiments/portable_checker_adaptation.json
  experiments/PORTABLE_CHECKER_CHANGELOG.md
```

Use Python 3 and already installed Lean **4.31.0** and **4.29.0** distributions. Git is required for dependency identity checks. The optional experiments stage requires NumPy already installed in the Python environment. The reference numerical run used NumPy 2.3.5; every new run records its own version.

The helper never installs or downloads a Lean toolchain. Supply each distribution's real `bin` directory with `--bin431` / `--bin429`. If omitted, the helper only looks for an already installed distribution in the standard elan toolchain directory. It does not invoke the elan dispatcher. Lean and Lake version strings are checked before use; an elan shim directory is rejected.

## 1. Prepare unchanged sources, without network access

From the parent of `reproducible/`:

```bash
python3 reproducible/reproduce.py --help
python3 reproducible/reproduce.py prepare \
  --sources /absolute/path/Next_Theorem_Sources.zip \
  --work /absolute/path/reproduction-work
```

The work path must not already exist. The helper verifies the entire ZIP hash before extraction, rejects duplicate member names, and reads only the **exact archive member names** obtained from the recorded prefix and each source mapping path. Every extracted file is independently checked against its recorded SHA-256. It writes into a temporary sibling and moves that directory into place only when preparation succeeds.

The result contains:

| Project | Original files extracted | Original modules selected for compilation | Original roots |
|---|---:|---:|---|
| `work/lean431` | 233 | 222 | `NeuralArtifacts.GeneralWidth`, `NeuralArtifacts.Policy`, `HeadDepth.DepthAxis`, the nine supplied `ExchangeWitness` modules, and `TLT_Proofs.ModelStore.Machine.Characterization` |
| `work/lean429` | 12 | 12 | `NN.Spec.Floats.RoundFinitenessStaged` and `NN.Spec.Layers.SoftmaxVecCoordReadStaged` |

The 233-file map is the supplied `source_mapping431.json`; the historical map is the `files` array in `source_mapping429.json`. The stored topological orders reproduce the selected original import closures. The eleven other extracted Lean 4.31 files are available source, not an additional claimed fresh compilation result.

The scoped Lake configurations and public dependency manifests are copied byte-for-byte from the audit harness. Original SLT, Cslib and NN option overrides remain in the Lean 4.31 configuration. The historical NN configuration keeps its separate options and toolchain. The configurations omit unrelated monorepo targets, documentation generation, and native backend execution. `HistoricalAudit` remains registered in its original scoped configuration, but the driver is executed from the separate audit folder rather than inserted into the original source tree.

## 2. Reproduce the Lean 4.31 checks

For a new work directory, explicitly allow fetching the recorded public Git dependencies and their Mathlib caches:

```bash
python3 reproducible/reproduce.py lean431 \
  --work /absolute/path/reproduction-work \
  --bin431 /absolute/path/lean-4.31.0/bin \
  --fetch-dependencies
```

The dependency stage uses `lake --keep-toolchain update` with the Mathlib post-update cache hook disabled. It then verifies that the resolved dependency package names, URLs, revisions and subdirectories match the pinned manifest. Every dependency's checked-out Git HEAD must match its recorded revision, its origin must match its recorded public URL, and its tracked worktree must be clean. Only after those checks does it request the public cache with `lake exe cache get`. Fetching the public cache may build Mathlib's cache utility; it does not launch a whole-project build.

The Lean 4.31 Mathlib pin is:

```
fabf563a7c95a166b8d7b6efca11c8b4dc9d911f
```

All transitive public pins are retained in `config/lean431/lake-manifest.json`. The helper checks that external imported `.olean` files exist and uses Lake's `--no-build` mode to verify the external targets are up to date. If dependencies are missing or stale, it stops rather than silently launching a broad Mathlib source build.

Original modules are requested **sequentially in their recorded topological order**, with the original harness's `-j2` Lean elaboration limit. There is no unrestricted `lake build` invocation. After original targets pass, the helper copies and compiles these separate files, in order:

1. `GaussianMargin`, `HeadDepthMarginBridge`, `ConstantWidthLookup`, `MixedExchange` in `work/proofs/lean431`.
2. `AuditHeadDepth`, `AuditExchange`, `AuditModelStore` in `work/audits/lean431`.

The added Lean 4.31 artifacts use `-j2 -DwarningAsError=true`; the original source options come from the scoped Lake configuration. Each audit's `#check` / `#print axioms` output is retained. A `sorryAx` occurrence causes failure. Read the axiom logs to assess the dependencies of the actual declarations; successful compilation alone does not establish their historical novelty or the adequacy of their modeling assumptions.

`ConstantWidthLookup` imports `HeadDepthMarginBridge` and constructs an actual real-valued `Model n (Fin 7) (Fin 2)` with profile `[1,1]` and signed margin greater than one half. Its fixed model/head widths coexist with n+1 target-dependent positional labels and coefficients depending on n and nonzero attention sharpness. The earlier scalar floating-point diagnostics do not execute this new matrix program; its arithmetic operation order differs.

For a work directory whose pinned dependencies and caches are already available, omit `--fetch-dependencies`. This mode verifies them and performs no dependency-fetch command. Repeated builds in the same work directory may be incremental; use a new preparation directory for a fresh local-source build.

## 3. Reproduce the separate Lean 4.29 historical bridge

```bash
python3 reproducible/reproduce.py lean429 \
  --work /absolute/path/reproduction-work \
  --bin429 /absolute/path/lean-4.29.0/bin \
  --fetch-dependencies
```

The historical Mathlib pin is:

```
8a178386ffc0f5fef0b77738bb5449d50efeea95
```

The twelve historical source files are checked with Lean 4.29, not substituted into the Lean 4.31 results. After the two selected target closures pass, `HistoricalAudit.lean` is compiled from `work/audits/lean429` using the historical project's dependency environment and `-j2`. The same dependency identity and unchanged-source checks apply.

## 4. Optional lightweight CPU diagnostics

This stage can run immediately after `prepare`; it does not require a Lean build. It only executes the two explicitly supplied Python diagnostics and requires NumPy already available:

```bash
python3 reproducible/reproduce.py experiments \
  --work /absolute/path/reproduction-work
```

It writes fresh numerical results into `work/experiment_results`, then independently checks the selected n=16,384 float32 failure using exact rational reconstruction. BLAS/OpenMP thread counts are capped at one. No package installer, model API, training job, GPU, Azure service, publication, or remote write is invoked.

The portable checker differs from the archival checker only in path plumbing. `portable_checker_adaptation.json` records both script hashes; the four helper-function ASTs and the 65-line numerical calculation block were compared for identity. The archival checker and its existing result hashes remain unchanged. See the accompanying changelog.

Numerical results concern reduced equations and the specified operation order. They do not certify a full neural execution kernel or every possible float implementation. NumPy/platform differences are recorded; identical semantics should be assessed with the numerical values and independent assertions, not solely a whole-file JSON hash that also includes provenance and implementation hashes.

## Outputs and failure behavior

Every subprocess writes a full log and a compact command/exit/time JSON record under `work/logs/<version>/`. Successful stage summaries are `work/logs/lean431/result.json`, `work/logs/lean429/result.json`, and `work/experiment_results/result.json`. A failed command stops the stage and writes a FAIL summary in an existing work directory, replacing a stale PASS if this is a rerun. No failure triggers dependency repinning, theorem edits, toolchain installation, or a different numerical formulation.

The helper checks the original source and configuration identities before and after compilation. It checks public dependency identities again at the end. Added proof/audit/experiment files must match `payload_manifest.json` before execution. Each subprocess has a default 1,800-second timeout, adjustable with `--timeout`; on POSIX systems its process group is terminated on timeout or interruption.

Only preparation and help were exercised while preparing this helper. The subsequent addition of `ConstantWidthLookup` to the payload and proof order was checked with help only; the preparation record retains the identity of the helper revision used for the earlier preparation checks. The helper is not itself evidence of another completed Lean build; the original audit logs supplied elsewhere in the final bundle document the completed research checks.

## For the final bundle assembler

Place the final checked artifact copies at the ten paths in the layout above. These include four new proof files, four audit drivers, and two diagnostics. The portable checker is already present. Do not put original theorem sources, dependency checkouts, toolchains, or prepared work directories inside this helper directory.

Then, from the parent of `reproducible/`, create the input manifest:

```python
from pathlib import Path
import hashlib
import json
import runpy

base = Path("reproducible")
definition = runpy.run_path(str(base / "reproduce.py"), run_name="packaging_only")
manifest = {}
for relative in definition["PAYLOADS"]:
    path = base / relative
    if path.is_symlink() or not path.is_file():
        raise RuntimeError(f"Missing final artifact: {path}")
    manifest[relative] = hashlib.sha256(path.read_bytes()).hexdigest()
(base / "payload_manifest.json").write_text(
    json.dumps(manifest, indent=2, sort_keys=True) + "\n"
)
```

This records exact artifact bytes; it is not a claim about signature-based provenance or authorship. Include the complete reproduction directory in the final bundle checksum list after assembling it.
