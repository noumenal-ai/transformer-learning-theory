# Scope, limitations and correction record

## Two assets and two evidence paths

The formalization is a first-class asset alongside the query manuscript.
The selected constructive statement is a strict depth hierarchy for a defined one-dimensional routed model with fixed arity, common quadratic score terms, affine branches and a binary affine readout.
Its explicit tent construction demonstrates representational capability while the separating bound makes that capability precise.
See [the result assessment](FORMAL_RESULT_ASSESSMENT.md) for source integrity, current kernel-check status, premises and prior work.
This is an expressivity theorem, not a guarantee that training finds the construction, a general approximation lower bound, or an explanation of every LLM-based discovery.
The arbitrary-arity hierarchy is the strongest model-specific original-contribution candidate found in this audit; novelty and priority have not been established by exhaustive literature review.

## The reproduced query result

In the supplied finite-round ancestor-query program, with six rounds per pass and four passes, adding an explicit transitive ancestor rule plus 100 empty workspace entries changes the fourth-pass longest returned link from 5 to 16.
The world has 32 parent edges connecting 33 named nodes.
This is a reproducible result of an independent Python port of the manuscript's symbolic illustration.
It is not a pretrained-model experiment or verification of a new theorem.

## What changed between conditions

The composition condition adds a program rule.
The empty entries add slots because this interpreter defines the open-question capacity as the length of the world.
The conditions differ in rules, available workspace and operation counts.
Longest link is a reach metric, not an accuracy score or equal-compute speedup.
Answers returned by a pass are appended for use in the next pass.
This explains the program's mechanism; it is not evidence of the same mechanism inside an LLM.

## Verification boundary

The graph check and an independent chain-order oracle establish that the returned ancestor pairs are true in this chain.
They do not establish completeness of a bounded pass, correctness on all possible inputs, equivalence across Lisp implementations, or a theorem about neural networks.
The 2,967 answer instances include repeated answers in different passes and conditions; they are not 2,967 independent experimental tasks.
Stable answer-discovery order is an explicit translation choice because Common Lisp leaves `set-difference` ordering unspecified.
The original Lisp runtime was not executed here.

## Corrections visible in RC1, 12 December 2026

1. Extra empty entries under the original rules leave longest reach unchanged at 2, 3, 4, 5, but change answer counts from 49, 79, 108, 136 to 63, 93, 122, 150.
   The manuscript's broader “changes nothing” wording is not supported by this port.
2. The chain definition contains 32 edges and 33 nodes; describe that definition precisely rather than repeating the manuscript's “32 people” phrase.
3. The manuscript's reported inverse example concerns one autoregressive completion, not an isolated forward pass.
   No numerical model-performance claim from that example is used on the launch page.

The preserved article and supplied PDF remain unchanged as historical source artifacts.
This correction record accompanies them; it does not silently rewrite either artifact.

## Claims not promoted

The 24-versus-65,535 refinement illustration, universal reasoning ceilings, model success rates, conditional float32 certificates, arbitrary polynomial-degree wording and neural-intervention predictions are not central evidence for this release.
The constructive routed-family hierarchy is separately promoted at its stated verification scope.
The other claims' status and source requirements remain in [the full claim ledger](CLAIM_LEDGER.csv) and [formal audit](FORMAL_AUDIT.md).
Raw E1-E8 model traces and scoring records are required before promoting reported examples to reproduced model evidence.
No model/API sweep, Azure job, researcher contact or journal submission was performed.
Journal review remains a separate workstream.

## Updating the release

A future revision should retain this version's source hashes, describe corrections explicitly, and rebuild the claim-to-evidence map before publication.
Broader execution-certificate or neural-model claims need corresponding inspectable source and verification, not just a stronger headline.
