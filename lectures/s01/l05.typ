#import "/lib/helpers.typ": *
#import "@preview/cetz-plot:0.1.1": plot

#cite(label("ads-s1-e5"), form: none)

== Naive version

This is the basic technique to search for an element in a sorted array.

=== Common example

We are given a sorted array $a$ and a target $x$.

We need to find some $i$ in the array such that $x = a[i]$.

To achieve that, we are going to use 2 pointers:
- $l =$ beginning at the leftmost index
- $r =$ beginning at the rightmost index

We are ensuring the property: if $x$ occurs in $a$, then $x in a[l..r]$.

#figure(
  caption: [Initial pointer bounds $l$ and $r$ for naive binary search.],
  align(center, diag-array(
    ($2$, $5$, $8$, $dots.c$, $15$, $18$, $21$),
    indices: ($0$, $1$, $2$, $dots.c$, $n - 3$, $n - 2$, $n - 1$),
    label: $a$,
    cell-width: 2.1em,
    cell-height: 1.55em,
    pointers: (
      (index: 0, label: $l$, color: c_blue, side: "top"),
      (index: 6, label: $r$, color: c_red, side: "top"),
    ),
  )),
) <fig-binsearch-naive>

We pick $m$ at the middle of this segment:

$
  m = floor((l + r) / 2)
$

Actually, this technique may lead to an overflow in the computing of $l + r$ depending on our language and used type. A better way to pick $m$ is:

$
  m = l + floor((r - l) / 2)
$


- if $a[m] < x$
  - since the array is sorted, all the elements to the left of $a[m]$ are also less than $x$
  - we want to look at the right of $m$
  - $l = m + 1$

- else if $a[m] > x$
  - then it is the opposite case, all the elements to the right of $a[m]$ are also greater than $x$
  - we want to look at the left of $m$
  - $r = m - 1$

- else $a[m] = x$
  - we return $m$

We have our algorithm.

#pseudocode-alg(title: "Naive Binary Search")[
  + fun bin_search_naive :: a:[int] -> x:int -> int
    + n = $|a|$
    + l = 0, r = n - 1
    + *while* $r - l + 1 gt.eq.slant 1$
      + m = $l + floor((r - l) / 2)$
      + if $a_m == x$
        + return m
      + else if $a_m < x$
        + l = m + 1
      + else
        + r = m - 1
    + return -1
]

If we have a more complex problem, this is not the most suitable version of binary search.

== Lower and upper bound

=== Greater or equal

We are again given a sorted array $a$ and a target $x$.

But this time we need to find $min(i)$ such that $x lt.eq.slant a[i]$.

We are using the same two pointers as before.

But this time, we want to ensure these invariants:
- $a[l] < x$
- $a[r] gt.eq.slant x$

The objective here is to find the leftmost position that the pointer $r$ can reach.

We need to be careful about where we place $l$ and $r$ to satisfy the invariants:
- Indeed, if all the elements are $gt.eq.slant x$, $l$ cannot be placed at index 0.
- The same goes for $r$: if all elements are $< x$, $r$ cannot be placed at index $n - 1$.

To get around this, we "add" $2$ more elements to the array:
- $- infinity$ for the leftmost position and starting point of $l$.
- $+ infinity$ for the rightmost position and starting point of $r$.

#figure(
  caption: [Virtual sentinel bounds $-infinity$ and $+infinity$ aligned against the original array for lower-bound binary search (orange cells satisfy $a[i] gt.eq.slant x$).],
  align(center, diagram(
    mark-scale: 52%,
    spacing: (2.1em, 1.55em),
    node((-1.15, 0), text(size: 8.5pt)[Naive:], stroke: none),
    for (i, val) in ((1, $2$), (2, $5$), (3, $8$), (4, $dots.c$), (5, $15$), (6, $18$), (7, $21$)) {
      let bg = if i >= 5 { diag-fill-orange } else { white }
      node((i, 0), text(size: 8.5pt, val), name: std.label("bn-" + str(i)), shape: shapes.rect, width: 2.0em, height: 1.5em, fill: bg, stroke: 0.75pt + black)
    },
    edge((1, -0.82), <bn-1>, "->", stroke: 0.85pt + c_blue, label: text(size: 8.5pt, fill: c_blue)[$l$], label-side: left),
    edge((7, -0.82), <bn-7>, "->", stroke: 0.85pt + c_red, label: text(size: 8.5pt, fill: c_red)[$r$], label-side: right),
    for (i, idx) in ((0, $-1$), (1, $0$), (2, $1$), (3, $2$), (4, $dots.c$), (5, $n - 3$), (6, $n - 2$), (7, $n - 1$), (8, $n$)) {
      let col = if i == 0 or i == 8 { c_red } else { diag-muted }
      node((i, 0.88), text(size: 7.5pt, fill: col, idx), stroke: none, inset: 0pt)
    },
    node((-1.15, 1.76), text(size: 8.5pt)[Sentinel:], stroke: none),
    for (i, val) in ((0, $-infinity$), (1, $2$), (2, $5$), (3, $8$), (4, $dots.c$), (5, $15$), (6, $18$), (7, $21$), (8, $+infinity$)) {
      let is-s = i == 0 or i == 8
      let bg = if is-s { diag-fill-muted } else if i >= 5 { diag-fill-orange } else { white }
      let brd = if is-s { (paint: c_red, dash: "dashed", thickness: 0.75pt) } else { 0.75pt + black }
      node((i, 1.76), text(size: 8.5pt, val), name: std.label("bs-" + str(i)), shape: shapes.rect, width: 2.0em, height: 1.5em, fill: bg, stroke: brd)
    },
    edge((0, 2.58), <bs-0>, "->", stroke: 0.85pt + c_blue, label: text(size: 8.5pt, fill: c_blue)[$l$], label-side: left),
    edge((8, 2.58), <bs-8>, "->", stroke: 0.85pt + c_red, label: text(size: 8.5pt, fill: c_red)[$r$], label-side: right),
  )),
) <fig-binsearch-sentinels>

This is a common workaround when we try to find elements with such properties.

Note that we do not actually put the elements in the array, but imagine $l$ and $r$ to have these values. (In some cases we can put the elements in, though not here.) It does not matter since we will never access these values.

#pseudocode-alg(title: "Lower Bound Binary Search")[
  + fun lower_bound :: a:[int] -> x:int -> int
    + n = $|a|$
    + l = -1, r = n
    + *while* $r > l + 1$
      + m = $l + floor((r - l) / 2)$
      + if $a_m gt.eq.slant x$
        + r = m
      + else
        + l = m
    + return r #alg-comment[if r = n, all elements are < x]
]

=== Less or equal

With the same idea, we can find $max(i)$ such that $a[i] lt.eq.slant x$.

This time the properties we need to satisfy are:
- $a[l] lt.eq.slant x$
- $a[r] > x$

#pseudocode-alg(title: "Upper Bound Binary Search")[
  + fun upper_bound :: a:[int] -> x:int -> int
    + n = $|a|$
    + l = -1, r = n
    + *while* $r > l + 1$
      + m = $l + floor((r - l) / 2)$
      + if $a_m > x$
        + r = m
      + else
        + l = m
    + return l #alg-comment[if l = -1, all elements are > x]
]

_Note: here we return the *inclusive* upper bound $l$ (the last index with $a[l] lt.eq.slant x$), whereas C++ `std::upper_bound` and Python `bisect_right` return $r$ (the first index with $a[r] > x$, forming the half-open range `[lower_bound, upper_bound)`)._

== Integer problem <good>

Common problems for binary search are:
- you take $NN$ (non-negative integers $ZZ_(gt.eq.slant 0)$)
- In this set, some numbers are good, and the others are not

If $x$ is good, $forall y in NN, y > x => y$ is good. Find the minimum of the set of good numbers.

These problems can be tricky.

=== Example

We have $n$ rectangles of size $h times w$.

$x in NN$ is a good number if we can put all the rectangles in a square of size $x times x$.
We want to find $min(x)$.

Let's define a function $"good"$ such that the function tells us if a number is good or not.

#pseudocode-alg(title: "Good Predicate")[
  + fun good_rect :: x:int -> n:int -> w:int -> h:int -> bool #alg-comment[x >= 0]
    + return $floor(x / w) dot floor(x / h) gt.eq.slant n$
]

This function is the trickiest part of those problems.

How can we use binary search here?
- $l$ will be the pointer on a bad number.
- $r$ will be the pointer on a good number.

We know then that our properties to satisfy for $l$ and $r$ are:
- $"good"(l) = "false"$
- $"good"(r) = "true"$

We now need to find what values to initialise our two pointers to.

Here we can choose $l = 0$ and $r = max(h, w) dot n$.

But if $h$ and $w$ are big, we may face integer overflow. There is no short answer to solve this problem.
- the most common workaround is to check what the biggest possible value for $r$ could be.
- another one could be to use floating-point numbers instead of integers to avoid overflow, though other problems would arise, such as the accuracy of such numbers.
- The best idea is generally to find a good number small enough. To achieve that we can use another function.

In our case:

#pseudocode-alg(title: "Find Small Good")[
  + fun find_small_good :: good:(int -> bool) -> int
    + r = 1
    + *while* !good r
      + r = $r dot 2$
    + return r
]

This is the safer way.

Now we can write our binary search algorithm.

#pseudocode-alg(title: "Binary Search on Answer")[
  + fun bin_search_answer :: good:(int -> bool) -> int
    + if good 0
      + return 0 #alg-comment[handles the case find_small_good returns r = 1]
    + r = find_small_good good
    + l = $floor(r / 2)$ #alg-comment[bad: checked by find_small_good, or l = 0 with good(0) = false proven above]
    + *while* $r > l + 1$
      + m = $l + floor((r - l) / 2)$
      + if good m
        + r = m
      + else
        + l = m
    + return r
]

_Note: the initial `if good 0` is required for correctness --- without it, when `find_small_good` returns $r = 1$ we would set $l = 0$ with no guarantee that $"good"(0) = "false"$, and the algorithm could return $1$ instead of $0$ (e.g. for the predicate $"good"(x) = (x gt.eq.slant 0)$)._

== Double problem

Let's consider the following problem: we have a line and $n$ people are living on this line at positions $x_i$.

For each person we know:
- his coordinate $x_i$
- his maximum moving speed $v_i$ on the line

Each person can move left or right. Our task is to find the minimum time $(t)$ we need to gather them at 1 point.

The number $t$ is considered good when all the people can gather in $t$ seconds.

It is our good property as in @good. We now need to define our $"good"$ function.

How do we check if we can get to the same point in $t$ seconds?

Within $t$ seconds we need to check the interval where a person can be. This interval is:

$
  [l_i, r_i] = [ x_i - t dot v_i, x_i + t dot v_i]
$

Our goal is to find a point which is in the interval for every person:

$
  exists x, forall i, quad cases(
    x gt.eq.slant l_i,
    x lt.eq.slant r_i
  ) quad <==> quad max_i l_i lt.eq.slant min_i r_i
$

#pseudocode-alg(title: "Good Time Predicate")[
  + fun good_time :: t:float -> x:[float] -> v:[float] -> bool
    + return $max_i (x_i - t dot v_i) lt.eq.slant min_i (x_i + t dot v_i)$
]

The next thing we need to consider is that in this example, $t$ is not necessarily an integer.

The basic idea stays the same:
- 1 pointer for the good values
- 1 pointer for the bad values

The first way to implement our binary search considering that our target is not an integer is to do the same as before, but our loop will be:

#align(center)[`while` $r - l > epsilon$, with $epsilon$ a small value.]

#pseudocode-alg(title: [Binary Search ($epsilon$)])[
  + fun bin_search_eps :: good:(float -> bool) -> float
    + $epsilon$ = $10^(-9)$
    + l = 0, r = $10^10$
    + *while* $r - l > epsilon$
      + m = $l + (r - l) / 2$
      + if good m
        + r = m
      + else
        + l = m
    + return r
]

_(Note: initialising $l = 0$ assumes the optimal answer satisfies $t > 0$ so that $"good"(0) = "false"$; if $t = 0$ is possible, e.g. when all $x_i$ are equal, check $"good"(0)$ first or start with negative $l$.)_

This way is not a good idea. Let's say that our answer is $t tilde.eq 3.14 dot 10^8$; we then have in our loop:

$
  l &= 314159265.3589793 \
  r &= 314159265.3589794
$

With approximately 16 digits for a double, in this case $r - l tilde.eq 10^(-7)$.

We will never be able to reach our $epsilon$ with double numbers, because in this example $l$ and $r$ are the closest they can be.

_It is the same as having two consecutive integers, except here we have two consecutive doubles._

How to fix this?
- first option: check if $m = l "or" r$
  - if it is the case then we are in the previous situation so we can break
- second option: The safest way
  - instead of a while-loop we can use a for-loop and do a given amount of iterations.
  - e.g. `for i = 0..99` instead of `while` $r - l > epsilon$
  since each time the difference between $l$ and $r$ is divided by 2, with this for-loop the distance will be divided by $2^100 tilde.eq 10^30$. This is more than enough; 100 may even be more iterations than needed when evaluating `good` is expensive.

#pseudocode-alg(title: "Binary Search (Fixed Iterations)")[
  + fun bin_search_iters :: good:(float -> bool) -> float
    + l = 0, r = $10^10$
    + *for* i = 0..99
      + m = $l + (r - l) / 2$
      + if good m
        + r = m
      + else
        + l = m
    + return r
]

== Ternary search

=== Example

Imagine you are given a function that you want to maximise. This is a function of $x$.

#figure(
  caption: [Unimodal objective function suitable for ternary search ($f(m_1) < f(m_2) arrow.r l := m_1$).],
  align(center, cetz.canvas({
    import cetz.draw: *
    plot.plot(
      size: (8.8, 3.6),
      x-min: -1,
      x-max: 1,
      y-min: -0.05,
      y-max: 0.80,
      x-label: $x$,
      y-label: $f(x)$,
      x-ticks: ((-0.8, $l$), (-0.27, $m_1$), (0.27, $m_2$), (0.8, $r$)),
      x-tick-step: none,
      y-tick-step: none,
      axis-style: "school-book",
      {
        let f(x) = -0.55 * calc.pow(x - 0.22, 2) + 0.70
        plot.add(domain: (-0.8, -0.27), samples: 25, style: (stroke: none, fill: diag-fill-red), fill: true, x => f(x))
        plot.add(domain: (-0.90, 0.95), samples: 80, style: (stroke: 1.4pt + c_blue), x => f(x))
        for (xv, col) in ((-0.8, diag-muted), (-0.27, c_red), (0.27, c_orange.darken(30%)), (0.8, diag-muted)) {
          plot.add(((xv, 0), (xv, f(xv))), style: (stroke: (paint: col, dash: "dashed", thickness: 0.8pt)))
          plot.add(((xv, f(xv)),), mark: "o", mark-style: (fill: col, stroke: col), style: (stroke: none))
        }
      },
    )
  })),
) <fig-ternary-curve>

On the interval where we want to maximise $f$, the function can be separated into 2 intervals: 1 where the function increases, and the other where the function decreases.

If at each point we can check if the function is increasing or not, then this check becomes our good function and we use the previous binary search example.

But if we can only compute the value of the given point:
- we set two pointers $l$ and $r$
- we maintain following properties,
  - in $l$ the function is increasing
  - in $r$ the function is decreasing
- we pick 2 middle points $m_1$ and $m_2$
  - $m_1 = l + (r - l) / 3$
  - $m_2 = l + (2(r - l)) / 3$
- now we compute $f(m_1)$ and $f(m_2)$
  - if $f(m_1) gt.eq.slant f(m_2)$
    - the maximum lies at or before $m_2$ (both points cannot be on the increasing side)
    - $r = m_2$
  - else
    - the maximum lies at or after $m_1$
    - $l = m_1$

At each step, we decrease the length of the segment by $1/3$ (to $2/3$ of its previous length).

The tricky part here is to choose $m_1$ and $m_2$, because in a case where the difference between $m_1$ and $m_2$ is small, we can face accuracy problems.

=== Make the algorithm faster

Most of the computation time here is spent evaluating $f$ at $m_1$ and $m_2$.

To save time, the idea is to choose our $m$ carefully so that only 1 of them changes at each iteration, i.e.:
- if $r = m_2$, the old $m_1$ becomes the new $m_2$ in the next iteration. Therefore the value of $f(m_1)$ is already known from the previous iteration and does not need to be recomputed, so we can save lots of time.
- if $l = m_1$, the old $m_2$ becomes the new $m_1$ in the next iteration. In this case we already know the value of $f(m_2)$.

In order to do that, we want to find $alpha$ such that:

$
  d_(l, m_1) &= d_(m_2, r) = alpha dot (r - l) \
  d_(m_1, m_2) &= alpha dot (r - m_1)
$

Let's find $alpha$:

$
  d_(m_1, r) & = (1 - alpha) dot (r - l) \
  d_(m_2, r) & = (1 - alpha) dot (r - m_1) \
             & = (1 - alpha) dot d_(m_1, r) \
             & = (1 - alpha)^2 dot (r - l)
$

$
       & alpha dot (r - l) && = (1 - alpha)^2 dot (r - l) \
  <==> & alpha             && = 1 - 2 alpha + alpha^2 \
  <==> & alpha^2 - 3 alpha + 1 && = 0
$

Since $alpha in (0, 1)$, we obtain $alpha = (3 - sqrt(5)) / 2 tilde.eq 0.382$.

This way of choosing $alpha$ will reduce the number of function evaluations by roughly a factor of $2.4$ because we only have to compute one $f(m_i)$ per iteration (and shrink by $1 - alpha tilde.eq 0.618$ instead of $2 / 3$ per two evaluations), and the computations of $f$ cost way more than the other operations.
