#import "/lib/helpers.typ": *

#cite(label("ads-s1-e3"), form: none)

== Randomised algorithms

#figure(
  caption: [High-level model of a randomised algorithm.],
  align(center, diagram(
    mark-scale: 52%,
    spacing: (2.2em, 1.4em),
    node((0, 0), [Input $a$], name: <in>, stroke: none),
    node(
      (1.2, 0),
      [Randomised\ Algorithm],
      name: <alg>,
      shape: shapes.rect,
      corner-radius: 3pt,
      inset: 7pt,
      stroke: 0.85pt + c_blue,
      fill: diag-fill-blue,
    ),
    node(
      (1.2, -1.1),
      [Random bits],
      name: <rng>,
      shape: shapes.rect,
      corner-radius: 3pt,
      inset: 5pt,
      stroke: 0.8pt + c_orange.darken(25%),
      fill: diag-fill-orange,
    ),
    node((2.5, 0), [Output], name: <out>, stroke: none),
    edge(<in>, <alg>, "->", stroke: 0.85pt + black),
    edge(<rng>, <alg>, "->", stroke: 0.8pt + c_orange.darken(25%)),
    edge(<alg>, <out>, "->", stroke: 0.85pt + black),
  )),
) <fig-rand-alg>

We add a bit of random data to our input. And that random data can help us to solve the problem more efficiently.

== Quick-sort <quick-sort>

=== Algorithm

We have an array $a$ that we want to sort:

#figure(
  caption: [Subarray $a[l..r-1]$ before partitioning ($r$ exclusive).],
  align(center, cetz.canvas({
    import cetz.draw: *
    content((-0.45, 0.36), [$a:$])
    rect((0, 0), (5.2, 0.72), fill: diag-fill-muted, stroke: 0.75pt + black)
    content((2.6, 0.36), [$a[l..r-1]$])
    for (xv, lbl, col) in ((0.0, $l$, c_blue), (5.2, $r$, c_red)) {
      line((xv, -0.58), (xv, -0.05), mark: (end: "stealth", fill: col, size: 0.13), stroke: 0.85pt + col)
      content((xv, -0.80), text(size: 8.5pt, fill: col)[#lbl])
    }
  })),
) <fig-qsort-array>

We choose $x$ as:

$
  x = a["random"(l, r - 1)]
$

Then we partition the array around $x$, placing all numbers $< x$ before all numbers $gt.eq.slant x$.

#figure(
  caption: [Two-way Quick-sort partition around pivot $x$.],
  align(center, cetz.canvas({
    import cetz.draw: *
    content((-0.45, 0.36), [$a:$])
    rect((0, 0), (2.4, 0.72), fill: diag-fill-blue, stroke: 0.75pt + c_blue)
    content((1.2, 0.36), [$< x$])
    rect((2.8, 0), (5.2, 0.72), fill: diag-fill-red, stroke: 0.75pt + c_red)
    content((4.0, 0.36), [$gt.eq.slant x$])
    for (xv, lbl, col) in ((0.0, $l$, c_blue), (2.6, $m$, c_orange.darken(30%)), (5.2, $r$, c_red)) {
      line((xv, -0.58), (xv, -0.05), mark: (end: "stealth", fill: col, size: 0.13), stroke: 0.85pt + col)
      content((xv, -0.80), text(size: 8.5pt, fill: col)[#lbl])
    }
  })),
) <fig-qsort-2way>

Then we recurse on each part until our array is completely sorted.

We do not need to make a new array at each recursion; everything can be done in the array $a$.

Let's write the algorithm for this sort:

#pseudocode-alg(title: "Quick-sort (Two-Way, Flawed)")[
  + fun quick_sort_2way :: a:[int] -> l:int -> r:int -> void
    + if $r - l lt.eq.slant 1$
      + return
    + p = random l (r - 1)
    + x = $a_p$
    + m = l
    + *for* i = l..r - 1
      + if $a_i < x$
        + swap $a_i$ $a_m$
        + m += 1
    + quick_sort_2way a l m
    + quick_sort_2way a m r
]

This algorithm actually has a flaw: if pivot $x$ equals the minimum element of $a[l..r-1]$ (including when multiple elements equal $x$), $m$ stays equal to $l$ and `quick_sort_2way a m r` repeats the exact same call `quick_sort_2way a l r` --- guaranteeing infinite recursion when all elements in $a[l..r-1]$ are equal. More generally, whenever the randomly chosen pivot is the minimum of the current subarray the algorithm does not terminate at all (non-termination, not a mere $Omicron(n^2)$ slowdown); with many duplicate minimums the probability of picking such a pivot --- and thus of looping forever --- grows accordingly.

One of the simplest ways to solve this problem is to split the array in three instead of two: one part for the numbers $< x$, one part for the numbers $= x$, and one part for the numbers $> x$.

#figure(
  caption: [Three-way Quick-sort partition handling duplicate pivots.],
  align(center, cetz.canvas({
    import cetz.draw: *
    content((-0.45, 0.36), [$a:$])
    rect((0, 0), (1.8, 0.72), fill: diag-fill-blue, stroke: 0.75pt + c_blue)
    content((0.9, 0.36), [$< x$])
    circle((0.9, 1.05), radius: 0.22, fill: diag-fill-blue, stroke: 0.75pt + c_blue)
    content((0.9, 1.05), text(size: 8pt, weight: "bold", fill: c_blue)[1])
    rect((2.1, 0), (3.5, 0.72), fill: diag-fill-orange, stroke: 0.75pt + c_orange.darken(25%))
    content((2.8, 0.36), [$= x$])
    rect((3.8, 0), (5.6, 0.72), fill: diag-fill-red, stroke: 0.75pt + c_red)
    content((4.7, 0.36), [$> x$])
    circle((4.7, 1.05), radius: 0.22, fill: diag-fill-red, stroke: 0.75pt + c_red)
    content((4.7, 1.05), text(size: 8pt, weight: "bold", fill: c_red)[2])
    for (xv, lbl, col) in (
      (0.0, $l$, c_blue),
      (1.95, $m_1$, c_orange.darken(30%)),
      (3.65, $m_2$, c_orange.darken(30%)),
      (5.6, $r$, c_red),
    ) {
      line((xv, -0.58), (xv, -0.05), mark: (end: "stealth", fill: col, size: 0.13), stroke: 0.85pt + col)
      content((xv, -0.80), text(size: 8.5pt, fill: col)[#lbl])
    }
  })),
) <fig-qsort-3way>

We then recurse on parts 1 and 2.

#pseudocode-alg(title: "Quick-sort (Three-Way Partition)")[
  + fun quick_sort :: a:[int] -> l:int -> r:int -> void
    + if $r - l lt.eq.slant 1$
      + return
    + p = random l (r - 1)
    + x = $a_p$
    + $m_1 = l, m_2 = r, i = l$
    + *while* $i < m_2$
      + if $a_i < x$
        + swap $a_i$ $a_(m_1)$
        + $m_1$ += 1
        + i += 1
      + else if $a_i > x$
        + $m_2$ -= 1
        + swap $a_i$ $a_(m_2)$
      + else
        + i += 1
    + quick_sort a l $m_1$
    + quick_sort a $m_2$ r
]

=== Time complexity

Since our algorithm is randomised, we will compute our complexity differently. We take the expected value of our time complexity.

$
  EE[T(n)] = sum_X X dot PP(T(n) = X)
$

Why is it important?

Because if we do not do that, for example, in the worst case (when each time the random $x$ that we choose is the current minimum) in our quick-sort, the complexity is $Omicron(n^2)$, and we are going to prove that our expected value is $Omicron(n log n)$.

$
  EE[T(n)] & = 1/n sum_(k=0)^(n-1) (n + EE[T(k)] + EE[T(n - 1 - k)]) \
  & lt.eq.slant underbrace(1/3 (EE[T(n/3)] + EE[T((2n)/3)]), #text($"good split" \ x tilde.eq "middle"$)) + underbrace(2/3 EE[T(n)], "bad split") + n \
  1/3 EE[T(n)] & lt.eq.slant 1/3 (EE[T(n/3)] + EE[T((2n)/3)]) + n \
  EE[T(n)] & lt.eq.slant 3n + EE[T(n/3)] + EE[T((2n)/3)]
$

_Note: the good/bad-split step above is an intuition pump, not a rigorous bound --- for a pivot in the middle third, monotonicity of $EE[T]$ alone only gives $2 EE[T((2n)/3)]$; the tighter form used here additionally relies on the convexity of $EE[T]$. The substitution proof below is rigorous._

Now let's prove that $EE[T(n)] lt.eq.slant c dot n log n$:

$
  EE[T(n)] & lt.eq.slant 3n + c dot n/3 log(n/3) + c dot (2n)/3 log((2n)/3) \
           & = 3n + c dot n/3 (log n - log 3) + c dot (2n)/3 (log n - log(3/2)) \
           & = c dot n log n + n underbrace((3 - 1/3 c dot log 3 - 2/3 c dot log(3/2)), lt.eq.slant 0 "for" c "large enough") \
           & lt.eq.slant c dot n log n
$

=== Improvement?

We cannot improve asymptotically our algorithm, but we can improve it by making our constant factor decrease. #strong()[Because the constant factor is also important if you seek real-world performance.]

To make it decrease, we need to raise the probability of choosing an $x$ that is good.

One idea is, instead of picking 1 random element, we pick 3 (or 5...) random elements and choose the middle one for $x$.

_We can understand, as said at the beginning of the time complexity part, that in the case of a randomised algorithm, our worst case comes from the random data that we inject and not from our input._

== Order statistics

Objective: find the $k^"th"$ smallest element of an array (using 0-based indexing, $0 lt.eq.slant k < n$).

=== Naive option

We can sort the array and pick the element at index $k$ ($Omicron(n log n)$).

This can also be done with a heap ($Omicron(n log k)$).

=== Linear solution

Sometimes randomised algorithms are faster than non-randomised ones, but sometimes they are not.

Here we are going to present two techniques that work in linear time for this problem. The objective here is not to compare the asymptotic difference, but the difference in the implementation complexity of the algorithm.

Because this is another reason to choose randomised algorithms: they can be as fast as the other ones, yet simpler.

==== Randomised: using quick-sort

Basically, the idea is to do a quick-sort, but instead of recursing on all sub-parts of the array, we do it only on the part that contains $k$ until we find it.

#pseudocode-alg(title: "Quick-select")[
  + fun quick_select :: a:[int] -> l:int -> r:int -> k:int -> int
    + if $r - l == 1$
      + return $a_k$
    + p = random l (r - 1)
    + x = $a_p$
    + $m_1 = l, m_2 = r, i = l$
    + *while* $i < m_2$
      + if $a_i < x$
        + swap $a_i$ $a_(m_1)$
        + $m_1$ += 1
        + i += 1
      + else if $a_i > x$
        + $m_2$ -= 1
        + swap $a_i$ $a_(m_2)$
      + else
        + i += 1
    + if $k < m_1$
      + return quick_select a l $m_1$ k
    + else if $k < m_2$
      + return x
    + else
      + return quick_select a $m_2$ r k
]

Here we are able to achieve a better complexity than $Omicron(n log n)$ because we make at most one recursive call instead of two like in the quick-sort algorithm (and the three-way partition avoids infinite recursion when all elements equal $x$, returning $x$ immediately if $k$ falls in the $= x$ range).

For a good split (probability $gt.eq.slant 1/3$), at least $n / 3$ elements are discarded; for a bad split (probability $lt.eq.slant 2/3$), at most $n - 1$ elements remain (the pivot itself is removed):

$
      EE[T(n)] & lt.eq.slant n + 1/3 EE[T((2n)/3)] + 2/3 EE[T(n)] \
  1/3 EE[T(n)] & lt.eq.slant n + 1/3 EE[T((2n)/3)] \
      EE[T(n)] & lt.eq.slant 3n + EE[T((2n)/3)] \
               & lt.eq.slant 3n (1 + 2/3 + 4/9 + dots.h.c) = 9n = Omicron(n)
$

==== Deterministic: Blum-Floyd-Pratt-Rivest-Tarjan

Here we are going to do the same algorithm as previously with the modified quick-sort, but instead of finding $x$ randomly, we are going to find it deterministically.

We separate our array $a$ into blocks of five elements.

#figure(
  caption: [Partitioning $a[l..r-1]$ ($r$ exclusive) into $n/5$ blocks of 5 elements.],
  align(center, cetz.canvas({
    import cetz.draw: *
    let bw = 0.82
    let n-blk = 7
    content((-0.45, 0.36), [$a:$])
    for i in range(n-blk) {
      let x0 = i * bw
      rect((x0, 0), (x0 + bw, 0.72), fill: diag-fill-blue, stroke: 0.75pt + c_blue)
      content((x0 + bw / 2, 0.36), text(size: 8.5pt)[$5$])
    }
    let x-end = n-blk * bw
    for (xv, lbl, col) in ((0.0, $l$, c_blue), (x-end, $r$, c_red)) {
      line((xv, -0.58), (xv, -0.05), mark: (end: "stealth", fill: col, size: 0.13), stroke: 0.85pt + col)
      content((xv, -0.80), text(size: 8.5pt, fill: col)[#lbl])
    }
    content((x-end / 2, -0.45), text(size: 8.5pt, fill: luma(60))[$n / 5$ blocks])
  })),
) <fig-bfprt-blocks>

We take the median of each block. After that, we take the median of those medians. This is our $x$.

#figure(
  caption: [BFPRT median-of-medians partition guarantee.],
  stack(
    dir: ttb,
    spacing: 0.65em,
    align(center, diagram(
      mark-scale: 52%,
      spacing: (2.2em, 1.45em),
      for c in range(5) {
        for r in range(5) {
          let bg = if c == 2 and r == 2 {
            diag-fill-orange
          } else if c <= 2 and r <= 2 {
            diag-fill-blue
          } else if c >= 2 and r >= 2 {
            diag-fill-red
          } else {
            white
          }
          let brd = if c == 2 and r == 2 {
            1.1pt + c_orange.darken(30%)
          } else if r == 2 {
            0.9pt + c_blue
          } else {
            0.7pt + luma(120)
          }
          let lbl = if c == 2 and r == 2 {
            text(weight: "bold", fill: c_orange.darken(45%))[$x$]
          } else if r == 2 {
            $m_#c$
          } else {
            $circle.small$
          }
          node((c, r * 0.72), lbl, shape: shapes.rect, width: 2.0em, height: 1.55em, fill: bg, stroke: brd)
        }
      },
      edge(
        (-1.28, 0),
        (-1.28, 2.88),
        "->",
        stroke: 0.75pt + diag-muted,
        label: rotate(90deg, reflow: true, text(size: 7.5pt, fill: diag-muted)[sorted]),
        label-side: left,
        label-sep: 2.5pt,
      ),
      node((-2.15, 1.44), text(size: 8pt, weight: "bold", fill: c_blue)[Medians:], stroke: none),
      node((5.3, 0.7), text(size: 8pt, fill: c_blue)[$gt.eq.slant (3n)/10 \ lt.eq.slant x$], stroke: none),
      node((5.3, 2.25), text(size: 8pt, fill: c_red)[$gt.eq.slant (3n)/10 \ gt.eq.slant x$], stroke: none),
      edge(
        (-0.4, 3.55),
        (4.4, 3.55),
        "->",
        stroke: 0.75pt + diag-muted,
        label: text(size: 8pt)[Groups sorted by median],
        label-side: right,
      ),
    )),
    diag-legend((
      (kind: "fill", color: diag-fill-blue, label: [Guaranteed $lt.eq.slant x$ ($gt.eq.slant (3n)/10$)]),
      (kind: "fill", color: diag-fill-orange, label: [Pivot $x$ (median of medians)]),
      (kind: "fill", color: diag-fill-red, label: [Guaranteed $gt.eq.slant x$ ($gt.eq.slant (3n)/10$)]),
    )),
  ),
) <fig-bfprt-grid>

To find the median of all the medians, we recursively call the algorithm that makes the blocks in the array and takes their median.

$
  T(n) = underbrace(n, #text([Make \ groups])) + underbrace(T(n/5), #text(fill: c_orange.darken(30%))[Find \ median]) + underbrace(T((7n)/10), #text([Recursion \ calls]))^(#text(fill: c_blue)[$*$]#text(fill: c_red)[$*$])
$

The blue and red stars ($#text(fill: c_blue)[$*$]#text(fill: c_red)[$*$]$) indicate why the recursive call has size at most $(7n)/10$: at least $3n/10$ elements are guaranteed to be $lt.eq.slant x$ and at least $3n/10$ are guaranteed to be $gt.eq.slant x$, so at most $n - 3n/10 = 7n/10$ elements remain.

Let's show that $T(n) lt.eq.slant c dot n$:

$
  T(n) & lt.eq.slant n + c dot n/5 + c dot (7n)/10 \
       & = n (1 + 9/10 c) \
       & lt.eq.slant c dot n quad "(for" c gt.eq.slant 10")"
$

The algorithm is indeed working as fast as the randomised one, but is far more complex to implement.
