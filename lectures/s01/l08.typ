#import "/lib/helpers.typ": *

#cite(label("ads-s1-e8"), form: none)

== Definition

Disjoint sets is a pretty simple data structure. However, this structure is important and will be used mostly in semester 3 (on graphs).

Imagine that you have objects and these objects are separated into disjoint sets; we want to perform 2 operations on those sets:
- Union: it takes two of our sets as input and outputs one set which is the union of those two (shown by the #text(fill: c_red)[red dashed box] in @fig-dsu-union).

#figure(
  caption: [Union of two disjoint sets.],
  align(center, diagram(
    mark-scale: 52%,
    spacing: (2.0em, 1.55em),
    diag-tree-node((0, 0), [`0`], name: <s0>, size: 1.45em),
    diag-tree-node((0.95, 0), [`1`], name: <s1>, size: 1.45em),
    diag-tree-node((1.9, 0), [`4`], name: <s4>, size: 1.45em),
    node(enclose: (<s0>, <s1>, <s4>), stroke: 0.8pt + c_blue, fill: diag-fill-blue.transparentize(65%), shape: shapes.pill, inset: 10pt),

    diag-tree-node((0.45, 1.8), [`2`], name: <s2>, size: 1.45em),
    diag-tree-node((0.45, 2.7), [`5`], name: <s5>, size: 1.45em),
    node(enclose: (<s2>, <s5>), stroke: 0.8pt + c_orange.darken(25%), fill: diag-fill-orange.transparentize(65%), shape: shapes.pill, inset: 10pt),

    diag-tree-node((1.55, 1.8), [`6`], name: <s6>, size: 1.45em),
    diag-tree-node((1.55, 2.7), [`3`], name: <s3>, size: 1.45em),
    node(enclose: (<s6>, <s3>), stroke: 0.8pt + c_orange.darken(25%), fill: diag-fill-orange.transparentize(65%), shape: shapes.pill, inset: 10pt),

    node(enclose: (<s2>, <s5>, <s6>, <s3>), stroke: (paint: c_red, dash: "dashed", thickness: 0.85pt), shape: shapes.rect, corner-radius: 5pt, inset: 14pt),
  )),
) <fig-dsu-union>

- Find: it takes an element $x$ as input and returns which set the element is in.
  - To do that, we use two types of objects: the set and the element.
  - To avoid dealing with two return types, we mark one unique element in each set as its representative (highlighted in #text(fill: c_red)[red] in @fig-dsu-rep), so that our return type is also an element.

  #figure(
    caption: [Representative elements highlighted for each disjoint set.],
    align(center, diagram(
      mark-scale: 52%,
      spacing: (2.0em, 1.55em),
      diag-tree-node((0, 0), [`0`], name: <r0>, size: 1.45em),
      diag-tree-node((0.95, 0), [`1`], name: <r1>, size: 1.45em),
      diag-tree-node((1.9, 0), [`4`], name: <r4>, size: 1.45em, fill: diag-fill-red, stroke: 0.95pt + c_red),
      node(enclose: (<r0>, <r1>, <r4>), stroke: 0.8pt + c_blue, fill: diag-fill-blue.transparentize(65%), shape: shapes.pill, inset: 10pt),

      diag-tree-node((0.45, 1.3), [`2`], name: <r2>, size: 1.45em, fill: diag-fill-red, stroke: 0.95pt + c_red),
      diag-tree-node((0.45, 2.2), [`5`], name: <r5>, size: 1.45em),
      node(enclose: (<r2>, <r5>), stroke: 0.8pt + c_orange.darken(25%), fill: diag-fill-orange.transparentize(65%), shape: shapes.pill, inset: 10pt),

      diag-tree-node((1.55, 1.3), [`6`], name: <r6>, size: 1.45em, fill: diag-fill-red, stroke: 0.95pt + c_red),
      diag-tree-node((1.55, 2.2), [`3`], name: <r3>, size: 1.45em),
      node(enclose: (<r6>, <r3>), stroke: 0.8pt + c_orange.darken(25%), fill: diag-fill-orange.transparentize(65%), shape: shapes.pill, inset: 10pt),
    )),
  ) <fig-dsu-rep>

  In this example:
  - $"find"(5) -> 2$
  - $"find"(4) -> 4$
  - $"find"(1) -> 4$
  Elements of the same set return the same result for `find`.

== Basic implementation

For this simple representation, we make an array of size $n$. For each object, we store in the array the representative of its set:

#align(center, diag-array(($4$, $4$, $2$, $6$, $4$, $2$, $6$), indices: ($0$, $1$, $2$, $3$, $4$, $5$, $6$), label: $p$, cell-width: 1.85em, cell-height: 1.5em))

$p$ represents our disjoint sets from the previous example. We package the array and element count into `DSU { n: int, p: [int] }`:

#grid(
  columns: (1fr, 1fr),
  [
    === Init

    #pseudocode-alg(title: "DSU Init (Array)")[
      + fun init :: n:int -> DSU
        + D = new DSU { n: n, p: [int; n] }
        + *for* i = 0..n - 1
          + $D.p_i = i$
        + return D
    ]
  ],
  [
    === Find

    #pseudocode-alg(title: "Disjoint Set Find (Array)")[
      + fun find :: D:DSU -> x:int -> int
        + return $D.p_x$
    ]
  ],
)

=== Union

In order to make our union operation between $X$ and $Y$, we want to change the representative of the elements of $X$ to the representative of $Y$.

#figure(
  caption: [Merging set $X$ (represented by 2) into set $Y$ (represented by 6).],
  align(center, diagram(
    mark-scale: 52%,
    spacing: (2.3em, 1.65em),
    diag-tree-node((0, 0), [`0`], name: <u0>, size: 1.5em),
    diag-tree-node((1, 0), [`1`], name: <u1>, size: 1.5em),
    diag-tree-node((2, 0), [`4`], name: <u4>, size: 1.5em),
    node(enclose: (<u0>, <u1>, <u4>), corner-radius: 6pt, inset: 7pt, stroke: 0.8pt + luma(140), fill: luma(246).transparentize(40%)),

    diag-tree-node((0.5, 1.75), [`2`], name: <u2>, size: 1.55em, fill: diag-fill-red, stroke: 1.0pt + c_red),
    diag-tree-node((0.5, 2.75), [`5`], name: <u5>, size: 1.5em, fill: diag-fill-blue, stroke: 0.75pt + c_blue),
    node(enclose: (<u2>, <u5>), name: <gx>, corner-radius: 6pt, inset: 7pt, stroke: 0.85pt + c_blue, fill: diag-fill-blue.transparentize(65%)),
    node((0.5, 4.05), text(size: 8.5pt, weight: "bold", fill: c_blue)[$X$], stroke: none),

    diag-tree-node((1.65, 1.75), [`6`], name: <u6>, size: 1.55em, fill: diag-fill-red, stroke: 1.0pt + c_red),
    diag-tree-node((1.65, 2.75), [`3`], name: <u3>, size: 1.5em, fill: diag-fill-orange, stroke: 0.75pt + c_orange.darken(25%)),
    node(enclose: (<u6>, <u3>), name: <gy>, corner-radius: 6pt, inset: 7pt, stroke: 0.85pt + c_orange.darken(25%), fill: diag-fill-orange.transparentize(65%)),
    node((1.65, 4.05), text(size: 8.5pt, weight: "bold", fill: c_orange.darken(35%))[$Y$], stroke: none),

    node(enclose: (<gx>, <gy>), corner-radius: 9pt, inset: 10pt, stroke: (paint: c_red, dash: "dashed", thickness: 0.95pt)),
  ))
) <fig-dsu-union-ex>

Here, to join our sets, we need to find in $p$ all the elements that have $2$ as a representative and change it to $6$.

#pseudocode-alg(title: "Disjoint Set Union (Array)")[
  + fun union :: D:DSU -> X:int -> Y:int -> void
    + x = find D X, y = find D Y
    + if x == y
      + return
    + *for* i = 0..D.n - 1
      + if $D.p_i == x$
        + $D.p_i = y$
]

The complexity of this union function is $Omicron(n)$.

The number of union operations that we can make in our structure is $lt.eq.slant n - 1$.

$->$ If at the beginning all objects are in different sets, we have $n$ sets. At the end, all of our elements will be in the same set. Since each time we call `union` we decrease the number of sets by 1, we have at most $n - 1$ union operations in our structure.

So we can compute the cost of all our union calls.

For this union function: $T("total union") = Omicron(n^2)$.

=== Union optimisation

To optimise the union function, we are going to maintain $n$ lists; each list stores all the elements for which that object is the representative.

In our previous example we would have:

$
  "lists": & 0: \
           & 1: \
           & 2: 2,5 \
           & 3: \
           & 4: 1,4,0 \
           & 5: \
           & 6: 6,3 \
$

We initialise `lists` alongside `p` in `DSU { n: int, p: [int], lists: [[int]] }` and rewrite the union function using this new structure:

#pseudocode-alg(title: "DSU Init (Lists)")[
  + fun init :: n:int -> DSU
    + D = new DSU { n: n, p: [int; n], lists: [[int]; n] }
    + *for* i = 0..n - 1
      + $D.p_i = i$
      + $D."lists"_i = [i]$
    + return D
]

#pseudocode-alg(title: "Disjoint Set Union (Lists)")[
  + fun union :: D:DSU -> X:int -> Y:int -> void
    + x = find D X, y = find D Y
    + if x == y
      + return
    + *for* i $in$ $D."lists"_x$
      + $D.p_i = y$
      + add $D."lists"_y$ i
    + clear $D."lists"_x$
]

Did we change our total cost?

It depends, it is still possible to have: $T("total union") = Theta(n^2)$.

#grid(
  columns: (50%, 50%),
  $
    p: & 0: 0 \
       & 1: 1 \
       & 2: 2 \
       & 3: 3 \
       & 4: 4 \
       & 5: 5 \
       & 6: 6
  $,
  $"union": 0, 1 \ T = 1$,
)

#grid(
  columns: (50%, 50%),
  $
    p: & 0: 1 \
       & 1: 1 \
       & 2: 2 \
       & 3: 3 \
       & 4: 4 \
       & 5: 5 \
       & 6: 6
  $,
  $"union": 1, 2 \ T = 2$,
)

#grid(
  columns: (50%, 50%),
  $
    p: & 0: 2 \
       & 1: 2 \
       & 2: 2 \
       & 3: 3 \
       & 4: 4 \
       & 5: 5 \
       & 6: 6 \
       & dots.v
  $,
  $"union": 2, 3 \ T = 3$,
)

In this case, we have $sum T = 1 + 2 + dots.c + (n - 1) = n(n - 1) / 2 = Theta(n^2)$.

We did not reduce our asymptotic cost. But with this structure, we can actually reduce it with a simple trick: instead of always changing the representative of the same set, we change the representative of the smaller set.

Our union function is then:

#pseudocode-alg(title: "Disjoint Set Union (Small-to-Large)")[
  + fun union :: D:DSU -> X:int -> Y:int -> void
    + x = find D X, y = find D Y
    + if x == y
      + return
    + if $|D."lists"_x| > |D."lists"_y|$
      + swap x y
    + *for* i $in$ $D."lists"_x$
      + $D.p_i = y$
      + add $D."lists"_y$ i
    + clear $D."lists"_x$
]

With this change, the previous example cannot occur again. Let's compute our new $T("total union")$:

#grid(
  columns: (50%, 50%),
  $
    p: & 0: 0 \
       & 1: 1 \
       & 2: 2 \
       & 3: 3 \
       & 4: 4 \
       & 5: 5 \
       & 6: 6
  $,
  $"union": 0, 1 \ T = 1$,
)

#grid(
  columns: (50%, 50%),
  $
    p: & 0: 1 \
       & 1: 1 \
       & 2: 2 \
       & 3: 3 \
       & 4: 4 \
       & 5: 5 \
       & 6: 6
  $,
  $"union": 1, 2 \ T = 1$,
)

#grid(
  columns: (50%, 50%),
  $
    p: & 0: 1 \
       & 1: 1 \
       & 2: 1 \
       & 3: 3 \
       & 4: 4 \
       & 5: 5 \
       & 6: 6 \
       & dots.v
  $,
  $"union": 2, 3 \ T = 1$,
)

We have: $sum T = Omicron(n)$, we have made our operation linear for this sequence.

But now our worst case has changed, it is when we merge two sets of equal size.

Let's look at an element's lifetime: how many times does $p[x]$ change? This will give us our $T("total union")$, since our complexity comes from there.

- We begin with $x$ alone in a set, we combine it with another set of size $gt.eq.slant 1$.
- $x$ is now in a set of size $gt.eq.slant 2$, we combine it with a set of size $gt.eq.slant 2$.
- $x$ is now in a set of size $gt.eq.slant 4$, we combine it with a set of size $gt.eq.slant 4$.
- And again with sets of size $gt.eq.slant 8$...

$x$ then changes at most $floor(log_2 n)$ times.

In the worst case:
$
  T("total union") = sum T = Omicron(n log n)
$

This is a simple yet important technique if you want to make a mergeable data structure. You want to move the elements of the smaller of the two sets one by one into the second, which will give $Omicron(n log n)$ total moves.

== Efficient implementation (rank & path compression)

#figure(
  kind: image,
  caption: [Disjoint sets and their chosen representatives before tree encoding.],
  align(center, stack(
    dir: ttb,
    spacing: 0.65em,
    diagram(
      mark-scale: 52%,
      spacing: (1.9em, 1.45em),
      diag-tree-node((0, 0), [`0`], name: <p0>, size: 1.45em),
      diag-tree-node((0.95, 0), [`1`], name: <p1>, size: 1.45em, fill: diag-fill-red, stroke: 0.95pt + c_red),
      diag-tree-node((1.9, 0), [`3`], name: <p3>, size: 1.45em),
      node(enclose: (<p0>, <p1>, <p3>), stroke: 0.8pt + c_blue, fill: diag-fill-blue.transparentize(65%), shape: shapes.pill, inset: 10pt),

      diag-tree-node((3.4, 0), [`5`], name: <p5>, size: 1.45em),
      diag-tree-node((4.35, 0), [`4`], name: <p4>, size: 1.45em),
      diag-tree-node((5.3, 0), [`2`], name: <p2>, size: 1.45em, fill: diag-fill-red, stroke: 0.95pt + c_red),
      node(enclose: (<p5>, <p4>, <p2>), stroke: 0.8pt + c_orange.darken(25%), fill: diag-fill-orange.transparentize(65%), shape: shapes.pill, inset: 10pt),

      diag-tree-node((6.8, 0), [`6`], name: <p6>, size: 1.45em),
      diag-tree-node((7.75, 0), [`7`], name: <p7>, size: 1.45em, fill: diag-fill-red, stroke: 0.95pt + c_red),
      node(enclose: (<p6>, <p7>), stroke: 0.8pt + c_blue, fill: diag-fill-blue.transparentize(65%), shape: shapes.pill, inset: 10pt),
    ),
    table(
      columns: (auto, auto),
      inset: 4pt,
      stroke: 0.6pt + luma(140),
      fill: (x, y) => if x == 0 { diag-fill-muted } else { white },
      text(size: 8pt)[`lists[1]`], text(size: 8pt)[`[0, 1, 3]`],
      text(size: 8pt)[`lists[2]`], text(size: 8pt)[`[5, 4, 2]`],
      text(size: 8pt)[`lists[7]`], text(size: 8pt)[`[6, 7]`],
    ),
  )),
) <fig-dsu-sets-tree>

We have our sets and their representatives.

The idea is to store the sets as trees with the representative as the root.

#figure(
  caption: [Tree representation of the disjoint sets above.],
  align(center, stack(
    dir: ttb,
    spacing: 0.65em,
    diagram(
      mark-scale: 85%,
      spacing: (1.8em, 1.4em),
      diag-tree-node((0, 0), [`1`], name: <t1>, size: 1.45em, fill: diag-fill-red, stroke: 0.9pt + c_red),
      diag-tree-node((-0.6, 1), [`0`], name: <t0>, size: 1.45em, fill: diag-fill-blue, stroke: 0.75pt + c_blue),
      diag-tree-node((0.6, 1), [`3`], name: <t3>, size: 1.45em, fill: diag-fill-blue, stroke: 0.75pt + c_blue),
      edge(<t0>, <t1>, "->"), edge(<t3>, <t1>, "->"),
      edge(<t1>, <t1>, "->", bend: 135deg, loop-angle: 90deg, stroke: 0.75pt + c_red),

      diag-tree-node((2.2, 0), [`2`], name: <t2>, size: 1.45em, fill: diag-fill-red, stroke: 0.9pt + c_red),
      diag-tree-node((2.2, 0.95), [`4`], name: <t4>, size: 1.45em, fill: diag-fill-orange, stroke: 0.75pt + c_orange.darken(25%)),
      diag-tree-node((2.2, 1.9), [`5`], name: <t5>, size: 1.45em, fill: diag-fill-orange, stroke: 0.75pt + c_orange.darken(25%)),
      edge(<t5>, <t4>, "->"), edge(<t4>, <t2>, "->"),
      edge(<t2>, <t2>, "->", bend: 135deg, loop-angle: 90deg, stroke: 0.75pt + c_red),

      diag-tree-node((4.0, 0), [`7`], name: <t7>, size: 1.45em, fill: diag-fill-red, stroke: 0.9pt + c_red),
      diag-tree-node((4.0, 0.95), [`6`], name: <t6>, size: 1.45em, fill: diag-fill-blue, stroke: 0.75pt + c_blue),
      edge(<t6>, <t7>, "->"),
      edge(<t7>, <t7>, "->", bend: 135deg, loop-angle: 90deg, stroke: 0.75pt + c_red),
    ),
    diag-array(($1$, $1$, $2$, $1$, $2$, $4$, $7$, $7$), indices: ($0$, $1$, $2$, $3$, $4$, $5$, $6$, $7$), label: `p:`, cell-width: 1.85em, cell-height: 1.5em, highlights: ("1": diag-fill-red, "2": diag-fill-red, "7": diag-fill-red)),
  )),
) <fig-dsu-forest>

$p: p[x] dash.em "parent of" x$ (`p = [1, 1, 2, 1, 2, 4, 7, 7]`)

=== Find

#pseudocode-alg(title: "Disjoint Set Find (Tree)")[
  + fun find :: D:DSU -> x:int -> int
    + *while* $D.p_x != x$
      + $x = D.p_x$
    + return x
]

=== Union

We need to do a find before just as in the previous implementation.

Then, we need to merge trees. The simplest way is to make $x$ point to $y$.

#pseudocode-alg(title: "Disjoint Set Union (Tree)")[
  + fun union :: D:DSU -> x:int -> y:int -> void
    + x = find D x, y = find D y
    + $D.p_x = y$
]

The complexity of our union function is the same as the one of our find function.

So, what is the complexity of the find function?

Is it possible to have $T("find") = Theta(n)$?

Yes, as before, if we make the merge in a bad order.

This is not good news; we need to work on our `find` function to improve its time complexity.

=== Balance the tree

To avoid long paths, we need to make the tree balanced. To do that, let's use the rank heuristic.

Rank heuristic: we maintain the rank $r[X]$ of each node (initially $0$ for a singleton; equal to the subtree height in edges without path compression, and always an upper bound on subtree height with compression):

#figure(
  caption: [Definition of tree rank $r[X]$.],
  align(center, diagram(
    mark-scale: 85%,
    spacing: (1.8em, 1.35em),
    edge((-1.6, 1.9), (1.6, 1.9), "-", stroke: 0.8pt + c_blue),
    edge((-1.6, 1.9), (0, 0), "-", stroke: 0.8pt + c_blue),
    edge((0, 0), (1.6, 1.9), "-", stroke: 0.8pt + c_blue),
    diag-tree-node((0, 0), [`X`], name: <rx>, size: 1.45em, fill: diag-fill-red, stroke: 0.9pt + c_red),
    diag-tree-node((0, 1.55), [], name: <rl>, size: 1.3em, fill: diag-fill-blue, stroke: 0.8pt + c_blue),
    edge(<rl>, <rx>, "->", stroke: (paint: black, dash: "dashed")),
    edge((2.1, 0), (2.1, 1.9), "<->", stroke: 0.8pt + c_red, label: text(size: 8.5pt, fill: c_red)[$r[X]$], label-side: right),
  )),
) <fig-dsu-rank>

What we want to do is to connect the tree with the smaller rank to the tree with the bigger rank.

Rank value after union:

#figure(
  caption: [Resulting tree rank after linking root $X$ under root $Y$ (case $r[X] < r[Y]$).],
  align(center, cetz.canvas({
    import cetz.draw: *
    // Left panel (Before): X (rank r[X]) and Y (rank r[Y])
    content((-2.7, 0.55), text(size: 8pt, weight: "bold", fill: luma(60))[Before])
    line((-4.2, -1.0), (-3.0, -1.0), (-3.6, 0.0), close: true, fill: diag-fill-blue, stroke: 0.8pt + c_blue)
    circle((-3.6, 0.0), radius: 0.22, fill: white, stroke: 0.85pt + c_blue)
    content((-3.6, 0.0), text(size: 8pt)[$X$])
    line((-4.45, 0.0), (-4.45, -1.0), mark: (start: "stealth", end: "stealth", fill: c_blue, size: 0.11), stroke: 0.7pt + c_blue)
    content((-4.9, -0.5), text(size: 7.5pt, fill: c_blue)[$r[X]$])

    line((-2.5, -1.7), (-0.9, -1.7), (-1.7, 0.0), close: true, fill: diag-fill-orange, stroke: 0.8pt + c_orange.darken(25%))
    circle((-1.7, 0.0), radius: 0.22, fill: white, stroke: 0.85pt + c_orange.darken(25%))
    content((-1.7, 0.0), text(size: 8pt)[$Y$])
    line((-0.65, 0.0), (-0.65, -1.7), mark: (start: "stealth", end: "stealth", fill: c_red, size: 0.11), stroke: 0.75pt + c_red)
    content((-0.25, -0.85), text(size: 7.5pt, fill: c_red)[$r[Y]$])

    // Transition arrow
    line((0.05, -0.85), (0.75, -0.85), mark: (end: "stealth", fill: black, size: 0.12), stroke: 0.85pt + black)
    content((0.40, -0.62), text(size: 7.5pt)[union])

    // Right panel (After): X linked under Y
    content((3.95, 0.55), text(size: 8pt, weight: "bold", fill: luma(60))[After])
    line((3.35, -1.7), (4.95, -1.7), (4.15, 0.0), close: true, fill: diag-fill-orange, stroke: 0.8pt + c_orange.darken(25%))
    line((2.40, -1.55), (3.60, -1.55), (3.00, -0.55), close: true, fill: diag-fill-blue, stroke: 0.8pt + c_blue)
    line((3.17, -0.43), (3.96, -0.10), mark: (end: "stealth", fill: c_red, size: 0.12), stroke: 0.9pt + c_red)
    circle((3.00, -0.55), radius: 0.22, fill: white, stroke: 0.85pt + c_blue)
    content((3.00, -0.55), text(size: 8pt)[$X$])
    circle((4.15, 0.0), radius: 0.22, fill: white, stroke: 0.85pt + c_orange.darken(25%))
    content((4.15, 0.0), text(size: 8pt)[$Y$])

    line((2.15, 0.0), (2.15, -1.55), mark: (start: "stealth", end: "stealth", fill: c_blue, size: 0.11), stroke: (paint: c_blue, dash: "dashed", thickness: 0.75pt))
    content((2.05, -0.78), anchor: "east", text(size: 7.5pt, fill: c_blue)[$r[X] + 1$])
    line((5.20, 0.0), (5.20, -1.7), mark: (start: "stealth", end: "stealth", fill: c_red, size: 0.11), stroke: 0.75pt + c_red)
    content((5.30, -0.85), anchor: "west", text(size: 7.5pt, fill: c_red)[$r[Y]$])
  }))
) <fig-dsu-rank-union>

$
  r'[Y] = cases(
    r[Y]     & "if" r[X] < r[Y] quad ("since" r[X] + 1 lt.eq.slant r[Y]),
    r[Y] + 1 & "if" r[X] = r[Y]
  )
$

#pseudocode-alg(title: "DSU Init (Rank Tree)")[
  + fun init :: n:int -> DSU
    + D = new DSU { n: n, p: [int; n], r: [int; n] }
    + *for* i = 0..n - 1
      + $D.p_i = i$
      + $D.r_i = 0$
    + return D
]

#pseudocode-alg(title: "Disjoint Set Union (By Rank)")[
  + fun union :: D:DSU -> X:int -> Y:int -> void
    + x = find D X, y = find D Y
    + if x == y
      + return
    + if $D.r_x > D.r_y$
      + swap x y
    + $D.p_x = y$
    + if $D.r_x == D.r_y$
      + $D.r_y$ += 1
]

Let's prove by induction that if we use this union function, the `find` function has an $Omicron(log n)$ complexity.

Our induction property is that a set with a representative $X$ of rank $r[X]$ has at least $2^(r[X])$ elements.

*Initialisation:*
- $r[X] = 0 ->$ then our set has only 1 element. $1 gt.eq.slant 2^0$ so property is true for $r[X] = 0$.

*After union operation:*
- we join 2 trees:
  - the first has a rank of $r[X]$ and its number of elements is $gt.eq.slant 2^(r[X])$
  - the second has a rank of $r[Y]$ and its number of elements is $gt.eq.slant 2^(r[Y])$
- if $r[X] < r[Y]:$
  - we saw that $r[Y]$ stays the same.
  - number of elements is at least $2^(r[Y])$ since the number of elements of the first tree is $gt.eq.slant 1$.
- if $r[X] = r[Y]:$
  - let $r = r[X] = r[Y]$; the updated rank becomes $r'[Y] = r + 1$.
  - we have at least $2^r + 2^r = 2^(r+1) = 2^(r'[Y])$ elements in our final tree since both of our trees had at least $2^r$ elements at the beginning.

The property stays true after the union operation and is true at the beginning, so the property is always true.

Since a tree has at least $2^(r[X])$ elements, we have $r[X] lt.eq.slant log n$.

=== Path compression

We want to optimise our `find` even more.

The first time we call `find`, we follow this path:

#figure(
  caption: [Find path before path compression.],
  align(center, diagram(
    mark-scale: 85%,
    spacing: (2.2em, 1.35em),
    diag-tree-node((0, 0), [`Y`], name: <by>, size: 1.45em, fill: diag-fill-red, stroke: 0.9pt + c_red),
    diag-tree-node((1, 0), [], name: <b2>, size: 1.4em),
    diag-tree-node((2, 0), [], name: <b3>, size: 1.4em),
    diag-tree-node((3, 0), [`X`], name: <bx>, size: 1.45em, fill: diag-fill-blue, stroke: 0.85pt + c_blue),
    edge(<by>, <by>, "->", bend: 135deg, loop-angle: 90deg, stroke: 0.75pt + c_red),
    edge(<b2>, <by>, "->"), edge(<b3>, <b2>, "->"), edge(<bx>, <b3>, "->"),
    edge((3, 0.72), <bx>, "->", stroke: 0.8pt + c_blue, label: text(size: 7.5pt, fill: c_blue)[`find`], label-side: right),
  )),
) <fig-dsu-pc-before>

but we change our pointers directly to the root $Y$:

#figure(
  caption: [Find path after compressing all visited nodes directly to root $Y$.],
  align(center, diagram(
    mark-scale: 85%,
    spacing: (2.2em, 1.35em),
    diag-tree-node((0, 0), [`Y`], name: <ay>, size: 1.45em, fill: diag-fill-red, stroke: 0.9pt + c_red),
    diag-tree-node((1, 0), [], name: <a2>, size: 1.4em),
    diag-tree-node((2, 0), [], name: <a3>, size: 1.4em),
    diag-tree-node((3, 0), [`X`], name: <ax>, size: 1.45em, fill: diag-fill-blue, stroke: 0.85pt + c_blue),
    edge(<ay>, <ay>, "->", bend: 135deg, loop-angle: 90deg, stroke: 0.75pt + c_red),
    edge(<a2>, <ay>, "->"),
    edge(<a3>, <ay>, "->", bend: 38deg, stroke: 0.85pt + c_red),
    edge(<ax>, <ay>, "->", bend: 46deg, stroke: 0.85pt + c_red),
  )),
) <fig-dsu-pc-after>

so that the next time we try to do a `find` for any node along this compressed path, it will be done in constant time.

#pseudocode-alg(title: "Disjoint Set Find (Path Compression)")[
  + fun find :: D:DSU -> x:int -> int
    + y = x
    + *while* $D.p_y != y$
      + $y = D.p_y$
    + *while* $D.p_x != x$
      + $z = D.p_x$
      + $D.p_x = y$
      + x = z
    + return y
]

Path compression costs: $tilde(T)("find") = Omicron(log n)$

Path compression + rank heuristics costs:
$ tilde(T)("find") = Omicron(alpha(m, n)) $ @tarjan-van-leeuwen where:
- $alpha$ is the inverse Ackermann function
- $n$ is the total number of elements in the whole structure.
- $m$ is the total number of operations (unions and finds).

When:
$
  n arrow.tr & ==> alpha(m, n) arrow.tr \
  m arrow.tr & ==> alpha(m, n) arrow.br
$

// TODO: add proof of O(alpha(m, n)) (bonus chapter at the end of this semester).

In the meantime, for $m = n$, we are going to prove the looser upper bound $tilde(T)("find") = Omicron(log^* n)$ (in fact $alpha(n, n)$ grows strictly slower than $log^* n$).

Where $log^*$ is the iterated logarithm function:
$
  log^* n eq.def cases(
    0 &"if" n lt.eq.slant 1,
    1 + log^* (log n) &"otherwise"
  )
$

Example for $log^*$:
$
  2^65536 arrow_log 2^16 arrow_log 2^4 arrow_log 2^2 arrow_log 2^1 arrow_log 2^0 => log^*(2^65536) = 5
$

Let's prove that $tilde(T)("find") = Omicron(log^* n)$:

$
  T("find") = "length of path between" X "and the root" Y
$

We want $tilde(T)("find")$, so we want the sum of all path lengths in our `find` calls.

#figure(
  caption: [Find path from $X$ to root $Y$ classified into small jumps, big jumps, and the last edge ($Omicron(log^* n)$ analysis).],
  align(center, stack(
    dir: ttb,
    spacing: 0.7em,
    diagram(
      mark-scale: 85%,
      spacing: (2.2em, 1.45em),
      diag-tree-node((0, 0), [`Y`], name: <ly>, size: 1.45em, fill: diag-fill-red, stroke: 0.9pt + c_red),
      diag-tree-node((1, 0), [], name: <l2>, size: 1.4em),
      diag-tree-node((2, 0), [], name: <l3>, size: 1.4em),
      diag-tree-node((3, 0), [], name: <l4>, size: 1.4em),
      diag-tree-node((4, 0), [], name: <l5>, size: 1.4em),
      diag-tree-node((5, 0), [`X`], name: <lx>, size: 1.45em, fill: diag-fill-blue, stroke: 0.85pt + c_blue),
      for (x, r) in ((0, `16`), (1, `15`), (2, `14`), (3, `4`), (4, `3`), (5, `2`)) {
        node((x, 0.75), text(size: 7pt, fill: diag-muted)[$r = #r$], stroke: none, inset: 0pt)
      },
      edge(<ly>, <ly>, "->", bend: 135deg, loop-angle: 90deg, stroke: 0.75pt + c_red),
      edge(<l2>, <ly>, "->", stroke: 1.05pt + c_blue),
      edge(<l3>, <l2>, "->", stroke: 1.0pt + c_red),
      edge(<l4>, <l3>, "->", stroke: 1.05pt + c_orange.darken(25%)),
      edge(<l5>, <l4>, "->", stroke: 1.0pt + c_red),
      edge(<lx>, <l5>, "->", stroke: 1.0pt + c_red),
      edge((5.9, 0), <lx>, "->", stroke: 0.8pt + c_blue, label: text(size: 7.5pt, fill: c_blue)[`find`], label-side: right),
    ),
    diag-legend((
      (kind: "line", color: c_red, label: [Small jump ($r[p[u]] < 1.9^(r[u])$)]),
      (kind: "line", color: c_orange.darken(30%), label: [Big jump ($r[p[u]] gt.eq.slant 1.9^(r[u])$)]),
      (kind: "line", color: c_blue, label: [Last edge (to root $Y$)]),
    )),
  )),
) <fig-dsu-logstar-path>

In each operation we have one last edge (highlighted in #text(fill: c_blue)[blue] in @fig-dsu-logstar-path and @fig-dsu-small-jump, corresponding to the #text(fill: c_blue)[blue] $m$ term below).

To classify the other edges, we split them into two groups:
- #text(fill: c_red)[small jumps] (in #text(fill: c_red)[red], corresponding to the #text(fill: c_red)[red] $n$ term below): $r[p[X]] < 1.9^(r[X])$
- #text(fill: c_orange.darken(30%))[big jumps] (in #text(fill: c_orange.darken(30%))[orange], corresponding to the #text(fill: c_orange.darken(30%))[orange] $m dot log^* n$ term below): $r[p[X]] gt.eq.slant 1.9^(r[X])$

Along any single `find` path, the number of big jumps is $Omicron(log^* n)$ (with the iterated logarithm taken in base $1.9$) because $r[X] lt.eq.slant log_2 n$.

Number of small jumps:

#figure(
  kind: image,
  caption: [Rank growth along a find path and across repeated finds during small-jump analysis.],
  diag-panel(
    columns: 2,
    divider: true,
    gutter: 1.8em,
    align-mode: center + horizon,
    diagram(
      mark-scale: 85%,
      spacing: (2.0em, 1.15em),
      diag-tree-node((0, 0), [`Y`], name: <sj0>, size: 1.4em, fill: diag-fill-red, stroke: 0.9pt + c_red),
      diag-tree-node((0, 1), [], name: <sj1>, size: 1.3em),
      diag-tree-node((0, 2), [], name: <sj2>, size: 1.3em),
      diag-tree-node((0, 3), [], name: <sj3>, size: 1.3em),
      diag-tree-node((0, 4), [], name: <sj4>, size: 1.3em),
      diag-tree-node((0, 5), [`X`], name: <sj5>, size: 1.4em, fill: diag-fill-blue, stroke: 0.85pt + c_blue),
      edge(<sj0>, <sj0>, "->", bend: 135deg, loop-angle: 0deg, stroke: 0.75pt + c_red),
      edge(<sj1>, <sj0>, "->", stroke: 0.9pt + c_blue),
      edge(<sj2>, <sj1>, "->"), edge(<sj3>, <sj2>, "->"), edge(<sj4>, <sj3>, "->"), edge(<sj5>, <sj4>, "->"),
      edge((1.2, 5), <sj5>, "->", stroke: 0.8pt + c_blue, label: text(size: 7.5pt, fill: c_blue)[`find`], label-side: right),
    ),
    align(left)[
      Along one `find` path, rank strictly increases ($r[u] < r[p[u]]$):
      #v(0.35em)
      #align(center, box(inset: 2pt, diagram(
        mark-scale: 85%,
        spacing: (2.2em, 1em),
        node((0, 0), [$r[u] = 1$], name: <r1>, shape: shapes.pill, inset: 4.5pt, fill: diag-fill-blue, stroke: 0.8pt + c_blue),
        node((1.65, 0), [$r[p[u]] = 2$], name: <r2>, shape: shapes.pill, inset: 4.5pt, fill: diag-fill-orange, stroke: 0.8pt + c_orange.darken(25%)),
        edge(<r1>, <r2>, "->"),
      )))
      #v(0.2em)
      When compression reparents $X$ to root $Y$ (with $p[X] != Y$), the new parent has $r[Y] > r[p[X]]$, so $r[p[X]]$ strictly increases across repeated `find`s.
    ],
  )
) <fig-dsu-small-jump>

How many small-jump steps can a node $X$ undergo before $X -> p[X]$ becomes a big jump?
- Once $X$ ceases to be a root, $r[X]$ never changes again, while each non-final `find` passing through $X$ reparents $X$ to a root $Y$ with $r[Y] gt.eq.slant r[p[X]] + 1$; thus at most $1.9^(r[X])$ small jumps can involve $X$.
$
  sum_X 1.9^(r[X]) = underbrace(sum_r "cnt"[r] dot 1.9^r, "we group the" X "by rank")
$

When a root reaches rank $r$, its tree has at least $2^r$ nodes, and two distinct nodes of rank $r$ cannot be ancestors of each other (so those $gt.eq.slant 2^r$-sized subtrees are disjoint); hence $"cnt"[r] lt.eq.slant n / 2^r$:

$
  sum_r "cnt"[r] dot 1.9^r lt.eq.slant n dot underbrace(sum (1.9 / 2)^r, = Omicron(1)) = Omicron(n)
$

So:

$
  sum T("find") & lt.eq.slant #text(fill: c_blue)[$m$] + #text(fill: c_orange.darken(30%))[$m dot log^* n$] + #text(fill: c_red)[$n$] \
                & lt.eq.slant Omicron(n log^* n)
$

since $m = n$ by hypothesis.

We have proved that $tilde(T)("find") = Omicron(log^* n)$.

This structure can be modified to compute functions on the tree; this is why it is such an important data structure.
