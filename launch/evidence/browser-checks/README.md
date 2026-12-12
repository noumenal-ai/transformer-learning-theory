# Browser verification

Run the local build and preview server, then execute:

```sh
node scripts/tests/launch-browser.mjs
```

The script reads the checked demo summary and compares all five query scenarios and four passes against the displayed metrics.
It also checks all six constructive-witness combinations against their exact rational data, including route changes, source-theorem bounds, sample counts, and accessible chart descriptions.
It checks scenario reset, correct and incorrect predictions, replay, keyboard controls, responsive widths, reduced motion, disabled JavaScript, failed data fetches, local link targets, and a project-style `/review-candidate/` base path.
The base-path fixture starts a temporary loopback-only server on port 8001 and closes it when finished.
The primary preview server remains under the caller's control.
Native witness selectors are exercised with keyboard type-ahead and Tab; the query range and buttons are also operated by keyboard.
Witness controls remain disabled during loading, and blocked witness fetches preserve the static example and leave the independent query replay available.

The latest machine-readable outcome is [results.json](results.json).
The screenshots show the three-branch, two-layer constructive witness and the composition-rule-plus-100-entries query scenario after revealing pass four.
The desktop viewport is 1440 by 1000 CSS pixels, the phone viewport is 390 by 844, and the narrow phone viewport is 320 by 700.
Each screenshot captures the full page.

This session used the bundled Playwright package and the installed Google Chrome executable.
The bundled package expected a Chromium version that was not installed, so no browser was downloaded and no project dependency was added.
Set `PLAYWRIGHT_MODULE`, `PLAYWRIGHT_CHROMIUM_EXECUTABLE`, `LAUNCH_PREVIEW_URL`, or `LAUNCH_SUBPATH_PORT` to override those environment-specific defaults.

The static social image was generated from [social-preview-source.html](social-preview-source.html) using:

```sh
node scripts/tests/launch-browser.mjs --render-social
```

This renders a 1200 by 630 pixel PNG to `launch/site/social-preview.png`.
The social image and full-page screenshots were visually inspected for clipped text, overflow, and layout problems.
