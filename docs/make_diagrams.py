# Draw the block diagram and the controller state machine for the report.
#      python3 docs/make_diagrams.py  ->  docs/fig_arch.png, docs/fig_fsm.png
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, FancyArrowPatch

BLUE = "#1f77b4"
GREY = "#555555"


def box(ax, x, y, w, h, text, fc="white", ec=BLUE, fs=10, lw=1.5):
    p = FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.02,rounding_size=0.06",
                       linewidth=lw, edgecolor=ec, facecolor=fc)
    ax.add_patch(p)
    ax.text(x + w / 2, y + h / 2, text, ha="center", va="center", fontsize=fs)


def arrow(ax, x0, y0, x1, y1, color=GREY, lw=1.4, style="-|>"):
    a = FancyArrowPatch((x0, y0), (x1, y1), arrowstyle=style,
                        mutation_scale=12, linewidth=lw, color=color)
    ax.add_patch(a)


# ---------- block diagram ----------
fig, ax = plt.subplots(figsize=(8.2, 6.2))
N = 3
cell, gap = 1.15, 0.55
step = cell + gap
x0, y0 = 2.2, 1.4

for i in range(N):          # i = row, counted from the top
    for j in range(N):
        cx = x0 + j * step
        cy = y0 + (N - 1 - i) * step
        box(ax, cx, cy, cell, cell, f"PE\n({i},{j})", fc="#eef4fb", fs=9)

# horizontal a links (west to east) and vertical b links (north to south)
for i in range(N):
    cy = y0 + (N - 1 - i) * step + cell / 2
    for j in range(N - 1):
        cx = x0 + j * step
        arrow(ax, cx + cell, cy, cx + step, cy, color=BLUE)
for j in range(N):
    cx = x0 + j * step + cell / 2
    for i in range(N - 1):
        cy = y0 + (N - 1 - i) * step
        arrow(ax, cx, cy, cx, cy - gap, color="#d62728")

# edge feeds
for i in range(N):
    cy = y0 + (N - 1 - i) * step + cell / 2
    arrow(ax, x0 - 1.0, cy, x0, cy, color=BLUE)
    ax.text(x0 - 1.05, cy, f"row {i} of A", ha="right", va="center", fontsize=8, color=BLUE)
for j in range(N):
    cx = x0 + j * step + cell / 2
    top = y0 + (N - 1) * step + cell
    arrow(ax, cx, top + 0.9, cx, top, color="#d62728")
    ax.text(cx, top + 1.0, f"col {j}\nof B", ha="center", va="bottom", fontsize=8, color="#d62728")

# controller, kept to the upper-left so it clears the red B labels
ctrl_y = y0 + (N - 1) * step + cell + 0.5
box(ax, -0.4, ctrl_y, 2.6, 0.9,
    "controller  (FSM)\nstart, en, clr, cnt, done", fc="#fff6e6", ec="#b8860b", fs=9)
arrow(ax, 1.3, ctrl_y, x0, y0 + (N - 1) * step + cell, color="#b8860b")

ax.text(x0 + (N * step) / 2 - gap / 2, y0 - 0.9,
        "each PE keeps its own C[i,j] in an accumulator (output stationary)",
        ha="center", va="center", fontsize=8.5, color=GREY)

ax.set_xlim(-0.4, x0 + N * step + 1.2)
ax.set_ylim(0.2, y0 + (N - 1) * step + cell + 1.9)
ax.set_aspect("equal")
ax.axis("off")
ax.set_title("Systolic array, N = 3 example", fontsize=12)
fig.tight_layout()
fig.savefig("docs/fig_arch.png", dpi=130)

# ---------- state machine ----------
fig, ax = plt.subplots(figsize=(8.6, 2.7))
states = [("IDLE", 1), ("CLEAR", 3.6), ("RUN", 6.2), ("FIN", 8.8)]
for name, x in states:
    box(ax, x - 0.55, 0.7, 1.1, 0.7, name, fc="#eef4fb", fs=10)

def link(xa, xb, label, dy=0.0, up=True):
    arrow(ax, xa + 0.55, 1.05 + dy, xb - 0.55, 1.05 + dy, color=GREY)
    ax.text((xa + xb) / 2, 1.05 + dy + (0.28 if up else -0.34), label,
            ha="center", va="center", fontsize=8.5)

link(1, 3.6, "start = 1")
link(3.6, 6.2, "load a,b\ncnt = 0, clr")
link(6.2, 8.8, "cnt = 3(N-1)")

# self loop on RUN, label kept clear above the loop
a = FancyArrowPatch((5.95, 1.4), (6.45, 1.4), connectionstyle="arc3,rad=-1.5",
                    arrowstyle="-|>", mutation_scale=11, color=GREY, linewidth=1.3)
ax.add_patch(a)
ax.text(6.2, 2.05, "cnt < 3(N-1):  cnt++,  en", ha="center", va="center", fontsize=8.5)

# FIN back to IDLE, routed shallowly below the row so it stays in frame
a = FancyArrowPatch((8.8, 0.7), (1, 0.7), connectionstyle="arc3,rad=-0.22",
                    arrowstyle="-|>", mutation_scale=12, color=GREY, linewidth=1.3)
ax.add_patch(a)
ax.text(4.9, -0.5, "done = 1", ha="center", va="center", fontsize=8.5)

ax.set_xlim(0, 9.8)
ax.set_ylim(-0.95, 2.45)
ax.axis("off")
ax.set_title("Controller state machine", fontsize=12)
fig.tight_layout()
fig.savefig("docs/fig_fsm.png", dpi=130)
print("wrote docs/fig_arch.png and docs/fig_fsm.png")
