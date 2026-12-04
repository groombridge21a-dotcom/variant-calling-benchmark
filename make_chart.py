import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
labels = ["Precision", "Recall", "F1"]
series = [("~4.6x coverage", [96.4, 50.1, 65.9]),
          ("~9x coverage", [99.9, 72.9, 84.3]),
          ("~18x coverage", [100.0, 91.3, 95.5])]
x = list(range(3))
w = 0.26
fig, ax = plt.subplots(figsize=(8, 4.5))
for k, (name, vals) in enumerate(series):
    bars = ax.bar([i + (k - 1) * w for i in x], vals, w, label=name)
    ax.bar_label(bars, fmt="%.1f", fontsize=8)
ax.set_xticks(x)
ax.set_xticklabels(labels)
ax.set_ylim(0, 112)
ax.set_ylabel("Percent")
ax.set_title("SNP calling accuracy, simulated chr20 (bcftools)")
ax.legend(loc="lower right")
fig.tight_layout()
fig.savefig("figures/coverage_benchmark.png", dpi=200)
