# RC3 editorial and production metadata checks

These checks cover the reviewed sentence correction, static production metadata, release status, relative routes and existing controls.
They do not rerun the scientific demonstrations or proofs, and do not replace the historical RC2 evidence.

## HTTP defect reproduction

`metadata-before.json` records the RC2 page served over loopback before editing.
It confirms the old Q05.2 sentence, absent canonical and Open Graph URL, relative social image URL, and missing Twitter image, image dimensions and alt metadata.
It records the source revision and response SHA-256.

## Pipeline regression

`pipeline-tests.txt` records all 17 passing pipeline tests.
The new regression builds the real page template in an isolated Git fixture, serves it over HTTP, and checks the exact correction, matching sentence ledger, public and manuscript status, production metadata, manifest configuration and actual PNG dimensions.
It repeats with a different configured host, project path and date to detect stale constants.

```sh
python3 -m unittest scripts.tests.test_launch_pipeline -v
```

## Browser smoke check

`metadata-after.json` records eight passing browser groups against the production subpath `/transformer-learning-theory/` on loopback.
The groups cover metadata and date, the precise sentence and proof status, existing controls, every local landing-page link, layouts at widths 1440, 390 and 320, and absence of browser errors or external requests.
`desktop.png` and `phone.png` are the final full-page captures and were visually inspected.
The capture honors the page's reduced-motion preference to avoid smooth scrolling racing tiled screenshots.
This is a local release preview, not evidence that the public URL has been deployed.

```sh
python3 scripts/build-launch.py
node scripts/tests/launch-rc3-browser.mjs
```

## Retained harness diagnostics

`metadata-harness-first-attempt.json` records an initial strict-locator failure because `.eyebrow` matched six page sections.
The test now scopes that locator to `.hero .eyebrow`.
`phone-capture-first-attempt.png` records the smooth-scroll screenshot artifact found during visual inspection.
Neither diagnostic was treated as a successful check or required a page-source change.
