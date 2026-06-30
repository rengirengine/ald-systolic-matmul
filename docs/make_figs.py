# Generate report figures from the measured GHDL and Yosys data.
#      python3 docs/make_figs.py to docs/fig_performance.png, docs/fig_skew.png
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

N_cyc = [2, 4, 8, 16]
sys_cyc = [7, 13, 25, 49]          # 3N+1
nai_cyc = [10, 66, 514, 4098]      # N^3+2
N_ar = [2, 4, 8]
sys_lut = [1071, 3602, 14375]
nai_lut = [283, 483, 1263]

fig, ax = plt.subplots(1, 2, figsize=(10, 4))
ax[0].plot(N_cyc, sys_cyc, "o-", label="systolic  (3N+1)")
ax[0].plot(N_cyc, nai_cyc, "s-", label="naive  (N^3+2)")
ax[0].set_yscale("log")
ax[0].set_xlabel("N"); ax[0].set_ylabel("cycles / matmul")
ax[0].set_title("Latency"); ax[0].grid(True, which="both", ls=":"); ax[0].legend()

ax[1].plot(N_ar, sys_lut, "o-", label="systolic")
ax[1].plot(N_ar, nai_lut, "s-", label="naive")
ax[1].set_xlabel("N"); ax[1].set_ylabel("iCE40 LUT4")
ax[1].set_title("Area"); ax[1].grid(True, ls=":"); ax[1].legend()
fig.tight_layout(); fig.savefig("docs/fig_performance.png", dpi=130)

N = 3
T = 3 * (N - 1) + 1
fig, axes = plt.subplots(2, 1, figsize=(8, 4.5))
for ax_, mat, title in [(axes[0], "a", "A feed at west edge (row i)"),
                        (axes[1], "b", "B feed at north edge (col j)")]:
    grid = np.zeros((N, T))
    for idx in range(N):
        for cnt in range(T):
            if idx <= cnt < idx + N:
                grid[idx, cnt] = 1
    ax_.imshow(grid, cmap="Blues", vmin=0, vmax=1.6, aspect="auto")
    for idx in range(N):
        for cnt in range(T):
            if idx <= cnt < idx + N:
                k = cnt - idx
                lbl = f"{mat}[{idx},{k}]" if mat == "a" else f"{mat}[{k},{idx}]"
                ax_.text(cnt, idx, lbl, ha="center", va="center", fontsize=8)
    ax_.set_yticks(range(N)); ax_.set_yticklabels([f"idx {i}" for i in range(N)])
    ax_.set_xticks(range(T)); ax_.set_xlabel("cnt"); ax_.set_title(title)
fig.suptitle("Input skew (N=3): index i enters i cycles late -> staircase")
fig.tight_layout(); fig.savefig("docs/fig_skew.png", dpi=130)
print("wrote docs/fig_performance.png and docs/fig_skew.png")
