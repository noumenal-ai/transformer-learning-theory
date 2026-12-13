"""Plot the recorded uniform-model float32 failure; never execute a model.

The only numerical inputs are the hash-bound JSON receipt produced earlier.
This figure is intentionally separate from the older n=8192 construction.
"""
from pathlib import Path
import hashlib
import json

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt


HERE = Path(__file__).resolve().parent
RECEIPT = HERE / "run1/uniform_matrix_results.json"
RECEIPT_SHA256 = "64c47ff93beb917aee0c1083eb46f108c5483e46584540d5d7c7ac66fb2d19f9"
COLORS = {"float64": "#166A7A", "float32": "#C65230"}
INK, MUTED, GRID = "#162A3B", "#536679", "#DEE5EB"


def main():
    raw = RECEIPT.read_bytes()
    assert hashlib.sha256(raw).hexdigest() == RECEIPT_SHA256
    receipt = json.loads(raw)
    selected = [r for r in receipt["full_all_token_confirmations"]
                if (r["n"], r["k"], r["mask"], r["input_pattern"])
                == (4096, 4096, "full", "prefix")]
    assert len(selected) == 2
    rows = {r["dtype"]: r for r in selected}
    assert set(rows) == {"float64", "float32"}
    assert all(r["execution_scope"] == "full all-token two-layer matrix forward"
               and r["block_size"] == 128 for r in selected)
    assert rows["float64"]["maximum_indices"] == [4096]
    assert rows["float32"]["maximum_indices"] == [4095]
    assert rows["float64"]["signed_margin"] > 0
    assert rows["float32"]["signed_margin"] < 0
    assert receipt["beta"] == 1
    window = [r["j"] for r in rows["float64"]["near_target"]]
    assert window == [r["j"] for r in rows["float32"]["near_target"]]
    assert window == list(range(4091, 4097))
    causal = {r["dtype"]: r for r in receipt["full_all_token_confirmations"]
              if (r["n"], r["k"], r["mask"]) == (4096, 4096, "causal")}
    assert all(causal[d]["score"] == rows[d]["score"] for d in rows)

    figure_data = {
        "title": "A fixed-weight parity model fails in float32",
        "source_receipt": "run1/uniform_matrix_results.json",
        "source_receipt_sha256": RECEIPT_SHA256,
        "source_implementation_sha256": receipt["implementation_sha256"],
        "generic_layer_implementation_sha256": receipt["generic_layer_implementation_sha256"],
        "figure_script_sha256": hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
        "model_rerun": False,
        "n": 4096, "k": 4096, "input": "all ones",
        "expected_boolean_output": False, "target_sign": -1, "target_index_j": 4096,
        "mask": "full", "beta": 1, "query_block_size": 128,
        "execution_scope": "full all-token two-layer matrix forward",
        "attention_window": "Final six key indices; all 4097 keys were used in the recorded forward pass.",
        "architecture": "Fixed matrices, two layers, one head per layer, residual dimension seven, head dimension two.",
        "positional_rule": "[0,0,(j+1)^2,(j+1)^3,(-1)^(j+1),0,0]; explicit parity feature, unbounded polynomial magnitudes.",
        "recorded_environment": {k: receipt[k] for k in ["python", "numpy", "blas_threads"]},
        "environment_context": "UNIFORM_NUMERICAL_REPORT.md records the OpenBLAS CPU environment.",
        "causal_score_matches_full_for_this_case": True,
        "scope_limit": "One recorded input and implementation; no training result, universal float32 impossibility claim or first-failure threshold.",
        "rows": rows,
    }
    (HERE / "figure_data.json").write_text(json.dumps(figure_data, indent=2) + "\n")

    plt.rcParams.update({
        "font.family": "DejaVu Sans", "font.size": 11,
        "text.color": INK, "axes.labelcolor": INK, "axes.edgecolor": GRID,
        "xtick.color": MUTED, "ytick.color": MUTED,
        "axes.spines.top": False, "axes.spines.right": False,
        "svg.fonttype": "none", "svg.hashsalt": "noumenal-uniform-n4096",
    })
    fig = plt.figure(figsize=(13.2, 7.6), facecolor="white")
    ax_a = fig.add_axes([0.075, 0.345, 0.49, 0.39])
    ax_b = fig.add_axes([0.69, 0.345, 0.275, 0.39])

    fig.text(.055, .951, "RECORDED MATRIX EXECUTION  /  CONSTRUCTED WEIGHTS",
             fontsize=10, fontweight="bold", color=MUTED)
    fig.text(.055, .900, "A fixed-weight parity model fails in float32",
             fontsize=22, fontweight="bold")
    fig.text(.055, .851,
             "All-ones input: n = k = 4,096   ·   2 layers   ·   1 head per layer   ·   residual width 7   ·   head dimension 2",
             fontsize=11.2, color=MUTED)
    fig.text(.075, .786, "A   Attention moves by one position", fontsize=13, fontweight="bold")
    fig.text(.69, .786, "B   The parity decision flips", fontsize=13, fontweight="bold")

    # Only display existing near-target observations. No interpolation or new logits.
    positions = list(range(len(window)))
    width = .34
    ax_a.axvspan(4.5, 5.5, facecolor="#F0F4F7", edgecolor="none", zorder=0)
    for dtype, shift in [("float64", -width / 2), ("float32", width / 2)]:
        weights = [r["weight"] for r in rows[dtype]["near_target"]]
        ax_a.bar([x + shift for x in positions], weights, width,
                 color=COLORS[dtype], label=dtype, zorder=3)
        peak_index = rows[dtype]["maximum_indices"][0]
        local = window.index(peak_index)
        ax_a.text(local + shift, weights[local] + .035, f"{weights[local]:.6f}",
                  ha="right" if dtype == "float32" else "left",
                  fontsize=10, fontweight="bold", color=COLORS[dtype])
    ax_a.set_xlim(-.6, 5.6)
    ax_a.set_ylim(0, 1.16)
    ax_a.set_yticks([0, .5, 1])
    ax_a.set_yticklabels(["0", "0.5", "1.0"])
    ax_a.set_xticks(positions)
    ax_a.set_xticklabels([f"{j:,}" for j in window])
    ax_a.set_xlabel("Key index j   (correct target: 4,096)", labelpad=11)
    ax_a.set_ylabel("Final query attention weight", labelpad=10)
    ax_a.grid(axis="y", color=GRID, linewidth=.8, zorder=0)
    ax_a.tick_params(axis="both", length=0, pad=7)
    ax_a.legend(loc="upper left", frameon=False, fontsize=11, handlelength=1.1)
    ax_a.text(.0, -.245,
              "Final six key positions shown; the full pass used all 4,097 keys.",
              transform=ax_a.transAxes, fontsize=9.5, color=MUTED, va="top")

    for dtype, y in [("float64", 1), ("float32", 0)]:
        margin = rows[dtype]["signed_margin"]
        ax_b.barh(y, margin, height=.50, color=COLORS[dtype], zorder=3)
        verdict = "Correct" if rows[dtype]["correct"] else "Incorrect"
        ax_b.text(margin / 2, y, f"{verdict}\n{margin:+.6f}",
                  color="white", ha="center", va="center", fontsize=11, fontweight="bold",
                  linespacing=1.5)
    ax_b.set_ylim(-.58, 1.58)
    ax_b.set_xlim(-1.12, 1.12)
    ax_b.set_yticks([1, 0])
    ax_b.set_yticklabels(["float64", "float32"])
    ax_b.set_xticks([-1, 0, 1])
    ax_b.set_xticklabels(["−1", "0", "+1"])
    ax_b.axvline(0, color=MUTED, linewidth=1, zorder=2)
    ax_b.grid(axis="x", color=GRID, linewidth=.8, zorder=0)
    ax_b.tick_params(axis="both", length=0, pad=7)
    ax_b.set_xlabel("Signed margin  y × score", labelpad=11)
    ax_b.text(.5, -.245, "Even parity: y = −1. Positive margin is correct.",
              transform=ax_b.transAxes, ha="center", va="top", fontsize=9.5, color=MUTED)

    fig.add_artist(plt.Line2D([.055, .965], [.215, .215], transform=fig.transFigure,
                             color=GRID, linewidth=1))
    footer = [
        "Full all-token forward · full mask · β = 1 · 128-query blocks. The recorded causal-mask scores are identical for this input.",
        f"NumPy {receipt['numpy']} / OpenBLAS CPU · one BLAS thread. Explicit parity positional feature; no training.",
        "One recorded input and implementation; no universal float32 impossibility claim or first-failure threshold.",
        f"Source: uniform_matrix_results.json · SHA-256 {RECEIPT_SHA256[:16]}… · figure generated without rerunning the model.",
    ]
    for y, line in zip([.174, .137, .100, .063], footer):
        fig.text(.055, y, line, fontsize=9.5, color=MUTED)

    metadata = {"Title": "Uniform parity model: recorded n=k=4096 precision failure",
                "Description": "Existing full-network NumPy/BLAS observations; float64 and float32. Source SHA-256 " + RECEIPT_SHA256,
                "Creator": "plot_uniform_boundary.py", "Date": None}
    fig.savefig(HERE / "uniform_precision_boundary.png", dpi=200, facecolor="white",
                metadata={k: v for k, v in metadata.items() if v is not None})
    fig.savefig(HERE / "uniform_precision_boundary.svg", facecolor="white", metadata=metadata)
    plt.close(fig)
    print("Saved PNG, SVG and figure_data.json from the existing hash-verified receipt; no model was executed.")


if __name__ == "__main__":
    main()
