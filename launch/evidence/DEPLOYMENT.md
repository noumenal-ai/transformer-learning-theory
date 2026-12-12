# Build, review and publication

Prepared 12 December 2026 for `noumenal-ai`.
No remote repository, branch, ownership, Pages setting, or public site was changed in this mission.
The local preview and release preparation use Python's standard library and local Git objects.
They do not call Lake, provision compute, or contact model APIs.

## Working preview

From the repository root:

```sh
python3 scripts/build-launch.py
python3 scripts/preview-launch.py --port 8000
```

Open `http://127.0.0.1:8000/`.
For a project-path rehearsal, add `--base-path /transformer-learning-theory/` and open the printed URL.
The server binds only to loopback.
It serves `.launch-build`, which is an ignored, reproducible local output.

The build starts from published commit `c91df02f609199f8a1d32637d73771c8b63d4afa` and preserves every published file except the intentionally replaced root `index.html`.
There are 5,214 files in that snapshot, totaling 658,336,722 bytes before the new launch assets.
The unchanged original landing page is available at `original-index.html`, keeping its relative paths usable.
The article remains at `presentation-and-query/index.html` and the technical documentation remains under `docs/`.
The builder checks the SHA-256 of all 5,213 preserved files and refuses an overlay that changes any of them.
The `formal-subset/` route exports only Lean source and allowlisted reproduction/package metadata.
The same allowlist produces a deterministic `formal-subset.tar.gz` download with normalized ownership, permissions and timestamps.
Its `.lake` caches and Git metadata are excluded, and every exported file must match the committed source during release preparation.
It includes the original `LICENSE` and `CITATION.cff`, the supplied PDF at `research/presentation-and-query.pdf`, and the demo and evidence records.

`release-manifest.json` records the source commit, dirty-checkout status, audited published base, and SHA-256 of every output file except the manifest itself.
A preview may be built while editing.
Publication preparation requires a clean committed checkout.

## Regression and preservation

The main-branch deployment script builds documentation, starts an orphan branch, copies docs and a landing page, and force-pushes by default.
Its copy stage omits the existing article.
That omission was reproduced before implementation using a temporary payload fixture with an existing article and representative generated documentation.
The reproduction did not run Lake, alter a branch, or contact a remote.
See `release-checks/legacy-article-loss.json`.

The preservation branch `e80f4de8275bf7ab1a28267ade71d977e09b1924` adds a fetch and copy of `presentation-and-query/`.
The new pipeline preserves the entire published tree from an exact local revision and verifies its bytes.
The original script remains unchanged as historical source and must not be used for this launch.
No unrelated branch changes were merged.

Run the regression suite with:

```sh
python3 -m unittest discover -s scripts/tests -p 'test_launch_pipeline.py' -v
```

The suite exercises preservation across builds, rejection of article replacement, refusal to erase an unowned output directory, HTTP serving and directory redirects at a project subpath, release preparation from committed source, refusal of dirty source, and rejection of unreviewed archives or unintended organizations before any remote call.

A trailing-slash redirect defect was reproduced through HTTP before fixing the preview handler.
`release-checks/subpath-redirect-repro.txt` is the expected failing pre-fix reproduction; `release-checks/pipeline-tests.txt` is the final passing run.

The final local safety review added six failing fixture reproductions before fixing output ownership and archive-validation gaps.
The final suite contains 16 passing tests.
See `release-checks/SAFETY_REVIEW.md` for the precise remaining concurrency and publication limits.

## Freeze the reviewed release candidate

After all source, evidence and screenshots have been reviewed and committed on `launch/noumenal`:

```sh
python3 scripts/prepare-launch-publication.py prepare
```

This creates `.launch-release/<source-commit-prefix>/site.tar.gz`, `candidate.json`, `SHA256SUMS` and a copy of `release-manifest.json`.
The archive is deterministic for the same committed inputs and contains the complete preserved site plus launch additions.
Preparation refuses dirty source, an existing candidate directory, or any packaged input that differs from its committed Git blob.
Ignored and untracked files therefore cannot enter a release just because Git reports a clean checkout.
Record the archive SHA-256 during review.
If any content changes, commit it and prepare a new candidate.
Do not publish a rebuilt working directory in place of the reviewed archive.

The separate `publish` subcommand is the concrete final remote action.
It copies the archive into private temporary staging before checking the supplied review hash.
It rejects archive traversal, noncanonical or duplicate paths and Git metadata, verifies every file against the embedded manifest, checks the full source commit is available locally, and requires the destination to be an explicit repository URL under `noumenal-ai`.
It creates a deployment commit whose parent is the preserved published revision and uses a normal Git push.
It refuses a destination `gh-pages` that has changed since the reviewed baseline.
It never force-pushes.
The reviewed archive supplies all public payload bytes; the local clone must still contain its recorded source commit and published base, and Git needs a configured author identity and destination credentials.
A changed working tree is not rebuilt during publication.
It does not create a repository or enable GitHub Pages.

Only after the destination and archive have been approved, use the actual printed values:

```sh
python3 scripts/prepare-launch-publication.py publish \
  --candidate .launch-release/<reviewed-source-commit-prefix> \
  --remote https://github.com/noumenal-ai/<chosen-repository>.git \
  --reviewed-sha256 <reviewed-archive-sha256>
```

This command was prepared but not executed.
Before pushing, it prints the deployment commit ID and reviewed archive hash.
If a push fails or its reply is lost, read the remote `gh-pages` revision and compare that ID before retrying; the remote may already have accepted the commit.
It does not attempt automatic rollback.
After a future push, verify the Pages build and root, article, documentation, PDF and demo routes before announcing the URL.
For rollback, restore the reviewed prelaunch tree as a new commit on the current deployment branch and push normally.
The prelaunch Git bundle and pinned published revision provide the original contents.

## Read-only access findings

On 12 December 2026, the available GitHub CLI authenticated as `ayushmi`.
`GET /user/memberships/orgs/noumenal-ai` returned active membership with admin role.
`GET /repos/Zetetic-Dhruv/transformer-learning-theory` returned read access, with `admin: false` and `push: false`.
This account cannot transfer or update the source repository on the author's behalf.
`GET /repos/noumenal-ai/transformer-learning-theory` returned HTTP 404.
An authenticated paginated organization repository listing found neither that name nor `noumenal-ai.github.io`.
These are availability observations at check time; destination and permissions must be rechecked at the final action.
No credentials were created or stored.

## Smallest ownership and hosting decisions

Choose one ownership route and the final repository/Pages URL before publication.
For canonical ownership continuity, ask the source owner or an administrator to transfer the existing repository into `noumenal-ai`.
Do not create a same-name repository before that decision.
A transfer preserves Git history and collaboration records, but GitHub Pages URLs are not redirected automatically.
The current article URL therefore needs an explicit continuity plan with its owner, such as retaining the existing site while the new destination is verified or agreeing a separate redirect/notice arrangement.
These constraints are documented in [GitHub's repository transfer guidance](https://docs.github.com/en/repositories/creating-and-managing-repositories/transferring-a-repository), checked 12 December 2026.

If the personal repository remains canonical, choose an independent company copy that preserves the existing Git ancestry.
Create that destination only as the separate approved action, then push the reviewed source branch and deployment history without rewriting their ancestry.
This avoids changing the existing article's hosting or source ownership.
The local clone is the preparation space; no public fork is needed for private review.

The final authorization should identify the chosen ownership route, destination repository/Pages configuration, and reviewed archive hash.
Journal submission, acceptance, GPU experiments and the missing wider proof closure are not deployment prerequisites for the scoped formal-subset result and symbolic demonstration presented on this page.
