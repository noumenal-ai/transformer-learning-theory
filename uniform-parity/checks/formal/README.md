# Fresh local formal verification

Both selected proof targets passed freshly on local CPU with Lean 4.31.0 for Apple ARM64 and Mathlib `fabf563a7c95a166b8d7b6efca11c8b4dc9d911f`.
The proof sources were compiled into new, initially empty output directories.
No source file changed during either successful run.
The compiler processes ran sequentially with `-j2`.
No GPU, paid compute, toolchain installation, or modification of a private source checkout was needed.

## Minimal uniform upper theorem

[The minimal result receipt](local-minimal-final-20261213/RESULT.json) records six exact project source modules and one reporting module, all successful, with 27.758 seconds of compiler time.
This target has its own fresh output directory and does not import the seven optional comparison modules.
The exact command from `proof/` was:

```sh
python3 reproduce.py --cached-packages .lake/packages --checks-dir ../checks/formal/local-minimal-final-20261213
```

[The uniform audit log](local-minimal-final-20261213/AuditUniform.log) prints ten advertised declarations and the concrete matrices, positional rule, query token, witness, mask type, score and representation definitions.
The declarations include literal layer uniformity across lengths, the one-head-per-layer profile, scalar gap and margin, the reciprocal identity, matrix-score equivalence, signed margin, representation and mask independence.
Every printed axiom set is exactly `[propext, Classical.choice, Quot.sound]`.
There is no `sorryAx` or custom axiom in these reports.

## Broader comparison

[The comparison result receipt](local-comparison-final-20261212/RESULT.json) records all thirteen exact project source modules and both reporting modules, all successful, with 60.249 seconds of compiler time.
The exact command from `proof/` was:

```sh
python3 reproduce.py --comparison --cached-packages .lake/packages --checks-dir ../checks/formal/local-comparison-final-20261212
```

[The comparison audit log](local-comparison-final-20261212/AuditComparison.log) adds seven printed declarations for the credited one-layer parity obstruction and RC4 constant-width realization.
Together with the uniform audit this gives seventeen audited declarations, each with exactly the same three standard axioms.
This broader target is useful for the resource comparison, but all thirteen modules are not needed for the new upper theorem.
No whole-library or historical TorchLean rebuild is claimed.

## Source and receipt integrity

[INTEGRITY_REVIEW.json](INTEGRITY_REVIEW.json) verifies successful log hashes, source hashes before and after compilation, the seventeen printed axiom sets and the exact selected dependency counts.
[The source manifest](../../proof/SOURCE_MANIFEST.json) records eight unchanged original modules, three unchanged RC4 refinements and two unchanged new uniform sources.
The supplied Linux proof receipts remain unchanged in the received packet and are separate from these fresh local macOS results.
The repository license and original source credits are preserved in the public proof subset.
The original private archive is neither copied into the export nor needed at reproduction time.

[MINIMAL_EXPORT_CHECK.json](MINIMAL_EXPORT_CHECK.json) records the later standalone six-module packaging check.
The export builder preserves the successful minimal receipt and all its logs byte-for-byte, verifies the six theorem files against that run, checks every standalone documentation link, and rejects the absent comparison target.
The reproduction helper now reads its source count and available targets from the package manifest, so the minimal export does not require the broader supplement's seven optional modules.
This changes packaging and source-inventory handling only; the compiler commands and theorem source bytes are unchanged.
After the manifest-handling change, [a fresh standalone-export check](minimal-export-fresh/RESULT.json) compiled the six included modules and `AuditUniform.lean` in 26.289 seconds using the revised helper.
This run had only the six-module source inventory and produced the same printed theorem signatures, definitions and axiom sets.
The broader thirteen-module target was not rerun.
The derived minimal Lake configuration also passed a separate Lean check with Lake's elaborator plugin loaded.
[The original executed helper](executed-reproduce.py) is preserved byte-for-byte with its historical runner hash, and [the exact packaging diff](reproducer-packaging.diff) records the later helper change.

The five new/refinement modules and both reporting modules were checked with warnings treated as errors.
The eight historical modules retain the received warning policy; their successful local logs contain no warnings.
Lean and the public dependency cache remain part of the trusted checking environment.
The receipts record exact dependency Git revisions and clean tracked source status, rather than claiming a fresh rebuild of Lean or Mathlib itself.

## Dependency preparation and unsuccessful attempts

The first read-only cache probe found a missing Mathlib `FDeriv.Pi` compiled object before any selected theorem was checked.
That machine-local diagnostic is kept in ignored `local-20261212/` because it includes a private cache location.
Its failure was a missing dependency object, not a mathematical counterexample or a failed theorem proof.

The package then fetched pinned public dependencies in its own ignored `.lake` directory.
The public cache download stalled near completion; its downloader was stopped after no progress, and the tool returned success despite incomplete objects.
[The preserved preparation attempt](local-comparison-20261212/RESULT.json) then failed on a missing Mathlib `RenameBVar` object.
Missing compiled public dependency files were filled from an existing cache at the same verified Git revision without overwriting already downloaded files.
The canonical successful runs above followed that recovery.

[A later network refresh attempt](local-minimal-20261213/RESULT.json) stalled in Git's HTTPS transport and was stopped.
It did not reach theorem compilation.
The script's public-network dependency setup is therefore provided but is not advertised as a successful cold-network end-to-end test in this environment.
The two successful one-command checks used the isolated, complete, exact-pinned public cache and required no private source input.
A fresh machine still needs access to the public Lean and Mathlib distribution services, as documented in the proof README.

## Scientific boundary

These checks establish the selected exact-real Lean declarations for the explicitly defined model.
They do not establish all-length floating-point correctness, trainability, historical priority, minimal width, or a result about arbitrary pretrained language models.
The positional rule includes an alternating sign and unbounded quadratic and cubic coordinates.
The final query must attend to all positions, including itself.
Those assumptions are visible in the exported sources and printed audit definitions.
