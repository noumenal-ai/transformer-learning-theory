# Independent review of the Gaussian lookup diagnostics

## Conclusion and scope

The reviewed implementation is faithful to the **reduced real-valued lookup equations** in the recovered `HeadDepth/Symmetric.lean`. Its selected float32 failure is real and independently reproducible. It is a failure of one explicitly staged numerical realization, not a counterexample to the Lean theorem over real numbers. The experiments do not train a neural network, execute the full canonical realization, certify a NumPy/GPU kernel, establish historical novelty, or validate deployed LLM behavior.

I reviewed the script, its result schema, and the original `bottomProg`, `topForm`, `lookup_bottom_query`, `lookup_logit`, `lookup_score`, and `realizable_symm_two` declarations. I independently reran **one case only**: n=16,384, Hamming count k=8,192, lambda=16,385, prefix pattern, float32. The independent script does not import the reviewed implementation. It reconstructs all 16,385 formed logits in that one case with exact rational round-to-nearest/ties-to-even arithmetic and checks them against independently written NumPy expressions. The matching result record is checked directly. Hashes of the reviewed files are in the accompanying JSON.

## Source faithfulness

The source bottom head attends uniformly over n input tokens and a zero query token, producing mean k/(n+1). Its top form assigns the coefficient 2*lambda*(n+1)*j to that mean and adds -lambda*j^2. Over real numbers this is lambda*(2*j*k-j^2). The final score is the softmax-weighted sum of the n+1 positional labels, each +1 or -1. These are the equations implemented by `source_logits` and the adversarial readout.

The original constructive theorem uses lambda=n+1. Lambda=2 is a proposed sharpening, not the original theorem statement. The script chooses and exposes a floating-point order for parameter construction, multiplication, addition, normalization, and reduction. The real-arithmetic source does not specify those execution choices. Algebraic cancellation of unused features and exact positional selectors also means the reduced script is not a full forward pass through the original canonical network.

The `centered_control` program computes -lambda*(j-reconstructed_count)^2. That is shift-equivalent to the real source equation when the count is exact; as a floating-point program it has different operations, including a separately rounded reconstruction of the count. Its numerical success is useful as a diagnostic and must retain that qualification.

## Independently confirmed failure

For the selected case, the uniform float32 weight is exactly 16,383/268,435,456. The observed bottom mean is exactly 16,383/32,768. Its exact effective count is

    (n+1)*mean = 8,192 - 1/32,768 = 8,191.999969482421875.

The float32 reconstruction of that count rounds to 8,192.0. Thus a reported zero error after the reconstructed-count multiplication does not mean the staged bottom mean is exact. The final reviewed script correctly distinguishes these quantities: it computes the effective count using `Fraction.from_float(stored_mean)*(n+1)`, stores its exact numerator and denominator, labels its decimal conversion as float64, and derives the absolute error before converting to float. This resolves both the initial float32 reconstruction issue and the analogous possible float64 reconstruction issue. The independent audit checks the selected record's exact rational fields.

All 16,385 staged logits matched exact binary32 rounding of the specified arithmetic. Their maximum is **1,099,578,736,640**, attained at **j=8,190, 8,191, 8,192, 8,193, and 8,194**. The next lower logit is 131,072 below the maximum. For comparison, the ideal real-valued gap between the correct position and an immediate neighbor is only lambda=16,385. Forming the large shared offset loses the distinctions needed by this readout.

This establishes the failure even without trusting a floating-point exponential implementation: exact real softmax applied to these already rounded logits assigns the target strictly less than 1/5 of the mass, because five logits tie and every other exponential is positive. The valid symmetric label profile +1 at k and -1 elsewhere therefore has signed score strictly less than -3/5.

The observed NumPy computation gives:

| Quantity | Value |
|---|---:|
| Returned target weight | 0.20000000298023224 |
| Exact rational signed score of returned weights | -0.6000000089406967 |
| Executed float32 adversarial readout | -0.6000000238418579 |
| Stable centered float64 reference target weight | 1.0 |
| Stable centered float64 reference signed score | 1.0 |

The centered reference's displayed 1.0 is a floating-point value: exact real tail weights are positive. A rigorous real-arithmetic upper bound on the total competitor-to-target mass ratio is

    2*exp(-16385)/(1-exp(-16385)).

The accompanying JSON gives its high-precision decimal approximation. The inequality follows from the integer squared distances and does not depend on numerical underflow.

## Worst-label reasoning and proposed bound

For any returned nonnegative weights w, the minimum exact signed score over all independent labels in {+1,-1} is w[k]-sum(j!=k,w[j]). Choosing +1 at k and -1 elsewhere realizes this minimum. The identity does not require the floating weights to sum exactly to 1. The root script's use of the actual returned sum is appropriate. Its float64 evaluation is a numerical approximation to that exact-readout quantity in general; in the audited case the independent rational calculation agrees exactly with its displayed result.

A positive exact-readout margin is distinct from a certificate for every floating-point readout reduction. The root script explicitly evaluates one adversarial reduction and exhaustively checks small label profiles; its larger checks should not be described as exhaustively testing all floating label reductions or all input permutations.

The proposed lambda=2 real-arithmetic argument is correct and elementary. With exact integer count k, the competitor-to-target ratio is at most

    2*sum(d>=1, exp(-lambda*d^2)) <= 2/(exp(lambda)-1).

At lambda=2 this gives signed margin at least (exp(2)-3)/(exp(2)+1), approximately 0.5231883119. This can strengthen the coefficient choice in the recovered construction, but it does not establish that the refinement is historically new.

The proposed perturbation bound is also algebraically sound under its stated premises: if the effective count error has absolute value at most epsilon<1/2, and every additive logit error has absolute value at most eta, then the ratio is at most

    2*exp(2*eta)/(exp(lambda*(1-2*epsilon))-1).

It follows by bounding the relative logit error by 2*eta and using d^2-2*|d|*epsilon >= |d|*(1-2*epsilon). The controlled perturbation experiment illustrates that ideal inequality. It does not yet connect epsilon and eta to all coefficient, matrix, summation, exponential, and normalization errors in an actual implementation.

## Resource and interpretation limits

The construction is nonuniform in length and target symmetric function. Its feature width grows with n, and the readout stores n+1 labels. Constant lambda does not bound parameters, norms, formed logit magnitudes, or precision requirements. The source realization's relationship to nonzero attention sharpness can also move scale into parameters. These costs must accompany any headline about one head per layer or constant sharpness.

For larger n the root diagnostic covers selected counts and three bit arrangements, not all 2^n vectors. Algebraic symmetry does not force floating reductions to be invariant under permutations. The finite observations provide engineering diagnostics, with an especially clear reproducible failure and stable control; they do not constitute a general finite-precision theorem or evidence of learned generalization.

## Files

- `check_one_gaussian_failure.py`: independent one-case exact-rounding and numerical check.
- `independent_gaussian_review.json`: exact dyadic values, nearby stages, compared file hashes, and bounded numerical results.

No source package files or reviewed experimental files were changed by this audit.
