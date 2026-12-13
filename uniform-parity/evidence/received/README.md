# Noumenal research supplement after RC4

Read `Noumenal_Research_Decision.md` first. It is the authoritative assembled status, including fresh proof completion after the numerical experiments were recorded.

## Contents

- `uniform_formal/`: two newly checked Lean files and scalar verification note.
- `formal_checks/`: commands, source hashes, logs and receipts. `*.latest.json` and the corresponding successful attempt log establish final status. Earlier failed attempts are retained as development history, not proof evidence.
- `formal_environment/`: version/pin/source mapping and the exact Lake configuration used. Original repository-backed source modules, the Lean distribution, Mathlib cache and private source ZIP are not duplicated here.
- `matrix/`: execution and precision analysis for the published RC4 seven-coordinate construction.
- `uniform_numeric/`: execution of the new fixed-weight parity construction and a definition-level formal/numeric alignment audit.
- `novelty/`: primary-source comparisons, including the much closer December paper.
- `direction/`: independent mathematical derivation, exact resource consequence and research prioritization.
- `Next_Codex_Research_Task.md`: a single integration/scientific communication handoff.
- `Contribution_and_Demo_Draft.md`: a reviewable contribution paragraph and short demonstration storyboard.
- `reproduce.py`: stages exact source inputs, checks hashes, optionally downloads pinned public Mathlib cache and compiles the selected modules with installed Lean 4.31.0.

The experiment code and historical numerical receipts retain their original candidate wording and hashes. The later proof receipts establish the current theorem status. The numerical implementation is not formally verified as IEEE arithmetic.

## Reproduction inputs

Supply the existing `Next_Theorem_Sources.zip` (SHA-256 `065717835712b38fc2d9b359386bf681509ecfb69f3f314e90e23d348664f538`) and frozen RC4 `site.tar.gz` (SHA-256 `d227d96c21326c42bcd2f4041f0e0cc683e7591d8a76d923fed2f82339881b2f`). The original sources correspond to private revision `54ab74cfc5c3b905f36efe60740b3f5531fe7d42`. Their inclusion in a public export is a deliberate repository integration step.

With Lean 4.31.0 installed:

```bash
python3 reproduce.py --source-zip /absolute/path/Next_Theorem_Sources.zip --rc4-archive /absolute/path/site.tar.gz --lean-bin /absolute/path/lean-4.31.0/bin --destination /absolute/path/new-proof-check
```

Use `--stage-only` to check all inputs and create the minimal project without downloading or compiling. The destination must not already exist. This creates a selected proof project, not a checkout or build of the whole historical library.

The numerical scripts are the original executed versions. They preserve workspace-specific source-provenance paths. See the reports and Codex task for a documented path-only integration. Their full recorded outputs are included and can be inspected without rerunning them.

## Claim scope

The new result is an exact-real representability theorem for a specified attention-only model. It uses an alternating positional feature and growing polynomial coordinates. It does not establish trainability, finite-precision correctness at every length, practical LLM limits, historical priority or a major journal result. The nearest-source comparison makes the potential contribution more precise rather than declaring it settled.
