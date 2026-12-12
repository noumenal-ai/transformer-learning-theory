# Additional primary comparisons for the HeadDepth result

Reviewed 2026-12-12. This is a bounded statement-level comparison, not a priority determination or a proof audit of these papers. Original recovered sources were not changed. No additional experiments were run.

## Finding

The additional papers materially strengthen the required related-work section. They do **not establish the exact same two-layer, one-head-per-layer theorem in the inspected statements**. This is a comparison of stated assumptions and resources, not evidence that no prior equivalent result exists. Broad claims that two attention-only layers are powerful, or that parity needs many heads at depth one, already have direct precedents.

The contribution worth evaluating remains the exact symmetric-function head/depth characterization in the supplied model, its fully checked realization bridge, and the newly derived uniform-margin refinement. Its significance depends on explicit accounting for the length-dependent answer table, width, parameter magnitudes, arithmetic precision and decoding. These costs are documented in `HEADS_DEPTH_AUDIT.md`.

## Hu et al.: two-layer universality already exists

**Primary sources:** [ICML 2026 publication record](https://proceedings.mlr.press/v306/hu26af.html); [arXiv v2 full text](https://arxiv.org/html/2504.15956v2).

**Inspected:** v2 theorem/proof text and publication abstract; the accepted PDF was not directly retrievable.

Theorem 3.3 gives two-layer multi-head universality with linear connections; Theorem D.1 adds uniform approximation. The linear maps can mix positions. Lemma 3.2's scalar construction uses a first-layer head sum and one second-layer lookup head. Equation E.46 contains **2d|G_D| heads**, with |G_D|=g^(dn), despite the abbreviated proof sketch's d|G_D| count. Equation E.48 stores target values at grid points; intermediate sequence length grows. The more Transformer-native Theorem G.1 uses **three** multi-head layers, one padding token, positional one-hots, and an intermediate dimension nN+n+1, where N is the approximating ReLU network's width. These statements do not guarantee a fixed [1,1] head profile.

**Comparison:** Uniform approximation can imply exact finite Boolean classification after thresholding; the substantive distinctions are architecture and resource bounds, not merely the word “approximation.”

## Rajaraman, Sundaram and Tesfaye: exact one-layer hierarchy and compactness

**Primary source:** [The Head Complexity of Boolean Functions in Single-Layer Attention, arXiv v1](https://arxiv.org/html/2609.04046v1).

**Inspected:** full-text model, Theorems 1–4 and 7, and the depth question in Section 6.

Theorems 1–2 establish that n-bit parity needs exactly n heads in a single attention-only layer. Lower bounds allow unrestricted joint token-position embeddings, dimension and real precision; the matching construction uses additive embeddings. Theorem 3 gives dimension at most min(kL,qN)+1 for k heads, L output labels, alphabet size q and length N. Theorem 4 gives a bounded-bit rational-parameter realization; this is not a guarantee for a particular floating-point evaluation. Theorem 7 proves that almost all Boolean functions need Ω(2^n/n²) heads. Section 6 asks for an explicit function with an exponential one-layer-versus-multilayer separation. Our n-to-one symmetric result does not answer that stronger question. Their inspected theorems are one-layer results; their parity lower bound is immediate prior art for that component of our comparison.

## Yu et al.: head/width tradeoffs with feed-forward computation

**Primary source:** [The Effect of Attention Head Count on Transformer Approximation, arXiv v1](https://arxiv.org/html/2510.06662v1).

**Inspected:** full-text model, Assumptions 1–3, Theorem 2, and the single-head construction.

Theorem 2 addresses generalized D-retrieval functions using one attention layer, learned input encoding and a feed-forward readout. Part (1) uses D heads and per-head dimension 2. Part (2), under the paper's bounded-embedding/weight and activation assumptions, lower-bounds the FFN parameter count by Ω(ε^(-κ)) for s<D heads, where κ=(T/4−s−D+1)/((n+1)s+1)−1. This lower bound is informative only when the exponent is positive. Part (3) permits one head with dimension n≥Td and a five-layer ReLU readout. The paper's parameter counter charges the encoding/readout FFNs; inverse temperature may grow. This is a direct precedent for trading heads against width and downstream computation, but its nonlinear readout and task class differ from our attention-only symmetric theorem. It reinforces the need to report all resources rather than head count alone.

## Kövér et al.: parameter geometry, not a head-minimum theorem

**Primary source:** [Understanding the Parameter Space Geometry of Transformers Encoding Boolean Functions, arXiv v1](https://arxiv.org/html/2606.08768v1).

**Inspected:** full-text architecture, margin-recognition definition, Corollary 3.4, Theorem 4.5 and Corollary 4.6.

The paper studies fixed architectures with ReLU MLPs, layer normalization and a prescribed positive recognition margin across input lengths. With positive layer-normalization epsilon, Corollary 3.4 rules out eventual nonconstant recognition at fixed margin under its setup. For zero epsilon, Theorem 4.5 and Corollary 4.6 give almost-everywhere statements over a fixed compact parameter space: sufficiently long recognized strings must include a specified number of sensitivity-zero examples. These are asymptotic parameter-volume results under the paper's dimensional assumptions, not a minimum-head formula. They do not contradict our separately chosen, length-dependent constructions with growing numerical magnitudes, including the new fixed-width realization. They also do not supply a training guarantee for our witness. We should not convert either existential expressivity or random-initialization geometry into a claim about successful gradient training.

## Wording implication

Defensible: “An exact head/depth tradeoff for symmetric Boolean functions in a specified softmax-attention-only model, with a machine-checked realization and quantitative margin refinement.”

Do not claim “first two-layer attention-only expressivity theorem,” “first exact parity head hierarchy,” “first depth advantage,” or established historical novelty. The present comparison also leaves the count-and-lookup mechanism's broader lineage intact; the candidate addition is the exact head-count theorem and its formal/quantitative treatment.
