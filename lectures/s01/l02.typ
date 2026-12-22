#import "/lib/helpers.typ": *

#cite(label("ads-s1-e2"), form: none)

== Data structures

We learned what an algorithm is; now let's tackle the other big part of problem solving in computer science. When algorithms take input --- in order to perform operations on it to get an answer --- it needs to be arranged in a certain way; this way is a data structure (e.g. the array of a sorting algorithm). \ 
Data structures are important. One may say that when solving a problem, the data structure choice comes before the algorithm internals. 

OK, but why? Because data structures are ways to arrange information. The way we arrange the data is going to make some operations easy and some hard. So when you are designing an algorithm, you need to think about what operations you need to do on your data (e.g. access, add, delete elements) because the choice you make will determine your ability to solve your problem efficiently. \ 
To ease this choice, we have categorised data structures into classes; each data structure class has a set of operations that it optimises. To analyse the operations, we analyse their complexity (e.g. in an array, the $"get"$ operation has a complexity of $Omicron(1)$). \ 
This way of analysing the capabilities of data structures is in reality the same as for our previous sorting algorithms, simply because our data structures are themselves implemented using algorithms. 

== Binary heap

- From the data structure class of heaps (priority queue)
- contains a set of elements
- two basic operations
  - $"insert"(x)$
  - $"remove_min"()$

=== Let's try to use simpler data structures to implement those operations

==== Array

We represent the priority queue as `struct ArrayPQ { a: [int], size: int }`:

#grid(
  columns: (1fr, 1fr),
  pseudocode-alg(title: "Insert operation")[
    + fun insert :: A:ArrayPQ -> x:int -> void
      + $A.a_(A."size")$ = x
      + A.size += 1
  ],
  pseudocode-alg(title: "Remove minimum operation")[
    + fun remove_min :: A:ArrayPQ -> int
      + j = 0
      + *for* i = 0..A.size - 1
        + if $A.a_i < A.a_j$
          + j = i
      + swap $A.a_j$ $A.a_(A."size" - 1)$
      + A.size -= 1
      + return $A.a_(A."size")$
  ],
)

==== Sorted array (desc)

We represent the sorted priority queue as `struct SortedPQ { a: [int], size: int }`:

#grid(
  columns: (1fr, 1fr),
  pseudocode-alg(title: "Insert operation")[
    + fun insert :: S:SortedPQ -> x:int -> void
      + $S.a_(S."size")$ = x
      + S.size += 1
      + i = S.size - 1
      + *while* i > 0 && $S.a_i > S.a_(i - 1)$
        + swap $S.a_i$ $S.a_(i - 1)$
        + i -= 1
  ],
  pseudocode-alg(title: "Remove minimum operation")[
    + fun remove_min :: S:SortedPQ -> int
      + S.size -= 1
      + return $S.a_(S."size")$
  ],
)

The two naive implementations have complementary complexities, which is exactly the trade-off a binary heap resolves:

#align(center, table(
  columns: (auto, auto, auto),
  inset: 6pt,
  stroke: 0.5pt + luma(160),
  align: (left, center, center),
  [*Implementation*], [*`insert`*], [*`remove_min`*],
  [Unsorted array], [$Omicron(1)$], [$Omicron(n)$],
  [Sorted array (desc)], [$Omicron(n)$], [$Omicron(1)$],
  [Binary heap (next section)], [$Omicron(log n)$], [$Omicron(log n)$],
))

_Note: both `remove_min` implementations above assume the priority queue is non-empty (no underflow check)._

=== Now let's construct a real binary heap

==== Heap properties and construction

We take a complete binary tree, where each layer is complete except for the last one, which may be partial and filled from the left. We index the tree from left to right and top to bottom --- red in @bin-heap. \ 
In order to get the wanted complexity for our operations, we keep the following property true: for a given element, its children are greater than or equal to it (min-heap) --- blue in @bin-heap.

#let _bheap-tree(show-10: false, hl: none, bad-edge: false, swap-arc: false) = align(center, cetz.canvas({
  import cetz.draw: *
  let pts = (
    (0.0, 0.0),
    (-2.0, -1.1),
    (2.0, -1.1),
    (-3.0, -2.2),
    (-1.0, -2.2),
    (1.0, -2.2),
    (3.0, -2.2),
    (-3.55, -3.3),
    (-2.45, -3.3),
    (-1.55, -3.3),
    (-0.45, -3.3),
  )
  let edges = (
    (0, 1), (0, 2),
    (1, 3), (1, 4),
    (2, 5), (2, 6),
    (3, 7), (3, 8),
    (4, 9),
  )
  if show-10 { edges.push((4, 10)) }
  for (u, v) in edges {
    let (x1, y1) = pts.at(u)
    let (x2, y2) = pts.at(v)
    let is-bad = bad-edge and u == 4 and v == 10
    let col = if is-bad { c_red } else { 0.7pt + black }
    line((x1, y1), (x2, y2), stroke: if is-bad { 1.0pt + c_red } else { col })
    let dx = x2 - x1
    let dy = y2 - y1
    let L = calc.sqrt(dx * dx + dy * dy)
    let mx = (x1 + x2) / 2
    let my = (y1 + y2) / 2
    let is-left = dx < 0
    let (nx, ny) = if is-left { (dy / L, -dx / L) } else { (-dy / L, dx / L) }
    let ang = if is-left { calc.atan2(-dx, dy) } else { calc.atan2(dx, -dy) }
    let sym = if is-bad {
      if is-left { $<$ } else { $>$ }
    } else {
      if is-left { $gt.eq.slant$ } else { $lt.eq.slant$ }
    }
    let sym-col = if is-bad { c_red } else { c_blue }
    content((mx + 0.22 * nx, my + 0.22 * ny), std.rotate(ang, reflow: true, text(size: 7.5pt, fill: sym-col)[#sym]))
  }
  if swap-arc {
    let (x4, y4) = pts.at(4)
    let (x10, y10) = pts.at(10)
    bezier((x4 + 0.27, y4 - 0.05), (x10 + 0.27, y10 + 0.08), (x4 + 0.95, (y4 + y10) / 2), mark: (start: "stealth", end: "stealth", fill: c_red, size: 0.13), stroke: 1.0pt + c_red)
  }
  let n-nodes = if show-10 { 11 } else { 10 }
  for i in range(n-nodes) {
    let (x, y) = pts.at(i)
    let is-hl = hl == i
    circle((x, y), radius: 0.26, fill: if is-hl { diag-fill-red } else { white }, stroke: if is-hl { 1.0pt + c_red } else { 0.8pt + black })
    let is-left-child = i > 0 and calc.rem(i, 2) == 1
    let dx-badge = if is-left-child { -0.3 } else { 0.3 }
    let dy-badge = if swap-arc and i == 10 { -0.3 } else { 0.3 }
    content((x + dx-badge, y + dy-badge), text(size: 7pt, weight: "bold", fill: if is-hl { c_red } else { c_red.darken(10%) })[#i])
  }
}))

#figure(
  caption: [Binary heap layout using ten nodes.],
  _bheap-tree(),
) <bin-heap>

Since the tree is filled left to right and a layer needs to be full to begin filling the next one, the structure of a tree for a given number of nodes is known. \ 
Given a binary tree of $n$ nodes, and using the fact that we know the structure of the tree, we can use an array as a container for our nodes. For the node of index $i$ in the array we have: 
- left child at index $2i + 1$.
- right child at index $2i + 2$.
- its parent at index $floor((i-1) / 2)$.

==== Insertion

In order to insert a new element in the tree: 
- we append it at the end of the array as in @adding-elt. 
- we check if the heap property is satisfied: 
  - if it is, we stop there. 
  - else, we swap the new element with its parent until the property is satisfied as in @swap. 

#figure(
  caption: [Append new node.],
  _bheap-tree(show-10: true, hl: 10, bad-edge: true),
) <adding-elt>

#figure(
  caption: [Swapping new node with parent.],
  _bheap-tree(show-10: true, hl: 4, swap-arc: true),
) <swap>

In @insert, the complexity comes from @sift_up; this operation is called sift up. It takes a node $i$ and swaps it with its parent until it respects the heap property; its complexity is $Omicron(log n)$ because we move up at each iteration. At most, we go from the bottom layer to the first, and since there are at most $log_2 n$ layers in a binary heap, the complexity of sift up is $Omicron(log n)$.

==== Remove minimum

Removing the minimum is done in 2 steps: firstly, we remove the minimum from the heap (i.e. we remove the first element) @remove_min (@rem_min) by swapping the minimum with the last element and popping it from the heap. \
Since the last element becomes the root of the tree, our heap does *not* satisfy the heap property anymore. To solve this problem, we use the sift down operation (@sift_down @rem_min); it makes the parent go down a layer if one or both of its children are smaller than it. If both children are smaller, we swap the parent with the smaller of them. If only one is smaller, we swap it with the parent. The loop runs until the heap property is satisfied. \
Here the complexity is logarithmic for the same reason as in @insert but the complexity comes from the sift down operation instead of sift up (i.e. at most we go from the root to the bottom layer instead of from the bottom layer to the root).  

We represent a binary heap as `struct Heap { a: [int], size: int }` (where `new Heap(capacity: n)` allocates `a = [int; n]` with `size = 0`).

#grid(
  columns: (1fr, 1fr),
  [
    #pseudocode-alg(title: "Heap Insertion")[
      + fun insert :: H:Heap -> x:int -> void
        + $H.a_(H."size") = x$
        + H.size += 1
        + i = H.size - 1
        + #line-label(<sift_up>) *while* i > 0 && $H.a_i < H.a_(floor((i - 1) / 2))$
          + swap $H.a_i$ $H.a_(floor((i - 1) / 2))$
          + i = $floor((i - 1) / 2)$
    ] <insert>
  ],
  [
    #pseudocode-alg(title: "Heap Remove Min")[
      + fun remove_min :: H:Heap -> int
        + #line-label(<remove_min>) swap $H.a_0$ $H.a_(H."size" - 1)$
        + H.size -= 1
        + i = 0
        + #line-label(<sift_down>) *while* $2i + 1 < H."size"$
          + j = 2i + 1
          + if $2i + 2 < H."size"$ && $H.a_(2i + 2) < H.a_j$
            + j = 2i + 2
          + if $H.a_j gt.eq.slant H.a_i$
            + break
          + swap $H.a_i$ $H.a_j$
          + i = j
        + return $H.a_(H."size")$
    ] <rem_min>
  ]
)

_Note: here we have implemented the binary heap using an array, but we could equally do it with a tree structure too._

== Heap-sort

The objective here is to create a sorting algorithm using the heap data structure. 

=== Naive version

Our first version is a really naive one. The idea is simple: given an array $A$ of length $n$, we create a heap $H$ by inserting all the elements of $A$ into it using the insertion function. After that, we remove the minimum of $H$ $n$ times and store it in $A$. 

#pseudocode-alg(title: "Naive Heap Sort")[
  + fun heap_sort_naive :: A:[int] -> void
    + n = $|A|$
    + H = new Heap { a: [int; n], size: 0 }
    + *for* i = 0..n - 1
      + insert H $A_i$
    + *for* i = 0..n - 1
      + $A_i$ = remove_min H
]

Here, our overall complexity is simple to calculate: we do $2n$ operations that have an $Omicron(log n)$ complexity, so our overall complexity is $Omicron(n log n)$. We will not go into further detail because our current implementation has a massive flaw. \ 
This flaw is that we allocate another array of size $n$ to create $H$. This costs us greatly; in order to improve this algorithm, we are going to transform it in a way that makes it in-place. 

=== In-place version

This version is actually what introduced heap-sort @heapsort. Instead of creating a new array, we heapify (transform the array into a max-heap by reversing the heap comparisons) and extract the maximum $n$ times to the end so that the array ends up sorted in ascending order.

#grid(
  columns: (1fr, 1fr),
  [
    #pseudocode-alg(title: "Max-Heap Sift Up")[
      + fun sift_up_max :: A:[int] -> i:int -> void
        + *while* i > 0 && $A_i > A_(floor((i - 1) / 2))$
          + swap $A_i$ $A_(floor((i - 1) / 2))$
          + i = $floor((i - 1) / 2)$
    ]
  ],
  [
    #pseudocode-alg(title: "Max-Heap Sift Down")[
      + fun sift_down_max :: A:[int] -> i:int -> size:int -> void
        + *while* $2i + 1 < "size"$
          + j = 2i + 1
          + if $2i + 2 < "size"$ && $A_(2i + 2) > A_j$
            + j = 2i + 2
          + if $A_j lt.eq.slant A_i$
            + break
          + swap $A_i$ $A_j$
          + i = j
    ]
  ]
)

#pseudocode-alg(title: "Heap Sort using 1 array")[
  + fun heap_sort :: A:[int] -> void
    + n = $|A|$
    + *for* i = 0..n - 1
      + sift_up_max A i
    + *for* i = n - 1 *downto* 1
      + swap $A_0$ $A_i$
      + sift_down_max A 0 i #alg-comment[sift down within heap of size i]
]

In this version we save space and we achieve $Omicron(1)$ memory complexity. Let's calculate our time complexity: 
$
  T("heap_sort") &= n dot T("sift_up_max") + n dot T("swap") + n dot T("sift_down_max") \
                 &= n dot Omicron(log n) + n + n dot Omicron(log n) \
                 &= 2n dot Omicron(log n) + Omicron(n) \
                 &= Omicron(n log n)
$

=== Linear heapify

We can improve further, currently the first `for` loop costs us $Omicron(n log n)$. We can make a linear time heapify @treesort.
Let's decompose why the complexity of this first for-loop is $Omicron(n log n)$ in order to improve it.

#figure(
  caption: [Depth-wise `sift_up` cost per node during top-down heapification.],
  align(center, diagram(
    mark-scale: 55%,
    spacing: (1.55em, 1.9em),
    node((0, -0.82), text(size: 8.5pt, weight: "bold", fill: luma(60))[Top-down (`sift_up` cost)], stroke: none),
    diag-tree-node((0, 0), [], name: <su0>, size: 1.3em, fill: diag-fill-blue, stroke: 0.8pt + c_blue),
    diag-tree-node((-1, 1), [], name: <su1>, size: 1.3em, fill: diag-fill-orange, stroke: 0.8pt + c_orange.darken(25%)),
    diag-tree-node((1, 1), [], name: <su2>, size: 1.3em, fill: diag-fill-orange, stroke: 0.8pt + c_orange.darken(25%)),
    node((0, 2), text(size: 8.5pt)[$dots.v$], stroke: none),
    diag-tree-node((-1.5, 3), [], name: <su3>, size: 1.3em, fill: diag-fill-red, stroke: 0.8pt + c_red),
    diag-tree-node((1.5, 3), [], name: <su4>, size: 1.3em, fill: diag-fill-red, stroke: 0.8pt + c_red),
    edge(<su0>, <su1>, "-", stroke: 0.8pt + c_blue),
    edge(<su0>, <su2>, "-", stroke: 0.8pt + c_blue),
    edge(<su1>, <su3>, "--", stroke: 0.7pt + diag-muted),
    edge(<su2>, <su4>, "--", stroke: 0.7pt + diag-muted),
    node((-2.85, 0), text(size: 8pt, fill: c_blue)[$0$ swaps], stroke: none),
    node((-2.85, 1), text(size: 8pt, fill: c_orange.darken(35%))[$1$ swap], stroke: none),
    node((-2.85, 3), text(size: 8pt, fill: c_red)[$log n$ swaps], stroke: none),
  )),
) <fig-heapify-sift-up>


So assuming that we are at a layer $gamma$, the total number of swaps in `sift_up` at that layer is at most $2^gamma dot gamma$, which gives an upper bound on the total cost:

$
  sum_(gamma=0)^(log n) 2^gamma dot gamma = Theta(n log n)
$

Hence top-down heapification runs in $Omicron(n log n)$ time.

To improve this complexity, we use `sift_down_max` instead of `sift_up_max` in the first for-loop, iterating in reverse from $i = floor(n / 2) - 1$ down to `0` (since leaves already satisfy the heap property), which gives us this situation:

#figure(
  caption: [Depth-wise `sift_down` cost per node during bottom-up heapification.],
  align(center, diagram(
    mark-scale: 55%,
    spacing: (1.55em, 1.9em),
    node((0, -0.82), text(size: 8.5pt, weight: "bold", fill: luma(60))[Bottom-up (`sift_down` cost)], stroke: none),
    diag-tree-node((0, 0), [], name: <sd0>, size: 1.3em, fill: diag-fill-red, stroke: 0.8pt + c_red),
    diag-tree-node((-1, 1), [], name: <sd1>, size: 1.3em, fill: diag-fill-orange, stroke: 0.8pt + c_orange.darken(25%)),
    diag-tree-node((1, 1), [], name: <sd2>, size: 1.3em, fill: diag-fill-orange, stroke: 0.8pt + c_orange.darken(25%)),
    node((0, 2), text(size: 8.5pt)[$dots.v$], stroke: none),
    diag-tree-node((-1.5, 3), [], name: <sd3>, size: 1.3em, fill: diag-fill-blue, stroke: 0.8pt + c_blue),
    diag-tree-node((1.5, 3), [], name: <sd4>, size: 1.3em, fill: diag-fill-blue, stroke: 0.8pt + c_blue),
    edge(<sd0>, <sd1>, "-", stroke: 0.8pt + c_blue),
    edge(<sd0>, <sd2>, "-", stroke: 0.8pt + c_blue),
    edge(<sd1>, <sd3>, "--", stroke: 0.7pt + diag-muted),
    edge(<sd2>, <sd4>, "--", stroke: 0.7pt + diag-muted),
    node((2.95, 0), text(size: 8pt, fill: c_red)[$log n$ swaps], stroke: none),
    node((2.95, 1), text(size: 8pt, fill: c_orange.darken(35%))[$log n - 1$ swaps], stroke: none),
    node((2.95, 3), text(size: 8pt, fill: c_blue)[$0$ swaps (leaves)], stroke: none),
  )),
) <fig-heapify-sift-down>

This brings our overall complexity to:

$
    & sum_(gamma=0)^(log n) 2^gamma dot (log n - gamma) \
  = & sum_(h=0)^(log n) 2^(log n - h) dot h quad #text(fill: luma(110))[$("using" h = log n - gamma, space.med gamma = log n - h)$] \
  = & n dot sum_(h=0)^(log n) h / 2^h \
  = & Omicron(n) quad #text(fill: luma(110))[$("because" sum_(k=0)^infinity k / 2^k = 2)$]
$

This brings our complexity for heap-sort to: 
$
  T("heap_sort") &= Omicron(n) + n dot T("swap") + n dot T("sift_down_max") \
                 &= Omicron(n) + n + n dot Omicron(log n) \
                 &= n dot Omicron(log n) + 2 dot Omicron(n) \
                 &= Omicron(n log n)
$

This gives the same overall asymptotic complexity, but we greatly improved the constant factors. We can improve the constant factor of this sort even further during the extraction `sift_down` phase. Standard `sift_down` needs 2 comparisons per level (one between the two children, and one against the parent), totalling around $2n log_2 n$ comparisons. Wegener's bottom-up heapsort @heapsort-bu instead descends from the root along the larger-child path to a leaf using only 1 comparison per level, and then sifts back up to find the element's final position. Since elements moved from the bottom typically settle near the leaves, this cuts the comparison count to roughly $n log_2 n$, making heap-sort roughly competitive with quick-sort. In a later version of this book, we will try to further improve heap-sort by making it better in terms of cache usage, increasing performance again @cache-in-sort. 
