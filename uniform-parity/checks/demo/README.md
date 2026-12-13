# Demonstration checks

These checks exercise the separate JavaScript binary64 implementation and the local demonstration UI.
They do not establish an all-length theorem, rerun NumPy's large cases or certify a floating-point kernel.

## Engine

From the repository root:

```sh
node research/uniform-parity/checks/demo/verify-engine.mjs
```

The finite enumeration covers all 511 bit strings with lengths zero through eight, using both full and causal masks: 1,022 forwards.
Two additional fixture forwards compare both masks against the saved NumPy n=8 case, including score, reciprocal and every final-query logit and weight.
The checks also reject inputs outside the UI contract and verify that matrices and source evidence are not mutated.
The output is `engine-results.json`.

## Browser

Start the whole supplement as a local static site, then run the browser checker from another terminal:

```sh
python3 -m http.server 8003 --bind 127.0.0.1 --directory research/uniform-parity
node research/uniform-parity/checks/demo/verify-browser.mjs
```

The working URL is `http://127.0.0.1:8003/demo/`.
The browser checker uses an existing Playwright installation and Chrome/Chromium; it installs nothing.
`PLAYWRIGHT_MODULE`, `PLAYWRIGHT_CHROMIUM_EXECUTABLE` and `UNIFORM_DEMO_URL` support local runtime overrides.
The final run checks the six tour chapters, playback/pause/end/restart, keyboard seeking, bit editing, lengths zero through twelve, both masks, matrix display, saved scores and addresses, responsive layouts, reduced motion, unavailable JSON, JavaScript-disabled content, browser errors and every local evidence link.
The `--preliminary` mode checks interactions before linked documentation is finalized, writes separately named receipts and deliberately defers evidence-link verification to the final mode.

`browser-results.json` and the desktop/phone screenshots are the final browser artifacts.
The preliminary result and `favicon-before.json` retain the original end-to-end reproduction of the missing favicon console error.
The completed final verification is recorded in `FINAL_REVIEW.md`; all 16 browser groups passed after the UI correction and linked documents were finalized.
