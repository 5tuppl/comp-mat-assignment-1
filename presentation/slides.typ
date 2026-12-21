// Computational Mathematics — Assignment 1 Presentation (4 Slides, 5 Minutes)
// Team: MCS-2501 T3 | Problem Set: C | Research Pair: T3 (Fixed-Point / Newton)

#let navy = rgb("#1b365d")
#let accent = rgb("#2563eb")
#let teal = rgb("#0d9488")
#let slate = rgb("#475569")
#let lightbg = rgb("#f1f5f9")
#let cardbg = rgb("#f8fafc")
#let borderc = rgb("#cbd5e1")
#let okc = rgb("#15803d")
#let warnc = rgb("#b45309")
#let errc = rgb("#b91c1c")

#set document(
  title: "Assignment 1 Presentation — MCS-2501 T3 (Set C)",
  author: ("Yerali Agibayev", "Alexander Bolotin", "Aldiyar Appaz"),
)

#set page(
  width: 25.4cm,
  height: 14.2875cm, // 16:9 widescreen
  margin: (top: 1.45cm, bottom: 0.95cm, left: 1.1cm, right: 1.1cm),
  background: place(
    top + left,
    block(
      width: 100%,
      height: 1.05cm,
      fill: navy,
      inset: (x: 1.1cm, y: 0.22cm),
    )[
      #grid(
        columns: (1fr, auto),
        align: (left + horizon, right + horizon),
        [
          #text(font: "Liberation Sans", size: 11pt, weight: "bold", fill: white)[
            Assignment 1: Finding Roots Numerically — Pair T3 (Fixed-Point / Newton)
          ]
        ],
        [
          #text(font: "Liberation Sans", size: 9.2pt, fill: rgb("#cbd5e1"), weight: "bold")[
            MCS-2501 T3 · Set C
          ]
        ],
      )
    ],
  ),
  footer: context {
    set text(font: "Liberation Sans", size: 8pt, fill: slate)
    line(length: 100%, stroke: 0.5pt + borderc)
    v(1pt)
    grid(
      columns: (1fr, auto),
      align: (left, right),
      [Yerali Agibayev · Alexander Bolotin · Aldiyar Appaz  |  Computational Mathematics],
      [*Slide #counter(page).display("1") / 4*],
    )
  },
)

#set text(
  font: "Liberation Sans",
  size: 9.8pt,
  fill: rgb("#1e293b"),
  lang: "en",
)

#set par(leading: 0.48em, spacing: 0.42em)

#let slide_title(title, subtitle) = {
  block(width: 100%, below: 0.45em)[
    #grid(
      columns: (1fr, auto),
      align: (left + bottom, right + bottom),
      text(size: 14pt, weight: "bold", fill: navy)[#title],
      text(size: 8.7pt, fill: slate)[#subtitle],
    )
    #v(2pt)
    #line(length: 100%, stroke: 1.2pt + accent)
  ]
}

#let card(title, accent_col, body) = block(
  width: 100%,
  fill: cardbg,
  stroke: (top: 2.4pt + accent_col, rest: 0.6pt + borderc),
  inset: (x: 9pt, y: 7pt),
  radius: (bottom: 4pt),
)[
  #text(size: 10.3pt, weight: "bold", fill: accent_col)[#title]
  #v(2.5pt)
  #set text(size: 9.1pt)
  #body
]

#let badge(s) = {
  if s == "converged" {
    text(fill: okc, weight: "bold", size: 7.5pt)[converged]
  } else if s == "max_iter" {
    text(fill: warnc, weight: "bold", size: 7.5pt)[max_iter]
  } else {
    text(fill: errc, weight: "bold", size: 7.5pt)[#s]
  }
}

// ============================================================================
// SLIDE 1 — ASSIGNED PAIR T3: FIXED-POINT & NEWTON-RAPHSON
// ============================================================================
#slide_title(
  "1. Pair T3: Fixed-Point Iteration & Newton–Raphson",
  "Formulation, geometry, and trade-offs (MCS-2501 T3 · Set C)",
)

#grid(
  columns: (1fr, 1fr),
  gutter: 11pt,
  card("Fixed-Point Iteration", teal, [
    Rewrite $f(x) = 0$ as $x = g(x)$ and iterate from $x_0$:
    #align(center)[
      #text(size: 11pt)[$ x_(n+1) = g(x_n), quad n = 0, 1, 2, dots $]
    ]
    - *Geometry:* Cobweb bouncing between $y = g(x)$ and $y = x$.
    - *Strength:* Derivative-free; 1 eval/step; globally convergent when $|g'(x)| <= k < 1$ everywhere.
    - *Weakness:* Needs a contractive $g(x)$; typically linear speed.
  ]),
  card("Newton–Raphson Method", accent, [
    Follow the tangent line at $(x_n, f(x_n))$ to the $x$-axis:
    #align(center)[
      #text(size: 11pt)[$ x_(n+1) = x_n - (f(x_n)) / (f'(x_n)) = g_N (x_n), quad f'(x_n) != 0 $]
    ]
    - *Key link:* Newton *is* fixed-point with $g_N (x) = x - (f(x)) / (f'(x))$, giving $g'_N (p) = (f(p) f''(p)) / ([f'(p)]^2) = 0$ at any simple root $p$.
    - *Strength / Weakness:* Automatic *quadratic* speed; needs $f'(x)$ and overshoots on flat slopes ($f' approx 0$).
  ]),
)

#v(5pt)
#grid(
  columns: (1fr, 1fr),
  gutter: 11pt,
  block(width: 100%, stroke: 0.6pt + borderc, radius: 4pt, inset: 5pt, fill: white)[
    #align(center)[#image("../report/fig_t3_fixed_point.png", height: 4.5cm, fit: "contain")]
    #align(center)[#text(size: 7.9pt, fill: slate)[*Set C cobwebs:* P2 contraction ($|g'(p)|=0.258$) vs P3 divergence ($e_0=1.5 > sqrt(2)$).]]
  ],
  block(width: 100%, stroke: 0.6pt + borderc, radius: 4pt, inset: 5pt, fill: white)[
    #align(center)[#image("../report/fig_t3_newton.png", height: 4.5cm, fit: "contain")]
    #align(center)[#text(size: 7.9pt, fill: slate)[*Set C tangents:* P1 quadratic collapse ($f'(3)=8$) vs P4 flat-tail overshoot ($x_0=5$).]]
  ],
)

#pagebreak()

// ============================================================================
// SLIDE 2 — CONVERGENCE THEORY MATCHED TO SET C DATA
// ============================================================================
#slide_title(
  "2. Convergence Theory & Verification on Set C",
  "Burden, Faires & Burden (2016), Theorems 2.3–2.4 & 2.6, pp. 58–84",
)

#grid(
  columns: (1fr, 1fr),
  gutter: 11pt,
  card("Theorem 1 — Fixed-Point Contraction", teal, [
    If $g in C[a,b]$ maps $[a,b] -> [a,b]$ with $|g'(x)| <= k < 1$:
    - Unique fixed point $p in [a,b]$; $x_n -> p$ for every $x_0 in [a,b]$.
    - Asymptotic linear ratio: $lim_(n -> infinity) e_(n+1) / e_n = g'(p)$.
    - *Higher order:* If $g'(p) = 0$ (Set C P1 & P4), Taylor expansion upgrades convergence to *quadratic* (or *cubic* if $g''(p)=0$).
  ]),
  card("Theorem 2 — Newton Quadratic Convergence", accent, [
    If $f in C^2[a,b]$ has a simple root $p$ ($f(p)=0, f'(p) != 0$):
    - For $x_0$ sufficiently close to $p$, convergence is *quadratic*:
    #align(center)[$ lim_(n -> infinity) e_(n+1) / e_n^2 = (f''(p)) / (2 f'(p)). $]
    - *Multiple root ($m > 1$):* $g'_N (p) = 1 - 1/m != 0$ degrades Newton to *linear* rate $(m-1)/m$ (on P3, $m=3 => 2/3$).
  ]),
)

#v(6pt)
#text(size: 9.6pt, weight: "bold", fill: navy)[Direct Quantitative Match Against Logged Set C Iterates (`results/set_C/iterations.csv`):]
#v(2pt)

#table(
  columns: (0.42fr, 1.32fr, 1.48fr, 1.18fr, 1.48fr, 1.18fr),
  stroke: 0.5pt + borderc,
  fill: (_, y) => if y == 0 { navy } else if calc.odd(y) { white } else { lightbg },
  inset: (x: 5pt, y: 4.8pt),
  align: (center, left, left, left, left, left),
  table.header(
    ..("Prob.", "Set C Equation", "Fixed-Point Theory", "Set C Observed", "Newton Theory", "Set C Observed").map(h =>
      text(size: 8.5pt, weight: "bold", fill: white)[#h]
    )
  ),
  [*P1*], [$x^3 - 5x^2 + 11x - 15$], [$g'(3)=0, med (g''(3))/2 = -0.5$], [$e_(n+1)/e_n^2 -> -0.500$ (*7 it.*)], [$M = (f''(3))/(2 f'(3)) = 0.500$], [$e_(n+1)/e_n^2 -> 0.500$ (*6 it.*)],
  [*P2*], [$e^(-x) - 3x$], [$g'(p) = -0.2576$ (linear)], [$e_(n+1)/e_n -> -0.2576$ (*16 it.*)], [$M = (f''(p))/(2 f'(p)) = -0.102$], [$e_(n+1)/e_n^2 -> -0.102$ (*4 it.*)],
  [*P3*], [$(x - 3)^3$ (triple root)], [$g'(3)=1$; basin $|e_0|<sqrt(2)$], [#text(fill: errc, weight: "bold")[diverged] ($e_0=1.5$, 5 it.)], [$m=3 => g'_N (3) = 2/3$ (lin.)], [$e_(n+1)/e_n = 0.6667$ (*51 it.*)],
  [*P4*], [$arctan(x - 3)$], [$g'=g''=0, med (g'''(3))/6 = 1/3$ (cubic)], [$e_(n+1)/e_n^3 -> 0.3333$ (*5 it.*)], [local basin $|u_0| < 1.392$], [#text(fill: errc, weight: "bold")[diverged] ($|u_0|=2$, 6 it.)],
)

#v(5pt)
#block(
  width: 100%,
  fill: lightbg,
  stroke: (left: 3pt + navy, rest: 0.5pt + borderc),
  inset: (x: 10pt, y: 6pt),
  radius: (right: 3pt),
)[
  #text(size: 8.9pt)[
    *Key Insight:* On P3's triple root, residual $|f(x_(51))| = 3.86 times 10^(-27)$ understates true error $|x_(51)-3| = 1.57 times 10^(-9)$ by *18 orders of magnitude*—confirming that residual alone cannot judge accuracy at multiple roots.
  ]
]

#pagebreak()

// ============================================================================
// SLIDE 3 — OUR SET C NUMERICAL RESULTS & STEP-SIZE PLOTS
// ============================================================================
#slide_title(
  "3. Our Set C Experimental Results (25 Runs)",
  "6 methods × 4 problems + extra Müller on P1 (tol = 1e-9, max 200)",
)

#grid(
  columns: (1.08fr, 1fr),
  gutter: 10pt,
  [
    #table(
      columns: (0.44fr, 0.85fr, 0.88fr, 0.88fr, 0.80fr, 0.85fr, 0.85fr),
      stroke: 0.45pt + borderc,
      fill: (_, y) => if y == 0 { navy } else if calc.odd(y) { white } else { lightbg },
      inset: (x: 2.5pt, y: 3.6pt),
      align: center + horizon,
      table.header(
        ..("Prob.", "Bisect.", "False P.", "Fix-Pt", "Secant", "Newton", "Müller").map(h =>
          text(size: 7.5pt, weight: "bold", fill: white)[#h]
        )
      ),
      [*P1*], [32\ #badge("converged")], [42\ #badge("converged")], [7\ #badge("converged")], [10\ #badge("converged")], [*6*\ #badge("converged")], [*6*\ #badge("converged")],
      [*P2*], [30\ #badge("converged")], [7\ #badge("converged")], [16\ #badge("converged")], [5\ #badge("converged")], [*4*\ #badge("converged")], [*4*\ #badge("converged")],
      [*P3*], [*32*\ #badge("converged")], [200\ #badge("max_iter")], [5\ #badge("diverged")], [69\ #badge("converged")], [51\ #badge("converged")], [64\ #badge("converged")],
      [*P4*], [34\ #badge("converged")], [6\ #badge("converged")], [*5*\ #badge("converged")], [12\ #badge("converged")], [6\ #badge("diverged")], [12\ #badge("diverged")],
    )
    #v(5pt)
    #card("Main Findings Across All 25 Runs", navy, [
      - *No single winner:* Newton & Müller tie on simple roots (*P1: 6*, *P2: 4*), Bisection wins on the triple root (*P3: 32*), and Fixed-Point wins on arctan (*P4: 5*, cubic).
      - *P1 Extra Müller $(4,5,6)$:* Enters $CC$ on step 1 and converges in *10 steps* to complex root $1 + 2i$ (residual $5.33 times 10^(-15)$), not real root $3$.
      - *P2 Secant vs False Pos.:* Diverge at *step 2* — False Position pins $a=0$ (7 steps), Secant moves both points (5 steps).
      - *P4 Flat Tails:* Newton ($x_0=5, f'(5)=0.2$) overshoots to $x_1=-0.54 -> x_2=16.95 -> 8.59 times 10^(20)$.
    ])
  ],
  [
    #block(width: 100%, stroke: 0.6pt + borderc, radius: 4pt, inset: 3pt, fill: white)[
      #align(center)[#image("../results/set_C/P2.png", height: 4.95cm, fit: "contain")]
    ]
    #v(4pt)
    #block(width: 100%, stroke: 0.6pt + borderc, radius: 4pt, inset: 3pt, fill: white)[
      #align(center)[#image("../results/set_C/P4.png", height: 4.95cm, fit: "contain")]
    ]
  ],
)

#pagebreak()

// ============================================================================
// SLIDE 4 — REAL-WORLD APPLICATIONS, METHOD CHOICE & SOURCES
// ============================================================================
#slide_title(
  "4. Real-World Applications & Sources",
  "Why Fixed-Point and Newton–Raphson matter in practice (Pair T3)",
)

#grid(
  columns: (1fr, 1fr),
  gutter: 11pt,
  card("Fixed-Point: Turbulent Pipe Friction (Hydraulics)", teal, [
    *Problem:* Solve the implicit Colebrook–White equation for Darcy friction factor $f_D$ (setting $y = 1/sqrt(f_D)$):
    #align(center)[
      $ y = -2 log_10 ( (epsilon.alt / D) / 3.7 + (2.51 / "Re") y ) $
    ]
    - *Why Fixed-Point works:* The logarithm compresses changes so $|g'(y)| << 1$ for all turbulent flows ($"Re" > 4000$).
    - *Performance:* Globally contractive; reaches engineering accuracy in *3–5 steps* without derivatives.
    - *Sources:* Colebrook (1939, pp. 139–141); Clamond (2009, pp. 3665–3671).
  ]),
  card("Newton–Raphson: Black–Scholes Implied Volatility", accent, [
    *Problem:* Invert the option pricing formula $C(sigma) - C_"mkt" = 0$ for market-implied volatility $sigma$:
    #align(center)[
      $ sigma_(n+1) = sigma_n - (C(sigma_n) - C_"mkt") / (cal(V)(sigma_n)), quad cal(V)(sigma) = (partial C) / (partial sigma) = S sqrt(T) phi(d_1) $
    ]
    - *Why Newton works:* Closed-form derivative (*Vega* $cal(V) > 0$) gives quadratic convergence in *3–5 iterations*.
    - *Set C P4 lesson:* Just like $arctan(x-3)$, $C(sigma)$ has flat tails; starting at inflection $sigma_0 = sqrt((2 |ln(S e^(r T)/K)|) / T)$ guarantees global convergence.
    - *Source:* Manaster & Koehler (1982, pp. 227–230).
  ]),
)

#v(6pt)
#grid(
  columns: (0.95fr, 1.25fr),
  gutter: 11pt,
  block(width: 100%, fill: lightbg, stroke: 0.6pt + borderc, radius: 4pt, inset: (x: 9pt, y: 7pt))[
    #text(size: 9.6pt, weight: "bold", fill: navy)[When to Choose Which Method?]
    #v(2pt)
    #set text(size: 8.5pt)
    - *Newton:* Smooth $f$, cheap $f'$, simple root, good $x_0$ (P1, P2).
    - *Fixed-Point:* Natural contractive map $|g'| << 1$ (P4, Colebrook).
    - *Bisection / Hybrid:* Guaranteed safety on multiple roots (P3) or flat tails (P4); production solvers (`scipy.optimize`) combine open steps with bracketing.
  ],
  block(width: 100%, fill: white, stroke: 0.6pt + borderc, radius: 4pt, inset: (x: 9pt, y: 7pt))[
    #text(size: 9.6pt, weight: "bold", fill: navy)[References]
    #v(2pt)
    #set text(size: 7.7pt)
    #set par(leading: 0.42em, spacing: 0.28em)
    1. Burden, R. L., Faires, J. D., & Burden, A. M. (2016). *Numerical Analysis* (10th ed.). Cengage Learning, pp. 56–85.
    2. Colebrook, C. F. (1939). Turbulent flow in pipes. *J. Inst. Civil Eng.*, 11(4), 133–156.
    3. Clamond, D. (2009). Efficient resolution of the Colebrook equation. *Ind. Eng. Chem. Res.*, 48(7), 3665–3671.
    4. Manaster, S., & Koehler, G. J. (1982). Implied variances from Black–Scholes. *J. Finance*, 37(1), 227–230.
    5. SciPy Developers (2026). `scipy.optimize.newton` — `docs.scipy.org/doc/scipy/reference/generated/scipy.optimize.newton.html`
  ],
)
