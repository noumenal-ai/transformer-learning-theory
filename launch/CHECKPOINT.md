# First launch-preparation checkpoint

Completed locally on 12 December 2026.
No public deployment, repository creation or transfer, paid compute, model API call, outreach, or manuscript submission was performed.
Journal review remains independent of this release.

## Working preview

The preview runs at http://127.0.0.1:8000/ while the local server is active.
From this repository, rebuild or restart it with:

```sh
python3 scripts/build-launch.py
python3 scripts/preview-launch.py --port 8000
```

[Desktop screenshot](evidence/browser-checks/desktop.png), [phone screenshot](evidence/browser-checks/phone.png), and [320-pixel screenshot](evidence/browser-checks/narrow-phone.png) were captured and visually inspected.
The page includes an interactive recorded replay, prediction controls, per-pass reach/answers/slots, a complete static table, scope labels, source links, author credit and a static social image.

## Preservation and changes

The source repository was cloned with full history into this child directory, its remote renamed `upstream`, and the local branch `launch/noumenal` created.
Main, gh-pages and the preservation-fix branch match all three packet revisions.
A verified complete Git bundle and initial ref inventory are retained in the sibling `preservation/` directory.
All eleven original packet artifacts match the supplied artifact manifest and remain unchanged.

The published article was recovered byte for byte into versioned source.
The static builder preserves all 5,213 existing published files other than the replaced root landing page, with the old landing retained at `original-index.html`.
The supplied PDF retains its own identity; its exact authoring source/build recipe was not located.
Original license, citation metadata, proof sources, dependency pins and historical deployment script remain unchanged.

Added a static launch page, unchanged supplied demo plus independent verifier, evidence package, local preview/build commands, immutable candidate packaging and a distinct explicit publication command.
The publication path uses a normal descendant commit and non-force push of the reviewed archive.
See [the deployment plan](evidence/DEPLOYMENT.md) for its checks and rollback procedure.

## Claim-evidence status

| Claim | Status for this release |
| --- | --- |
| Explicit composition rule plus 100 workspace entries changes fourth-pass longest reach from 5 to 16 | Independently reproduced in the fixed symbolic interpreter; changed rules/resources stated |
| Extra entries alone leave longest reach unchanged but increase answers | Reproduced; correction visible on the page |
| Five manuscript reach sequences and 2,967 returned answer instances | Reproduced; all pairs checked, zero false; repeated answers and incompleteness limits stated |
| LLM success rates, universal reasoning ceilings and measured neural mechanisms | Not used as release evidence |
| Pooled bound, literal float32 certificate, routing hierarchy and finite-store claims | Source audit recorded; no fresh full Lean build or axiom report claimed |

[The updated claim ledger](evidence/CLAIM_LEDGER.csv) retains all seventeen packet claims.
[The page mapping](evidence/PAGE_CLAIMS.csv) records 61 sentence and dynamic-display entries with evidence locators, revisions, assumptions and status.
[Provenance](evidence/PROVENANCE.json) records upstream revisions, preserved artifact hashes and scope.
The enclosing generated `release-manifest.json` identifies the committed release source and every deployed file hash.

## Checks performed

- Original packet integrity: all eleven manifest entries matched.
- Git preservation: complete bundle verified; upstream main and published refs matched the expected snapshot.
- Demo: exact reruns matched the supplied JSON; independent chain oracle checked 2,967 answer instances per run with zero false answers.
- Verifier controls: four deliberately corrupted records were rejected.
- Build preservation: all 5,213 retained public files matched their original SHA-256; no remote operations.
- Release pipeline: fourteen E2E tests passed, covering preservation, subpath HTTP and redirects, deterministic archives, source/output ownership, committed-input equality, archive validation and publication guards.
- Browser: thirteen check groups passed across all five configurations and four passes, keyboard interactions, 1440/390/320-pixel layouts, reduced motion, no-JavaScript and failed-fetch fallbacks, all page-local links and project subpaths.
- Normal page: zero external requests, console errors or uncaught page errors.
- JavaScript syntax and whitespace checks passed; page claim groups all have evidence mappings.
- Formal check: exact Lean 4.29 was installed through existing mise-managed elan; the attempted pinned build was stopped during dependency retrieval with exit 143 because customized TorchLean remained unavailable.
  Compilation did not complete and no axiom report was obtained.

Detailed outputs are in `evidence/demo-checks/`, `evidence/release-checks/`, `evidence/browser-checks/` and `evidence/formal-checks/`.
The article-loss and redirect failures were reproduced before their replacement/fix, with passing E2E regressions retained.
The existing browser bundle lacked its requested Chromium binary; installed system Chrome supplied the browser checks without installing another browser.

## Smallest remaining publication decisions

1. Review and accept this narrow symbolic-illustration release candidate, including its visible limits and preserved broader article.
2. Choose the company repository/Pages destination and ownership route.
   Company admin access is available; source-owner cooperation is needed for transfer because this account has read-only source access.
   An independent history-preserving company copy can leave the current article URL intact.
   Do not create a conflicting same-name repository before deciding on transfer.

No missing scientific source is a blocker to publishing the precise symbolic result shown here.
The exact customized TorchLean closure, declaration mapping for broader manuscript results, E1-E8 model records, certificate nonempty-regime check and PDF authoring source are dependencies for stronger or maintained future claims, not for this narrow page.
Journal selection, submission, acceptance and GPU experiments are optional later work.

## Recommended next action

Review the working preview and frozen candidate, then choose independent company hosting if retaining the existing personal article is desired.
If canonical ownership transfer is preferred, coordinate that decision with the source owner and preserve the old Pages URL explicitly.
Publication must use the reviewed archive's exact SHA-256 through the separate `publish` action, never the mutable preview directory.
