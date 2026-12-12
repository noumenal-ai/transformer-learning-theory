# Reproduce the release illustration

From the repository root, run the standard-library-only CPU check:

```sh
python3 launch/demo/verify_demo.py
```

It runs the unchanged Python interpreter twice into temporary files, compares each output byte for byte with the preserved trace, and checks every returned pair using an independent oracle for this directed chain.
The oracle uses the fact that `a_i` reaches `a_j` exactly when `0 <= i < j <= 32` and imports no interpreter or BFS code.
The script fails on a changed trace, invalid answer, incorrect reach, missing condition, incorrect count, or inconsistent slot accounting.

To inspect one newly generated complete trace:

```sh
python3 launch/demo/ancestor_query_demo.py --output /tmp/noumenal-ancestor-results.json
```

To regenerate the compact browser replay data from the saved complete trace:

```sh
python3 launch/demo/build_summary.py
```

The browser replay displays saved measurements from the Python program.
It is not a live LLM run, a neural mechanism measurement, or a formal theorem checker.
See [the original port documentation](README.md) for translation choices and [the session audit](../evidence/DEMO_AUDIT.md) for verification outcomes and corrected manuscript wording.
