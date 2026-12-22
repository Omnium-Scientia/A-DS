#import "/lib/helpers.typ": *

#cite(label("ads-s1-e4"), form: none)

#set math.cases(reverse: true)
$
  cases(
    "Merge sort",
    "Heap sort",
    "Quick sort (expected; worst case" Omicron(n^2)")"
  ) -> Omicron(n log n)
$

== Can we go faster than $Omicron(n log n)$?

The only operations needed in these sorts are the comparisons between two elements.

Let's prove that if we only have the comparison operations, the lower bound for sorting is $Omega(n log n)$.

Let's say we have an array of three elements $[x;y;z]$. Let's compute all the different outputs that the sort function can give for this array.

#figure(
  caption: [Comparison decision tree for three elements $[x; y; z]$.],
  align(center, diagram(
    mark-scale: 52%,
    spacing: (1.7em, 1.9em),
    node(
      (0, 0),
      [$x < y$],
      name: <dt0>,
      shape: shapes.rect,
      corner-radius: 3pt,
      inset: 4.5pt,
      fill: diag-fill-blue,
      stroke: 0.8pt + c_blue,
    ),
    node(
      (-1.5, 1),
      [$x < z$],
      name: <dt1>,
      shape: shapes.rect,
      corner-radius: 3pt,
      inset: 4.5pt,
      fill: diag-fill-blue,
      stroke: 0.8pt + c_blue,
    ),
    node(
      (1.5, 1),
      [$y < z$],
      name: <dt2>,
      shape: shapes.rect,
      corner-radius: 3pt,
      inset: 4.5pt,
      fill: diag-fill-blue,
      stroke: 0.8pt + c_blue,
    ),
    node(
      (-2.25, 2.1),
      [$y < z$],
      name: <dt3>,
      shape: shapes.rect,
      corner-radius: 3pt,
      inset: 4.5pt,
      fill: diag-fill-blue,
      stroke: 0.8pt + c_blue,
    ),
    node(
      (-0.75, 2.1),
      [$[z;x;y]$],
      name: <l1>,
      shape: shapes.pill,
      inset: 4.5pt,
      fill: diag-fill-orange,
      stroke: 0.75pt + c_orange.darken(25%),
    ),
    node(
      (0.75, 2.1),
      [$x < z$],
      name: <dt4>,
      shape: shapes.rect,
      corner-radius: 3pt,
      inset: 4.5pt,
      fill: diag-fill-blue,
      stroke: 0.8pt + c_blue,
    ),
    node(
      (2.25, 2.1),
      [$[z;y;x]$],
      name: <l2>,
      shape: shapes.pill,
      inset: 4.5pt,
      fill: diag-fill-orange,
      stroke: 0.75pt + c_orange.darken(25%),
    ),
    node(
      (-2.95, 3.2),
      [$[x;y;z]$],
      name: <l3>,
      shape: shapes.pill,
      inset: 4.5pt,
      fill: diag-fill-orange,
      stroke: 0.75pt + c_orange.darken(25%),
    ),
    node(
      (-1.55, 3.2),
      [$[x;z;y]$],
      name: <l4>,
      shape: shapes.pill,
      inset: 4.5pt,
      fill: diag-fill-orange,
      stroke: 0.75pt + c_orange.darken(25%),
    ),
    node(
      (0.05, 3.2),
      [$[y;x;z]$],
      name: <l5>,
      shape: shapes.pill,
      inset: 4.5pt,
      fill: diag-fill-orange,
      stroke: 0.75pt + c_orange.darken(25%),
    ),
    node(
      (1.45, 3.2),
      [$[y;z;x]$],
      name: <l6>,
      shape: shapes.pill,
      inset: 4.5pt,
      fill: diag-fill-orange,
      stroke: 0.75pt + c_orange.darken(25%),
    ),
    edge(<dt0>, <dt1>, "->", stroke: 0.8pt + c_blue, label: text(size: 7.5pt, fill: c_blue)[T], label-side: left),
    edge(<dt0>, <dt2>, "->", stroke: 0.8pt + c_red, label: text(size: 7.5pt, fill: c_red)[F], label-side: right),
    edge(<dt1>, <dt3>, "->", stroke: 0.8pt + c_blue, label: text(size: 7.5pt, fill: c_blue)[T], label-side: left),
    edge(<dt1>, <l1>, "->", stroke: 0.8pt + c_red, label: text(size: 7.5pt, fill: c_red)[F], label-side: right),
    edge(<dt2>, <dt4>, "->", stroke: 0.8pt + c_blue, label: text(size: 7.5pt, fill: c_blue)[T], label-side: left),
    edge(<dt2>, <l2>, "->", stroke: 0.8pt + c_red, label: text(size: 7.5pt, fill: c_red)[F], label-side: right),
    edge(<dt3>, <l3>, "->", stroke: 0.8pt + c_blue, label: text(size: 7.5pt, fill: c_blue)[T], label-side: left),
    edge(<dt3>, <l4>, "->", stroke: 0.8pt + c_red, label: text(size: 7.5pt, fill: c_red)[F], label-side: right),
    edge(<dt4>, <l5>, "->", stroke: 0.8pt + c_blue, label: text(size: 7.5pt, fill: c_blue)[T], label-side: left),
    edge(<dt4>, <l6>, "->", stroke: 0.8pt + c_red, label: text(size: 7.5pt, fill: c_red)[F], label-side: right),
    edge(
      (3.15, 0),
      (3.15, 3.2),
      "<->",
      stroke: 0.85pt + c_red,
      label: text(size: 8pt, fill: c_red)[$T(n)$],
      label-side: left,
    ),
  )),
) <fig-decision-tree>

We can build this kind of tree for every sorting algorithm.

If we look at the tree, we see that the height $h$ of the tree is the worst-case number of comparisons needed to find our result, so $T(n) = h$.

Since each internal node represents a binary comparison, a binary tree of height $h$ has at most $2^h$ leaves. Distinguishing all $n!$ possible permutations requires at least $n!$ leaves, so $2^h gt.eq.slant n!$, which yields:

$
  T(n) = h & gt.eq.slant log_2 n! \
       & = sum_(i=1)^n log_2 i \
       & gt.eq.slant sum_(i=ceil(n/2))^n log_2 (n / 2) \
       & gt.eq.slant n / 2 log_2 (n / 2) = Omega(n log n)
$

We have proved that in our comparison model, the lower bound for sorting is $Omega(n log n)$.

== Counting sort

=== Version 1

We have an array $a$ with:

$
  a[i] in bracket.stroked.l 0..m-1 bracket.stroked.r quad "where" m "is small"
$

Let's take for example $m = 3$ and $a[1;0;1;2;2;0;1;1;2;0]$.

We count the occurrences in $a$ into `cnt`, and reconstruct the sorted array $a'$ in $Omicron(n + m)$ time, where $n =$ the number of elements in $a$ and $m =$ number of elements in `cnt`:

#figure(
  caption: [Counting sort frequency histogram (`cnt`) and reconstructed sorted array $a'$ for $m = 3$.],
  align(center, stack(
    dir: ttb,
    spacing: 0.6em,
    diag-array(
      ($1$, $0$, $1$, $2$, $2$, $0$, $1$, $1$, $2$, $0$),
      indices: none,
      label: $a$,
      cell-width: 1.75em,
      cell-height: 1.55em,
      highlights: (
        "1": diag-fill-blue,
        "5": diag-fill-blue,
        "9": diag-fill-blue,
        "0": diag-fill-orange,
        "2": diag-fill-orange,
        "6": diag-fill-orange,
        "7": diag-fill-orange,
        "3": diag-fill-red,
        "4": diag-fill-red,
        "8": diag-fill-red,
      ),
    ),
    diag-array(($3$, $4$, $3$), label: text(size: 8.5pt)[`cnt`], cell-width: 2.2em, cell-height: 1.55em, highlights: (
      "0": diag-fill-blue,
      "1": diag-fill-orange,
      "2": diag-fill-red,
    )),
    v(0.55em),
    diag-array(
      ($0$, $0$, $0$, $1$, $1$, $1$, $1$, $2$, $2$, $2$),
      indices: none,
      label: $a'$,
      cell-width: 1.75em,
      cell-height: 1.55em,
      highlights: (
        "0": diag-fill-blue,
        "1": diag-fill-blue,
        "2": diag-fill-blue,
        "3": diag-fill-orange,
        "4": diag-fill-orange,
        "5": diag-fill-orange,
        "6": diag-fill-orange,
        "7": diag-fill-red,
        "8": diag-fill-red,
        "9": diag-fill-red,
      ),
    ),
  )),
) <fig-counting-sort>

Overall we just made an algorithm that sorts in $Omicron(n + m)$.

Usually this sort is used in situations where we know that $n tilde.eq m$.

=== Version 2

In reality, we generally don't want to sort integers, but records by key.

```
struct Item {
    int Key // 0..m-1
    Data data
}
```

$
  a[(1,A);(0,B);(1,C);(2,D);(2,E);(0,F);(1,G);(1,H);(2,I);(0,J)]
$

#set math.cases(reverse: false)
$
  "buckets" := cases(
    0 " "[B;F;J],
    1 " "[A;C;G;H],
    2 " "[D;E;I],
  )
$

$
  a'[underbrace(B thin F thin J, 0) quad underbrace(A thin C thin G thin H, 1) quad underbrace(D thin E thin I, 2)]
$

Instead of creating $m$ vectors, we can count like in the first version, take prefix sums of `cnt` to find each key's starting position (`pos = [0, 3, 7]`), and then scan $a$ from left to right placing each item at `a'[pos[k]]` and incrementing `pos[k]` (which preserves relative order and keeps counting sort stable).

$
  a[(1,A);(0,B);(1,C);(2,D);(2,E);(0,F);(1,G);(1,H);(2,I);(0,J)]
$

#align(center, diag-array(($3$, $4$, $3$), label: text(size: 8.5pt)[`cnt`], cell-width: 2.0em, cell-height: 1.45em))
#v(0.55em)

$
  a'[underbrace(B thin F thin J, 0) quad underbrace(A thin C thin G thin H, 1) quad underbrace(D thin E thin I, 2)]
$

Complexity is still $Omicron(n + m)$.

== Radix sort

Let's do counting sort with bigger integers. We still have our array $a$ but this time:

$
  a[i] in bracket.stroked.l 0..m^2-1 bracket.stroked.r quad "where" m "is small"
$

For $x$ an element of $a$ we have:

$
  x & in bracket.stroked.l 0..m^2-1 bracket.stroked.r \
  x & = y dot m + z quad "such that" y, z in bracket.stroked.l 0..m-1 bracket.stroked.r
$

We make two arrays $b$ and $c$ for $y$ and $z$ and we have:

$
  a[i] = b[i] dot m + c[i]
$

Compare $a[i] "and" a[j]$ is then the same as comparing $(b[i],c[i]) "and" (b[j],c[j])$.

$
  a[6;2;4;1;7;2;3;4;6] = a[(2,0);(0,2);(1,1);(0,1);(2,1);(0,2);(1,0);(1,1);(2,0)]
$

In order to sort this array we do the counting sort 2 times.

We need to begin by sorting the second element:

$
  "cnt"[3;4;2]
$

$
  a'[(2,0);(1,0);(2,0);(1,1);(0,1);(2,1);(1,1);(0,2);(0,2)]
$

Now we do the counting sort on the first element:

$
  "cnt"[3;3;3]
$

$
  a''[(0,1);(0,2);(0,2);(1,0);(1,1);(1,1);(2,0);(2,0);(2,1)]
$

Then we can reconstruct the numbers of the original $a$.

$
  a''[1;2;2;3;4;4;6;6;7]
$

Here, we have sorted our array because we started by sorting the second element of the pair and then the first element; since counting sort is stable, the combination of these two sorts has sorted our whole array.

Since the complexity of counting sort is $Omicron(n + m)$ and we do it two times, our complexity is also $Omicron(n + m)$ here.

Now instead of being limited to $m^2$, let's do it for integers up to $m^k - 1$.

The reasoning is the same, but here we need to do $k$ iterations of our counting sort.

Our total complexity will be: $Omicron(k dot (n + m))$.

And this is the radix sort.

Note that in practice algorithms with worse asymptotic complexity can be better than algorithms with better ones.

This algorithm is usually not the best for sorting an array if $n, m$ are not that big. You'll need to check for your case if it is worth it. This algorithm is also a very important sort because in some algorithms that we will discuss in later lessons, it is at the base of the algorithm.

== Sorting networks

=== Concurrent calls

We want to sort an array and the only allowed operation in our model is:

#pseudocode-alg(title: "Comparator")[
  + fun cmp :: a:[int] -> i:int -> j:int -> void
    + if $a_i > a_j$
      + swap $a_i$ $a_j$
]

$
  "Example for" n = 3 "we do: " cases(
    "cmp"(0,1),
    "cmp"(1,2),
    "cmp"(0,1),
  )
$

Let's schematise those calls over time:

#figure(
  caption: [Sorting network for $n = 3$ elements.],
  align(center, diag-sorting-net(
    3,
    ((1, 0, 1, c_blue), (2, 1, 2, c_orange.darken(25%)), (3, 0, 1, c_red)),
    show-time: true,
    max-x: 4,
  )),
) <fig-sortnet-3>

Let's do it now with an array of 5 elements:

#figure(
  caption: [Sequential sorting network for 5 elements ($Omicron(n^2)$ depth).],
  align(center, diag-sorting-net(
    5,
    (
      (1, 0, 1),
      (2, 1, 2),
      (3, 2, 3),
      (4, 3, 4),
      (5, 0, 1, c_orange.darken(25%)),
      (6, 1, 2, c_orange.darken(25%)),
      (7, 2, 3, c_orange.darken(25%)),
      (8, 0, 1, c_red),
      (9, 1, 2, c_red),
      (10, 0, 1),
    ),
    stages: (4.5, 7.5, 9.5),
    x-step: 0.82,
    y-step: 0.65,
  )),
) <fig-sortnet-5-seq>

Here we have depth $Omicron(n^2)$ ($Omicron(n^2)$ sequential steps).

We want to optimise 2 parameters here:
- The number of comparators
- The depth of the network

We are allowed to call unrelated comparators simultaneously.

If we do that, the previous example becomes:

#figure(
  caption: [Parallelised sorting network for 5 elements ($Omicron(n)$ depth).],
  align(center, diag-sorting-net(
    5,
    (
      (1, 0, 1),
      (2, 1, 2),
      (3, 2, 3),
      (3, 0, 1, c_orange.darken(25%)),
      (4, 1, 2, c_orange.darken(25%)),
      (4, 3, 4),
      (5, 0, 1, c_red),
      (5, 2, 3, c_orange.darken(25%)),
      (6, 1, 2, c_red),
      (7, 0, 1, c_blue),
    ),
    stages: (2.5, 3.5, 4.5, 5.5, 6.5),
    x-step: 0.95,
    y-step: 0.65,
  )),
) <fig-sortnet-5-par>

We now achieve depth $Omicron(n)$ (still using $Omicron(n^2)$ comparators in total).

It is even possible to achieve both $Omicron(n log n)$ comparators and $Omicron(log n)$ depth (the AKS sorting network), though its constant factors are far too large for practical use.

=== Zero-one principle

If a network sorts any array of $0$s and $1$s, it can sort any array.

Let's prove that by taking an array $a[6;2;4;1;5]$ and associating $0$ and $1$ with it. The minimum element is paired with a zero and the others are paired with ones.

$
  a[(6,1);(2,1);(4,1);(1,0);(5,1)]
$

#let _zero-one-net(rows, t-lbl, note) = align(center, cetz.canvas({
  import cetz.draw: *
  content((-3.38, 2.82), text(size: 8pt, weight: "bold", fill: luma(60))[Input: $f_#t-lbl (x) in {0, 1}$])
  content((3.38, 2.82), text(size: 8pt, weight: "bold", fill: luma(60))[Sorted output (`0`/`1` & keys)])

  rect((-1.15, -2.50), (1.15, 2.50), fill: luma(246), stroke: 0.85pt + black)
  content((0, 0), align(center)[Sorting \ Network])

  for (y, ik, ib, ob, ok) in rows {
    let ibg = if ib == $1$ { diag-fill-red } else { diag-fill-blue }
    let obg = if ob == $1$ { diag-fill-red } else { diag-fill-blue }

    rect((-3.95 - 0.38, y - 0.26), (-3.95 + 0.38, y + 0.26), fill: white, stroke: 0.65pt + black)
    content((-3.95, y), text(size: 8.5pt)[#ik])
    rect((3.95 - 0.38, y - 0.26), (3.95 + 0.38, y + 0.26), fill: white, stroke: 0.65pt + black)
    content((3.95, y), text(size: 8.5pt)[#ok])

    rect((-2.80 - 0.31, y - 0.26), (-2.80 + 0.31, y + 0.26), fill: ibg, stroke: 0.65pt + black)
    content((-2.80, y), text(size: 8.5pt, weight: "bold")[#ib])
    rect((2.80 - 0.31, y - 0.26), (2.80 + 0.31, y + 0.26), fill: obg, stroke: 0.65pt + black)
    content((2.80, y), text(size: 8.5pt, weight: "bold")[#ob])

    line((-2.25, y), (-1.15, y), stroke: 0.7pt + black)
    line((1.15, y), (2.25, y), stroke: 0.7pt + black)
  }

  content((2.80, -2.72), text(size: 7.5pt, fill: c_blue)[#note])
}))

#figure(
  caption: [Zero-one principle step 1: isolating the minimum element.],
  _zero-one-net(
    (
      (2.0, $6$, $1$, $0$, $1$),
      (1.0, $2$, $1$, $1$, $dot$),
      (0.0, $4$, $1$, $1$, $dot$),
      (-1.0, $1$, $0$, $1$, $dot$),
      (-2.0, $5$, $1$, $1$, $dot$),
    ),
    $1$,
    [fixed $f_1 (1) = 0$],
  ),
) <fig-zero-one-1>

Since the threshold map $f_t (x) = [x > t]$ is monotone, every comparator satisfies $f_t (min(a, b)) = min(f_t (a), f_t (b))$ and $f_t (max(a, b)) = max(f_t (a), f_t (b))$. Thus sorting the original keys commutes with applying $f_t$. Taking $t = 1$, $f_1$ assigns $0$ to the minimum $1$ and $1$ to all larger elements; because the network sorts all $0$-$1$ arrays, $0$ must land at index $0$, fixing key $1$ at index $0$:

$
  a[(1,0);(dot,1);(dot,1);(dot,1);(dot,1)]
$

Next we take $t = 2$, so two elements ($1$ and $2$) map to $0$ and the rest map to $1$. Since our network sorts $0$-$1$ arrays, the two zeros must occupy the first two positions; and since key $1$ (the unique value $< 2$) already lands at index $0$, key $2$ must land at index $1$.

#figure(
  caption: [Zero-one principle step 2: fixing the second smallest element.],
  _zero-one-net(
    (
      (2.0, $6$, $1$, $0$, $1$),
      (1.0, $2$, $0$, $0$, $2$),
      (0.0, $4$, $1$, $1$, $dot$),
      (-1.0, $1$, $0$, $1$, $dot$),
      (-2.0, $5$, $1$, $1$, $dot$),
    ),
    $2$,
    [fixed $f_2 (2) = 0$],
  ),
) <fig-zero-one-2>

We iterate 2 more times for $t = 4$ and $t = 5$ (fixing keys $4$ and $5$ at indices $2$ and $3$, which leaves key $6$ forced into the last position) and we have sorted our array.

=== Bitonic sort

A bitonic sorter is a sorting network made to sort bitonic sequences; bitonic sort uses it recursively.

==== Bitonic sequence

A bitonic sequence is a sequence made of an increasing interval followed by a decreasing interval, or a cyclic rotation of such a sequence.

Example:

$
  a[3;2;4;6;10;25;17;11;8;6]
$

$a$ is a bitonic sequence because if we move $[3;2]$ to the end of the array we have:

$
  a[4;6;10;25;17;11;8;6;3;2]
$

which is composed of 1 increasing interval (index 0 to 3) and 1 decreasing (index 3 to 9).

==== Sort

Now let's build the sorting network that will sort the bitonic sequence.

By the zero-one principle, we only need to sort any bitonic sequence of zeros and ones (such as $a[0;0;0;0;1;1;1;0;0;0]$).

_Note: to achieve this in the RAM model we just need to find the minimum and merge the 2 parts. Here the model is different and we cannot do that._

===== Sort a bitonic sequence

#figure(
  caption: [First bitonic split layer comparing indices $i$ and $i + 2^(k-1)$ (assuming $n = 2^k$).],
  align(center, cetz.canvas({
    import cetz.draw: *
    for w in range(8) {
      let y = -w * 0.45
      line((0, y), (3.1, y), stroke: 0.65pt + black)
      content((-0.3, y), text(size: 8pt)[$a_#w$])
    }
    for w in range(4) {
      let x = 0.75 + w * 0.55
      let y1 = -w * 0.45
      let y2 = -(w + 4) * 0.45
      circle((x, y1), radius: 0.065, fill: white, stroke: 0.85pt + c_blue)
      line((x, y1 - 0.065), (x, y2), mark: (end: "stealth", fill: c_blue, size: 0.12), stroke: 0.8pt + c_blue)
    }
    // Right-side half & full brackets
    bezier((3.25, 0.08), (3.25, -3 * 0.45 - 0.08), (3.65, -1.5 * 0.45), stroke: 0.8pt + c_red)
    content((3.92, -1.5 * 0.45), text(size: 8pt, fill: c_red)[$2^(k-1)$])
    bezier((3.25, -4 * 0.45 + 0.08), (3.25, -7 * 0.45 - 0.08), (3.65, -5.5 * 0.45), stroke: 0.8pt + c_red)
    content((3.92, -5.5 * 0.45), text(size: 8pt, fill: c_red)[$2^(k-1)$])
    bezier((4.35, 0.12), (4.35, -7 * 0.45 - 0.12), (4.95, -3.5 * 0.45), stroke: 0.8pt + black)
    content((5.02, -3.5 * 0.45), text(size: 8pt)[$2^k$])
  })),
) <fig-bitonic-layer>

$
  [0 med 0 med 0 med 1 med 1 med 1 med 0 med 0] -> [underbrace(0 med 0 med 0 med 0, u) quad underbrace(1 med 1 med 0 med 1, v)]
$

Let's prove that each half $u$ and $v$ is a bitonic sequence and that every element of $u$ is less than or equal to every element of $v$.

We have three possibilities, illustrated below on 0-1 examples (the same case analysis applies to any bitonic 0-1 sequence, which suffices by the zero-one principle):

- either there were only zeros in $u$ before the comparison:
  - in that case, no element in the first half can be greater than the corresponding one in the second half, so we do not have any swap, and after the comparison no element of $u$ has changed.

  $
    [underbrace(0 med 0 med 0 med 0, u) quad underbrace(0 med 1 med 1 med 0, v)] -> [underbrace(0 med 0 med 0 med 0, u) quad underbrace(0 med 1 med 1 med 0, v)]
  $

- all the ones of the sequence were in $u$:
  - so after comparisons all the ones are in $v$ and only zeros are in $u$.

  $
    [underbrace(0 med 1 med 1 med 0, u) quad underbrace(0 med 0 med 0 med 0, v)] -> [underbrace(0 med 0 med 0 med 0, u) quad underbrace(0 med 1 med 1 med 0, v)]
  $

- there were ones in both $u$ and $v$:
  - either the total number of ones is $lt.eq.slant n / 2$, so all of them end up in $v$ while $u$ contains only zeros:

  $
    [underbrace(0 med 0 med 1 med 1, u) quad underbrace(1 med 0 med 0 med 0, v)] -> [underbrace(0 med 0 med 0 med 0, u) quad underbrace(1 med 0 med 1 med 1, v)]
  $

  - or the total number of ones is $> n / 2$, so some ones remain in $u$ and all of $v$ is filled with ones:

  $
    [underbrace(0 med 1 med 1 med 1, u) quad underbrace(1 med 1 med 0 med 0, v)] -> [underbrace(0 med 1 med 0 med 0, u) quad underbrace(1 med 1 med 1 med 1, v)]
  $

As we can see, in all cases $u$ and $v$ are bitonic sequences, and every element of $u$ is less than or equal to every element of $v$, so we can sort both halves recursively in parallel.

So we can apply the same process as before but recursively:

#figure(
  caption: [Recursive bitonic merger network for 8 elements.],
  align(center, diagram(
    mark-scale: 50%,
    spacing: (2.1em, 1.35em),
    for w in range(8) {
      edge((0, w), (7.5, w), "-", stroke: 0.65pt + black)
      node((-0.6, w), text(size: 8pt)[$a_#w$], stroke: none)
    },
    for w in range(4) { edge((1 + w * 0.25, w), (1 + w * 0.25, w + 4), "O->", stroke: 0.8pt + c_blue) },
    node((1.35, -0.85), text(size: 8pt, fill: c_blue)[$n/2$ half-cleaner], stroke: none),
    edge((2.4, -0.4), (2.4, 7.4), "--", stroke: 0.7pt + diag-muted),
    for w in range(2) {
      edge((3.1 + w * 0.25, w), (3.1 + w * 0.25, w + 2), "O->", stroke: 0.8pt + c_orange.darken(25%))
    },
    for w in range(2) {
      edge((3.1 + w * 0.25, w + 4), (3.1 + w * 0.25, w + 6), "O->", stroke: 0.8pt + c_orange.darken(25%))
    },
    node((3.3, -0.85), text(size: 8pt, fill: c_orange.darken(35%))[$n/4$ half-cleaners], stroke: none),
    edge((4.4, -0.4), (4.4, 7.4), "--", stroke: 0.7pt + diag-muted),
    for w in (0, 2, 4, 6) { edge((5.5, w), (5.5, w + 1), "O->", stroke: 0.8pt + c_red) },
    node((5.6, -0.85), text(size: 8pt, fill: c_red)[$1$-step half-cleaners], stroke: none),
  )),
) <fig-bitonic-full>

Here, we have:
- $Omicron(n log n)$ comparators
- $Omicron(log n)$ depth

===== Sort a non-bitonic sequence

To sort an arbitrary (non-bitonic) array bottom-up, we start from pairs of size 2 (because an array of size 2 is necessarily bitonic) and repeatedly merge sorted halves into larger bitonic sequences. At each stage, adjacent pairs or halves are sorted in opposite directions --- the first ascending and the second descending, as shown by the reversed red comparator in @fig-bitonic-nonbitonic --- so that concatenating them forms a bitonic sequence, to which we then apply the bitonic sorter.

#figure(
  caption: [Bottom-up construction of bitonic sequences to sort an arbitrary array.],
  {
    let stage-net(comps, divider-x: none) = cetz.canvas({
      import cetz.draw: *
      rect((-0.15, -1.95), (4.55, 0.28), stroke: none, fill: none)
      for w in range(4) {
        let y = -w * 0.52
        line((0, y), (4.4, y), stroke: 0.65pt + black)
      }
      if divider-x != none {
        line((divider-x, 0.20), (divider-x, -1.78), stroke: (paint: diag-muted, dash: "dashed", thickness: 0.7pt))
      }
      for (cx, w1, w2, col) in comps {
        let y1 = -w1 * 0.52
        let y2 = -w2 * 0.52
        let sgn = if y2 < y1 { -1 } else { 1 }
        circle((cx, y1), radius: 0.065, fill: white, stroke: 0.85pt + col)
        line((cx, y1 + sgn * 0.065), (cx, y2), mark: (end: "stealth", fill: col, size: 0.12), stroke: 0.8pt + col)
      }
    })
    diag-panel(
      columns: 2,
      divider: true,
      gutter: 1.8em,
      ([Stage 1: Build bitonic ($n=2$)], stage-net(((1.5, 0, 1, c_blue), (1.5, 3, 2, c_red)))),
      (
        [Stage 2: Bitonic sort ($n=4$)],
        stage-net(
          (
            (1.1, 0, 2, c_blue),
            (1.7, 1, 3, c_blue),
            (3.2, 0, 1, c_orange.darken(25%)),
            (3.2, 2, 3, c_orange.darken(25%)),
          ),
          divider-x: 2.45,
        ),
      ),
    )
  },
) <fig-bitonic-nonbitonic>

Across stages $k = 1, dots.c, log_2 n$, stage $k$ uses a bitonic merger of depth $k$ and $(n / 2) dot k$ comparators in total, yielding:

$
  sum_(k=1)^(log_2 n) k = (log_2 n (log_2 n + 1)) / 2 &= Omicron(log^2 n) quad "(depth)" \
  n / 2 sum_(k=1)^(log_2 n) k = n / 4 log_2 n (log_2 n + 1) &= Omicron(n log^2 n) quad "(comparators)"
$
