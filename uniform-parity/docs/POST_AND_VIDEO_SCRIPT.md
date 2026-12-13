# Public explanation

The [public demonstration](https://noumenal-ai.github.io/transformer-learning-theory/uniform-parity/demo/) contains a 60-second guided tour, editable small inputs, exact matrices and links to the evidence.
This document supplies the publication text and script; its reader-test plan remains unsent.

## Short post

What does a proof of a transformer's capability actually guarantee?

We have a Lean-checked construction: the same two attention layers compute parity at every finite input length, with an exact-real signed margin greater than one half.
It uses one head per layer, seven coordinates per token and no MLP.
Its fixed positional rule contains an alternating parity feature and growing quadratic/cubic values.

That arithmetic condition matters.
On 4,096 one-bits, our full-network float64 execution returns the correct even answer; float32 shifts attention to a neighboring address and returns odd.
The real-valued theorem and the measured computer execution answer different questions.

The proposed contribution is direct reciprocal-to-cubic addressing under simultaneous uniformity, no-MLP, linear-readout and constant-margin constraints.
Reciprocal counting and positional lookup have precedents; our comparison credits them and leaves historical priority open.
Explore the [demonstration](https://noumenal-ai.github.io/transformer-learning-theory/uniform-parity/demo/), inspect the [statement and assumptions](https://noumenal-ai.github.io/transformer-learning-theory/uniform-parity/docs/STATEMENT_AND_SCOPE.md), and download the [checked minimal proof](https://noumenal-ai.github.io/transformer-learning-theory/uniform-parity/downloads/Noumenal_Uniform_Parity_Minimal_Proof.zip).
The [source, recorded traces and prior-work comparison](https://noumenal-ai.github.io/transformer-learning-theory/uniform-parity/) accompany the result.
Reciprocal-count attention is credited to Yehudai et al.; the focused comparison also credits Hsu and Xu, Xie et al., Kozachinskiy, Steifer and Wałęga, and the one-layer head law of Viswanathan et al.
The [complete research download](https://noumenal-ai.github.io/transformer-learning-theory/uniform-parity/downloads/Noumenal_Uniform_Research_Supplement.zip) preserves reviewed source snapshot `17bf29d`, rather than the current publication layout.

## Sixty-second script

| Time | Picture and interaction | Spoken text |
| --- | --- | --- |
| 0–8 s | Open the input panel; flip one bit; show even/odd and the live matrix score | “What does a proof of a transformer's capability actually guarantee? Start with parity: is the number of ones odd?” |
| 8–20 s | Move to both attention heads, then the seven coordinates and fixed matrices | “This tiny constructed network has two attention layers, one head each. The same matrices work at every length. One head encodes a reciprocal count; the next uses it as an address.” |
| 20–31 s | Show the exact-real margin and fresh Lean status; keep positional assumptions visible | “Lean checks a proof covering every finite input, with margin greater than one half. The positional rule supplies alternating signs and growing polynomial values. There is no MLP, but these assumptions matter.” |
| 31–44 s | Show the saved n=k=4096 input and float64 score, then compare the adjacent float32 card | “Now execute the matrices on 4,096 ones. Float64 says even, correctly. Float32 says odd. These are recorded full-network CPU runs, not live browser results.” |
| 44–55 s | Compare attention bars: target r=4097 versus selected r=4096; highlight growing terms | “The attention maximum shifts one position. Large polynomial terms lose distinctions under rounding. Fixed weights do not mean bounded numbers, and a real-valued margin does not certify floating-point execution.” |
| 55–60 s | Open evidence links | “Inspect the proof, assumptions and prior work. Capability and its implementation are both testable.” |

Timing is a presentation target, not a claimed recorded voiceover duration.
The tour can pause, seek and restart, and its motion respects the user's reduced-motion setting.
The interactive tour remains distinct from any separately recorded publication clip.

## Evidence used in the script

- [Exact statement and scope](STATEMENT_AND_SCOPE.md), including query visibility, β, readout, growing task-structured positions and empty input.
- [Fresh minimal Lean receipt](../checks/formal/local-minimal-final-20261213/RESULT.json) and [printed declarations/axioms](../checks/formal/local-minimal-final-20261213/AuditUniform.log).
- [Actual local numerical report](../checks/numerical/NUMERICAL_REPRODUCTION.md) and [compact recorded trace](../experiments/demo_trace.json), with the new uniform example separate from older RC4.
- [Contribution and attribution](CONTRIBUTION.md) and the [matched prior-work comparison](PRIOR_WORK_COMPARISON.md).

## Unsent clarity test

A separately authorized small reader test can ask:

1. What exactly did the theorem prove?
2. Which assumption explains why the recorded float32 result can disagree?
3. What part of the construction is proposed as the contribution, and what was already known?

Success means readers distinguish the all-input exact-real guarantee from finite numerical observations and identify the growing task-structured positions.
If they instead conclude that parity was newly invented, all LLMs fail, or float64 is certified for every length, revise the explanation before widening the audience.
No reader recruitment or external message has been sent, and predicted reach is not an evidence claim.
