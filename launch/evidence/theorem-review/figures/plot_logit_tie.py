"""Plot only the nine recorded rows in independent_gaussian_review.json.

No attention, softmax, neural-network or training experiment is executed.
Reference subtraction is performed on the recorded exact integers/Fractions
before converting the resulting small differences to plotting coordinates.
"""
from pathlib import Path
from fractions import Fraction
import argparse
import hashlib
import json

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.ticker import MultipleLocator


def main() -> None:
    here = Path(__file__).resolve().parent
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--input", type=Path,
        default=here.parents[1] / "modelstore_integrity/numerical_review/independent_gaussian_review.json",
    )
    parser.add_argument("--output-dir", type=Path, default=here)
    args = parser.parse_args()
    source_bytes = args.input.read_bytes()
    report = json.loads(source_bytes)
    rows = sorted(report["near_target_stages"], key=lambda row: row["index"])
    case = report["case"]
    n, k, lam = case["n_bits"], case["count"], case["lambda"]
    offsets = [row["index"] - k for row in rows]
    if offsets != list(range(-4, 5)):
        raise ValueError("Expected the recorded nine-position window j-k = -4,...,4")
    if (n, k, lam, case["dtype"]) != (16384, 8192, 16385, "float32"):
        raise ValueError("This figure/caption is scoped to the reviewed arithmetic case")

    target_row = next(row for row in rows if row["index"] == k)
    ideal_reference = Fraction(target_row["ideal_real_logit"])
    formed_reference = Fraction(report["maximum_logit"]["rational"])
    ideal_gaps = [Fraction(row["ideal_real_logit"]) - ideal_reference for row in rows]
    formed_gaps = [Fraction(row["formed_logit"]) - formed_reference for row in rows]
    tied_offsets = [j - k for j in report["maximizing_indices"]]
    if tied_offsets != [-2, -1, 0, 1, 2]:
        raise ValueError("The recorded global maximizing indices do not give the expected five-way tie")
    if any(formed_gaps[offsets.index(j)] != 0 for j in tied_offsets):
        raise ValueError("Recorded maximum does not match the recorded near-target logits")

    args.output_dir.mkdir(parents=True, exist_ok=True)
    plt.rcParams.update({
        "font.family": "DejaVu Sans",
        "font.size": 10.5,
        "axes.labelsize": 11,
        "axes.titlesize": 14,
        "axes.spines.top": False,
        "axes.spines.right": False,
        "axes.edgecolor": "#58616A",
        "axes.linewidth": 0.8,
        "xtick.color": "#343B42",
        "ytick.color": "#343B42",
        "text.color": "#22282E",
        "svg.fonttype": "none",
        "savefig.facecolor": "white",
    })
    blue, orange = "#0072B2", "#D55E00"
    fig, ax = plt.subplots(figsize=(8.8, 5.9))
    fig.subplots_adjust(left=0.115, right=0.975, bottom=0.215, top=0.765)

    fig.text(0.115, 0.963, "Float32 produces five tied maxima", fontsize=17, weight="semibold", va="top")
    fig.text(0.115, 0.909, rf"$n={n:,}$, $k={k:,}$, $\lambda={lam:,}$", fontsize=11.5, va="top", color="#4B535B")

    ideal_line, = ax.plot(
        offsets, [float(v / 1000) for v in ideal_gaps],
        color=blue, linewidth=1.8, marker="o", markersize=7.8,
        markerfacecolor="white", markeredgewidth=1.6, zorder=3,
        label="Ideal real logits − ideal target logit",
    )
    formed_line, = ax.plot(
        offsets, [float(v / 1000) for v in formed_gaps],
        color=orange, linewidth=1.8, linestyle=(0, (4, 2.8)),
        marker="s", markersize=4.8, zorder=4,
        label="Recorded float32 logits − recorded maximum",
    )
    ax.scatter(tied_offsets, [0] * len(tied_offsets), s=155,
               facecolors="none", edgecolors=orange, linewidths=1.2, zorder=5)
    ax.axhline(0, color="#77818B", linewidth=0.7, zorder=1)
    ax.plot([-2, -2, 2, 2], [10, 24, 24, 10], color=orange, linewidth=1.1, clip_on=False)
    ax.text(0, 34, "Five-way maximum tie", ha="center", va="bottom", color=orange, fontsize=10.5)
    ax.set_xlim(-4.45, 4.45)
    ax.set_ylim(-425, 74)
    ax.set_xlabel(r"$j-k$ (position relative to the target)", labelpad=9)
    ax.set_ylabel(r"Logit difference from reference ($10^3$)", labelpad=9)
    ax.xaxis.set_major_locator(MultipleLocator(1))
    ax.yaxis.set_major_locator(MultipleLocator(100))
    ax.grid(axis="y", color="#DDE2E6", linewidth=0.65, zorder=0)
    ax.set_axisbelow(True)
    fig.legend(handles=[ideal_line, formed_line], loc="upper left",
               bbox_to_anchor=(0.105, 0.865), frameon=False,
               borderaxespad=0, handlelength=3.2, labelspacing=0.55, fontsize=10)
    fig.text(0.115, 0.105,
             "Nine recorded positions · one independently checked arithmetic case",
             fontsize=9.5, color="#4B535B")
    fig.text(0.115, 0.064,
             "Reduced source equations; no full-network or training claim.",
             fontsize=9.5, color="#4B535B")

    stem = args.output_dir / "float32_logit_tie"
    fig.savefig(stem.with_suffix(".svg"), metadata={"Title": "Float32 produces five tied maxima"})
    fig.savefig(stem.with_suffix(".png"), dpi=300)
    plt.close(fig)

    provenance = {
        "source": str(args.input.resolve()),
        "source_sha256": hashlib.sha256(source_bytes).hexdigest(),
        "case": case,
        "rows_plotted": len(rows),
        "offsets": offsets,
        "ideal_reference": str(ideal_reference),
        "formed_reference": str(formed_reference),
        "ideal_logit_differences": [str(v) for v in ideal_gaps],
        "formed_logit_differences": [str(v) for v in formed_gaps],
        "recorded_maximizing_offsets": tied_offsets,
        "transformations": "Exact subtraction of recorded references, then division by 1000 for display; no new numerical experiment",
        "matplotlib_version": matplotlib.__version__,
    }
    (args.output_dir / "figure_data.json").write_text(json.dumps(provenance, indent=2) + "\n")
    print(json.dumps({"svg": str(stem.with_suffix('.svg')), "png": str(stem.with_suffix('.png')),
                      "rows_plotted": len(rows), "source_sha256": provenance['source_sha256']}, indent=2))


if __name__ == "__main__":
    main()
