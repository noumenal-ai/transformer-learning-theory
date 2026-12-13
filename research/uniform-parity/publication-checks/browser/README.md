# Uniform-parity publication browser check

All 13 publication check groups passed at 2026-12-13T03:10:31.244Z using Chrome 158.0.8127.108.
The tested supplement base was `http://127.0.0.1:8004/transformer-learning-theory/uniform-parity/`.
The public canonical base is `https://noumenal-ai.github.io/transformer-learning-theory/uniform-parity/`.

## Results

- research home exposes the uniform-parity demonstration entry: PASS.
- public entry and demo use canonical share metadata and the preserved figure: PASS.
- publication labels preserve material assumptions and proof setup qualification: PASS.
- both downloads have the exact reviewed archive hashes: PASS.
- all entry and demo local links resolve under the company project path: PASS.
- live browser fixture, bit interaction and tour remain functional: PASS.
- recorded new and older results retain exact reviewed values: PASS.
- entry and demo layout at 1440x1000: PASS.
- entry and demo layout at 390x844: PASS.
- entry and demo layout at 320x700: PASS.
- failed trace fetch retains public-facing fallback: PASS.
- reviewed programs, styles and numerical payload remain byte-identical: PASS.
- normal publication preview has no browser errors or external requests: PASS.

Eighteen unique local targets across the supplement entry and demonstration resolved under the actual company project path.
The research-home entry points to the new demonstration.
Both ZIP responses matched the exact reviewed SHA-256 hashes: minimal `e3a50709bd6551dc4f5f960604e43df634a158e741d46da3217c3e786362297c` and complete `21fb8fb220cd86d75824bf2abba8c2b9379790d531477f5f6eca470d4e694006`.
The complete download is explicitly labeled as reviewed source snapshot `17bf29d`, not the current deployment.
Canonical/Open Graph/Twitter image metadata uses the public URLs and preserved recorded-result PNG.
Material assumptions, local CPU provenance, separate live/stored-result labels and the cold-network setup qualification remain visible.
The normal preview produced no console errors, uncaught page errors or external requests.

Entry and demo layouts were checked at 1440×1000, 390×844 and 320×700 with disclosures expanded.
All six layouts had no horizontal document overflow.
The entry desktop/phone captures and demo phone capture were opened and visually inspected without clipping, overlap or repeated sections.
Fresh browser contexts were used for each viewport to avoid the known resize/capture artifact.

This was a publication regression check, not another engine enumeration, numerical experiment or theorem build.
The two demonstration programs, shared style sheet and `demo_trace.json` remain byte-identical to reviewed base `17bf29d`.
Historical research check receipts were not overwritten.

## Reproduce

With the publication build served at the company project path and an existing Playwright/Chromium installation:

```sh
UNIFORM_PUBLICATION_BASE_URL=http://127.0.0.1:8004/transformer-learning-theory/uniform-parity/ \
EXPECTED_MINIMAL_SHA256=e3a50709bd6551dc4f5f960604e43df634a158e741d46da3217c3e786362297c \
EXPECTED_COMPLETE_SHA256=21fb8fb220cd86d75824bf2abba8c2b9379790d531477f5f6eca470d4e694006 \
node research/uniform-parity/publication-checks/browser/verify-publication.mjs
```

`PLAYWRIGHT_MODULE` and `PLAYWRIGHT_CHROMIUM_EXECUTABLE` can select existing local runtime installations.
The checker installs nothing and makes no publication mutation.
