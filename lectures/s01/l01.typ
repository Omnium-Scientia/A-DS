#import "/lib/helpers.typ": *

#cite(label("ads-s1-e1"), form: none)

== What is an algorithm?

An algorithm is a formalised way to solve a problem. Taking input parameters of the problem (e.g. position, temperature), it outputs the solution to it (e.g. next move, energy needed).

#figure(
  caption: [High-level model of an algorithm.],
  align(center, diagram(
    mark-scale: 52%,
    spacing: (2.2em, 1.4em),
    node((0, 0), [Input data], name: <I>, shape: shapes.rect, inset: 6pt, stroke: 0.65pt + black, fill: white),
    node((1.35, 0), [Algorithm], name: <A>, shape: shapes.rect, inset: 6pt, stroke: 0.65pt + black, fill: white),
    node((2.7, 0), [Output data], name: <O>, shape: shapes.rect, inset: 6pt, stroke: 0.65pt + black, fill: white),
    edge(<I>, <A>, "->", stroke: 0.75pt + black),
    edge(<A>, <O>, "->", stroke: 0.75pt + black),
  )),
) <fig-alg-io>

For example, given an array $(A_i | i in bracket.stroked.l 0, n - 1 bracket.stroked.r)$ we can use @array-sum to compute $sum_(i) A_i$.

#pseudocode-alg(title: [Sum of an array])[
  + fun array_sum :: A:[int] -> int
    + n = $|A|$
    + s = 0
    + *for* i = 0..n - 1
      + s += $A_i$
    + return s
] <array-sum>


== Time complexity

We denote the time complexity function as $T$ taking in parameter the size / value of the parameters (e.g. for @array-sum, we want to compute $T(n)$ where $n$ is the size of the inputted array). \
The unit of the complexity is the _number of operations_. To know how to calculate the number of operations, we need a computational model (i.e. a mathematical abstraction that is a simplified version of our processor).

=== Random Access Machine Model

In the Random Access Machine (RAM) model, our memory is a big array of size $M$ ($(A_i | i in bracket.stroked.l 0, M - 1 bracket.stroked.r)$). We can access an element $A_i$ of the memory in constant time (which is not the case of all computational models).

If we take back @array-sum, we have:
- 1 operation to instantiate $s$.
- $n$ iterations of the *for* loop with:
  - 2 operations for: increment $i$ and compare it to $n$.
  - 3 operations for: adding $A_i$ to $s$.
- 1 operation to return $s$.

In the end, we have: $ T(n) = 2 + 5n $

== Big-O notation

=== Big-$Omicron$

$
       & f(n) = Omicron(g(n)) \
  <==> & exists n_0 in NN, exists c in RR_+^* mid(|) forall n gt.eq.slant n_0, quad f(n) lt.eq.slant c dot g(n)
$

Let's prove that for @array-sum, $T(n) = Omicron(n)$. We use the previous definition with $f(n) = T(n)$ and $g(n) = n$. \ With $n_0 = 2$ and $c = 6$, for all $n gt.eq.slant 2$ we have $2 lt.eq.slant n$, hence $f(n) = 2 + 5n lt.eq.slant n + 5n = 6n = 6 dot g(n)$ (e.g. $f(2) = 12 lt.eq.slant 6 dot g(2) = 12$).

The $Omicron(.)$ represents an asymptotic upper bound. This means that if a function $f$ is $Omicron(g)$ bounded, we can be certain that $f$ does not grow faster than $g$. \
This is generally the bound we aim to establish when analysing algorithms, as it provides a guarantee of our worst-case performance for large size input. It is often the simplest bound to prove because it only requires the dominant term that limits the growth rate. \
In other words, proving $Omicron$ is sufficient to show that we are fast enough.

=== Big-$Omega$

$
       & f(n) = Omega(g(n)) \
  <==> & exists n_0 in NN, exists c in RR_+^* mid(|) forall n gt.eq.slant n_0, quad f(n) gt.eq.slant c dot g(n)
$

Let's prove that for @array-sum, $T(n) = Omega(n)$. We use the previous definition with $f(n) = T(n)$ and $g(n) = n$. \ With $n_0 = 1$ and $c = 1$, for all $n gt.eq.slant 1$ we have $f(n) = 2 + 5n gt.eq.slant n = 1 dot g(n)$ (e.g. $f(1) = 7 gt.eq.slant g(1) = 1$).

The $Omega(.)$ represents an asymptotic lower bound. This means that if a function $f$ is $Omega(g)$ bounded, we can be certain that $f$ grows at least as fast as $g$. \
This is generally used when we want to prove that a problem requires a minimum amount of computational resources. \
In other words, proving $Omega$ is useful to show that we cannot be faster than $g$.

=== Big-$Theta$

This represents a tight bound, meaning that our function $f$ is bounded above and below by the same growth rate $g$. Formally:

$
  & f(n) = Theta(g(n)) \
  <==> & exists n_0 in NN, exists c_1, c_2 in RR_+^* mid(|) forall n gt.eq.slant n_0, quad c_1 dot g(n) lt.eq.slant f(n) lt.eq.slant c_2 dot g(n) \
  <==> & f(n) = Omicron(g(n)) and f(n) = Omega(g(n))
$

For @array-sum, we proved both bounds, so we have $T(n) = Theta(n)$.

Here, $f$ grows precisely the same way as $g$ ignoring constant factors. This is the bound we try to prove when we invent a new algorithm to show that the bound is tight.

=== Common time complexities <common-compl>

#grid(
  columns: (1fr, 1fr, 1fr),
  column-gutter: 0pt,
  pseudocode-alg-nt(title: [For loop ($Omicron(n)$)])[
    - *for* i = 0..n - 1
  ],
  pseudocode-alg-nt(title: [For loop ($Omicron(n^2)$)])[
    - *for* i = 0..n - 1
      - *for* j = 0..n - 1
  ],
  pseudocode-alg-nt(title: [For loop ($Omicron(n^2)$)])[
    - *for* i = 0..n - 1
      - *for* j = 0..i
  ],
)

For loops are trivial; while loops can be trickier:

#grid(
  columns: (1fr, 1fr),
  column-gutter: 0pt,
  pseudocode-alg-nt(title: [While loop ($Omicron(sqrt(n))$)])[
    - i = 1
    - *while* $i^2 lt.eq.slant n$
      - i += 1
  ],
  pseudocode-alg-nt(title: [While loop ($Omicron(log_2 n) = Omicron(log n)$)])[
    - i = 1
    - *while* i $lt.eq.slant$ n
      - i \*= 2
  ],
)

_Constants do not affect asymptotic time_.

== Recursive algorithms

A recursive function $f$ is a function that calls itself; to compute its complexity like we did for @array-sum, we need to calculate 2 things:
- the number of operations in one $f$ (the same way we did for @array-sum).
- the number of times a call to $f$ is made.

=== Examples

#let call_tree_note = [
  A *calling tree* (also known as a *call tree* or *recursion tree*) is a graph/tree where nodes represent individual function invocations. Edges are directed from the caller to the callee. In recursive algorithms, the total node count reflects the algorithm's time complexity, provided each call performs $Omicron(1)$ non-recursive work; it is also useful to calculate memory usage and call stack size. For more info see @call-tree.
]

#grid(
  columns: (40%, 1fr),
  row-gutter: 10pt,
  align: horizon,
  pseudocode-alg-nt(title: "Example 1")[
    - fun m :: n:int -> void
      - if n == 0
        - return
      - m (n - 1)
  ],
  [
    Here, we execute a constant number of operations each time we call $m$ (check if $n = 0$ and call $m$ decrementing $n$), and we make $n + 1$ calls to $m$ in total ($n$ recursive calls plus the base case $m(0)$). Therefore, the complexity of $m$ is $Omicron(n)$.
  ],

  pseudocode-alg-nt(title: "Example 2")[
    - fun h :: n:int -> void
      - if n == 0
        - return
      - h $floor(n \/ 2)$
  ],
  [
    In this example, we do the same constant number of operations in each call to $h$ as with $m$. But we call:

    #align(center, diagram(
      $
        h(n) edge(->, shift: #0pt) & h(n / 2) edge(->, shift: #0pt) & h(n / 4) edge(->, shift: #0pt) & dots.c edge(->, shift: #0pt) & h(0)
      $,
    ))

    which makes $floor(log_2 n) + 1$ recursive calls ($floor(log_2 n) + 2$ calls in total). Overall, the complexity of $h$ is $Omicron(log n)$.
  ],

  pseudocode-alg-nt(title: "Example 3")[
    - fun h :: n:int -> void
      - if n == 0
        - return
      - h $floor(n \/ 2)$
      - h $floor(n \/ 2)$
  ],
  [
    Again, we have the same constant number of operations inside $h$, but instead of making one recursive call, we do two of them. The calling tree#footnote(call_tree_note) of the function (@call-2) allows us to compute the number of calls to $h$ by counting its number of nodes. Therefore, our function complexity is the bound on the number of nodes. \
    We call the total number of nodes $c$. The tree is not necessarily perfect (because of the floors in $floor(n \/ 2)$), so we upper-bound $c$ by the node count of a perfect tree of height $H$:
    $
      c lt.eq.slant 1 + 2 + 4 + dots.h + 2^H quad "where" H = "tree height"
    $
    In our case, $h(1)$ sits at depth $log_2 n$ and the base-case leaves $h(0)$ sit at depth $H = log_2 n + 1$ (more generally, $H = floor(log_2 n) + 1$). The time complexity of $h$ is:
    $ T(h(n)) = Omicron(2^(log_2 n + 1)) = Omicron(n) $
  ],

  pseudocode-alg-nt(title: "Example 4")[
    - fun h :: n:int -> void
      - if n == 0
        - return
      - h $floor(n \/ 2)$
      - h $floor(n \/ 2)$
      - h $floor(n \/ 2)$
  ],
  [
    We use the same technique as before, graphing the calling tree (@call-3). \
    The height of the tree is the same ($H = log_2 n + 1$), but the total number of calls will now be $Omicron(3^H)$ because we make three recursive calls to $h$.

    The time complexity for this new $h$ is:
    $
      T(h(n)) = Omicron(3^(log_2 n + 1)) = Omicron(n^(log_2 3)) tilde.eq Omicron(n^1.585)
    $
  ],
)

#figure(
  caption: [Calling tree making two recursive calls.],
  align(center, diagram(
    mark-scale: 50%,
    spacing: (1.65em, 2.15em),
    node(
      (0, 0),
      box(inset: (x: 7pt, y: 5pt), text(size: 8.5pt)[$h(n)$]),
      name: <N>,
      shape: shapes.rect,
      corner-radius: 6pt,
      inset: 0pt,
      fill: diag-fill-blue,
      stroke: 0.8pt + c_blue,
    ),
    for (nm, x, lbl) in ((<H>, -2.0, $h(n/2)$), (<I>, 2.0, $h(n/2)$)) {
      node(
        (x, 1),
        box(inset: (x: 7pt, y: 5pt), text(size: 8.5pt)[#lbl]),
        name: nm,
        shape: shapes.rect,
        corner-radius: 6pt,
        inset: 0pt,
        fill: diag-fill-blue,
        stroke: 0.75pt + c_blue,
      )
      edge(<N>, nm, "->", stroke: 0.75pt + black)
    },
    for (pnm, nm, x) in ((<H>, <Q>, -3.0), (<H>, <R>, -1.0), (<I>, <S>, 1.0), (<I>, <T>, 3.0)) {
      node(
        (x, 2),
        box(inset: (x: 7pt, y: 5pt), text(size: 8pt)[$h(n/4)$]),
        name: nm,
        shape: shapes.rect,
        corner-radius: 6pt,
        inset: 0pt,
        fill: diag-fill-blue,
        stroke: 0.75pt + c_blue,
      )
      edge(pnm, nm, "->", stroke: 0.75pt + black)
    },
    for (gi, (pnm, xs)) in (
      (<Q>, (-3.45, -2.55)),
      (<R>, (-1.45, -0.55)),
      (<S>, (0.55, 1.45)),
      (<T>, (2.55, 3.45)),
    ).enumerate() {
      for (k, x) in xs.enumerate() {
        let nm = std.label("c2l-" + str(gi) + "-" + str(k))
        node(
          (x, 3.1),
          box(inset: (x: 5.5pt, y: 3.5pt), text(size: 7.5pt)[$h(0)$]),
          name: nm,
          shape: shapes.rect,
          corner-radius: 6pt,
          inset: 0pt,
          fill: diag-fill-orange,
          stroke: 0.7pt + c_orange.darken(25%),
        )
        edge(pnm, nm, "--", stroke: 0.7pt + diag-muted)
      }
    },
    node((-4.6, 0), text(size: 8pt, fill: luma(45))[$1$ call], stroke: none),
    node((-4.6, 1), text(size: 8pt, fill: luma(45))[$2$ calls], stroke: none),
    node((-4.6, 2), text(size: 8pt, fill: luma(45))[$4$ calls], name: <c2c4>, stroke: none),
    node((-4.6, 3.1), text(size: 8pt, fill: luma(45))[$2^H$ calls], name: <c2ch>, stroke: none),
    edge(<c2c4>, <c2ch>, "--", stroke: 0.7pt + luma(90)),
    edge(
      (4.45, 0),
      (4.45, 3.1),
      "<->",
      stroke: 0.8pt + luma(80),
      label: text(size: 8.5pt, fill: luma(45))[$H = log_2 n + 1$],
      label-side: left,
    ),
  )),
) <call-2>

#figure(
  caption: [Calling tree making three recursive calls.],
  layout(avail => {
    let body = diagram(
      mark-scale: 48%,
      spacing: (1.65em, 2.25em),
      node(
        (0, 0),
        box(inset: (x: 7pt, y: 5pt), text(size: 8.5pt)[$h(n)$]),
        name: <N3>,
        shape: shapes.rect,
        corner-radius: 6pt,
        inset: 0pt,
        fill: diag-fill-blue,
        stroke: 0.8pt + c_blue,
      ),
      for (nm, x) in ((<H3>, -4.0), (<I3>, 0.0), (<G3>, 4.0)) {
        node(
          (x, 1),
          box(inset: (x: 7pt, y: 5pt), text(size: 8pt)[$h(n/2)$]),
          name: nm,
          shape: shapes.rect,
          corner-radius: 6pt,
          inset: 0pt,
          fill: diag-fill-blue,
          stroke: 0.75pt + c_blue,
        )
        edge(<N3>, nm, "->", stroke: 0.75pt + black)
      },
      for (pi, (pnm, px)) in ((<H3>, -4.0), (<I3>, 0.0), (<G3>, 4.0)).enumerate() {
        for (ci, dx) in (-1.33, 0.0, 1.33).enumerate() {
          let x = px + dx
          let cnm = std.label("c3m-" + str(pi) + "-" + str(ci))
          node(
            (x, 2),
            box(inset: (x: 7pt, y: 5pt), text(size: 8pt)[$h(n/4)$]),
            name: cnm,
            shape: shapes.rect,
            corner-radius: 6pt,
            inset: 0pt,
            fill: diag-fill-blue,
            stroke: 0.75pt + c_blue,
          )
          edge(pnm, cnm, "->", stroke: 0.7pt + black)
          for ldx in (-0.32, 0.0, 0.32) {
            edge(cnm, (x + ldx, 2.72), "--", stroke: 0.65pt + diag-muted)
          }
          node((x, 2.88), text(size: 7pt, fill: diag-muted)[$dots.v$], stroke: none, inset: 0pt)
        }
      },
      node(
        (0, 3.38),
        box(inset: (x: 12pt, y: 4pt), text(size: 8pt, fill: c_orange.darken(40%))[$h(0), med h(0), med dots.h, med h(0) quad (3^H "base-case calls")$]),
        shape: shapes.rect,
        corner-radius: 6pt,
        inset: 0pt,
        fill: diag-fill-orange,
        stroke: 0.65pt + c_orange.darken(25%),
      ),
      edge(
        (6.3, 0),
        (6.3, 3.38),
        "<->",
        stroke: 0.8pt + luma(80),
        label: text(size: 8.5pt, fill: luma(45))[$H = log_2 n + 1$],
        label-side: left,
      ),
    )
    let b = box(width: auto, body)
    let m = measure(b)
    let s = if m.width > avail.width and m.width > 0pt { avail.width / m.width } else { 1 }
    align(center, scale(x: s * 100%, y: s * 100%, reflow: true, b))
  }),
) <call-3>

== Sorting

#let in_place = [
  An algorithm is considered in-place if it transforms its input using a constant amount of auxiliary space. In the context of sorting, this means the algorithm reorganises the elements within the original array $A$ rather than allocating and returning a new array $B$. This approach allows better memory performance and avoids some performance costs associated with dynamic memory allocations.
]

A sorting algorithm is an algorithm that takes an array $A$ of sortable elements (e.g. numbers, strings) as input and outputs an array $B$ of the same elements but in sorted order. _We can also make a sorting algorithm that sorts elements in-place#footnote(in_place)._ In our examples, the arrays are of length $n$ and contain integers for simplicity.

=== Insertion sort

Insertion sort is the first sort algorithm we learn largely because it is intuitive; it is analogous to what we do when we sort cards while playing card games. It is an in-place sorting algorithm.

==== Algorithm

The principle is easy: to insert the element initially at $A_i$, we track its position $j$ (starting at $j = i$) and swap $A_j$ with $A_(j-1)$ while $j > 0$ and $A_j < A_(j-1)$. \ Let's schematise the insertion sort with the array $A[3,1,4,2]$.

#grid(
  columns: (40%, 1fr),
  row-gutter: 10pt,
  align: horizon,
  [#figure(
    caption: [Insertion sort for $A[3,1,4,2]$],
    align(center, diagram(
      mark-scale: 48%,
      spacing: (1.9em, 1.55em),
      for (ry, sorted-cnt, vals) in (
        (0, 1, (3, 1, 4, 2)),
        (1, 2, (1, 3, 4, 2)),
        (2, 3, (1, 3, 4, 2)),
        (3, 4, (1, 2, 3, 4)),
      ) {
        for (cx, v) in vals.enumerate() {
          let is-sorted = cx < sorted-cnt
          node(
            (cx, ry),
            text(size: 8.5pt)[$#v$],
            name: std.label("ins-" + str(ry) + "-" + str(cx)),
            shape: shapes.rect,
            width: 1.65em,
            height: 1.45em,
            corner-radius: 1.5pt,
            fill: if is-sorted { diag-fill-blue } else { diag-fill-red },
            stroke: if is-sorted { 0.8pt + c_blue } else { 0.75pt + c_red },
          )
        }
      },
      edge(<ins-0-1>, <ins-0-0>, "<->", bend: 55deg, stroke: 0.75pt + c_red),
      edge((2, 1.52), <ins-1-2>, "->", stroke: 0.75pt + c_blue),
      edge(<ins-2-3>, <ins-2-2>, "<->", bend: 55deg, stroke: 0.75pt + c_red),
      edge(<ins-2-2>, <ins-2-1>, "<->", bend: 55deg, stroke: 0.75pt + c_red),
    )),
  ) <fig-insertion-sort>],
  [
    #pseudocode-alg(title: "Insertion sort")[
      + fun insertion_sort :: A:[int] -> void
        + n = $|A|$
        + #line-label(<for-insert>) *for* i = 1..n - 1
          + j = i
          + #line-label(<while-insert>) *while* j > 0 && $A_j < A_(j - 1)$
            + swap $A_j$ $A_(j - 1)$
            + j -= 1
        + return
    ] <insert-sort>
  ],
)

Let's prove that this algorithm is correct using a *for-loop* invariant on @for-insert. To do that, we have to prove that after iteration $i$ of @for-insert, the array $A$ is sorted from index $0$ to $i$ (i.e. $A_(0:i)$ is sorted). \
Using induction:
- Before the first iteration, the slice of $A$ from index $0$ to $0$ is sorted.
- At the $i^"th"$ iteration, we have $A_(0:i-1)$ sorted. We swap $A_j$ leftward until $j = 0$ or $A_j gt.eq.slant A_(j-1)$, while any element moved past satisfies $A_j < A_(j+1)$ (when $j < i$). Thus $A_(j-1) lt.eq.slant A_j$ (if $j > 0$) and $A_j < A_(j+1)$ (if $j < i$), so $A_(0:i)$ is sorted.
- When we have iterated over all the $n$ elements of $A$, we have sorted the entire array.

==== Complexity

Now, let's calculate the algorithm complexity. What is tricky here is that the complexity may vary from one input to another.

===== Best case

The best case complexity of insertion sort is when the array is already sorted. Indeed, we do not enter the while-loop so we have a constant number of operations per iteration of @for-insert, giving a complexity of $Omicron(n)$.

===== Worst case

The worst case of execution is when the array is sorted in reverse order of the way we want to sort it (i.e. sorted in decreasing order for @insert-sort). In this case, we iterate over @while-insert all the way down until $j = 0$ each time. So the complexity is $Omicron(n^2)$. \
Without assumption or specific understanding of input, we always take the worst case complexity for the study of algorithms.

==== Usefulness

Since the overhead (i.e. the constant value in front of $n^2$ inside $T("insertion_sort"(n))$) is smaller than in algorithms with better asymptotic complexity, it is faster for small input sizes (up until $n tilde.eq 2^5 "or" 2^6$). \
This is why algorithms in standard libraries generally use hybrid algorithms that use an algorithm with better asymptotic complexity --- such as merge sort#footnote[see @merge-sort] or quick-sort#footnote[see @quick-sort] --- when input is large and switch to insertion sort when input is small enough.

It is also useful when you know you are in a case where the array is almost sorted. Here the algorithm will be really fast.

=== Merge sort <merge-sort>

#let divide_conquer = [
  The Divide & Conquer method is an important piece of algorithm methodology. It consists of breaking a problem into smaller sub-problems that are simpler to solve. We then solve all the simpler sub-problems individually, and we merge their solutions to reach the answer to our main problem. It is used to solve many common problems efficiently (e.g. Multiplication, Fast Fourier Transform). For more insight on this technique see @divide-conquer.
]

As a second study on sorting, we will examine merge sort. A very common algorithm and arguably the most straightforward method to achieve a better complexity than $Omicron(n^2)$ --- precisely $Omicron(n log n)$. \
This algorithm uses two functions to work. The main one is a recursive sort function based on the Divide & Conquer#footnote[#divide_conquer] method.

The logic behind it follows three steps:
- Divide: we divide recursively the array until it is divided in $n$ sub-arrays of length one.
- Conquer: we recognise that an array of length one is sorted.
- Merge: we recursively combine these small arrays into larger sorted ones until the entire array is reconstructed in order.

==== Merge function

Let's begin with the last step: merge two sorted arrays into one sorted array containing all the elements of the two arrays.

#let two-pointer = [
  The two-pointer technique is an algorithmic technique using two indices (or pointers) to go through a linear data structure --- such as arrays or linked lists (we will cover them in @linked-list) --- simultaneously. Moving the pointers at different speeds or directions (e.g. one from left to right and the other from right to left until they cross), we can solve problems involving searching, merging, or partitioning, avoiding other methods using nested for-loops, thus making the complexity $Omicron(n)$ instead of $Omicron(n^2)$.
]

To achieve this, we use the two-pointer technique#footnote[#two-pointer]. Let's see how the algorithm works using an example: we have $A[1,5,10]$ and $B[2,4,6]$; let's merge them into a sorted array $C$ containing the elements of both $A$ and $B$:

#figure(
  caption: [Two-pointer merge trace on $A[1,5,10]$ and $B[2,4,6]$.],
  layout(avail => {
    let body = diag-panel(
      columns: 3,
      divider: true,
      gutter: 1.5em,
      (
        [Step 1: $1 < 2 arrow.r C[0] = 1$],
        stack(
          dir: ttb,
          spacing: 0.45em,
          diag-array(
            ($1$, $5$, $10$),
            indices: none,
            label: $A$,
            cell-width: 1.85em,
            cell-height: 1.5em,
            highlights: ("0": diag-fill-blue),
            pointers: ((index: 0, label: $i$, color: c_blue, side: "top", label-side: "left"),),
          ),
          diag-array(
            ($2$, $4$, $6$),
            indices: none,
            label: $B$,
            cell-width: 1.85em,
            cell-height: 1.5em,
            highlights: ("0": diag-fill-orange),
            pointers: ((index: 0, label: $j$, color: c_orange.darken(30%), side: "top", label-side: "left"),),
          ),
          v(1.35em),
          diag-array(
            ($1$, [], [], [], [], []),
            indices: none,
            label: $C$,
            cell-width: 1.25em,
            cell-height: 1.45em,
            highlights: ("0": diag-fill-blue),
            dashed: (1, 2, 3, 4, 5),
          ),
        ),
      ),
      (
        [Step 2: $2 < 5 arrow.r C[1] = 2$],
        stack(
          dir: ttb,
          spacing: 0.45em,
          diag-array(
            ($1$, $5$, $10$),
            indices: none,
            label: $A$,
            cell-width: 1.85em,
            cell-height: 1.5em,
            highlights: ("0": diag-fill-muted, "1": diag-fill-blue),
            pointers: ((index: 1, label: $i$, color: c_blue, side: "top", label-side: "left"),),
          ),
          diag-array(
            ($2$, $4$, $6$),
            indices: none,
            label: $B$,
            cell-width: 1.85em,
            cell-height: 1.5em,
            highlights: ("0": diag-fill-orange),
            pointers: ((index: 0, label: $j$, color: c_orange.darken(30%), side: "top", label-side: "left"),),
          ),
          v(1.35em),
          diag-array(
            ($1$, $2$, [], [], [], []),
            indices: none,
            label: $C$,
            cell-width: 1.25em,
            cell-height: 1.45em,
            highlights: ("1": diag-fill-orange),
            dashed: (2, 3, 4, 5),
          ),
        ),
      ),
      (
        [Step 3: $4 < 5 arrow.r C[2] = 4$],
        stack(
          dir: ttb,
          spacing: 0.45em,
          diag-array(
            ($1$, $5$, $10$),
            indices: none,
            label: $A$,
            cell-width: 1.85em,
            cell-height: 1.5em,
            highlights: ("0": diag-fill-muted, "1": diag-fill-blue),
            pointers: ((index: 1, label: $i$, color: c_blue, side: "top", label-side: "left"),),
          ),
          diag-array(
            ($2$, $4$, $6$),
            indices: none,
            label: $B$,
            cell-width: 1.85em,
            cell-height: 1.5em,
            highlights: ("0": diag-fill-muted, "1": diag-fill-orange),
            pointers: ((index: 1, label: $j$, color: c_orange.darken(30%), side: "top", label-side: "left"),),
          ),
          v(1.35em),
          diag-array(
            ($1$, $2$, $4$, [], [], []),
            indices: none,
            label: $C$,
            cell-width: 1.25em,
            cell-height: 1.45em,
            highlights: ("2": diag-fill-orange),
            dashed: (3, 4, 5),
          ),
        ),
      ),
    )
    let b = box(width: auto, body)
    let m = measure(b)
    let s = if m.width > avail.width and m.width > 0pt { avail.width / m.width } else { 1 }
    align(center, scale(x: s * 100%, y: s * 100%, reflow: true, b))
  }),
) <fig-merge-trace>

We continue until $i$ and $j$ reach the end of $A$ and $B$. This gives us $C[1,2,4,5,6,10]$.

#pseudocode-alg(title: "Merge function")[
  + fun merge :: A:[int] -> B:[int] -> [int]
    + n = $|A|$
    + m = $|B|$
    + C = [int; n + m]
    + i, j, k = 0
    + *while* i < n || j < m
      + if j == m || (i < n && $A_i lt.eq.slant B_j$)
        + $C_k = A_i$
        + i += 1
      + else
        + $C_k = B_j$
        + j += 1
      + k += 1
    + return C
]

_Note that here we construct a new array $C$ to store our merged array, this is not a necessity but it is way simpler._

==== Algorithm

Now that we know how to merge, let's see how the sort function works. The objective here is to make recursive calls dividing the array by 2 each time until its size is 1. After that, we reconstruct the array with our merge function.

#pseudocode-alg(title: "Merge Sort")[
  + fun merge_sort :: A:[int] -> [int]
    + n = $|A|$
    + if n < 2
      + return A
    + m = $floor(n / 2)$
    + B = merge_sort $A_(0..m - 1)$
    + C = merge_sort $A_(m..n - 1)$
    + return merge B C
]

==== Time complexity

Time complexity here is the time complexity of each recursive call added to the time complexity of the merge function. \
We have:
$
  T("merge_sort"(n)) & = 2 dot T("merge_sort"(n/2)) + T("merge"(n)) \
                     & = 2 dot T("merge_sort"(n/2)) + c dot n = Omicron(n log n)
$

A proof using a calling tree:
#figure(
  caption: [Merge sort calling tree and per-level work.],
  stack(
    dir: ttb,
    spacing: 0.65em,
    align(center, diagram(
      mark-scale: 50%,
      spacing: (1.65em, 2.15em),
      node(
        (0, 0),
        text(size: 8.5pt)[$n$],
        name: <msN>,
        shape: shapes.circle,
        width: 1.5em,
        height: 1.5em,
        inset: 0pt,
        fill: diag-fill-blue,
        stroke: 0.8pt + c_blue,
      ),
      for (nm, x) in ((<msH>, -2.0), (<msI>, 2.0)) {
        node(
          (x, 1),
          text(size: 8.5pt)[$n/2$],
          name: nm,
          shape: shapes.circle,
          width: 1.5em,
          height: 1.5em,
          inset: 0pt,
          fill: diag-fill-blue,
          stroke: 0.75pt + c_blue,
        )
        edge(<msN>, nm, "->", stroke: 0.75pt + black)
      },
      for (pnm, nm, x) in ((<msH>, <msQ>, -3.0), (<msH>, <msR>, -1.0), (<msI>, <msS>, 1.0), (<msI>, <msT>, 3.0)) {
        node(
          (x, 2),
          text(size: 8.5pt)[$n/4$],
          name: nm,
          shape: shapes.circle,
          width: 1.5em,
          height: 1.5em,
          inset: 0pt,
          fill: diag-fill-blue,
          stroke: 0.75pt + c_blue,
        )
        edge(pnm, nm, "->", stroke: 0.7pt + black)
      },
      for (gi, (pnm, xs)) in (
        (<msQ>, (-3.45, -2.55)),
        (<msR>, (-1.45, -0.55)),
        (<msS>, (0.55, 1.45)),
        (<msT>, (2.55, 3.45)),
      ).enumerate() {
        for (k, x) in xs.enumerate() {
          let nm = std.label("msl-" + str(gi) + "-" + str(k))
          node(
            (x, 3.1),
            [],
            name: nm,
            shape: shapes.circle,
            width: 1em,
            height: 1em,
            fill: diag-fill-orange,
            stroke: 0.7pt + c_orange.darken(25%),
          )
          edge(pnm, nm, "--", stroke: 0.7pt + diag-muted)
        }
      },
      node((5.15, 0), text(size: 8.5pt, fill: luma(45))[$n$ operations], stroke: none),
      node((5.15, 1), text(size: 8.5pt, fill: luma(45))[$n$ operations], stroke: none),
      node((5.15, 2), text(size: 8.5pt, fill: luma(45))[$n$ operations], name: <msop2>, stroke: none),
      node((5.15, 3.1), text(size: 8.5pt, fill: luma(45))[$n$ leaves ($Omicron(1)$ each)], name: <msop3>, stroke: none),
      edge(<msop2>, <msop3>, "--", stroke: 0.7pt + luma(90)),
      edge(
        (7.25, 0),
        (7.25, 3.1),
        "<->",
        stroke: 0.8pt + luma(80),
        label: text(size: 8.5pt, fill: luma(45))[$H + 1 = log_2 n + 1$ levels],
        label-side: left,
      ),
    )),
    align(center, text(size: 8.5pt, weight: "semibold")[Overall complexity $= Theta(n log n)$]),
  ),
) <fig-merge-sort-tree>

Another proof (by induction on powers of $2$, choosing $c > 0$ large enough that $T("merge_sort"(2)) lt.eq.slant 2 c = c dot 2 log_2 2$ for the base case $n = 2$ and $T("merge"(n)) lt.eq.slant c dot n$; assuming $T("merge_sort"(k)) lt.eq.slant c dot k log_2 k$ for $2 lt.eq.slant k < n$):
$
  T("merge_sort"(n)) & lt.eq.slant 2 dot T("merge_sort"(n/2)) + T("merge"(n)) \
                     & lt.eq.slant 2 c dot n/2 dot log_2(n/2) + c dot n \
                     & = c dot n dot (log_2 n - 1) + c dot n \
                     & = c dot n log_2 n = Omicron(n log n)
$

==== Usefulness

Merge sort is interesting for two main reasons:
- Its stability: this means that if there are multiple occurrences of the same element in the unsorted array, they are in the same order in the sorted array.
- Parallelism capabilities: the divide & conquer recursive calls are independent of each other. Therefore, they can be run in parallel.

== Time complexity: Master theorem

Let's generalise the complexity pattern of merge sort for all divide-and-conquer recurrences; this result is called the master theorem @master-theo.

We want to determine the complexity of $g(n)$. This function makes $a$ calls to $g(n/b)$ and 1 call to $f(n)$.

$
  T(g(n)) & = a dot T(g(n/b)) + T(f(n)) \
          & = a^(log_b n) dot T(g(1)) + sum_(k=0)^(log_b n - 1) a^k dot T(f(n / b^k)) \
          & = Theta(n^(log_b a)) + sum_(k=0)^(log_b n - 1) a^k dot T(f(n / b^k))
$

From there, there are multiple cases (for some constant $epsilon > 0$):

$
  T(f(n)) & = Omicron(n^((log_b a) - epsilon)) quad && => T(g(n)) = Theta(n^(log_b a)) \
  T(f(n)) & = Omega(n^((log_b a) + epsilon)) quad   && => T(g(n)) = Theta(T(f(n))) quad "(if" a dot T(f(n/b)) lt.eq.slant c dot T(f(n)) "for some" c < 1 "and sufficiently large" n")" \
  T(f(n)) & = Theta(n^(log_b a)) quad               && => T(g(n)) = Theta(n^(log_b a) log n)
$

_Note that the master theorem gives tight ($Theta$) bounds._
