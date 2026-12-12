# Constructive capability and launch framing

Source check: 12 December 2026.
This note supports an opening about what computation makes possible, alongside the release's explicit limitations.
The external discoveries below were checked against primary publications; their search runs and proof artifacts were not independently rerun in this session.
The dated results establish that LLM-based systems have contributed new mathematics, without making a claim that each remains the current record.

## Three concrete examples

### FunSearch: a new cap-set construction

FunSearch found a program generating a cap set of 512 vectors in eight dimensions, improving the previous reported size of 496.
The system combined a frozen code-generating LLM with an evolutionary program database and automatic evaluation.
Humans supplied the task, evaluator, and program skeleton, and later simplified and interpreted the discovered construction.
Only four of 140 reported eight-dimensional experiments reached 512, so this was a search-system result rather than a reliable answer from one completion.
It improved a construction and a lower bound; it did not solve the cap-set problem in general.
The article was published online in December 2023 and appeared in Nature volume 625 in 2024.
See the [Nature paper](https://www.nature.com/articles/s41586-023-06924-6), especially Figure 4 and supplementary sections A.3 and E.2, and its [author-hosted manuscript](https://storage.googleapis.com/deepmind-media/DeepMind.com/Blog/funsearch-making-new-discoveries-in-mathematical-sciences-using-large-language-models/Mathematical-discoveries-from-program-search-with-large-language-models.pdf).

### AlphaEvolve: a smaller matrix-multiplication construction

The June 2025 AlphaEvolve white paper reports a search algorithm that found a rank-48 decomposition for multiplying two 4 by 4 complex-valued matrices.
Recursive use of Strassen's construction gives 49 scalar multiplications in that setting.
The result concerns a particular algebraic operation count, not a universal runtime improvement or a solution to the matrix-multiplication exponent problem.
Users provided initial code and evaluation machinery; LLM-generated code changes, execution feedback, and evolutionary selection improved the search procedure.
The paper makes the resulting constructions available for inspection.
See [AlphaEvolve v1, sections 2 and 3.1](https://arxiv.org/html/2506.13131v1).

The [official system description](https://deepmind.google/blog/alphaevolve-a-gemini-powered-coding-agent-for-designing-advanced-algorithms/) identifies Gemini Flash and Pro as proposal generators and automated evaluators as the correctness and scoring component.
This division of labor should remain visible when crediting the discovery.

### AlphaEvolve, Deep Think, and AlphaProof: construction through formal proof

A December 2025 revision of the mathematical follow-up reports lower-order improvements in finite-field Kakeya constructions.
For a three-dimensional case, AlphaEvolve supplied a construction, Deep Think supplied a size formula and mathematical proof, and AlphaProof formalized a proof in Lean.
The authors also describe harder cases requiring manual checking and a Nikodym construction improved by human simplification.
Thus this example includes constructive search, proof generation, formal checking, and mathematical judgment, with their roles distinguished.
It does not establish general autonomous mathematical competence or a proof of the Kakeya conjecture.
See [Georgiev, Gómez-Serrano, Tao, and Wagner, v3, sections 1.5 and 6.1](https://arxiv.org/html/2511.02864v3).
The [accompanying repository](https://github.com/google-deepmind/alphaevolve_repository_of_problems) describes prompts, initial and evolved programs, and verification code for many examples; it does not release the AlphaEvolve system itself.

## What follows for this launch

These examples make a purely incapacity-centered opening unnecessarily narrow.
A useful motivating question is how a system organizes, composes, and checks computations so that it can construct something it could not produce through a simpler computation.
That is a framing recommendation, not a causal conclusion about the cited systems.
No Noumenal theorem has been shown here to explain FunSearch, AlphaEvolve, or their discoveries.
Their human-specified tasks, execution feedback, search state, and verification also make them a different setting from a single frozen transformer forward pass.

Keep three distinct evidential roles visible:

| Role | Release material | Permitted claim |
| --- | --- | --- |
| Established external capability context | The primary studies above | LLM-based discovery systems have produced new mathematical constructions and algorithms in specified tasks. |
| Noumenal research and formal source | Transformer Learning Theory, selected theorem declarations, and dependency audit | The repository develops precise learning-theory and representational claims for defined computational objects; describe only the verified subset at its actual status. |
| Executable illustration | The ancestor-query interpreter and the exact rational depth witness | Readers can inspect particular computations and reproduce their finite outputs locally. |

Place Transformer Learning Theory beside Presentation and Query as a first-class research entry, with separate links to theorem statements, source, existing API documentation, and build status.
The article should supply the broader question and narrative; it should not be the only visible scientific object.
The symbolic demo should explain an idea without carrying the whole weight of the project's claimed formal contribution.

## Closest depth-composition context

Telgarsky's 2016 result uses oscillatory constructions from repeated triangle-like maps to show an approximation separation between deep networks and much shallower networks unless the latter have exponentially many nodes.
This is direct prior art for depth amplification through repeated folding.
See [Benefits of depth in neural networks, COLT 2016](https://proceedings.mlr.press/v49/telgarsky16.html), especially the [paper's construction and crossing-number arguments](https://proceedings.mlr.press/v49/telgarsky16.pdf).

Montúfar, Pascanu, Cho, and Bengio's 2014 work develops input-space folding and compositional reuse to obtain exponentially many linear regions with depth for appropriate piecewise-linear networks.
See [On the Number of Linear Regions of Deep Neural Networks, NeurIPS 2014](https://proceedings.neurips.cc/paper_files/paper/2014/file/fa6f2a469cc4d61a92d96e74617c3d2a-Paper.pdf).
These are constructed representational capacities, not measurements of intelligence or evidence that training finds the constructions.

The coordinated source audit identifies `PolyDepthSeparation.polyDepthGrade_ssubset_succ` as an exact-representation separation in a specified one-dimensional routing-cascade family.
Its parameter `d` gives `d + 1` branches with a common quadratic score term, affine branch maps, and a binary affine least-argmax readout.
The explicit witness iterates a `d + 1`-ary tent map.
For witness depth `N`, its sampled route changes total `(d + 1)^N`, exceeding the source theorem's bound `(d + 1)^N - 1` for the corresponding depth-`N - 1` class.
See [the local formal audit](FORMAL_AUDIT.md) and the [pinned source](https://github.com/Zetetic-Dhruv/transformer-learning-theory/blob/a8f9406f50220faa43eb70f73d4c3be00c098bec/TLT_Proofs/TemperedDesignLaw/PolyDepthSeparation.lean).

The overlap in proof ideas should be credited explicitly.
The candidate contribution is the precise formal development and any further connections actually established in this repository, not the general discovery that depth or composition increases expressive power.
A claim of mathematical novelty needs a more detailed comparison than this bounded launch audit supplies.
The cascade result should not be relabeled as a theorem about arbitrary deployed transformers.

## Three opening variants

### A. Recommended: How computation becomes capability

Suggested opening:

> AI systems already help discover new mathematics.
> What makes a computation capable of building something new from what came before?
> We study how composition changes what a model can represent, and how precise assumptions make those claims checkable.

The first sentence is supported by the three primary examples above.
The remaining sentences pose the research question and describe the intended research program, rather than claiming a universal explanation.
Pair the opening with two immediate actions: inspect a constructive depth witness and read the research.
Introduce the transformer formalization and the essay at equal visual prominence.
This version welcomes the user's constructive emphasis while allowing an exact theorem to anchor the release when its subset check is complete.

### B. Formal result first: What another layer makes possible

Suggested opening:

> In a defined family of routing cascades, one more layer can represent a decision pattern that every shallower member misses.
> Explore the construction, its formal statement, and the assumptions that make the separation precise.

This is the strongest focused opening if the selected theorem and its dependency closure are checked successfully.
Keep “defined family of routing cascades” in the opening, and identify exact representation rather than a measured improvement in reasoning accuracy.
A finite rational plot illustrates the witness; it does not prove the universal lower bound over the shallower class.
Until the formal check succeeds, label the assertion as a source theorem under audit.

### C. Essay first: When answers become tools

Suggested opening:

> An answer can become material for the next computation.
> How does that change what a system can build?
> Follow a reproducible query program, then inspect the mathematical models behind the research.

The first sentence is supported locally by explicit answer reuse in the interpreter.
This version connects most directly to Presentation and Query and is immediately supported by the reproduced demo.
Its weakness is that it foregrounds the illustration more than the formal contribution, so use a prominent adjacent transformer-research entry.

## Minimal action needed

Choose one opening after the selected constructive theorem's check status is known, update the sentence-level page ledger, and rerun the existing browser checks after the content changes.
No new model evaluation campaign, cloud resource, journal decision, or external contact is required for this framing improvement.

## Chosen RC2 opening

The controller selected **“What can thinking build?”**, with the subtitle **“Constructive capability. Precisely stated limits.”**
This question accommodates both first-class assets without asserting a universal mechanism of discovery.
The formal hierarchy supplies the positive construction and its separating argument; the query demonstration supplies a distinct executable account of answer reuse.
The page places each verification status beside its claim and links the external discovery examples as context, not as validation of Noumenal's theorem.
The earlier limits-centered preview remains preserved in local commit `5a40e85`.
