"""Generate geometric diagrams for the T3 research section (Fixed-point & Newton)
directly from Set C equations and iterates.
"""
import math
from pathlib import Path
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

OUT = Path(__file__).parent

plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "font.size": 9.5,
    "axes.titlesize": 10.5,
    "axes.labelsize": 9.5,
    "legend.fontsize": 8.2,
    "axes.edgecolor": "#444444",
    "axes.linewidth": 0.8,
})


def make_fixed_point_diagram():
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(10.2, 4.0), dpi=300)

    # --- Panel A: P2 convergent cobweb g(x) = exp(-x)/3 ---
    g2 = lambda x: np.exp(-x) / 3.0
    p2 = 0.2576276530497367
    xs = np.linspace(0.05, 0.56, 300)
    ax1.plot(xs, xs, color="#888888", ls="--", lw=1.2, label=r"$y = x$")
    ax1.plot(xs, g2(xs), color="#008a73", lw=2.2, label=r"$g(x) = e^{-x}/3$")

    # Cobweb from x0 = 0.5
    x = 0.5
    pts_x, pts_y = [x], [0.05]
    iterates = [x]
    for _ in range(5):
        y = float(g2(x))
        pts_x.extend([x, y])
        pts_y.extend([y, y])
        x = y
        iterates.append(x)

    ax1.plot(pts_x, pts_y, color="#e66101", lw=1.35, alpha=0.92, label="cobweb iterates")
    ax1.scatter([p2], [p2], color="#111111", s=34, zorder=6)
    ax1.annotate(r"fixed point $p \approx 0.2576$" + "\n" + r"$g'(p) \approx -0.258$",
                 xy=(p2, p2), xytext=(0.28, 0.12),
                 fontsize=8.2,
                 arrowprops=dict(arrowstyle="->", color="#222222", lw=0.9))

    # Label x0, x1, x2
    ax1.annotate(r"$x_0 = 0.5$", xy=(0.5, 0.202), xytext=(0.43, 0.08),
                 fontsize=8.2, color="#b84a00",
                 arrowprops=dict(arrowstyle="->", color="#b84a00", lw=0.8))
    ax1.annotate(r"$x_1$", xy=(iterates[1], iterates[1]), xytext=(0.11, 0.23),
                 fontsize=8.2, color="#b84a00",
                 arrowprops=dict(arrowstyle="->", color="#b84a00", lw=0.8))
    ax1.annotate(r"$x_2$", xy=(iterates[2], iterates[2]), xytext=(0.31, 0.36),
                 fontsize=8.2, color="#b84a00",
                 arrowprops=dict(arrowstyle="->", color="#b84a00", lw=0.8))

    ax1.set_xlim(0.08, 0.55)
    ax1.set_ylim(0.06, 0.52)
    ax1.set_title("(a) Convergent cobweb: Set C, P2 ($|g'(p)| < 1$)", loc="left", fontweight="bold")
    ax1.set_xlabel("$x$")
    ax1.set_ylabel("$y$")
    ax1.grid(color="#eaeaea", lw=0.6)
    ax1.spines[["top", "right"]].set_visible(False)
    ax1.legend(loc="upper left", frameon=True, facecolor="white", edgecolor="#dddddd")

    # --- Panel B: P3 divergent cobweb g(x) = x - (x-3)^3 ---
    g3 = lambda x: x - (x - 3.0) ** 3
    xs3 = np.linspace(0.7, 5.1, 400)
    ax2.axvspan(3.0 - math.sqrt(2), 3.0 + math.sqrt(2), color="#e8f5e9", alpha=0.65,
                label=r"basin $|x-3| < \sqrt{2}$")
    ax2.plot(xs3, xs3, color="#888888", ls="--", lw=1.2, label=r"$y = x$")
    ax2.plot(xs3, g3(xs3), color="#008a73", lw=2.2, label=r"$g(x) = x - (x-3)^3$")

    # Trace x0 = 4.5 -> x1 = 1.125 -> g(x1) = 7.717 (clipped cleanly)
    x0 = 4.5
    x1 = float(g3(x0))  # 1.125
    ax2.plot([x0, x0, x1, x1], [0.4, x1, x1, 6.0], color="#d62728", lw=1.5, label="diverging cobweb")
    ax2.annotate("", xy=(x1, 6.12), xytext=(x1, 5.35),
                 arrowprops=dict(arrowstyle="-|>", color="#d62728", lw=1.5))
    ax2.scatter([3.0], [3.0], color="#111111", s=34, zorder=6)
    ax2.scatter([x0, x1], [x1, x1], color="#d62728", s=24, zorder=6)

    ax2.annotate(r"$x_0 = 4.5$ (outside basin)", xy=(x0, x1), xytext=(2.45, 0.62),
                 fontsize=8.0, color="#b01c1c",
                 arrowprops=dict(arrowstyle="->", color="#b01c1c", lw=0.85))
    ax2.annotate(r"$x_1 = 1.125 \to x_2 = 7.72$", xy=(x1, 5.15), xytext=(1.70, 5.65),
                 fontsize=8.0, color="#b01c1c",
                 arrowprops=dict(arrowstyle="->", color="#b01c1c", lw=0.85))
    ax2.annotate(r"$p = 3,\; g'(3)=1$", xy=(3.0, 3.0), xytext=(3.18, 2.15),
                 fontsize=8.2,
                 arrowprops=dict(arrowstyle="->", color="#222222", lw=0.85))

    ax2.set_xlim(0.7, 5.1)
    ax2.set_ylim(0.35, 6.35)
    ax2.set_title("(b) Divergent cobweb: Set C, P3 ($g'(p)=1$, $e_0 > \\sqrt{2}$)", loc="left", fontweight="bold")
    ax2.set_xlabel("$x$")
    ax2.set_ylabel("$y$")
    ax2.grid(color="#eaeaea", lw=0.6)
    ax2.spines[["top", "right"]].set_visible(False)
    ax2.legend(loc="upper right", frameon=True, facecolor="white", edgecolor="#dddddd", fontsize=7.6)

    fig.tight_layout(pad=1.3)
    fig.savefig(OUT / "fig_t3_fixed_point.png", dpi=300, bbox_inches="tight")
    plt.close(fig)


def make_newton_diagram():
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(10.2, 4.0), dpi=300)

    # --- Panel A: P1 quadratic convergence f(x) = x^3 - 5x^2 + 11x - 15 ---
    f1 = lambda x: x**3 - 5*x**2 + 11*x - 15
    df1 = lambda x: 3*x**2 - 10*x + 11
    xs1 = np.linspace(2.6, 4.45, 300)
    ax1.axhline(0, color="#888888", lw=1.0)
    ax1.plot(xs1, f1(xs1), color="#2563eb", lw=2.2, label=r"$f(x) = x^3 - 5x^2 + 11x - 15$")

    x0 = 4.2
    x1 = x0 - f1(x0) / df1(x0)  # 3.4204
    x2 = x1 - f1(x1) / df1(x1)  # 3.0719

    # Tangent 1: from (x0, f(x0)) to (x1, 0)
    ax1.plot([x0, x0], [0, f1(x0)], color="#aaaaaa", ls=":", lw=1.0)
    ax1.plot([x0, x1], [f1(x0), 0], color="#d946ef", lw=1.6, label="tangent steps")
    # Tangent 2: from (x1, f(x1)) to (x2, 0)
    ax1.plot([x1, x1], [0, f1(x1)], color="#aaaaaa", ls=":", lw=1.0)
    ax1.plot([x1, x2], [f1(x1), 0], color="#d946ef", lw=1.6)
    ax1.scatter([x0, x1, x2, 3.0], [f1(x0), f1(x1), 0, 0],
                color=["#a21caf", "#a21caf", "#a21caf", "#111111"], s=[26, 26, 24, 36], zorder=6)

    ax1.annotate(r"$x_0 = 4.2$", xy=(x0, 0), xytext=(4.04, -3.5), fontsize=8.3, color="#86198f")
    ax1.annotate(r"$x_1 \approx 3.42$", xy=(x1, 0), xytext=(3.32, -3.5), fontsize=8.3, color="#86198f")
    ax1.annotate(r"$x_2 \approx 3.07$", xy=(x2, 0), xytext=(3.00, 5.2), fontsize=8.2, color="#86198f",
                 arrowprops=dict(arrowstyle="->", color="#86198f", lw=0.8))
    ax1.annotate(r"root $p = 3$", xy=(3.0, 0), xytext=(2.66, 3.2), fontsize=8.3,
                 arrowprops=dict(arrowstyle="->", color="#222222", lw=0.85))

    ax1.set_xlim(2.6, 4.45)
    ax1.set_ylim(-5.2, 20.5)
    ax1.set_title("(a) Quadratic convergence: Set C, P1 ($f'(3)=8 \\neq 0$)", loc="left", fontweight="bold")
    ax1.set_xlabel("$x$")
    ax1.set_ylabel("$f(x)$")
    ax1.grid(color="#eaeaea", lw=0.6)
    ax1.spines[["top", "right"]].set_visible(False)
    ax1.legend(loc="upper left", frameon=True, facecolor="white", edgecolor="#dddddd")

    # --- Panel B: P4 tangent overshoot f(x) = arctan(x - 3) ---
    f4 = lambda x: np.arctan(x - 3.0)
    df4 = lambda x: 1.0 / (1.0 + (x - 3.0)**2)
    u_star = 1.391745200270735
    xs4 = np.linspace(-2.5, 9.5, 400)
    ax2.axvspan(3.0 - u_star, 3.0 + u_star, color="#e8f5e9", alpha=0.65,
                label=r"local basin $|x-3|<1.392$")
    ax2.axhline(0, color="#888888", lw=1.0)
    ax2.axhline(math.pi / 2, color="#cccccc", ls="--", lw=0.9)
    ax2.axhline(-math.pi / 2, color="#cccccc", ls="--", lw=0.9)
    ax2.plot(xs4, f4(xs4), color="#2563eb", lw=2.2, label=r"$f(x) = \arctan(x-3)$")

    x0 = 5.0
    x1 = x0 - float(f4(x0)) / float(df4(x0))  # -0.53574
    # Tangent 1: (5, f(5)) to (x1, 0)
    ax2.plot([x0, x0], [0, f4(x0)], color="#aaaaaa", ls=":", lw=1.0)
    ax2.plot([x0, x1], [f4(x0), 0], color="#d62728", lw=1.6, label="overshooting tangents")
    # Tangent 2 from (x1, f(x1)) pointing toward x2 = 16.95 (draw up to x = 9.2)
    ax2.plot([x1, x1], [0, f4(x1)], color="#aaaaaa", ls=":", lw=1.0)
    x_clip = 9.1
    y_clip = float(f4(x1)) + float(df4(x1)) * (x_clip - x1)
    ax2.plot([x1, x_clip], [f4(x1), y_clip], color="#d62728", lw=1.5, ls="-.")
    ax2.annotate("", xy=(9.35, float(f4(x1)) + float(df4(x1)) * (9.35 - x1)),
                 xytext=(8.6, float(f4(x1)) + float(df4(x1)) * (8.6 - x1)),
                 arrowprops=dict(arrowstyle="-|>", color="#d62728", lw=1.5))

    ax2.scatter([x0, x1, 3.0], [f4(x0), f4(x1), 0.0],
                color=["#b01c1c", "#b01c1c", "#111111"], s=[26, 26, 36], zorder=6)

    ax2.annotate(r"$x_0 = 5,\; f'(5) = 0.2$", xy=(x0, f4(x0)), xytext=(4.85, 1.38),
                 fontsize=8.0, color="#b01c1c",
                 arrowprops=dict(arrowstyle="->", color="#b01c1c", lw=0.8))
    ax2.annotate(r"$x_1 \approx -0.54$" + "\n" + r"$f'(x_1) \approx 0.074$",
                 xy=(x1, f4(x1)), xytext=(-2.35, -0.78), fontsize=8.0, color="#b01c1c",
                 arrowprops=dict(arrowstyle="->", color="#b01c1c", lw=0.8))
    ax2.annotate(r"toward $x_2 \approx 16.95$", xy=(8.0, float(f4(x1)) + float(df4(x1)) * (8.0 - x1)),
                 xytext=(5.15, -1.25), fontsize=8.0, color="#b01c1c",
                 arrowprops=dict(arrowstyle="->", color="#b01c1c", lw=0.8))

    ax2.set_xlim(-2.5, 9.5)
    ax2.set_ylim(-1.82, 1.82)
    ax2.set_title("(b) Flat-tail divergence: Set C, P4 ($x_0 = 5$ outside basin)", loc="left", fontweight="bold")
    ax2.set_xlabel("$x$")
    ax2.set_ylabel("$f(x)$")
    ax2.grid(color="#eaeaea", lw=0.6)
    ax2.spines[["top", "right"]].set_visible(False)
    ax2.legend(loc="upper left", frameon=True, facecolor="white", edgecolor="#dddddd", fontsize=7.8)

    fig.tight_layout(pad=1.3)
    fig.savefig(OUT / "fig_t3_newton.png", dpi=300, bbox_inches="tight")
    plt.close(fig)


if __name__ == "__main__":
    make_fixed_point_diagram()
    make_newton_diagram()
    print("Generated fig_t3_fixed_point.png and fig_t3_newton.png")
