# Final local publication safety review

Reviewed 12 December 2026 before the release-source commit.
No actual publish command or network mutation was performed.

## Reproduced and fixed

The six expected failures in `safety-guard-repro.txt` were reproduced in isolated temporary Git repositories before changing their guards.
The final 16-test suite passes in `pipeline-tests.txt`.

- A build output symlink could previously be followed into its target; an explicit output symlink is now rejected before resolving its path.
- A symlinked marker could previously make an unrelated directory look owned; ownership now requires a regular nonsymlink marker with the exact expected bytes.
- A marked launch-source directory could previously be used as output; launch inputs, scripts and Git metadata are now protected, in addition to the repository root and its ancestors.
- Git cleanliness alone did not exclude ignored overlay files; release preparation now compares every included input with the exact committed Git blob before and after the build.
- A crafted archive could include `.git/config`; Git metadata and noncanonical archive paths are now rejected before extraction can affect a Git checkout.
- A malformed source revision could appear in the embedded manifest; schema, checksum shape, clean-source flag, complete source commit ID and local commit availability are now validated before any destination query.

Direct checks also reject the real repository root, its parent, its `.git` directory and `launch/site` as output.
See `protected-output-paths.json`.

## What is frozen

The archive supplies every byte deployed to the site.
The publisher does not rebuild current source and does not trust editable `candidate.json` or an external manifest to choose payload files.
It copies the archive into private temporary staging, verifies that copy against the explicit reviewed SHA-256, and verifies its complete file inventory against the embedded manifest.
The local clone still supplies the original published Git parent and the recorded source commit.
The command also requires destination credentials and a configured Git author identity.
Run the publication command from the reviewed release's scripts.

Preparation rejects an existing candidate directory and emits deterministic archives for unchanged committed inputs.
The regression suite prepares the same fixture twice and checks equal SHA-256 values.
These local artifacts are content-addressed review records, not filesystem write-protected objects.
A later edit is detected by the explicitly supplied review hash.

## Destination and failure behavior

The destination must be an HTTPS repository URL under `noumenal-ai`.
Before creating a deployment commit, the command requires remote `gh-pages` to be absent or exactly the audited published base.
The new deployment commit descends from that base, and the push uses ordinary fast-forward rules with no force option.
A concurrent divergent update is rejected by Git.
The read and push are separate operations, so this is not an atomic compare-and-swap guarantee against every possible administrative action, such as a concurrent branch deletion followed by recreation.
Use a single agreed publisher during this final action.

The deployment commit ID and archive hash are printed before the push.
A nonzero push result may mean rejection or an interrupted response after acceptance.
Read the destination revision and compare it with the printed commit ID before retrying.
A retry against an already advanced branch is refused and requires review rather than replacement.

The publisher never enables Pages, creates a repository, transfers ownership or changes the source author's repository.
A successful push still requires a separate check that the Pages build and public routes succeeded.
Rollback should restore the pinned prelaunch tree as a new descendant commit, followed by a normal push.
No automatic rollback or force replacement is attempted.

## Local concurrency limit

The preview output is an owned, replaceable build directory.
A successful build replaces it, so there can be a brief missing-path window while a running preview serves requests.
The pipeline assumes one build writer at a time and no concurrent manual replacement of its output directory.
Parent-directory filesystem symlinks are resolved normally; deletion still requires the target output's exact regular ownership marker and a target outside protected source paths.
This is appropriate for the local preparation workflow and is not a multi-user deployment service.
