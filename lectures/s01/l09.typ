#import "/lib/helpers.typ": *

#cite(label("ads-s1-e9"), form: none)

This is a heap that supports more operations than a classical one.

Classical operations are:
- $"add"(x)$
- $"remove_min()"$
New ones are:
- $"merge"(H_1,H_2) ->$ merge two heaps into 1 big one
- $"decrease_key"(x,y) ->$ change the key of node $x$ to $y$; can only be done when $y < x."key"$

For binary heap, we have:
- $"add"(x) -> log n$
- $"remove_min()" -> log n$
- $"decrease_key"(x,y) -> log n$

== Binomial trees

Before going on to the Fibonacci heap, we are going to talk about binomial trees and heaps. This will ease our comprehension when we move on to the Fibonacci heap.

#figure(
  caption: [Binomial trees $B_0, B_1, B_2, B_3$.],
  diag-panel(
    columns: 4,
    divider: true,
    gutter: 1.3em,
    (
      [$B_0$],
      diagram(spacing: (1.5em, 1.45em), diag-tree-node((0, 0), [], size: 1.2em, fill: diag-fill-blue, stroke: 0.9pt + c_blue)),
    ),
    (
      [$B_1$],
      diagram(
        spacing: (1.5em, 1.45em),
        diag-tree-node((0, 0), [], name: <bt1a>, size: 1.2em, fill: diag-fill-blue, stroke: 0.9pt + c_blue),
        diag-tree-node((0, 1), [], name: <bt1b>, size: 1.2em),
        edge(<bt1a>, <bt1b>),
      ),
    ),
    (
      [$B_2$],
      diagram(
        spacing: (1.5em, 1.45em),
        diag-tree-node((0, 0), [], name: <bt2a>, size: 1.2em, fill: diag-fill-blue, stroke: 0.9pt + c_blue),
        diag-tree-node((0, 1), [], name: <bt2b>, size: 1.2em),
        diag-tree-node((0.85, 1), [], name: <bt2c>, size: 1.2em),
        diag-tree-node((0.85, 2), [], name: <bt2d>, size: 1.2em),
        edge(<bt2a>, <bt2b>), edge(<bt2a>, <bt2c>), edge(<bt2c>, <bt2d>),
      ),
    ),
    (
      [$B_3$],
      diagram(
        spacing: (1.75em, 1.45em),
        diag-tree-node((0, 0), [], name: <bt3a>, size: 1.2em, fill: diag-fill-blue, stroke: 0.9pt + c_blue),
        diag-tree-node((0, 1), [], name: <bt3b>, size: 1.2em),
        diag-tree-node((0.9, 1), [], name: <bt3c>, size: 1.2em),
        diag-tree-node((0.9, 2), [], name: <bt3d>, size: 1.2em),
        diag-tree-node((2.0, 1), [], name: <bt3e>, size: 1.2em),
        diag-tree-node((2.0, 2), [], name: <bt3f>, size: 1.2em),
        diag-tree-node((2.9, 2), [], name: <bt3g>, size: 1.2em),
        diag-tree-node((2.9, 3), [], name: <bt3h>, size: 1.2em),
        edge(<bt3a>, <bt3b>), edge(<bt3a>, <bt3c>), edge(<bt3c>, <bt3d>),
        edge(<bt3a>, <bt3e>), edge(<bt3e>, <bt3f>), edge(<bt3e>, <bt3g>), edge(<bt3g>, <bt3h>),
      ),
    ),
  )
) <fig-binom-trees>

#let _binom-tri(cx, cy, w, h, lbl, fill-col: diag-fill-blue, stroke-col: c_blue) = {
  import cetz.draw: *
  line((cx - w / 2, cy - h), (cx + w / 2, cy - h), (cx, cy), close: true, fill: fill-col, stroke: 0.8pt + stroke-col)
  circle((cx, cy), radius: 0.10, fill: white, stroke: 0.85pt + stroke-col)
  content((cx, cy - h * 0.67), text(size: 7.5pt)[#lbl])
}

#figure(
  caption: [Recursive structure of a binomial tree $B_k$.],
  align(center, cetz.canvas({
    import cetz.draw: *
    // Left view: B_k with root attached to B_0..B_{k-1}
    content((1.6, 0.55), text(size: 8.5pt, weight: "bold", fill: c_blue)[$B_k$])
    let sub = ((-0.18, 0.72, 0.72, $B_0$), (0.95, 0.76, 0.92, $B_1$), (2.05, 0.90, 1.15, $B_2$), (3.65, 1.10, 1.35, $B_(k-1)$))
    for (sx, sw, sh, slbl) in sub {
      line((1.6, 0.0), (sx, -0.75), stroke: 0.75pt + black)
      _binom-tri(sx, -0.75, sw, sh, slbl)
    }
    content((2.82, -1.35), text(size: 8.5pt)[$dots.h$])
    circle((1.6, 0.0), radius: 0.14, fill: diag-fill-blue, stroke: 0.9pt + c_blue)

    content((4.85, -0.75), text(size: 10pt)[$=$])

    // Right view: linking two B_{k-1}
    content((6.55, 0.55), text(size: 8.5pt, weight: "bold", fill: c_blue)[$B_k$])
    line((6.0, 0.0), (7.3, -0.75), stroke: 0.75pt + black)
    _binom-tri(6.0, 0.0, 1.05, 1.35, $B_(k-1)$, fill-col: diag-fill-blue, stroke-col: c_blue)
    _binom-tri(7.3, -0.75, 1.05, 1.35, $B_(k-1)$, fill-col: diag-fill-orange, stroke-col: c_orange.darken(25%))
  }))
) <fig-binom-rec>

Number of nodes in $B_k$ is $2^k$.

== Binomial heap

=== Definition

We build a heap on top of binomial trees like we did with binary trees.

Example with $n = 8$:

#figure(
  caption: [Binomial heap of $n = 8$ nodes ($B_3$).],
  align(center, cetz.canvas({
    import cetz.draw: *
    let pts = (
      n1: (0.0, 0.0),
      n2: (0.0, -1.25),
      n3: (1.45, -1.25),
      n4: (1.45, -2.50),
      n5: (3.35, -1.25),
      n6: (3.35, -2.50),
      n7: (4.80, -2.50),
      n8: (4.80, -3.75),
    )
    let edges = (
      ("n1", "n2"),
      ("n1", "n3"),
      ("n3", "n4"),
      ("n1", "n5"),
      ("n5", "n6"),
      ("n5", "n7"),
      ("n7", "n8"),
    )
    for (a, b) in edges {
      let (x1, y1) = pts.at(a)
      let (x2, y2) = pts.at(b)
      line((x1, y1), (x2, y2), stroke: 0.75pt + black)
      let dx = x2 - x1
      let dy = y2 - y1
      let L = calc.sqrt(dx * dx + dy * dy)
      let mx = (x1 + x2) / 2
      let my = (y1 + y2) / 2
      let nx = -dy / L
      let ny = dx / L
      let ang = calc.atan2(dx, -dy)
      content((mx + 0.22 * nx, my + 0.22 * ny), std.rotate(ang, reflow: true, text(size: 7.5pt, fill: c_red)[$lt.eq.slant$]))
    }
    let nodes = (
      ("n1", `1`, true),
      ("n2", `5`, false),
      ("n3", `6`, false),
      ("n4", `8`, false),
      ("n5", `3`, false),
      ("n6", `9`, false),
      ("n7", `10`, false),
      ("n8", `25`, false),
    )
    for (k, lbl, root) in nodes {
      let pos = pts.at(k)
      circle(
        pos,
        radius: 0.29,
        fill: if root { diag-fill-blue } else { white },
        stroke: if root { 0.9pt + c_blue } else { 0.85pt + black },
      )
      content(pos, text(size: 8.5pt)[#lbl])
    }
  }))
) <fig-bheap-8>

But if $n eq.not 2^k$, for example $n = 11$, then we take multiple trees:

#let _bheap-draw(pts, edges, links: (), show-order: false, roots: (), new-nodes: ()) = align(center, cetz.canvas({
  import cetz.draw: *
  for (u, v) in links {
    line(pts.at(u).slice(0, 2), pts.at(v).slice(0, 2), stroke: (paint: diag-muted, dash: "dashed", thickness: 0.75pt))
  }
  for (u, v) in edges {
    let (x1, y1, _) = pts.at(u)
    let (x2, y2, _) = pts.at(v)
    line((x1, y1), (x2, y2), stroke: 0.75pt + black)
    if show-order {
      let dx = x2 - x1
      let dy = y2 - y1
      let L = calc.sqrt(dx * dx + dy * dy)
      let mx = (x1 + x2) / 2
      let my = (y1 + y2) / 2
      let nx = -dy / L
      let ny = dx / L
      let ang = calc.atan2(dx, -dy)
      content((mx + 0.22 * nx, my + 0.22 * ny), std.rotate(ang, reflow: true, text(size: 7.5pt, fill: c_red)[$lt.eq.slant$]))
    }
  }
  for (k, (x, y, lbl)) in pts {
    let fl = if k in new-nodes { diag-fill-red } else if k in roots { diag-fill-blue } else { white }
    let st = if k in new-nodes { 0.95pt + c_red } else if k in roots { 0.9pt + c_blue } else { 0.85pt + black }
    circle((x, y), radius: 0.27, fill: fl, stroke: st)
    content((x, y), text(size: 8.5pt)[#lbl])
  }
}))

#let _bh11-pts = (
  n1: (0.0, 0.0, `1`), n2: (0.0, -1.2, `5`), n3: (1.35, -1.2, `6`), n4: (1.35, -2.4, `8`),
  n5: (3.1, -1.2, `3`), n6: (3.1, -2.4, `9`), n7: (4.45, -2.4, `10`), n8: (4.45, -3.6, `25`),
  n9: (5.4, 0.0, `2`), n10: (5.4, -1.2, `7`),
  n11: (6.7, 0.0, `17`),
)
#let _bh11-edges = (
  ("n1", "n2"), ("n1", "n3"), ("n3", "n4"), ("n1", "n5"), ("n5", "n6"), ("n5", "n7"), ("n7", "n8"),
  ("n9", "n10"),
)
#let _bh11-links = (("n1", "n9"), ("n9", "n11"))

#figure(
  kind: image,
  caption: [Binomial heap of $n = 11$ nodes composed of $B_3, B_1, B_0$.],
  _bheap-draw(_bh11-pts, _bh11-edges, links: _bh11-links, show-order: true, roots: ("n1", "n9", "n11")),
) <fig-bheap-11>

For a given number of elements, the tree structure is always the same, and it is composed of trees from the decomposition in powers of 2 (the minimum number of trees).

Two consequences:
+ All the ranks are different because if 2 trees have the same rank, we can link them into a binomial tree of the next higher rank.
+ number of trees $lt.eq.slant floor(log_2 n) + 1$.

=== Add

We want to add the node $4$ to the binomial heap in @fig-bheap-11. The node $4$ is a binomial tree of rank $0$. What we want to do is to add the node as a tree in our heap.
- if $B_0$ is not already present in our heap, we add it to the heap as $B_0$.
- otherwise, we merge the $B_0$ of our heap and the node we want to add.
  - to do that we take the minimal root and set it as the root of our $B_1$ tree.
  Now, we only have a $B_1$ tree to add to the binomial heap.
- the same process is repeated, if $B_1$ is not already present in our heap, we add it to the heap as $B_1$.
- otherwise, we merge the $B_1$ of our heap and the node we want to add.
  - to do that we take the minimal root and set it as the root of our $B_2$ tree.
  Now, we only have a $B_2$ tree to add to the binomial heap.

We do the same until we merge a $B_k$ that is not in our heap.

Let's see what our example gives us:
- $B_0$ is in our heap, so we merge our node $4$ with the $B_0$ of the heap, we obtain:
  #figure(
    kind: image,
    caption: [Carry step 1: merging $4$ with $B_0$ (17) into $B_1$.],
    _bheap-draw(
      (a4: (0.0, 0.0, `4`), a17: (0.0, -1.15, `17`)),
      (("a4", "a17"),),
      new-nodes: ("a4",),
    ),
  ) <fig-bheap-add-s1>
- $B_1$ is in our heap, so we merge our $B_1$ with the $B_1$ of the heap:
  #figure(
    kind: image,
    caption: [Carry step 2: merging $B_1$ (4, 17) with existing $B_1$ (2, 7) into $B_2$.],
    _bheap-draw(
      (a2: (0.0, 0.0, `2`), a7: (0.0, -1.15, `7`), a4: (1.25, -1.15, `4`), a17: (1.25, -2.3, `17`)),
      (("a2", "a7"), ("a2", "a4"), ("a4", "a17")),
      roots: ("a2",),
      new-nodes: ("a4",),
    ),
  ) <fig-bheap-add-s2>
- $B_2$ is not in our heap so we can add it to the binomial heap and get our resulting heap after adding:

  #figure(
    kind: image,
    caption: [Resulting binomial heap after inserting 4 ($B_3$ and $B_2$).],
    _bheap-draw(
      (
        n1: (0.0, 0.0, `1`), n2: (0.0, -1.2, `5`), n3: (1.35, -1.2, `6`), n4: (1.35, -2.4, `8`),
        n5: (3.1, -1.2, `3`), n6: (3.1, -2.4, `9`), n7: (4.45, -2.4, `10`), n8: (4.45, -3.6, `25`),
        n9: (5.55, 0.0, `2`), n10: (5.55, -1.2, `7`), n11: (6.8, -1.2, `4`), n12: (6.8, -2.4, `17`),
      ),
      (
        ("n1", "n2"), ("n1", "n3"), ("n3", "n4"), ("n1", "n5"), ("n5", "n6"), ("n5", "n7"), ("n7", "n8"),
        ("n9", "n10"), ("n9", "n11"), ("n11", "n12"),
      ),
      links: (("n1", "n9"),),
      roots: ("n1", "n9"),
      new-nodes: ("n11",),
    ),
  ) <fig-bheap-add-end>

Since our addition is based on merging, to have a fast addition, we need to have a fast merge operation.

=== Merge

#figure(
  caption: [Linking two equal-rank binomial trees in $Omicron(1)$ time.],
  align(center, cetz.canvas({
    import cetz.draw: *
    content((0.65, 0.55), text(size: 8.5pt, weight: "bold", fill: c_blue)[$B_(k+1)$])
    line((0.0, 0.0), (1.35, -0.75), stroke: 0.75pt + black)
    _binom-tri(0.0, 0.0, 1.05, 1.35, $B_k$, fill-col: diag-fill-blue, stroke-col: c_blue)
    _binom-tri(1.35, -0.75, 1.05, 1.35, $B_k$, fill-col: diag-fill-orange, stroke-col: c_orange.darken(25%))
  }))
) <fig-bheap-link>

With the blue $B_k$ root less than or equal to the orange $B_k$ root.

This can be done in constant time if we use a good data structure to make our trees.

We represent the children of a node as a linked list. The parent has access to the first and last elements of the linked list (i.e. the first and the last child).

Example for $B_3$:

#figure(
  kind: image,
  caption: [First/last child and doubly-linked sibling pointers for $B_3$.],
  stack(
    dir: ttb,
    spacing: 0.55em,
    align(center, diagram(
      mark-scale: 52%,
      spacing: (2.3em, 1.7em),
      diag-tree-node((0, 0), [`1`], name: <p1>, size: 1.5em, fill: diag-fill-blue, stroke: 0.9pt + c_blue),
      diag-tree-node((0, 1), [`5`], name: <p2>, size: 1.45em),
      diag-tree-node((1.1, 1), [`6`], name: <p3>, size: 1.45em),
      diag-tree-node((1.1, 2), [`8`], name: <p4>, size: 1.45em),
      diag-tree-node((2.6, 1), [`3`], name: <p5>, size: 1.45em),
      diag-tree-node((2.6, 2), [`9`], name: <p6>, size: 1.45em),
      diag-tree-node((3.7, 2), [`10`], name: <p7>, size: 1.45em),
      diag-tree-node((3.7, 3), [`25`], name: <p8>, size: 1.45em),
      edge(<p1>, <p2>, "->", stroke: 0.85pt + c_blue),
      edge(<p1>, <p5>, "->", stroke: 0.85pt + c_blue),
      edge(<p3>, <p4>, "->", bend: -20deg, stroke: 0.85pt + c_blue),
      edge(<p4>, <p3>, "->", bend: -20deg, stroke: (paint: c_red, dash: "dashed", thickness: 0.8pt)),
      edge(<p5>, <p6>, "->", stroke: 0.85pt + c_blue),
      edge(<p5>, <p7>, "->", stroke: 0.85pt + c_blue),
      edge(<p7>, <p8>, "->", stroke: 0.85pt + c_blue),
      edge(<p2>, <p3>, "<->", stroke: 0.8pt + c_orange.darken(25%)),
      edge(<p3>, <p5>, "<->", stroke: 0.8pt + c_orange.darken(25%)),
      edge(<p6>, <p7>, "<->", stroke: 0.8pt + c_orange.darken(25%)),
    )),
    diag-legend((
      (kind: "line", color: c_blue, label: [`child`]),
      (kind: "line", color: c_orange.darken(25%), label: [`next` / `prev` sibling]),
      (kind: "dashed", color: c_red, label: [`parent`]),
    )),
  )
) <fig-bheap-ptrs>

With this representation, we can link two equal-rank trees in constant time simply by attaching the root of the tree with the larger root key to the end of the child list of the tree with the smaller root key.

With this technique that allows us to merge two trees of the same rank in constant time, our merge function will work in $Omicron(log n)$.

Indeed our technique to merge is the same idea as the merge sort:
- We put a pointer on the smallest tree of each heap
- If the size of the tree for both pointers is the same we merge them,
  - We try to put our result in the resulting heap
- Otherwise we take the smallest,
  - We try to put the smallest tree in the result heap
- To add it in the result heap,
  - We check if a tree of the same size is already in the heap,
  - If not we add it at the end of our heap
  - Otherwise, we merge the two and try to add the result to the result heap
  - We repeat that until we are able to place the tree in the heap

// Add schema

With this technique the time complexity of our merge function is $Omicron(m)$ where $m$ is the number of trees in the heaps. And since there are at most $floor(log_2 n) + 1$ trees in a heap, the merging complexity is $Omicron(log n)$.

=== Remove minimum

We scan all $Omicron(log n)$ roots in the heap to find the minimum root, remove it, and collect its children.

All of those children are the roots of binomial trees of distinct ranks ($B_0, B_1, dots.c, B_(k-1)$), so they already form a valid binomial heap (when root lists and child lists use opposite rank orders---e.g. decreasing vs. increasing rank---we reverse the child list to match the root-list ordering). Now we have two binomial heaps: the one just built from the removed root's children, and the remaining trees from the original heap.

We merge the two of them in order to obtain a single binomial heap again.

// Add schema

This puts the complexity of our remove minimum function at $Omicron(log n)$.

=== Decrease key

The idea is to do the same as in the binary heap:
- Change the value
- Sift up to recover the heap property.

== Fibonacci heap

The idea of the Fibonacci heap is to have the same operations as the binomial heap, but with a complexity of $Omicron(1)$ for some of them.

Our goal is:
- $T("add") = Omicron(1)$
- $T("merge") = Omicron(1)$
- $tilde(T)("decrease key") = Omicron(1)$
- $tilde(T)("remove min") = Omicron(log n)$

=== Add

By removing the property that all trees must have different ranks, adding in constant time is a trivial problem.

We just take the element we want to add and add it at the end of the heap as a $B_0$.

#figure(
  caption: [Adding a new element $x$ to a Fibonacci heap root list.],
  align(center, diagram(
    mark-scale: 52%,
    spacing: (2.0em, 1.65em),
    diag-tree-node((0, 0), [], name: <fa1>, size: 1.3em, fill: diag-fill-blue, stroke: 0.85pt + c_blue),
    diag-tree-node((0, 1), [], name: <fa2>, size: 1.3em),
    diag-tree-node((0.9, 1), [], name: <fa3>, size: 1.3em),
    diag-tree-node((0.9, 2), [], name: <fa4>, size: 1.3em),
    edge(<fa1>, <fa2>), edge(<fa1>, <fa3>), edge(<fa3>, <fa4>),
    diag-tree-node((2.0, 0), [], name: <fa5>, size: 1.3em, fill: diag-fill-blue, stroke: 0.85pt + c_blue),
    diag-tree-node((3.15, 0), text(fill: c_red, weight: "bold")[$x$], name: <fax>, size: 1.4em, fill: diag-fill-red, stroke: 0.9pt + c_red),
    edge(<fa1>, <fa5>, "--", stroke: 0.75pt + diag-muted),
    edge(<fa5>, <fax>, "--", stroke: diag-stroke-new),
  ))
) <fig-fib-add>

=== Merge

With our rank property gone, merging has become as easy as adding.

#figure(
  caption: [Concatenating two Fibonacci heap root lists $H_1$ and $H_2$.],
  align(center, diagram(
    mark-scale: 52%,
    spacing: (1.9em, 1.65em),
    diag-tree-node((0, 0), [], name: <fm1>, size: 1.25em, fill: diag-fill-blue, stroke: 0.85pt + c_blue),
    diag-tree-node((0, 1), [], name: <fm2>, size: 1.25em),
    diag-tree-node((0.85, 1), [], name: <fm3>, size: 1.25em),
    diag-tree-node((0.85, 2), [], name: <fm4>, size: 1.25em),
    edge(<fm1>, <fm2>), edge(<fm1>, <fm3>), edge(<fm3>, <fm4>),
    diag-tree-node((1.85, 0), [], name: <fm5>, size: 1.25em, fill: diag-fill-blue, stroke: 0.85pt + c_blue),
    diag-tree-node((1.85, 1), [], name: <fm6>, size: 1.25em),
    edge(<fm1>, <fm5>, "--", stroke: 0.75pt + diag-muted), edge(<fm5>, <fm6>),

    diag-tree-node((3.6, 0), [], name: <fm7>, size: 1.25em, fill: diag-fill-orange, stroke: 0.85pt + c_orange.darken(25%)),
    diag-tree-node((3.6, 1), [], name: <fm8>, size: 1.25em),
    diag-tree-node((4.45, 1), [], name: <fm9>, size: 1.25em),
    diag-tree-node((4.45, 2), [], name: <fm10>, size: 1.25em),
    edge(<fm7>, <fm8>), edge(<fm7>, <fm9>), edge(<fm9>, <fm10>),
    diag-tree-node((5.45, 0), [], name: <fm11>, size: 1.25em, fill: diag-fill-orange, stroke: 0.85pt + c_orange.darken(25%)),
    diag-tree-node((5.45, 1), [], name: <fm12>, size: 1.25em),
    edge(<fm7>, <fm11>, "--", stroke: 0.75pt + diag-muted), edge(<fm11>, <fm12>),

    edge(<fm5>, <fm7>, "--", stroke: diag-stroke-new),
    edge((2.72, -0.55), (2.72, 2.35), "--", stroke: 0.8pt + c_blue),
    node((1.95, -0.65), text(size: 8.5pt, weight: "bold", fill: c_blue)[$H_1$], stroke: none),
    node((3.5, -0.65), text(size: 8.5pt, weight: "bold", fill: c_orange.darken(35%))[$H_2$], stroke: none),
  ))
) <fig-fib-merge>

We then have our merge of complexity $Omicron(1)$.

=== Remove minimum

We need to maintain a pointer to the minimum element:
- When we add, we check if our new element is less than our current minimum
- Same for merging: both heaps have a minimum, and we keep the smaller one.

With this, we can just remove the minimum element. After that, we take each child as a tree and add them to the root list.

Now, to find the new minimum, we need to check each tree in the root list, and there are at most $n$ of them. Since this operation is going to cost us some time, we are going to use it to balance our trees.

Let's take an array listing the rank of trees and if 2 trees have the same rank, we merge them.

From this:

#figure(
  caption: [Fibonacci heap root list with duplicate tree ranks before consolidation.],
  align(center, stack(
    dir: ttb,
    spacing: 0.65em,
    diagram(
      mark-scale: 52%,
      spacing: (2.0em, 1.75em),
      diag-tree-node((-0.6, 0), [], name: <b0a>, size: 1.3em, fill: diag-fill-blue, stroke: 0.85pt + c_blue, badge: [1], badge-color: c_red, badge-pos: "top"),
      diag-tree-node((-0.6, 1), [], name: <b0b>, size: 1.3em),
      edge(<b0a>, <b0b>),

      diag-tree-node((0.65, 0), [], name: <b1a>, size: 1.3em, fill: diag-fill-blue, stroke: 0.85pt + c_blue, badge: [2], badge-color: c_blue, badge-pos: "top"),
      diag-tree-node((0.65, 1), [], name: <b1b>, size: 1.3em),
      diag-tree-node((1.55, 1), [], name: <b1c>, size: 1.3em),
      diag-tree-node((1.55, 2), [], name: <b1d>, size: 1.3em),
      edge(<b1a>, <b1b>), edge(<b1a>, <b1c>), edge(<b1c>, <b1d>),

      diag-tree-node((2.65, 0), [], name: <b2a>, size: 1.3em, fill: diag-fill-blue, stroke: 0.85pt + c_blue, badge: [1], badge-color: c_red, badge-pos: "top"),
      diag-tree-node((2.65, 1), [], name: <b2b>, size: 1.3em),
      edge(<b2a>, <b2b>),

      diag-tree-node((3.6, 0), [], name: <b3a>, size: 1.3em, fill: diag-fill-blue, stroke: 0.85pt + c_blue, badge: [0], badge-color: c_red, badge-pos: "top"),
      diag-tree-node((4.55, 0), [], name: <b4a>, size: 1.3em, fill: diag-fill-blue, stroke: 0.85pt + c_blue, badge: [0], badge-color: c_red, badge-pos: "top"),

      diag-tree-node((5.5, 0), [], name: <b5a>, size: 1.3em, fill: diag-fill-blue, stroke: 0.85pt + c_blue, badge: [1], badge-color: c_red, badge-pos: "top"),
      diag-tree-node((5.5, 1), [], name: <b5b>, size: 1.3em),
      edge(<b5a>, <b5b>),

      diag-tree-node((6.5, 0), [], name: <b6a>, size: 1.3em, fill: diag-fill-blue, stroke: 0.85pt + c_blue, badge: [0], badge-color: c_red, badge-pos: "top"),
      edge(<b0a>, <b1a>, "--"), edge(<b1a>, <b2a>, "--"), edge(<b2a>, <b3a>, "--"),
      edge(<b3a>, <b4a>, "--"), edge(<b4a>, <b5a>, "--"), edge(<b5a>, <b6a>, "--"),
    ),
    diag-legend((
      (kind: "fill", color: diag-fill-blue, label: [Tree root]),
      (kind: "dot", color: c_red, label: [Duplicate rank (to merge)]),
      (kind: "dot", color: c_blue, label: [Initially unique rank]),
    )),
  ))
) <fig-fib-consolidate-before>

We end up with this:

#figure(
  caption: [Consolidated Fibonacci heap with pairwise distinct root ranks.],
  align(center, stack(
    dir: ttb,
    spacing: 0.65em,
    diagram(
      mark-scale: 52%,
      spacing: (2.0em, 1.75em),
      diag-tree-node((0, 0), [], name: <a3a>, size: 1.3em, fill: diag-fill-blue, stroke: 0.9pt + c_blue, badge: [3], badge-color: c_blue, badge-pos: "top"),
      diag-tree-node((0, 1), [], name: <a3b>, size: 1.3em),
      diag-tree-node((0.95, 1), [], name: <a3c>, size: 1.3em),
      diag-tree-node((0.95, 2), [], name: <a3d>, size: 1.3em),
      diag-tree-node((2.0, 1), [], name: <a3e>, size: 1.3em, fill: diag-fill-orange, stroke: 0.85pt + c_orange.darken(25%)),
      diag-tree-node((2.0, 2), [], name: <a3f>, size: 1.3em),
      diag-tree-node((2.85, 2), [], name: <a3g>, size: 1.3em),
      diag-tree-node((2.85, 3), [], name: <a3h>, size: 1.3em),
      edge(<a3a>, <a3b>), edge(<a3a>, <a3c>), edge(<a3c>, <a3d>),
      edge(<a3a>, <a3e>), edge(<a3e>, <a3f>), edge(<a3e>, <a3g>), edge(<a3g>, <a3h>),

      diag-tree-node((4.2, 0), [], name: <a2a>, size: 1.3em, fill: diag-fill-blue, stroke: 0.9pt + c_blue, badge: [2], badge-color: c_blue, badge-pos: "top"),
      diag-tree-node((4.2, 1), [], name: <a2b>, size: 1.3em),
      diag-tree-node((5.15, 1), [], name: <a2c>, size: 1.3em, fill: diag-fill-orange, stroke: 0.85pt + c_orange.darken(25%)),
      diag-tree-node((5.15, 2), [], name: <a2d>, size: 1.3em),
      edge(<a2a>, <a2b>), edge(<a2a>, <a2c>), edge(<a2c>, <a2d>),

      diag-tree-node((6.3, 0), [], name: <a0a>, size: 1.3em, fill: diag-fill-blue, stroke: 0.9pt + c_blue, badge: [0], badge-color: c_blue, badge-pos: "top"),
      edge(<a3a>, <a2a>, "--"), edge(<a2a>, <a0a>, "--"),
    ),
    diag-legend((
      (kind: "fill", color: diag-fill-blue, label: [Consolidated root (distinct rank)]),
      (kind: "fill", color: diag-fill-orange, label: [Linked subtree root]),
    )),
  ))
) <fig-fib-consolidate-after>

// Add transition schema

At the end of this clean up, all the trees have different ranks. With the golden ratio $phi = (1 + sqrt(5)) / 2 tilde.eq 1.618$, the maximum rank in an $n$-node heap is $D(n) lt.eq.slant floor(log_phi n) = Omicron(log n)$ (proved in the Decrease key section below), so there are at most $D(n) + 1 = Omicron(log n)$ trees left, and we can iterate over them to find the new minimum.

The cost of this clean up (plus promoting the $d = Omicron(log n)$ children of the removed minimum) defines the cost of the remove minimum function.

Let the potential function be $Phi eq.def "number of trees"$. Before `remove min`, the heap has $m - d + 1$ trees; after removing the minimum and promoting its $d$ children we scan $m$ trees, and consolidation leaves at most $D(n) + 1$ trees, so $Delta Phi lt.eq.slant (D(n) + 1) - (m - d + 1) = D(n) + d - m$:

$
  tilde(T)("remove min") & = T + Delta Phi \
                         & lt.eq.slant (m + d) + (D(n) + d - m) \
                         & = 2d + D(n) = Omicron(log n)
$

=== Decrease key

When the value of our node breaks the heap property:

#figure(
  caption: [Heap-order violation after decreasing node $X$ to $Y$.],
  align(center, cetz.canvas({
    import cetz.draw: *
    for (ox, lbl, sym, col, fl) in (
      (0.0, $X$, $lt.eq.slant$, c_blue, diag-fill-blue),
      (4.8, $Y$, $>$, c_red, diag-fill-red),
    ) {
      line((ox, 1.1), (ox, 0.0), stroke: if sym == $>$ { 0.95pt + c_red } else { 0.75pt + black })
      content((ox + 0.25, 0.55), std.rotate(90deg, reflow: true, text(size: 8pt, fill: col)[#sym]))
      for cx in (-0.85, 0.0, 0.85) {
        line((ox, 0.0), (ox + cx, -1.05), stroke: 0.75pt + black)
        circle((ox + cx, -1.05), radius: 0.22, fill: white, stroke: 0.8pt + black)
      }
      circle((ox, 1.1), radius: 0.24, fill: white, stroke: 0.85pt + black)
      circle((ox, 0.0), radius: 0.26, fill: fl, stroke: 0.9pt + col)
      content((ox, 0.0), text(size: 8.5pt, weight: "bold")[#lbl])
    }
    line((1.55, 0.0), (3.25, 0.0), mark: (end: "stealth", fill: c_red, size: 0.13), stroke: 0.9pt + c_red)
    content((2.4, 0.28), text(size: 8pt, fill: c_red)[decrease])
  }))
) <fig-fib-decrease-violation>

We have a problem, because the structure of the binomial tree is too rigid to achieve constant amortised time for the decrease key function.

For now, our tree looks like:

#let _fib-rank-row(root-lbl, child-items, marked: false, ellipsis-after: none, note: none) = {
  let root-fill = if marked { diag-fill-orange } else { diag-fill-blue }
  let root-stroke = if marked { 0.9pt + c_orange.darken(25%) } else { 0.9pt + c_blue }
  align(center, diagram(
    mark-scale: 52%,
    spacing: (2.0em, 1.6em),
    diag-tree-node((0, 0), text(size: 8.5pt, weight: "bold")[#root-lbl], name: <fr-root>, size: 1.65em, fill: root-fill, stroke: root-stroke),
    for (i, (x, lbl)) in child-items.enumerate() {
      let nm = std.label("fr-c-" + str(i))
      node((x, 1.15), text(size: 8pt)[#lbl], name: nm, shape: shapes.pill, inset: 4.5pt, fill: white, stroke: 0.8pt + black)
      edge(<fr-root>, nm, "-", stroke: 0.75pt + black)
    },
    if ellipsis-after != none {
      node((ellipsis-after, 1.15), text(size: 9pt, fill: diag-muted)[$dots.h$], stroke: none)
    },
    if note != none {
      let last = std.label("fr-c-" + str(child-items.len() - 1))
      node((3.15, 1.15), text(size: 7.5pt, fill: c_blue, note), name: <fr-note>, stroke: none)
      edge(<fr-note>, last, "->", stroke: 0.8pt + c_blue)
    },
  ))
}

#figure(
  caption: [Strict child-rank invariant of a binomial tree of rank $K$.],
  _fib-rank-row($K$, ((-1.4, $0$), (-0.4, $1$), (1.5, $K - 1$)), ellipsis-after: 0.55),
) <fig-fib-rank-strict>

Let's change the tree structure to:

#figure(
  caption: [Relaxed Fibonacci tree child ranks for an unmarked node $K$.],
  _fib-rank-row($K$, ((-1.55, $gt.eq.slant 0$), (-0.45, $gt.eq.slant 1$), (1.65, $gt.eq.slant K - 1$)), ellipsis-after: 0.6),
) <fig-fib-rank-relaxed>

and

#figure(
  caption: [Marked node $K^*$ having lost one child.],
  _fib-rank-row($K^*$, ((-1.55, $gt.eq.slant 0$), (-0.45, $gt.eq.slant 1$), (1.65, $gt.eq.slant K - 2$)), marked: true, ellipsis-after: 0.6),
) <fig-fib-rank-marked>

$K^*$ is a tree of rank $K$ that has one child fewer.

#figure(
  caption: [Comparison between an unmarked rank-$2$ tree and a marked rank-$3^*$ tree.],
  diag-panel(
    columns: 2,
    divider: true,
    gutter: 2.0em,
    ([Rank $2$ (unmarked)], _fib-rank-row($2$, ((-0.75, $gt.eq.slant 0$), (0.75, $gt.eq.slant 1$)))),
    ([Rank $3^*$ (marked)], _fib-rank-row($3^*$, ((-0.75, $gt.eq.slant 0$), (0.75, $gt.eq.slant 1$)), marked: true)),
  )
) <fig-fib-2-vs-3star>

The difference between those two trees is that $3^*$ is of rank $3$ and not $2$.

#figure(
  caption: [Rank constraint on the children of a rank-4 Fibonacci tree node.],
  _fib-rank-row($4$, ((-1.65, $gt.eq.slant 0$), (-0.55, $gt.eq.slant 1$), (0.55, $gt.eq.slant 2$), (1.65, $gt.eq.slant 3$)), note: [here we can \ put $3^*$ but \ not $2$]),
) <fig-fib-rank4-rule>

This is a valid Fibonacci tree:

#figure(
  caption: [Example of a valid Fibonacci tree (node labels show ranks, not keys; orange `*` nodes are marked).],
  align(center, diagram(
    mark-scale: 52%,
    spacing: (2.0em, 1.55em),
    diag-tree-node((0.3, 0), [`4`], name: <vt4>, size: 1.55em, fill: diag-fill-blue, stroke: 0.9pt + c_blue),
    diag-tree-node((-2.3, 1.15), [`0`], name: <vt0>, size: 1.45em),
    diag-tree-node((-1.2, 1.15), [`1*`], name: <vt1>, size: 1.45em, fill: diag-fill-orange, stroke: 0.85pt + c_orange.darken(25%)),
    diag-tree-node((0.3, 1.15), [`2`], name: <vt2>, size: 1.45em),
    diag-tree-node((2.35, 1.15), [`3*`], name: <vt3>, size: 1.45em, fill: diag-fill-orange, stroke: 0.85pt + c_orange.darken(25%)),
    diag-tree-node((-0.2, 2.25), [`1`], name: <vt2a>, size: 1.35em),
    diag-tree-node((0.8, 2.25), [`1*`], name: <vt2b>, size: 1.35em, fill: diag-fill-orange, stroke: 0.85pt + c_orange.darken(25%)),
    diag-tree-node((-0.2, 3.25), [`0`], name: <vt2ac>, size: 1.3em),
    diag-tree-node((1.85, 2.25), [`1*`], name: <vt3a>, size: 1.35em, fill: diag-fill-orange, stroke: 0.85pt + c_orange.darken(25%)),
    diag-tree-node((2.85, 2.25), [`1`], name: <vt3b>, size: 1.35em),
    diag-tree-node((2.85, 3.25), [`0`], name: <vt3bc>, size: 1.3em),
    edge(<vt4>, <vt0>), edge(<vt4>, <vt1>), edge(<vt4>, <vt2>), edge(<vt4>, <vt3>),
    edge(<vt2>, <vt2a>), edge(<vt2>, <vt2b>), edge(<vt2a>, <vt2ac>),
    edge(<vt3>, <vt3a>), edge(<vt3>, <vt3b>), edge(<vt3b>, <vt3bc>),
    edge((3.7, 1.15), <vt3>, "->", stroke: 0.8pt + c_blue),
    node((4.85, 1.15), text(size: 7.5pt, fill: c_blue)[here we can put $3^*$ \ (lost 1 child), not $2$], stroke: none),
  ))
) <fig-fib-valid-tree>

The rank $K$ of any tree in an $n$-node Fibonacci heap satisfies $K lt.eq.slant floor(log_phi n) = Omicron(log n)$ (where $phi = (1 + sqrt(5)) / 2$).

*Proof:* Let $S(K)$ be the minimum number of nodes in a valid subtree whose root has rank $K$ (possibly marked $K^*$), and $R(K)$ the minimum number of nodes in an unmarked rank-$K$ tree (such as any root tree).
- With Fibonacci numbers $F_0 = 0, F_1 = 1, F_2 = 1, dots.c$: a rank-$0$ node has size $S(0) = 1 = F_1$, a rank-$1$ subtree (possibly $1^*$) has $S(1) gt.eq.slant 1 = F_2$, and for $K gt.eq.slant 2$, even if marked ($K^*$), the node retains $K - 1$ children of ranks at least $0, 1, dots.c, K - 2$, giving:
$
  S(K) gt.eq.slant 1 + sum_(i=0)^(K-2) S(i) gt.eq.slant 1 + sum_(j=1)^(K-1) F_j = F_(K+1)
$
- Since a tree root is never marked, it keeps all $K$ children of ranks at least $0, 1, dots.c, K - 1$:
$
  R(K) gt.eq.slant 1 + sum_(i=0)^(K-1) S(i) gt.eq.slant 1 + sum_(j=1)^K F_j = F_(K+2)
$
- By induction on $K$ using $phi^2 = phi + 1$ (base cases $F_2 = 1 = phi^0$ and $F_3 = 2 > phi^1$), $F_(K+2) gt.eq.slant phi^K$ for all $K gt.eq.slant 0$.
Therefore $n gt.eq.slant R(K) gt.eq.slant phi^K$, which gives $K lt.eq.slant floor(log_phi n) = Omicron(log n)$. $qed$

How do we decrease the key:
- If our new element $X$ is less than its parent $A$, we cut the subtree of root $X$, unmark $X$ if marked, and move it to the root list (updating the `min` pointer if needed). If $A$ is not a root and was unmarked, we mark $A$ and stop.
- If $A$ was already marked, we cannot remove 1 more of its children, so we also cut $A$ (unmarking it) and move it to the root list, then cascade up to $A$'s parent.

We repeat until the parent is unmarked (and mark it if it is not a root) or we reach a root (roots are never marked).

For the marked nodes we moved to the root during the cascade, their rank goes from $K^*$ to $K - 2$: having lost a second child, only $K - 2$ children remain, which is exactly what an unmarked rank-$(K - 2)$ root requires. (The first cut node $X$ itself, if it was marked, goes from $K^*$ to $K - 1$ since it keeps its $K - 1$ children.)

$
  tilde(T) = underbrace(T, = "number of moved marked nodes" + 1 ("for" X) \ = H + 1) + Delta Phi
$

Let's redefine $Phi$ for it to be enough for all our operations.

$
  Phi eq.def & underbrace("number of trees", #text(fill: c_blue)[from remove min]) + 2 dot "number of marked nodes"
$

$
  tilde(T)("decrease key") & lt.eq.slant (H+1) + (H + 1 - 2H + 2) \
                           & = (H + 1) + (3 - H) \
                           & = 4 = Omicron(1)
$

We decrease keys in $Omicron(1)$ amortised time.

That's it---we have our Fibonacci heap with the desired complexity for each operation.

_Note: Despite these optimal amortised bounds, Fibonacci heaps have large constant factors, high pointer and memory overhead, and poor cache locality compared to binary or $d$-ary heaps, making them mostly impractical in real-world code outside specialised cases._
