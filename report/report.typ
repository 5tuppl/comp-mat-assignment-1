// Computational Mathematics — Assignment 1 Report
// Team: MCS-2501 T3 | Problem Set: C | Research Pair: T3 (Fixed-Point / Newton)

#let navy = rgb("#1b365d")
#let slate = rgb("#4a5568")
#let lightbg = rgb("#f6f8fb")
#let borderc = rgb("#d5dce6")
#let okc = rgb("#137333")
#let warnc = rgb("#b45309")
#let errc = rgb("#b91c1c")

#set document(
  title: "Assignment 1: Finding Roots Numerically — MCS-2501 T3 (Set C)",
  author: ("Yerali Agibayev", "Alexander Bolotin", "Aldiyar Appaz"),
)

#set page(
  paper: "a4",
  margin: (top: 1.65cm, bottom: 1.65cm, left: 1.75cm, right: 1.75cm),
  header: context {
    if counter(page).get().first() > 1 {
      set text(size: 7.8pt, fill: slate, font: "Liberation Sans")
      grid(
        columns: (1fr, 1fr),
        align(left)[Computational Mathematics — Assignment 1],
        align(right)[MCS-2501 T3 · Set C · Fixed-Point / Newton],
      )
      v(-6pt)
      line(length: 100%, stroke: 0.4pt + borderc)
    }
  },
  footer: context {
    set text(size: 8.2pt, fill: slate, font: "Liberation Sans")
    line(length: 100%, stroke: 0.4pt + borderc)
    v(-5pt)
    grid(
      columns: (1fr, 1fr),
      align(left)[Y. Agibayev, A. Bolotin, A. Appaz],
      align(right)[Page #counter(page).display("1")],
    )
  },
)

#set text(
  font: "Libertinus Serif",
  size: 9.3pt,
  fill: rgb("#1a202c"),
  lang: "en",
)

#set par(
  justify: true,
  leading: 0.52em,
  spacing: 0.58em,
)

#set math.equation(numbering: none)

#show heading.where(level: 1): it => {
  v(0.45em)
  set text(font: "Liberation Sans", size: 11.8pt, weight: "bold", fill: navy)
  block(breakable: false)[
    #it
    #v(-5pt)
    #line(length: 100%, stroke: 0.9pt + navy)
  ]
  v(0.2em)
}

#show heading.where(level: 2): it => {
  v(0.38em)
  set text(font: "Liberation Sans", size: 9.8pt, weight: "bold", fill: rgb("#234876"))
  block(breakable: false)[#it]
  v(0.12em)
}

#show heading.where(level: 3): it => {
  v(0.22em)
  set text(font: "Liberation Sans", size: 8.9pt, weight: "bold", fill: rgb("#2d3748"))
  block(breakable: false)[#it]
  v(0.05em)
}

#let callout(title, body) = block(
  width: 100%,
  fill: lightbg,
  stroke: (left: 2.5pt + navy, rest: 0.5pt + borderc),
  inset: (x: 9pt, y: 6.5pt),
  radius: (right: 3pt),
  breakable: false,
)[
  #text(font: "Liberation Sans", size: 8.7pt, weight: "bold", fill: navy)[#title]
  #v(2pt)
  #set text(size: 8.9pt)
  #body
]

#let status_badge(s) = {
  if s == "converged" {
    text(fill: okc, weight: "bold", font: "Liberation Sans", size: 7.3pt)[converged]
  } else if s == "max_iter" {
    text(fill: warnc, weight: "bold", font: "Liberation Sans", size: 7.3pt)[max_iter]
  } else {
    text(fill: errc, weight: "bold", font: "Liberation Sans", size: 7.3pt)[#s]
  }
}

#let alg_box(title, steps) = block(
  width: 100%,
  fill: rgb("#fafbfd"),
  stroke: 0.5pt + borderc,
  inset: (x: 7.5pt, y: 5.5pt),
  radius: 3pt,
  breakable: false,
)[
  #text(font: "Liberation Sans", size: 8.8pt, weight: "bold", fill: navy)[#title]
  #v(2pt)
  #set text(size: 8.55pt)
  #set par(leading: 0.46em, spacing: 0.30em)
  #steps
]

// ==================== TITLE BANNER ====================
#block(
  width: 100%,
  fill: navy,
  inset: (x: 15pt, y: 12pt),
  radius: 4pt,
)[
  #text(font: "Liberation Sans", size: 8.3pt, fill: rgb("#cbd5e1"), tracking: 0.8pt)[
    COMPUTATIONAL MATHEMATICS · ASSIGNMENT 1 REPORT
  ]
  #v(2pt)
  #text(font: "Liberation Sans", size: 17pt, weight: "bold", fill: white)[
    Finding Roots Numerically
  ]
  #v(2pt)
  #text(font: "Liberation Sans", size: 9.3pt, fill: rgb("#e2e8f0"))[
    Comparative Numerical Study on Problem Set C & Research Focus on Pair T3 (Fixed-Point / Newton)
  ]
]

#v(4pt)
#table(
  columns: (auto, 1.32fr, auto, 1.0fr),
  stroke: 0.5pt + borderc,
  fill: (x, y) => if x == 0 or x == 2 { lightbg } else { white },
  inset: (x: 6.5pt, y: 4.5pt),
  [#text(font: "Liberation Sans", size: 8.1pt, weight: "bold", fill: navy)[Team Tag]],
  [#text(size: 8.7pt)[*MCS-2501 T3*]],
  [#text(font: "Liberation Sans", size: 8.1pt, weight: "bold", fill: navy)[Problem Set]],
  [#text(size: 8.7pt)[*Set C* (25 runs: P1–P4 + extra Müller)]],
  [#text(font: "Liberation Sans", size: 8.1pt, weight: "bold", fill: navy)[Members]],
  [#text(size: 8.7pt)[Yerali Agibayev, Alexander Bolotin, Aldiyar Appaz]],
  [#text(font: "Liberation Sans", size: 8.1pt, weight: "bold", fill: navy)[Research Pair]],
  [#text(size: 8.7pt)[*T3:* Fixed-Point / Newton–Raphson]],
)

// ==================== SECTION 1 ====================
= 1. Experimental Setup and Problem Set C

We implemented all six root-finding algorithms from scratch in Python (`methods.py`, `problems.py`, `main.py`, `Assignment1_T3.ipynb`) alongside each member's standalone implementations (`newton_secant.py`, `A1_Problems_FPnMm.py`, and C++ `main.cpp`), using library solvers (`numpy.roots`, `scipy.optimize.brentq`) solely for post-hoc verification (`verify.py`). Every analytical derivative $f'(x)$ was differentiated by hand and cross-checked against centered finite differences.

All six methods were evaluated on the four equations of *Set C* (24 standard runs), plus one extra run of Müller's method on P1 with starting triplet $(4, 5, 6)$, yielding 25 recorded runs in `results/set_C/results.csv`. Table 1 summarises the test problems and starting inputs.

#figure(
  table(
    columns: (0.38fr, 1.48fr, 1.25fr, 1.15fr, 0.68fr, 0.45fr, 1.28fr),
    stroke: 0.5pt + borderc,
    fill: (_, y) => if y == 0 { navy } else if calc.odd(y) { white } else { lightbg },
    inset: (x: 4.5pt, y: 4.2pt),
    align: (center, left, left, left, center, center, left),
    table.header(
      text(font: "Liberation Sans", size: 7.7pt, weight: "bold", fill: white)[ID],
      text(font: "Liberation Sans", size: 7.7pt, weight: "bold", fill: white)[$f(x)$],
      text(font: "Liberation Sans", size: 7.7pt, weight: "bold", fill: white)[$f'(x)$ (hand)],
      text(font: "Liberation Sans", size: 7.7pt, weight: "bold", fill: white)[$g(x)$ (fixed-pt)],
      text(font: "Liberation Sans", size: 7.7pt, weight: "bold", fill: white)[$[a,b]$],
      text(font: "Liberation Sans", size: 7.7pt, weight: "bold", fill: white)[$x_0$],
      text(font: "Liberation Sans", size: 7.7pt, weight: "bold", fill: white)[Exact root(s)],
    ),
    [*P1*], [$x^3 - 5x^2 + 11x - 15$], [$3x^2 - 10x + 11$], [$x - (f(x)) / 8$], [$[1.5, 5]$], [$4.2$], [$3, med 1 plus.minus 2i$],
    [*P2*], [$e^(-x) - 3x$], [$-e^(-x) - 3$], [$e^(-x) / 3$], [$[0, 1]$], [$0.5$], [$W(1/3) approx 0.25763$],
    [*P3*], [$(x - 3)^3$], [$3(x - 3)^2$], [$x - (x - 3)^3$], [$[2, 4.5]$], [$4.5$], [$3$ (multiplicity 3)],
    [*P4*], [$arctan(x - 3)$], [$1 / (1 + (x - 3)^2)$], [$x - arctan(x - 3)$], [$[-1, 9]$], [$5.0$], [$3$ (inflection pt)],
  ),
  caption: text(size: 8.2pt)[Problem Set C equations, hand-worked derivatives, fixed-point maps, and starting inputs. For P1, Müller is run twice: standard start $(1.5, 3.25, 5.0)$ and extra start $(4, 5, 6)$.],
)

*Stopping rules and iteration counting.* Each newly computed approximation $x_n$ counts as one update; initial values never count. A run terminates with `converged` upon hitting an exact floating-point zero ($f(x_n) = 0$) or when the successive step satisfies $|x_n - x_(n-1)| < 10^(-9)$. For bracketing methods, successive trial points are compared starting at the second trial ($n = 2$), so $n = 1$ has no defined step. Runs halt at 200 updates (`max_iter`), when an iterate is nonfinite or satisfies $|x_n| > 10^(12)$ (`diverged`), or upon division by zero (`failed`). Bracketing routines first accept an endpoint root if $f(a)=0$ or $f(b)=0$, and otherwise return `no_bracket` when $f(a)$ and $f(b)$ share the same sign.

// ==================== SECTION 2 ====================
= 2. Algorithm Descriptions

Each method was implemented directly from its mathematical update rule in IEEE-754 double precision (`float`, or `complex` for Müller's method).

#grid(
  columns: (1fr, 1fr),
  gutter: 7.5pt,
  alg_box("1. Bisection Method (Bracketing)", [
    + Evaluate $f(a)$ and $f(b)$; accept an endpoint root if either is zero, or stop with `no_bracket` if $f(a) f(b) > 0$.
    + Compute the midpoint $c_n = (a + b) / 2$ and evaluate $f(c_n)$.
    + Record $c_n$, step $|c_n - c_(n-1)|$ (for $n >= 2$), and residual $|f(c_n)|$; stop if $f(c_n) = 0$, step $< 10^(-9)$, or $n = 200$.
    + Replace $b <- c_n$ if $f(a)$ and $f(c_n)$ have opposite signs; otherwise replace $a <- c_n$. Repeat from Step 2.
  ]),
  alg_box("2. False Position / Regula Falsi (Bracketing)", [
    + Check endpoint roots and verify $f(a) f(b) < 0$; otherwise stop with `no_bracket`.
    + Compute the chord intercept $c_n = b - f(b) dot (b - a) / (f(b) - f(a))$ and evaluate $f(c_n)$.
    + Record $c_n$, step $|c_n - c_(n-1)|$ ($n >= 2$), and $|f(c_n)|$; check the shared stopping criteria.
    + Keep the subinterval with a sign change ($b <- c_n$ if $f(a) f(c_n) < 0$, else $a <- c_n$) and repeat from Step 2.
  ]),
  alg_box("3. Fixed-Point Iteration (Open)", [
    + Start at $x_0$ with the problem-specific iteration map $g(x)$ satisfying $f(p) = 0 <=> g(p) = p$.
    + Compute the next iterate $x_n = g(x_(n-1))$.
    + Check finiteness and $|x_n| <= 10^(12)$; evaluate $f(x_n)$, record step $|x_n - x_(n-1)|$ and residual $|f(x_n)|$.
    + Stop if converged, diverged, or $n = 200$; otherwise set $x_(n-1) <- x_n$ and repeat from Step 2.
  ]),
  alg_box("4. Secant Method (Open)", [
    + Initialise $x_0 = a$, $x_1 = b$, and evaluate $f(x_0), f(x_1)$.
    + If $f(x_1) = f(x_0)$, halt with `failed` (zero denominator).
    + Compute $x_2 = x_1 - f(x_1) dot (x_1 - x_0) / (f(x_1) - f(x_0))$ using the secant slope through the last two points.
    + Record $x_2$, step $|x_2 - x_1|$, and $|f(x_2)|$; check stopping rules.
    + Shift $(x_0, x_1) <- (x_1, x_2)$ unconditionally (dropping the oldest iterate) and repeat from Step 2.
  ]),
  alg_box("5. Newton–Raphson Method (Open)", [
    + Start at $x_0$ and evaluate $f(x_0)$; if $f(x_0) = 0$, stop immediately as `converged`.
    + Evaluate the analytical derivative $f'(x_(n-1))$; if $f'(x_(n-1)) = 0$, halt with `failed`.
    + Follow the tangent line to the axis: $x_n = x_(n-1) - (f(x_(n-1))) / (f'(x_(n-1)))$.
    + Record $x_n$, step $|x_n - x_(n-1)|$, and $|f(x_n)|$; check stopping rules (convergence, divergence, or `max_iter`).
    + Set $x_(n-1) <- x_n$ and repeat from Step 2.
  ]),
  alg_box("6. Müller's Method (Open, Complex Arithmetic)", [
    + Cast the three starts $(x_0, x_1, x_2)$ to `complex` (standard: $a, (a+b)/2, b$) and evaluate $f_0, f_1, f_2$.
    + Compute $h_1 = x_1 - x_0$, $h_2 = x_2 - x_1$; fail if any two points coincide. Form $d_1 = (f_1 - f_0) / h_1$, $d_2 = (f_2 - f_1) / h_2$.
    + Fit $A(x-x_2)^2 + B(x-x_2) + C$ with $A = (d_2 - d_1) / (h_1 + h_2)$, $B = A h_2 + d_2$, $C = f_2$.
    + Evaluate $D = sqrt(B^2 - 4 A C)$ in $CC$ and pick $E in {B + D, B - D}$ with larger modulus so $x_3 = x_2 - (2 C) / E$ selects the root nearest $x_2$ (fail if $E = 0$).
    + Record $x_3$, step $|x_3 - x_2|$, and $|f(x_3)|$; shift $(x_0, x_1, x_2) <- (x_1, x_2, x_3)$ and repeat until stopped.
  ]),
)

// ==================== SECTION 3 ====================
= 3. Summary of Experimental Results

Table 2 presents all 24 standard runs for Set C (four problem rows by six method columns), reporting iteration count, final residual $|f(x_n)|$, and status in each cell. Table 3 records the extra Müller run on P1 separately alongside the standard Müller run so both roots can be compared directly.

#figure(
  table(
    columns: (0.45fr, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr),
    stroke: 0.5pt + borderc,
    fill: (_, y) => if y == 0 { navy } else if calc.odd(y) { white } else { lightbg },
    inset: (x: 4.5pt, y: 4.8pt),
    align: center + horizon,
    table.header(
      ..("Prob.", "Bisection", "False Pos.", "Fixed-Point", "Secant", "Newton", "Müller").map(h =>
        text(font: "Liberation Sans", size: 7.9pt, weight: "bold", fill: white)[#h]
      )
    ),
    [*P1*],
    [32\ `4.66e-09`\ #status_badge("converged")],
    [42\ `9.13e-09`\ #status_badge("converged")],
    [7\ `1.07e-14`\ #status_badge("converged")],
    [10\ `7.11e-15`\ #status_badge("converged")],
    [*6*\ `1.07e-14`\ #status_badge("converged")],
    [*6*\ `7.11e-15`\ #status_badge("converged")],

    [*P2*],
    [30\ `3.17e-09`\ #status_badge("converged")],
    [7\ `3.20e-11`\ #status_badge("converged")],
    [16\ `3.13e-10`\ #status_badge("converged")],
    [5\ `1.11e-16`\ #status_badge("converged")],
    [*4*\ `0.00e+00`\ #status_badge("converged")],
    [*4*\ `0.00e+00`\ #status_badge("converged")],

    [*P3*],
    [*32*\ `4.26e-29`\ #status_badge("converged")],
    [200\ `3.56e-04`\ #status_badge("max_iter")],
    [5\ `1.06e+54`\ #status_badge("diverged")],
    [69\ `1.38e-26`\ #status_badge("converged")],
    [51\ `3.86e-27`\ #status_badge("converged")],
    [64\ `7.34e-27`\ #status_badge("converged")],

    [*P4*],
    [34\ `3.49e-10`\ #status_badge("converged")],
    [6\ `0.00e+00`\ #status_badge("converged")],
    [*5*\ `0.00e+00`\ #status_badge("converged")],
    [12\ `0.00e+00`\ #status_badge("converged")],
    [6\ `1.57e+00`\ #status_badge("diverged")],
    [12\ `1.57e+00`\ #status_badge("diverged")],
  ),
  caption: text(size: 8.2pt)[Summary of the 24 standard runs on Set C. Each cell shows *iterations*, *final residual* $|f(x_n)|$, and *status*. Bold iteration counts mark the fewest converged iterations for each problem.],
)

#figure(
  table(
    columns: (1.15fr, 0.95fr, 2.38fr, 0.42fr, 0.72fr, 0.70fr),
    stroke: 0.5pt + borderc,
    fill: (_, y) => if y == 0 { navy } else if calc.odd(y) { white } else { lightbg },
    inset: (x: 4.5pt, y: 4.5pt),
    align: (left, center, left, center, center, center),
    table.header(
      ..("Run", "Starting Triplet", "Final Approximation", "Iter.", "Residual", "Status").map(h =>
        text(font: "Liberation Sans", size: 7.8pt, weight: "bold", fill: white)[#h]
      )
    ),
    [Müller (standard)], [$(1.5, 3.25, 5.0)$], [#text(font: "DejaVu Sans Mono", size: 7.3pt)[3.0000000000000004]], [6], [#text(font: "DejaVu Sans Mono", size: 7.5pt)[7.11e-15]], [#status_badge("converged")],
    [Müller (extra start)], [$(4, 5, 6)$], [#text(font: "DejaVu Sans Mono", size: 7.3pt)[1.0000000000000002+1.9999999999999998i]], [10], [#text(font: "DejaVu Sans Mono", size: 7.5pt)[5.33e-15]], [#status_badge("converged")],
  ),
  caption: text(size: 8.2pt)[Comparison of the two Müller runs on Set C, P1 ($f(x) = x^3 - 5x^2 + 11x - 15$). The extra start reaches the complex root $1 + 2i$ instead of the real root $3$.],
)

Across all 25 runs, 21 converged, 3 diverged (P3 Fixed-Point; P4 Newton and Müller), and 1 hit the iteration cap (P3 False Position). Notably, *no single method dominates every problem*: Newton and Müller tie for fastest on smooth simple roots (P1 and P2), Bisection is the fastest method on the triple root (P3), and Fixed-Point wins outright on the arctangent equation (P4). Every converged run matches the library-verified roots in Appendix A to at least $10^(-9)$ (and down to machine precision $approx 10^(-15)$ for fast open methods), except on P3 where linear convergence causes Newton ($1.57 times 10^(-9)$), Müller ($1.94 times 10^(-9)$), and Secant ($2.40 times 10^(-9)$) to stop slightly above $10^(-9)$ true error even though $|x_n - x_(n-1)| < 10^(-9)$.

#pagebreak()

// ==================== SECTION 4 (PAGES 3–5) ====================
= 4. Problem-by-Problem Analysis

== 4.1 P1 — Cubic with Real and Complex Roots: $f(x) = x^3 - 5x^2 + 11x - 15$

#figure(
  image("../results/set_C/P1.png", width: 73%),
  caption: text(size: 8.1pt)[Step size $|x_n - x_(n-1)|$ against iteration $n$ for Set C, P1 (logarithmic vertical axis; zero steps omitted).],
)

Factoring $f(x) = (x - 3)(x^2 - 2x + 5)$ reveals one real root $p = 3$ and a complex conjugate pair $1 plus.minus 2i$. All six standard runs converge to the real root $3$, with *Newton and Müller tied for the fewest iterations at 6 updates*.

*Answer to P1 question (both Müller runs).* No—the extra start does *not* reach the same root. From the standard bracketing start $(1.5, 3.25, 5.0)$, Müller stays on the real axis and converges in 6 iterations to $x_6 = 3.0000000000000004$ with residual $|f(x_6)| = 7.11 times 10^(-15)$ (true error $4.44 times 10^(-16)$). From the extra start $(4, 5, 6)$, Müller converges in 10 iterations to the complex root $x_(10) = 1.0000000000000002 + 1.9999999999999998i$ with residual $|f(x_(10))| = 5.33 times 10^(-15)$ (true error $3.14 times 10^(-16)$). Because $(4, 5, 6)$ lies entirely to the right of $x = 3$ where $f$ is positive and strongly convex ($f(4)=13, f(5)=40, f(6)=87$), the interpolating parabola through those points has a negative discriminant ($B^2 - 4 A C < 0$) on the first update, yielding $x_1 = 3.15 + 0.75993i$ inside the complex basin of attraction of $1 + 2i$.

*Fast and slow runs, and accuracy.* Newton (6 iter, $x_6 = 2.999999999999999$, $|f| = 1.07 times 10^(-14)$), Müller (6 iter), and Secant (10 iter, $|f| = 7.11 times 10^(-15)$) all reach machine precision because $p = 3$ is simple ($f'(3) = 8 != 0$). Remarkably, Fixed-Point ($g(x) = x - (f(x))/8$) converges in just *7 iterations* ($|f| = 1.07 times 10^(-14)$) because the divisor $d = 8$ equals $f'(3)$ exactly, giving $g'(3) = 1 - (f'(3))/8 = 0$ and upgrading Fixed-Point to *quadratic* convergence. By contrast, Bisection takes 32 iterations (residual $4.66 times 10^(-9)$, error $5.82 times 10^(-10)$) at its fixed $1/2$ rate, and False Position takes *42 iterations* (residual $9.13 times 10^(-9)$, error $1.14 times 10^(-9)$): since $f''(x) = 6x - 10 > 0$ on $[5/3, 5]$, strict convexity pins the right endpoint $b = 5$ ($f(5) = 40$) across all 42 steps while $a$ creeps up linearly from below (factor $approx 0.60$).

== 4.2 P2 — Exponential Equation: $f(x) = e^(-x) - 3x$

#figure(
  image("../results/set_C/P2.png", width: 73%),
  caption: text(size: 8.1pt)[Step size $|x_n - x_(n-1)|$ against iteration $n$ for Set C, P2 (logarithmic vertical axis).],
)

The unique real root is $p = W(1/3) approx 0.2576276530497367$. All six methods converge smoothly, with *Newton and Müller tied for the fewest iterations at 4 updates*—both achieving exact zero residual (`0.0`) and exact IEEE-754 double precision.

*Answer to P2 question 1 (Newton vs Fixed-Point).* Starting from $x_0 = 0.5$, Newton finishes in *4 iterations* ($x_4 = 0.2576276530497367$, residual $0.0$), whereas Fixed-Point ($g(x) = e^(-x)/3$) requires *16 iterations* ($x_(16) = 0.25762765313259844$, residual $3.13 times 10^(-10)$, error $8.29 times 10^(-11)$). Because $f'(p) = -e^(-p) - 3 approx -3.773 != 0$, Newton converges quadratically with $e_(n+1) / e_n^2 -> (f''(p)) / (2 f'(p)) approx -0.1024$, roughly doubling accurate digits each step ($|e_1| = 5.36 times 10^(-3) -> |e_2| = 2.95 times 10^(-6) -> |e_3| = 8.94 times 10^(-13) -> |e_4| = 0$). Fixed-Point converges linearly with factor $g'(p) = -e^(-p)/3 = -p approx -0.25763$, alternating sides of $p$ and gaining $-log_10(0.2576) approx 0.59$ decimal digits per iteration (the straight line in Figure 2).

*Answer to P2 question 2 (Secant vs False Position).* On iteration $n = 1$, both use $(0, 1)$ and produce the identical first iterate $x_1 = c_1 = 0.2753212575968357$. Because $f(0) = 1 > 0$, $f(1) = e^(-1) - 3 approx -2.6321 < 0$, and $f(x_1) approx -0.06658 < 0$, *iteration $n = 2$ is the first update where they use different points*:
- *False Position* must retain a sign change, so it replaces $b = 1$ with $x_1$ and uses $(0, 0.275321)$, giving $c_2 = 0.258121189834446$.
- *Secant* unconditionally drops the oldest point $x_0 = 0$ and uses $(1, 0.275321)$, obtaining $x_2 = 0.25649853015464424$.

Although $c_2$ is momentarily closer to $p$ than $x_2$, Secant overtakes False Position immediately and finishes in *5 iterations* (residual $1.11 times 10^(-16)$, error $5.55 times 10^(-17)$) vs *7 iterations* (residual $3.20 times 10^(-11)$, error $8.49 times 10^(-12)$): strict convexity ($f''(x) = e^(-x) > 0$) pins $a = 0$ permanently in False Position (linear), whereas Secant moves both points near $p$ (superlinear, order $phi approx 1.618$). Bisection is the slowest run at 30 iterations (residual $3.17 times 10^(-9)$, error $8.40 times 10^(-10)$), matching $ceil(log_2(1 / 10^(-9))) = 30$.

== 4.3 P3 — Repeated (Triple) Root: $f(x) = (x - 3)^3$

#figure(
  image("../results/set_C/P3.png", width: 73%),
  caption: text(size: 8.1pt)[Step size $|x_n - x_(n-1)|$ against iteration $n$ for Set C, P3 (logarithmic vertical axis). Bisection beats all open methods while Fixed-Point blows up and False Position stagnates.],
)

Here $r = 3$ is a root of multiplicity $m = 3$, so $f(3) = f'(3) = f''(3) = 0$. This reverses the usual ranking: *Bisection converges in the fewest iterations (32 updates)*, reaching $x_(32) = 3.000000000349246$ with true error $3.49 times 10^(-10)$ and residual $4.26 times 10^(-29)$. Odd multiplicity preserves the sign change across $x = 3$, and because Bisection ignores derivatives, its $1/2$ rate is untouched.

*Answer to P3 question (triple root effect on Newton; error vs residual).* For $f(x) = (x - 3)^3$, Newton simplifies algebraically to
$ x_(n+1) - 3 = (x_n - 3) - (x_n - 3)^3 / (3 (x_n - 3)^2) = 2 / 3 (x_n - 3). $
The triple root destroys quadratic convergence and degrades Newton to *strictly linear convergence* with exact factor $(m - 1)/m = 2/3 approx 0.666667$ at every step (*51 iterations*). Furthermore, because $|f(x_n)| = |x_n - 3|^3$, the residual severely understates the actual error:
- At $n = 20$: $x_(20) = 3.0004510929897323$, giving actual error $|x_(20) - 3| = 4.5109 times 10^(-4)$, while $|f(x_(20))| = 9.1791 times 10^(-11)$—nearly *seven orders of magnitude smaller*.
- At termination ($n = 51$): $|x_(51) - 3| = 1.5683 times 10^(-9)$ while $|f(x_(51))| = 3.8575 times 10^(-27)$ (*18 orders of magnitude smaller*). Because $|e_(51)| = 2 |x_(51) - x_(50)| > 10^(-9)$, stopping on step size during slow linear convergence ($2/3$) leaves an actual error twice the step tolerance.

*Slow and unsuccessful runs.* Secant (69 iter, error $2.40 times 10^(-9)$) and Müller (64 iter, error $1.94 times 10^(-9)$, picking up a tiny $-1.94 times 10^(-9)i$ imaginary perturbation on the flat cubic) also degrade to linear convergence. Two runs fail to converge:
- *Fixed-Point (`diverged` in 5 iterations):* With $e_n = x_n - 3$, the map is $e_(n+1) = e_n - e_n^3 = e_n (1 - e_n^2)$. Since $g'(3) = 1$, convergence requires $|e_0| < sqrt(2) approx 1.4142$. Starting at $x_0 = 4.5$ ($e_0 = 1.5 > sqrt(2)$) yields $x_1 = 1.125 -> x_2 = 7.717 -> x_3 = -97.22 -> x_5 approx -1.02 times 10^(18)$ (residual $1.06 times 10^(54)$).
- *False Position (`max_iter` at 200 iterations):* After $c_1 = 2.5714$, $b = 4.5$ ($f(b) = 3.375$) remains pinned for all 200 steps while $a$ creeps up where $|f(a)| = O(|e|^3)$ is tiny, stagnating at $x_(200) = 2.9291$ (true error $7.09 times 10^(-2)$, residual $3.56 times 10^(-4)$).

== 4.4 P4 — Arctangent Equation: $f(x) = arctan(x - 3)$

#figure(
  image("../results/set_C/P4.png", width: 73%),
  caption: text(size: 8.1pt)[Step size $|x_n - x_(n-1)|$ against iteration $n$ for Set C, P4 (logarithmic vertical axis). Fixed-Point converges cubically in 5 steps while Newton and Müller diverge.],
)

Here $f(x) = arctan(x - 3)$ has its unique root at the inflection point $s = 3$ and flattens toward $plus.minus pi/2$ as $x -> plus.minus infinity$. *Fixed-Point iteration converges in the fewest iterations (5 updates)*, landing on exact $x_5 = 3.0$ with zero residual (`0.0`).

*Answer to P4 question 1 (Newton's first two updates via tangent slopes).* Starting at $x_0 = 5$ (distance $u_0 = 2$ from $3$), the curve is already flattening toward its horizontal asymptote:
- *Update $n = 1$:* $f(5) = arctan(2) approx 1.107149$, while the tangent slope has flattened to $f'(5) = 1 / (1 + 2^2) = 0.2$. Dividing by this shallow slope produces a step of $-5.5357$, overshooting $3$ to $x_1 = 5 - 1.107149 / 0.2 = -0.535744$ (distance $|u_1| = 3.5357 > 2$).
- *Update $n = 2$:* Deeper in the flat tail, $f(x_1) approx -1.295169$ and the slope collapses to $f'(x_1) = 1 / (1 + 3.5357^2) approx 0.074066$. The step $+17.4867$ overshoots wildly to $x_2 = 16.950959$.

Because $f(x) -> plus.minus pi/2$ while $f'(x) tilde.op 1 / (x - 3)^2$, each step amplifies $|x_n - 3|$ quadratically with alternating sign: $x_3 = -276.34 -> x_4 = 1.22 times 10^5 -> x_5 = -2.34 times 10^(10) -> x_6 = 8.59 times 10^(20)$ (`diverged` at $n = 6$, residual $pi/2 approx 1.57$). Analytically, Newton on $arctan(u)$ converges if and only if $|u_0| < u^* approx 1.391745$ (the unstable 2-cycle root of $2 u = (1 + u^2) arctan(u)$); our start $|x_0 - 3| = 2$ lies strictly outside this basin.

*Answer to P4 question 2 (comparison with Bisection and Fixed-Point; other runs).*
- *Fixed-Point (`converged` in 5 iterations, exact $3.0$, residual $0.0$):* Since $g(x) = x - arctan(x - 3)$ shifts $x$ toward $3$ by strictly less than $|x - 3|$ (and at most $pi/2$), it converges globally from *any* $x_0 in RR$. Moreover, $g'(3) = g''(3) = 0$ and $g'''(3) = 2$, so Taylor expansion gives $e_(n+1) = (1/3) e_n^3 + O(e_n^5)$—*cubic convergence*! Observed ratios $e_(n+1) / e_n^3$ climb $0.112 -> 0.230 -> 0.328 -> 0.33333$, collapsing $e_3 = 1.45 times 10^(-3) -> e_4 = 1.01 times 10^(-9) -> e_5 = 0$.
- *Bisection (`converged` in 34 iterations, $x_(34) = 2.999999999650754$, residual $3.49 times 10^(-10)$):* Unaffected by vanishing slopes on $[-1, 9]$; halving width $10$ below $10^(-9)$ requires $ceil(log_2(10 / 10^(-9))) = 34$ steps.
- *Other runs:* False Position converges rapidly in *6 iterations* (exact $3.0$) because concavity switches sign at the inflection root $x = 3$, preventing endpoint pinning. Secant recovers from initial oscillations to converge in *12 iterations* (exact $3.0$). Müller diverges in *12 iterations* ($x_(12) approx 5.44 times 10^(13)$, residual $1.57$) because parabolic fits across the flat tails likewise shoot far outside the central zone.

#pagebreak()

// ==================== SECTION 5 (EXACTLY TWO PAGES: PAGES 6–7) ====================
= 5. Research Study (Pair T3): Fixed-Point Iteration and Newton–Raphson

== 5.1 Unified Formulation and Geometric Interpretation

Fixed-point iteration and Newton–Raphson are closely linked open methods that generate a sequence from a single starting value $x_0$. *Fixed-point iteration* rewrites $f(x) = 0$ as $x = g(x)$ and applies the recurrence
$ x_(n+1) = g(x_n), quad n = 0, 1, 2, dots $
Geometrically, each update projects $(x_n, x_n)$ vertically onto $y = g(x)$ and horizontally back to $y = x$, tracing a "cobweb" diagram (Figure 5). Convergence occurs when $g$ is flatter than the diagonal near $p$ ($|g'(p)| < 1$); otherwise iterates spiral outward.

*Newton–Raphson* linearises $f$ at $x_n$ via its tangent line $T_n (x) = f(x_n) + f'(x_n)(x - x_n)$ and takes its zero $T_n (x_(n+1)) = 0$:
$ x_(n+1) = x_n - (f(x_n)) / (f'(x_n)) = g_N (x_n), quad f'(x_n) != 0. $
Crucially, Newton's method *is* a fixed-point iteration with $g_N (x) = x - (f(x)) / (f'(x))$ (Burden, Faires & Burden, 2016, pp. 67–71). Differentiating $g_N$ gives
$ g'_N (x) = 1 - ([f'(x)]^2 - f(x) f''(x)) / ([f'(x)]^2) = (f(x) f''(x)) / ([f'(x)]^2). $
At a simple root $p$ ($f(p) = 0, f'(p) != 0$), $g'_N (p) = 0$ automatically—eliminating first-order error without manual tuning of $g$. Figure 6 illustrates Newton's rapid tangent collapse on P1 and its catastrophic flat-tail overshoot on P4.

#figure(
  image("fig_t3_fixed_point.png", width: 93%),
  caption: text(size: 8.0pt)[Fixed-point cobweb geometry from Set C: *(a)* contraction on P2 ($g'(p) approx -0.258$) spirals steadily into $p approx 0.2576$; *(b)* non-hyperbolic map on P3 ($g'(3)=1$) diverges once $x_0 = 4.5$ sits outside $|x-3| < sqrt(2)$.],
)

#figure(
  image("fig_t3_newton.png", width: 93%),
  caption: text(size: 8.0pt)[Newton–Raphson tangent geometry from Set C: *(a)* steep, non-vanishing slope on P1 drives rapid quadratic convergence to $p = 3$; *(b)* flat tails of $arctan(x-3)$ on P4 shoot $x_0 = 5$ outside the local basin $|x-3| < 1.392$ into alternating divergence.],
)

== 5.2 Convergence Theory and Connection to Set C Data

*Theorem 1 (Fixed-Point Convergence — Burden, Faires & Burden, 2016, Theorems 2.3–2.4, pp. 58–62).* Let $g in C[a, b]$ map $[a, b]$ into $[a, b]$, with $|g'(x)| <= k < 1$ on $(a, b)$. Then $g$ has a unique fixed point $p in [a, b]$, $x_n -> p$ for every $x_0 in [a, b]$, $|x_n - p| <= (k^n / (1 - k)) |x_1 - x_0|$, and $lim_(n -> infinity) e_(n+1)/e_n = g'(p)$. If additionally $g'(p) = 0$ and $g in C^2$, Taylor's theorem yields quadratic convergence $e_(n+1) approx (g''(p)) / 2 dot e_n^2$ (and order $q$ when derivatives up to order $q-1$ vanish at $p$).

*Theorem 2 (Newton–Raphson Quadratic Convergence — Burden, Faires & Burden, 2016, Theorem 2.6, pp. 71–73).* Let $f in C^2[a, b]$ have a simple root $p in [a, b]$ ($f(p) = 0, f'(p) != 0$). Then there exists $delta > 0$ such that for any $x_0 in [p - delta, p + delta]$, Newton's iterates converge quadratically:
$ lim_(n -> infinity) e_(n+1) / e_n^2 = (f''(p)) / (2 f'(p)). $
At a root of multiplicity $m > 1$, $g'_N (p) = 1 - 1/m != 0$, degrading Newton to *linear* convergence with factor $(m - 1)/m$ (Burden, Faires & Burden, 2016, Sec. 2.4, pp. 80–84).

*Direct verification on Set C.* Table 4 matches every theoretical regime against our logged Set C iterates (`results/set_C/iterations.csv`): linear contraction on P2 ($g'(p) = -0.25763$); quadratic and cubic fixed-point convergence on P1 and P4 where $g'(3) = 0$; exact quadratic constants $M = (f''(p))/(2 f'(p))$ for Newton on P1 ($0.5000$) and P2 ($-0.10243$); linear multiplicity degradation ($2/3$) on P3; and basin-boundary divergence on P3 Fixed-Point ($e_0 = 1.5 > sqrt(2)$) and P4 Newton ($|u_0| = 2 > 1.3917$).

#figure(
  table(
    columns: (0.40fr, 1.38fr, 1.12fr, 1.38fr, 1.12fr),
    stroke: 0.5pt + borderc,
    fill: (_, y) => if y == 0 { navy } else if calc.odd(y) { white } else { lightbg },
    inset: (x: 4pt, y: 3.5pt),
    align: (center, left, left, left, left),
    table.header(
      ..("Prob.", "Fixed-Point Theory", "Set C Observed", "Newton Theory", "Set C Observed").map(h =>
        text(font: "Liberation Sans", size: 7.5pt, weight: "bold", fill: white)[#h]
      )
    ),
    [*P1*], [$g'(3) = 0, med (g''(3)) / 2 = -0.5$ (quad.)], [$e_(n+1)/e_n^2 -> -0.4998$ (7 it.)], [$M = (f''(3))/(2 f'(3)) = 0.5000$], [$e_(n+1)/e_n^2 -> 0.4999$ (6 it.)],
    [*P2*], [$g'(p) = -0.25763$ (linear)], [$e_(n+1)/e_n -> -0.25763$ (16 it.)], [$M = (f''(p))/(2 f'(p)) = -0.10243$], [$e_(n+1)/e_n^2 -> -0.10243$ (4 it.)],
    [*P3*], [$g'(3) = 1$; basin $|e_0| < sqrt(2)$], [diverged ($e_0 = 1.5$, 5 it.)], [$m=3 => g'_N (3) = 2/3$ (lin.)], [$e_(n+1)/e_n = 0.66667$ (51 it.)],
    [*P4*], [$g'=g''=0, med (g'''(3)) / 6 = 1/3$ (cubic)], [$e_(n+1)/e_n^3 -> 0.33333$ (5 it.)], [local basin $|u_0| < 1.3917$], [diverged ($|u_0| = 2$, 6 it.)],
  ),
  caption: text(size: 8.0pt)[Quantitative match between theoretical convergence constants and empirical Set C iteration trajectories.],
)

== 5.3 Sourced Real-World Applications

*Fixed-Point Iteration — Turbulent Pipe Friction (Colebrook–White Equation).* In hydraulic engineering and municipal water-network solvers, head loss in turbulent pipe flow requires solving the implicit Colebrook–White equation (Colebrook, 1939, pp. 139–141) for the Darcy friction factor $f_D$:
$ y = -2 log_10 ( (epsilon.alt / D) / 3.7 + (2.51 / "Re") y ), quad "where" quad y = 1 / sqrt(f_D), $
with relative roughness $epsilon.alt/D$ and Reynolds number $"Re"$. Because the logarithm compresses changes in $y$, the right-hand side $g(y)$ has derivative $|g'(y)| = (2 / ln(10)) dot (2.51 / "Re") / (epsilon.alt / (3.7 D) + 2.51 y / "Re") << 1$ throughout the turbulent regime ($"Re" > 4000$). By Theorem 1, direct fixed-point iteration $y_(n+1) = g(y_n)$ is a strong global contraction converging to engineering accuracy in 3–5 iterations without differentiation—an approach benchmarked by Clamond (2009, pp. 3665–3671).

*Newton–Raphson — Black–Scholes Implied Volatility.* In quantitative finance, option pricing desks invert the Black–Scholes call formula $C(sigma) - C_"mkt" = 0$ to recover market-implied volatility $sigma$ from an observed price $C_"mkt"$. Because the analytical derivative—option *Vega* $cal(V)(sigma) = (partial C)/(partial sigma) = S sqrt(T) phi(d_1) > 0$—is available in closed form, Newton–Raphson converges quadratically in 3–5 steps. Crucially, just like $arctan(x-3)$ in P4, $C(sigma)$ is S-shaped with near-zero Vega in the tails ($sigma -> 0$ or $infinity$), so naive starts diverge. Manaster and Koehler (1982, pp. 227–230) proved that starting at the inflection point $sigma_0 = sqrt(2 |ln(S e^(r T)/K)| / T)$ (where Vega peaks) guarantees *monotone, global* Newton convergence for every arbitrage-free option price.

== 5.4 Comparative Assessment: Speed, Reliability, and Starting Information

As documented in production libraries such as SciPy's `scipy.optimize.newton` (SciPy Developers, 2026)—which falls back to Secant when `fprime` is omitted and warns that convergence is not guaranteed without bracketing—each method trades off speed, derivative cost, and robustness (Table 5).

#figure(
  table(
    columns: (0.88fr, 1.58fr, 1.58fr),
    stroke: 0.5pt + borderc,
    fill: (_, y) => if y == 0 { navy } else if calc.odd(y) { white } else { lightbg },
    inset: (x: 5pt, y: 3.8pt),
    align: left,
    table.header(
      ..("Criterion", "Fixed-Point Iteration", "Newton–Raphson").map(h =>
        text(font: "Liberation Sans", size: 7.8pt, weight: "bold", fill: white)[#h]
      )
    ),
    [*Speed*],
    [Typically linear (rate $|g'(p)|$); 1 evaluation of $g$ per step. Achieves order $>= 2$ only if $g'(p) = 0$ by construction (Set C P1, P4).],
    [Quadratic at simple roots (doubles digits per step); requires $f$ and $f'$ per step. Drops to linear $(m-1)/m$ at multiplicity $m > 1$ (P3).],
    [*Reliability*],
    [Depends heavily on rearranging $f(x)=0$ into $x=g(x)$. Globally convergent when $|g'| <= k < 1$ everywhere (P4, Colebrook); diverges outside basin (P3).],
    [Highly reliable near simple roots, but fragile globally: flat slopes ($f' approx 0$) or inflection tails trigger explosive overshoots (P4, deep OTM options).],
    [*Starting Info*],
    [One guess $x_0$ plus a *contractive map* $g(x)$ (non-trivial unless physics yields $x = g(x)$ naturally). No derivative required at runtime.],
    [One guess $x_0$ inside local basin plus an *analytical derivative* $f'(x)$ (or autodiff). No algebraic reformulation of $f$ needed.],
  ),
  caption: text(size: 8.0pt)[Head-to-head comparison of Fixed-Point Iteration and Newton–Raphson (Research Pair T3).],
)

*References.*
#set text(size: 8.0pt)
#set par(hanging-indent: 1.1em, leading: 0.42em, spacing: 0.25em)

Burden, R. L., Faires, J. D., & Burden, A. M. (2016). *Numerical Analysis* (10th ed.). Cengage Learning, Sections 2.2–2.4, pp. 56–85.

Clamond, D. (2009). Efficient resolution of the Colebrook equation. *Industrial & Engineering Chemistry Research*, 48(7), 3665–3671.

Colebrook, C. F. (1939). Turbulent flow in pipes, with particular reference to the transition region between the smooth and rough pipe laws. *Journal of the Institution of Civil Engineers*, 11(4), 133–156.

Manaster, S., & Koehler, G. J. (1982). The calculation of implied variances from the Black–Scholes model: A note. *The Journal of Finance*, 37(1), 227–230.

SciPy Developers. (2026). `scipy.optimize.newton` — SciPy Reference Guide. #link("https://docs.scipy.org/doc/scipy/reference/generated/scipy.optimize.newton.html")[`https://docs.scipy.org/doc/scipy/reference/generated/scipy.optimize.newton.html`]

#set text(size: 9.3pt)
#set par(hanging-indent: 0em, leading: 0.52em, spacing: 0.58em)

#pagebreak()

// ==================== SECTION 6 (PAGE 8 — END OF MAIN REPORT) ====================
= 6. Conclusion and Method Selection Guide

Our 25 experiments on Problem Set C demonstrate why practical numerical root finding depends on matching the algorithm to the local and global geometry of $f(x)$ rather than relying on a single solver:

+ *Smooth simple roots favour Newton and Müller:* On P1 and P2, where $f'(p) != 0$ and initial guesses lie inside the attraction basin, Newton and Müller reached machine precision in 4–6 iterations—five to eight times fewer updates than Bisection.
+ *Multiple roots break fast open methods and False Position:* On P3's triple root, Bisection was the fastest converged method (32 updates) because sign changes ignore vanishing derivatives, whereas Newton degraded to linear rate $2/3$ (51 updates), False Position stagnated for 200 iterations, and $O(e^3)$ residuals masked true errors by 18 orders of magnitude.
+ *Flat asymptotes punish derivative-based extrapolation:* On P4, starting outside $|x_0 - 3| < 1.392$ caused both Newton and Müller to diverge explosively, while the contractive map $g(x) = x - arctan(x - 3)$ converged cubically in just 5 steps.
+ *Complex arithmetic unlocks non-real roots:* Müller's quadratic model naturally left the real line from $(4, 5, 6)$ on P1 to recover $1 + 2i$ to 15 digits—unreachable by real bracketing or real-started Newton.

In production software (such as Brent's method or safeguarded Newton), reliability and speed are combined by wrapping a superlinear/quadratic open step inside a bracketing safety net: accept the fast step only when it stays inside the bracket and decreases the residual, otherwise bisect. Table 6 summarises our method selection recommendations.

#figure(
  table(
    columns: (1.75fr, 1.05fr, 2.0fr),
    stroke: 0.5pt + borderc,
    fill: (_, y) => if y == 0 { navy } else if calc.odd(y) { white } else { lightbg },
    inset: (x: 5.5pt, y: 4.8pt),
    align: left,
    table.header(
      ..("Problem Situation", "Recommended Method", "Rationale (Supported by Set C)").map(h =>
        text(font: "Liberation Sans", size: 8.0pt, weight: "bold", fill: white)[#h]
      )
    ),
    [Sign-changing bracket $[a, b]$ is known; reliability is paramount or function is rough / noisy],
    [*Bisection* (or safeguarded hybrid)],
    [Unconditionally guaranteed convergence at rate $1/2$; immune to flat derivatives, inflection points, and odd-multiplicity roots (fastest on P3).],
    [Smooth function, cheap analytical $f'(x)$, simple root, and good initial guess $x_0$],
    [*Newton–Raphson*],
    [Quadratic convergence reaches IEEE-754 precision in 4–6 updates (tied fastest on P1 and P2). Avoid when starting in flat-slope tails (P4).],
    [Smooth function and good starts, but $f'(x)$ is unavailable or expensive to compute],
    [*Secant*],
    [Order $phi approx 1.618$ using only one new $f$ evaluation per step; closely trails Newton on P1 (10 it.) and P2 (5 it.) without needing $f'$.],
    [Complex roots are sought or polynomial roots may be non-real],
    [*Müller's Method*],
    [Order $approx 1.839$ and naturally enters $CC$ from real starting values (recovered $1 + 2i$ on P1 extra start in 10 iterations).],
    [Equation naturally has a contractive form $x = g(x)$ with $|g'| << 1$ (or $g'(p)=0$)],
    [*Fixed-Point Iteration*],
    [Simple, derivative-free, and globally convergent when contractive everywhere; beat every other solver on P4 (5 iterations, cubic) and solves Colebrook–White in 3–5 steps.],
    [Known bracket with mild curvature or an inflection point at the root (no severe convexity)],
    [*False Position* (Illinois / Pegasus variant)],
    [Rapidly shrinks brackets when curvature switches sign (6 iter on P4) or is mild (7 iter on P2); plain version stalls on strongly one-sided convex functions (P1, P3).],
    [Suspected multiple root ($f(p) = f'(p) = 0$)],
    [*Bisection* (odd $m$) or *Modified Newton*],
    [Standard Newton/Secant/Müller degrade to linear convergence and residual stops become misleading (P3); use $x_(n+1) = x_n - m (f(x_n))/(f'(x_n))$ or Newton on $u = f/f'$ to restore quadratic speed.],
  ),
  caption: text(size: 8.2pt)[Decision guide matching practical root-finding scenarios to the most suitable numerical method.],
)

#v(4pt)
#callout("Practical Note on Stopping Criteria", [
  Our P3 experiment highlights an important numerical rule: *never rely on the residual $|f(x_n)|$ alone* to declare convergence, since $|f(x_n)| approx |x_n - p|^m$ vanishes far faster than the true error at multiple roots. Likewise, *step size alone* ($|x_n - x_(n-1)| < epsilon.alt$) underestimates true error by a factor of $k/(1-k)$ during slow linear convergence (giving $2 times$ error on P3 Newton). Production solvers combine bracket width, relative step tolerance, and residual checks.
])

#pagebreak()

// ==================== APPENDIX (PAGES 9–10) ====================
#counter(heading).update(0)
#set heading(numbering: none)

= Appendix A. Verification Against Library Solvers

To verify our from-scratch implementation (`methods.py`), `verify.py` compares all 25 Set C outputs in `results/set_C/results.csv` against `numpy.roots` (P1), `scipy.optimize.brentq(..., xtol=1e-15)` (P2), and the exact analytical roots $r = 3$ (P3) and $s = 3$ (P4). In addition, every hand-differentiated derivative $f'(x)$ agreed with centered finite differences $(f(x+h)-f(x-h))/(2h)$ ($h = 10^(-5)$) at $a$, $x_0$, and $b$ within $10^(-5)$ relative tolerance.

#figure(
  table(
    columns: (0.40fr, 1.35fr, 2.15fr, 0.40fr, 0.76fr, 0.76fr, 0.65fr),
    stroke: 0.45pt + borderc,
    fill: (_, y) => if y == 0 { navy } else if calc.odd(y) { white } else { lightbg },
    inset: (x: 4pt, y: 3.3pt),
    align: (center, left, left, center, right, right, center),
    table.header(
      ..("Prob.", "Method", "Final Approximation", "Iter.", "Residual", "True Error", "Status").map(h =>
        text(font: "Liberation Sans", size: 7.4pt, weight: "bold", fill: white)[#h]
      )
    ),
    ..{
      let rows = (
        ("P1", "Bisection", "2.9999999994179234", "32", "4.66e-09", "5.82e-10", "converged"),
        ("P1", "False position", "2.999999998858398", "42", "9.13e-09", "1.14e-09", "converged"),
        ("P1", "Fixed-point", "2.999999999999999", "7", "1.07e-14", "8.88e-16", "converged"),
        ("P1", "Secant", "3.0000000000000004", "10", "7.11e-15", "4.44e-16", "converged"),
        ("P1", "Newton", "2.999999999999999", "6", "1.07e-14", "8.88e-16", "converged"),
        ("P1", "Müller", "3.0000000000000004", "6", "7.11e-15", "4.44e-16", "converged"),
        ("P1", "Müller (extra)", "1.0000000000000002+1.9999999999999998i", "10", "5.33e-15", "3.14e-16", "converged"),
        ("P2", "Bisection", "0.25762765388935804", "30", "3.17e-09", "8.40e-10", "converged"),
        ("P2", "False position", "0.25762765305823127", "7", "3.20e-11", "8.49e-12", "converged"),
        ("P2", "Fixed-point", "0.25762765313259844", "16", "3.13e-10", "8.29e-11", "converged"),
        ("P2", "Secant", "0.25762765304973667", "5", "1.11e-16", "5.55e-17", "converged"),
        ("P2", "Newton", "0.2576276530497367", "4", "0.00e+00", "0.00e+00", "converged"),
        ("P2", "Müller", "0.2576276530497367", "4", "0.00e+00", "0.00e+00", "converged"),
        ("P3", "Bisection", "3.000000000349246", "32", "4.26e-29", "3.49e-10", "converged"),
        ("P3", "False position", "2.9291077085538824", "200", "3.56e-04", "7.09e-02", "max_iter"),
        ("P3", "Fixed-point", "-1.0199741167698993e+18", "5", "1.06e+54", "1.02e+18", "diverged"),
        ("P3", "Secant", "2.999999997603303", "69", "1.38e-26", "2.40e-09", "converged"),
        ("P3", "Newton", "3.0000000015683286", "51", "3.86e-27", "1.57e-09", "converged"),
        ("P3", "Müller", "3.0000000000352216-1.9432767047911448e-09i", "64", "7.34e-27", "1.94e-09", "converged"),
        ("P4", "Bisection", "2.999999999650754", "34", "3.49e-10", "3.49e-10", "converged"),
        ("P4", "False position", "3.0", "6", "0.00e+00", "0.00e+00", "converged"),
        ("P4", "Fixed-point", "3.0", "5", "0.00e+00", "0.00e+00", "converged"),
        ("P4", "Secant", "3.0", "12", "0.00e+00", "0.00e+00", "converged"),
        ("P4", "Newton", "8.590766671950354e+20", "6", "1.57e+00", "8.59e+20", "diverged"),
        ("P4", "Müller", "54401229884932.44", "12", "1.57e+00", "5.44e+13", "diverged"),
      )
      rows.map(r => (
        text(size: 7.6pt, weight: "bold")[#r.at(0)],
        text(size: 7.6pt)[#r.at(1)],
        text(font: "DejaVu Sans Mono", size: 6.4pt)[#r.at(2)],
        text(size: 7.6pt)[#r.at(3)],
        text(font: "DejaVu Sans Mono", size: 7pt)[#r.at(4)],
        text(font: "DejaVu Sans Mono", size: 7pt)[#r.at(5)],
        status_badge(r.at(6)),
      )).flatten()
    }
  ),
  caption: text(size: 8.2pt)[Complete 25-run verification log for Set C. True error is measured against exact roots $3$, $1+2i$, and $W(1/3)$.],
)

#pagebreak()

= Appendix B. Selected Iteration Traces (Key Questions & Defence Reference)

#grid(
  columns: (1fr, 1fr),
  gutter: 9pt,
  [
    === P1: Müller Extra Start $(4, 5, 6)$ Entering $CC$
    #table(
      columns: (0.25fr, 1.38fr, 0.55fr),
      stroke: 0.45pt + borderc,
      fill: (_, y) => if y == 0 { navy } else if calc.odd(y) { white } else { lightbg },
      inset: (x: 3.5pt, y: 3.2pt),
      align: (center, left, right),
      table.header(
        text(font: "Liberation Sans", size: 7.1pt, weight: "bold", fill: white)[$n$],
        text(font: "Liberation Sans", size: 7.1pt, weight: "bold", fill: white)[$x_n$],
        text(font: "Liberation Sans", size: 7.1pt, weight: "bold", fill: white)[$|f(x_n)|$],
      ),
      [1], [#text(font: "DejaVu Sans Mono", size: 6.8pt)[3.150000 + 0.759934i]], [#text(font: "DejaVu Sans Mono", size: 6.9pt)[6.73e+00]],
      [2], [#text(font: "DejaVu Sans Mono", size: 6.8pt)[2.525922 + 0.812124i]], [#text(font: "DejaVu Sans Mono", size: 6.9pt)[5.82e+00]],
      [3], [#text(font: "DejaVu Sans Mono", size: 6.8pt)[1.621319 + 0.839036i]], [#text(font: "DejaVu Sans Mono", size: 6.9pt)[6.18e+00]],
      [4], [#text(font: "DejaVu Sans Mono", size: 6.8pt)[0.546910 + 1.466309i]], [#text(font: "DejaVu Sans Mono", size: 6.9pt)[6.99e+00]],
      [10], [#text(font: "DejaVu Sans Mono", size: 6.8pt)[1.000000 + 2.000000i]], [#text(font: "DejaVu Sans Mono", size: 6.9pt)[5.33e-15]],
    )
    #v(6pt)
    === P2: False Position vs Secant (First 4 Steps)
    #table(
      columns: (0.25fr, 1.05fr, 1.05fr),
      stroke: 0.45pt + borderc,
      fill: (_, y) => if y == 0 { navy } else if calc.odd(y) { white } else { lightbg },
      inset: (x: 3.5pt, y: 3.2pt),
      align: (center, left, left),
      table.header(
        text(font: "Liberation Sans", size: 7.1pt, weight: "bold", fill: white)[$n$],
        text(font: "Liberation Sans", size: 7.1pt, weight: "bold", fill: white)[False Pos. $(a, b) -> c_n$],
        text(font: "Liberation Sans", size: 7.1pt, weight: "bold", fill: white)[Secant $(x_(n-2), x_(n-1)) -> x_n$],
      ),
      [1], [#text(font: "DejaVu Sans Mono", size: 6.6pt)[(0, 1) → 0.275321]], [#text(font: "DejaVu Sans Mono", size: 6.6pt)[(0, 1) → 0.275321]],
      [*2*], [#text(font: "DejaVu Sans Mono", size: 6.6pt)[(0, 0.2753) → 0.258121]], [#text(font: "DejaVu Sans Mono", size: 6.6pt)[(1, 0.2753) → 0.256499]],
      [3], [#text(font: "DejaVu Sans Mono", size: 6.6pt)[(0, 0.2581) → 0.257641]], [#text(font: "DejaVu Sans Mono", size: 6.6pt)[(0.275, 0.256) → 0.257630]],
      [4], [#text(font: "DejaVu Sans Mono", size: 6.6pt)[(0, 0.2576) → 0.257628]], [#text(font: "DejaVu Sans Mono", size: 6.6pt)[(0.256, 0.258) → 0.257628]],
    )
    #v(6pt)
    === P4: Newton Divergence Steps ($x_0 = 5$)
    #table(
      columns: (0.26fr, 0.88fr, 0.72fr, 0.76fr, 0.90fr),
      stroke: 0.45pt + borderc,
      fill: (_, y) => if y == 0 { navy } else if calc.odd(y) { white } else { lightbg },
      inset: (x: 3pt, y: 3.2pt),
      align: (center, right, right, right, right),
      table.header(
        text(font: "Liberation Sans", size: 7.1pt, weight: "bold", fill: white)[$n$],
        text(font: "Liberation Sans", size: 7.1pt, weight: "bold", fill: white)[$x_(n-1)$],
        text(font: "Liberation Sans", size: 7.1pt, weight: "bold", fill: white)[$f(x)$],
        text(font: "Liberation Sans", size: 7.1pt, weight: "bold", fill: white)[$f'(x)$],
        text(font: "Liberation Sans", size: 7.1pt, weight: "bold", fill: white)[$x_n$],
      ),
      [1], [`5.0`], [`1.10715`], [`0.2000`], [`-0.53574`],
      [2], [`-0.53574`], [`-1.29517`], [`0.07407`], [`16.95096`],
      [3], [`16.95096`], [`1.49924`], [`5.11e-3`], [`-276.344`],
      [4], [`-276.344`], [`-1.56722`], [`1.28e-5`], [`1.22e+05`],
      [5], [`1.22e+05`], [`1.57079`], [`6.72e-11`], [`-2.34e+10`],
      [6], [`-2.34e+10`], [`-1.57080`], [`1.83e-21`], [`8.59e+20`],
    )
  ],
  [
    === P3: Newton Error vs Residual ($r = 3$)
    #table(
      columns: (0.28fr, 1.08fr, 0.82fr, 0.60fr, 0.82fr),
      stroke: 0.45pt + borderc,
      fill: (_, y) => if y == 0 { navy } else if calc.odd(y) { white } else { lightbg },
      inset: (x: 3pt, y: 3.2pt),
      align: (center, right, right, right, right),
      table.header(
        text(font: "Liberation Sans", size: 7.1pt, weight: "bold", fill: white)[$n$],
        text(font: "Liberation Sans", size: 7.1pt, weight: "bold", fill: white)[$x_n$],
        text(font: "Liberation Sans", size: 7.1pt, weight: "bold", fill: white)[$|e_n|$],
        text(font: "Liberation Sans", size: 7.1pt, weight: "bold", fill: white)[$e_n/e_(n-1)$],
        text(font: "Liberation Sans", size: 7.1pt, weight: "bold", fill: white)[$|f(x_n)|$],
      ),
      [1], [`4.000000000`], [`1.00e+00`], [`0.6667`], [`1.00e+00`],
      [2], [`3.666666667`], [`6.67e-01`], [`0.6667`], [`2.96e-01`],
      [3], [`3.444444444`], [`4.44e-01`], [`0.6667`], [`8.78e-02`],
      [4], [`3.296296296`], [`2.96e-01`], [`0.6667`], [`2.60e-02`],
      [10], [`3.026012295`], [`2.60e-02`], [`0.6667`], [`1.76e-05`],
      [20], [`3.000451093`], [`4.51e-04`], [`0.6667`], [`9.18e-11`],
      [30], [`3.000007823`], [`7.82e-06`], [`0.6667`], [`4.79e-16`],
      [40], [`3.000000136`], [`1.36e-07`], [`0.6667`], [`2.50e-21`],
      [50], [`3.000000002`], [`2.35e-09`], [`0.6667`], [`1.30e-26`],
      [51], [`3.000000002`], [`1.57e-09`], [`0.6667`], [`3.86e-27`],
    )
    #v(6pt)
    === P4: Fixed-Point Cubic Convergence ($x_0 = 5$)
    #table(
      columns: (0.28fr, 1.15fr, 0.85fr, 0.72fr),
      stroke: 0.45pt + borderc,
      fill: (_, y) => if y == 0 { navy } else if calc.odd(y) { white } else { lightbg },
      inset: (x: 3pt, y: 3.2pt),
      align: (center, right, right, right),
      table.header(
        text(font: "Liberation Sans", size: 7.1pt, weight: "bold", fill: white)[$n$],
        text(font: "Liberation Sans", size: 7.1pt, weight: "bold", fill: white)[$x_n$],
        text(font: "Liberation Sans", size: 7.1pt, weight: "bold", fill: white)[$|e_n|$],
        text(font: "Liberation Sans", size: 7.1pt, weight: "bold", fill: white)[$e_n / e_(n-1)^3$],
      ),
      [1], [`3.892851282`], [`8.93e-01`], [`0.1116`],
      [2], [`3.163999817`], [`1.64e-01`], [`0.2304`],
      [3], [`3.001447029`], [`1.45e-03`], [`0.3281`],
      [4], [`3.000000001`], [`1.01e-09`], [`0.3333`],
      [5], [`3.000000000`], [`0.00e+00`], [`—`],
    )
  ],
)

#v(8pt)
= Appendix C. AI-Use Statement

#block(
  width: 100%,
  fill: lightbg,
  stroke: (left: 2.5pt + navy, rest: 0.5pt + borderc),
  inset: (x: 10pt, y: 8pt),
  radius: (right: 3pt),
)[
  #set text(size: 8.9pt)
  #set par(leading: 0.52em, spacing: 0.38em)
  *Tool:* Antigravity AI coding assistant (Gemini) was used during report preparation and repository packaging.

  *Purpose:* Assisting with Matplotlib geometric diagrams for Section 5, Typst document typesetting, and checking bibliographic metadata.

  *Changes made:* Every numerical experiment, derivative, CSV log, and verification check was executed locally on Set C; all equations, numbers, citations, and analytical explanations were verified and edited by the team.
]
