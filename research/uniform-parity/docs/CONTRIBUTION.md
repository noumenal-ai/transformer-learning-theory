# Proposed contribution

## Review paragraph

Building on prior reciprocal-count attention, count-to-position lookup and the credited one-layer head law, this supplement gives a Lean-checked construction in which one fixed pair of attention layers computes parity for every finite bit input, including the empty input, with exact-real signed margin greater than one half.
It uses one head per layer, seven residual coordinates, two head coordinates, no MLP or layer normalization, a fixed linear readout and one length-independent positional formula.
The specific contribution is a direct reciprocal-to-cubic-address composition: its second head uses the first head's reciprocal count without an inversion MLP, while a uniform gap bound controls the entire competing softmax mass.
The positional rule supplies an alternating parity feature and unbounded quadratic/cubic values, so the result is a scoped constructive capability theorem, not a training or bounded-precision guarantee.
The local full-network numerical execution makes that distinction concrete: for 4,096 one-bits, float64 returns the correct sign while float32 selects the wrong neighboring address.
The originality claim is limited to the simultaneous resource statement relative to the inspected constructions; reciprocal counting, two-layer parity and positional lookup are credited ingredients, not inventions claimed here.

## Selected novelty judgment

**A defensible new simultaneous resource statement, within the focused primary-source comparison.**

The [matched comparison](PRIOR_WORK_COMPARISON.md) covers the five required version-pinned sources with the same resource fields.
The closest length-dependent Gaussian lookup retains length-scaled positional coordinates and a final ReLU, while the closest fixed two-loop construction uses nonlinear tents.
Removing a zero-count correction or rescaling labels does not remove those simultaneous differences.
The uniform polynomial-position comparator uses four layers, multiple heads and feed-forward processing.
These are concrete differences in the inspected constructions, not a proof that every adaptation is impossible.

The positive argument is the cubic score itself.
For ideal reciprocal `t = 1/a`, the score `12r² - 8tr³` has target-relative gap

```text
-4(r-a)² - (8r/a)(r-a)² ≤ -4(r-a)².
```

The curvature bound is independent of the target address `a`.
By comparison, the simple reciprocal quadratic `2r - tr²` has gap `-(r-a)²/a`, which weakens as the address grows.
The proved cubic construction retains a uniform gap after bounding the actual reciprocal's contamination, then connects the resulting scalar margin to the literal attention matrices.
This identifies what the composition contributes beyond a change of notation.

This judgment does not establish first-ever priority or a large conceptual advance.
The result trades away MLP processing using stronger positional structure and growth, and does not dominate every comparator's resources.
If an equivalent prior construction is found, the proof export and measured numerical result remain useful as an independent refinement.

## Attribution and boundaries

Reciprocal counting is credited to [Yehudai et al., Appendix B](https://arxiv.org/html/2407.15160v3), and reciprocal-affine representations to [Hsu and Xu](https://arxiv.org/html/2608.04243v1).
The near two-loop constructions are [Xie et al., E.4 and E.5](https://arxiv.org/html/2612.12433v1); the uniform polynomial-position comparison is [Kozachinskiy, Steifer and Wałęga, v3](https://arxiv.org/html/2602.05896v3).
The exact one-layer head law and existing formalization are credited to [Viswanathan et al.](https://arxiv.org/html/2610.25341v1).
The eight original source files retain Dhruv Gupta's copyright and authorship notices; the [source credits](../proof/CREDITS.md) and [manifest](../proof/SOURCE_MANIFEST.json) preserve their provenance.
The new proof bytes and supplied author headers are unchanged.

The earlier RC4 count lookup remains a useful checked refinement, but its broad existence statement is plausibly a routine adaptation of nearby lookup work.
The new uniform statement is the research lead.
This supplement makes no claim about the discovery ability of general LLM-based systems and no inference from this parity model to a limit on mathematical discovery.
Journal assessment, campaign reach and historical priority are separate from proof correctness.
