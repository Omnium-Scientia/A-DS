#import "/lib/helpers.typ": *

#cite(label("ads-s1-e10"), form: none)

Dynamic programming is one of the basic techniques of algorithm theory. It is used in various algorithms to solve various types of problems.

In this first part we are going to see common simple problems that will help us understand the basics of dynamic programming.

== Fibonacci sequence

=== Definition

$
  F_0 = 0, quad F_1 = F_2 = 1 \
  forall n > 1, quad F_n = F_(n-1) + F_(n-2)
$

=== Naive implementation

#pseudocode-alg(title: "Fibonacci (Naive)")[
  + fun F :: n:int -> int
    + if n == 0
      + return 0
    + if $n lt.eq.slant 2$
      + return 1
    + else
      + return F (n - 1) + F (n - 2)
]

This solution is totally correct, but its time complexity is far too big (with $phi = (1 + sqrt(5)) / 2 tilde.eq 1.618$):

$
  T(n) & = 1 + T(n - 1) + T(n - 2) && quad (n gt.eq.slant 3) \
       & = 2 F_n - 1                 && quad (n gt.eq.slant 1) \
       & = Theta(phi^n)
$

An exponential complexity is not usable in real life. Let's try to understand why our complexity is that big. Then we will try to decrease it.

#figure(
  caption: [Naive Fibonacci recursion tree showing overlapping subproblems.],
  align(center, diagram(
    mark-scale: 52%,
    spacing: (1.5em, 1.45em),
    node((0, 0), [$F(10)$], name: <n10>, shape: shapes.pill, inset: 4pt, fill: white, stroke: 0.8pt + black),
    node((-1.4, 1), [$F(9)$], name: <n9>, shape: shapes.pill, inset: 4pt, fill: white, stroke: 0.8pt + black),
    node((1.4, 1), [$F(8)$], name: <n8b>, shape: shapes.pill, inset: 4pt, fill: diag-fill-blue, stroke: 0.9pt + c_blue),
    node((-2.1, 2), [$F(8)$], name: <n8a>, shape: shapes.pill, inset: 4pt, fill: diag-fill-blue, stroke: 0.9pt + c_blue),
    node((-0.7, 2), [$F(7)$], name: <n7a>, shape: shapes.pill, inset: 4pt, fill: diag-fill-red, stroke: 0.9pt + c_red),
    node((0.7, 2), [$F(7)$], name: <n7b>, shape: shapes.pill, inset: 4pt, fill: diag-fill-red, stroke: 0.9pt + c_red),
    node((2.1, 2), [$F(6)$], name: <n6b>, shape: shapes.pill, inset: 4pt, fill: white, stroke: 0.8pt + black),
    node((-2.6, 3), [$F(7)$], name: <n7c>, shape: shapes.pill, inset: 4pt, fill: diag-fill-red, stroke: 0.9pt + c_red),
    node((-1.6, 3), [$dots.c$], name: <d1>, stroke: none),
    node((-1.0, 3), [$dots.c$], name: <d2>, stroke: none),
    node((-0.4, 3), [$dots.c$], name: <d3>, stroke: none),
    node((0.4, 3), [$dots.c$], name: <d4>, stroke: none),
    node((1.0, 3), [$dots.c$], name: <d5>, stroke: none),
    node((1.8, 3), [$dots.c$], name: <d6>, stroke: none),
    node((2.4, 3), [$dots.c$], name: <d7>, stroke: none),
    edge(<n10>, <n9>, "->"), edge(<n10>, <n8b>, "->"),
    edge(<n9>, <n8a>, "->"), edge(<n9>, <n7a>, "->"),
    edge(<n8b>, <n7b>, "->"), edge(<n8b>, <n6b>, "->"),
    edge(<n8a>, <n7c>, "->"), edge(<n8a>, <d1>, "--"),
    edge(<n7a>, <d2>, "--"), edge(<n7a>, <d3>, "--"),
    edge(<n7b>, <d4>, "--"), edge(<n7b>, <d5>, "--"),
    edge(<n6b>, <d6>, "--"), edge(<n6b>, <d7>, "--"),
  )),
) <fig-fib-call-tree>

As we can see, we are computing the same value multiple times (red and blue nodes for example). Our objective is that our next implementation computes each value only once.

In order to do that, we will use memoisation.

=== Memoisation

The objective here is to save the Fibonacci number for each $n$. When we need that number again, we will get it from our saved array instead of computing it again (the caller passes `res = [null; n + 1]` initialised with $"res"_0 = 0, "res"_1 = "res"_2 = 1$).

#pseudocode-alg(title: "Fibonacci (Memoisation)")[
  + fun fib_memo :: n:int -> res:[int?] -> int #alg-comment[initialised by caller]
    + if $"res"_n !=$ null
      + return $"res"_n$
    + else
      + $"res"_n$ = fib_memo (n - 1) res + fib_memo (n - 2) res
    + return $"res"_n$
]

Since we do the recursive call $1$ time for each $n$ and looking up an entry in our array is $Omicron(1)$, we have:

$
  T(n) = Omicron(n)
$

Our new call tree is now:

#figure(
  caption: [Memoised Fibonacci call tree of linear size ($Omicron(1)$ cached lookups).],
  align(center, diagram(
    mark-scale: 52%,
    spacing: (1.55em, 1.35em),
    node((0, 0), [$F(10)$], name: <m10>, shape: shapes.pill, inset: 4pt, fill: white, stroke: 0.8pt + black),
    node((-0.8, 1), [$F(9)$], name: <m9>, shape: shapes.pill, inset: 4pt, fill: white, stroke: 0.8pt + black),
    node((0.9, 1), [$F(8)$], name: <m8h>, shape: shapes.rect, corner-radius: 3pt, inset: 4pt, fill: diag-fill-blue, stroke: (paint: c_blue, dash: "dashed")),
    node((-1.4, 2), [$F(8)$], name: <m8>, shape: shapes.pill, inset: 4pt, fill: white, stroke: 0.8pt + black),
    node((0.2, 2), [$F(7)$], name: <m7h>, shape: shapes.rect, corner-radius: 3pt, inset: 4pt, fill: diag-fill-blue, stroke: (paint: c_blue, dash: "dashed")),
    node((-2.0, 3), [$F(7)$], name: <m7>, shape: shapes.pill, inset: 4pt, fill: white, stroke: 0.8pt + black),
    node((-0.4, 3), [$F(6)$], name: <m6h>, shape: shapes.rect, corner-radius: 3pt, inset: 4pt, fill: diag-fill-blue, stroke: (paint: c_blue, dash: "dashed")),
    node((-2.6, 4), [$F(6)$], name: <m6>, shape: shapes.pill, inset: 4pt, fill: white, stroke: 0.8pt + black),
    node((-1.1, 4), [$F(5)$], name: <m5h>, shape: shapes.rect, corner-radius: 3pt, inset: 4pt, fill: diag-fill-blue, stroke: (paint: c_blue, dash: "dashed")),
    node((-3.15, 4.85), [$dots.c$], name: <md>, stroke: none),
    edge(<m10>, <m9>), edge(<m10>, <m8h>, "--", stroke: 0.8pt + c_blue),
    edge(<m9>, <m8>), edge(<m9>, <m7h>, "--", stroke: 0.8pt + c_blue),
    edge(<m8>, <m7>), edge(<m8>, <m6h>, "--", stroke: 0.8pt + c_blue),
    edge(<m7>, <m6>), edge(<m7>, <m5h>, "--", stroke: 0.8pt + c_blue),
    edge(<m6>, <md>, stroke: (dash: "dotted", thickness: 0.9pt)),
    edge(<m10>, (-3.4, 4.85), bend: -32deg, stroke: 0.95pt + c_red, label: text(size: 8pt, fill: c_red)[$n$ elements], label-side: right),
  )),
) <fig-fib-memo-tree>

=== Bottom up approach

Let's simplify the procedure using a for-loop instead of recursion.

#pseudocode-alg(title: "Fibonacci (Bottom-Up)")[
  + fun F :: n:int -> int
    + D = [int; n + 1]
    + $D_0 = 0$
    + if $n gt.eq.slant 1$
      + $D_1 = 1$
    + *for* i = 2..n
      + $D_i = D_(i - 1) + D_(i - 2)$
    + return $D_n$
]

_Note 1: if you want, you can make this function keep only the 2 previous results to achieve the computation of $F_n$ in order to optimise memory usage. But that is not the focus of this session._

_Note 2: the Fibonacci sequence is well known and we can achieve even better complexity to compute it. If you want to see cool techniques to do that, such as the fast Fourier transform and other things, see the video $->$ #link("https://www.youtube.com/watch?v=KzT9I1d-LlQ&t=1333s", [One second to compute the largest Fibonacci number I can])._

== Grasshopper problem

We are given an array, and a grasshopper is on the leftmost cell of this array. This grasshopper wants to go to the rightmost cell of the array.

It can make a small jump:
- from index $i$ to $i+1$
and a big jump:
- from $i$ to $i+2$

We want to calculate the number of different paths that exist between the leftmost and rightmost positions.

Example:

#figure(
  caption: [Grasshopper starting at cell 0 on a 10-cell strip.],
  align(center, diag-array(
    range(10).map(i => $#i$),
    indices: none,
    cell-width: 2.1em,
    cell-height: 1.65em,
    highlights: ("0": diag-fill-blue),
    pointers: ((index: 0, label: [start], color: c_blue, side: "bottom"),),
  ))
) <fig-grasshopper-start>

If we have a path that makes us arrive on cell $9$:
- It means that we either came from cell $8$ with a small jump
- Or from cell $7$ with a big jump

The number of paths to cell $9$ is then the number of paths to cell $8 +$ the number of paths to cell $7$.

Let's define:
$
  D[n] & eq.def "number of paths to cell" n \
  D[n] & = D[n-1] + D[n-2]
$

We have the same recurrence relation as for the Fibonacci sequence. But here our initial values are:

$
  D[0] = D[1] = 1
$

#pseudocode-alg(title: "Grasshopper")[
  + fun grasshopper :: n:int -> int
    + D = [0; n + 1]
    + $D_0 = 1$
    + if $n gt.eq.slant 1$
      + $D_1 = 1$
    + *for* i = 2..n
      + $D_i = D_(i - 1) + D_(i - 2)$
    + return $D_n$
]

Example answer:

#figure(
  caption: [Number of paths $D[i]$ to each cell for the grasshopper problem.],
  align(center, diag-array(
    ($1$, $1$, $2$, $3$, $5$, $8$, $13$, $21$, $34$, $55$),
    label: $D$,
    cell-width: 2.1em,
    cell-height: 1.65em,
    highlights: ("0": diag-fill-blue, "1": diag-fill-blue, "9": diag-fill-orange),
    pointers: ((index: 9, label: [goal], color: c_orange.darken(30%), side: "bottom"),),
  ))
) <fig-grasshopper-dp>

== Number of binary vectors not containing `11`

We have a binary vector of length $n$. We want the vector not to contain the sequence `11`.

How many different vectors not containing `11` are there for a given $n$?

Let's define:
$
  D[n] & eq.def "number of different vectors without 11" \
  D[n] & = underbrace(D[n-1], #text(fill: c_blue)[our vector ends with `0`]) + underbrace(D[n-2], #text(fill: c_blue)[our vector ends with `01`])
$

We have $D[0] = 1$, $D[1] = 2$ (and hence $D[2] = 3$).

These kinds of problems can occur in some encoding theory algorithms. It is more practical than the other problems, though still quite basic.

== Grasshopper with $k$ jumps

=== $3$ jumps

We simply add one more layer to our first grasshopper algorithm.

#pseudocode-alg(title: "Grasshopper (3 Jumps)")[
  + fun grasshopper_3 :: n:int -> int
    + D = [0; n + 1]
    + $D_0 = 1$
    + if $n gt.eq.slant 1$
      + $D_1 = 1$
    + if $n gt.eq.slant 2$
      + $D_2 = 2$
    + *for* i = 3..n
      + $D_i = D_(i - 1) + D_(i - 2) + D_(i - 3)$
    + return $D_n$
]

The algorithm begins to get bad: we have many special cases, which is never a good thing.

This will become a real problem if we add more jumps.

=== $k$ jumps

Now our grasshopper may do $k$ types of jumps:
- $i^("th") "cell" -> (i+1)^("th") "cell"$
- $i^("th") "cell" -> (i+2)^("th") "cell"$
  #h(3.2em) $dots.v$
- $i^("th") "cell" -> (i+k)^("th") "cell"$

In this case we cannot use the same technique of just adding more layers as the one for $3$ jumps.

We can only compute the first value by hand:
$
  D[0] = 1
$

The idea is to loop over all possible jumps. We check if the jump is possible, and if so, we add this value to our result.

#pseudocode-alg(title: "Grasshopper (k Jumps)")[
  + fun grasshopper_k :: n:int -> k:int -> int
    + D = [0; n + 1]
    + $D_0 = 1$
    + *for* i = 1..n
      + *for* j = 1..k
        + if $i - j gt.eq.slant 0$
          + $D_i$ += $D_(i - j)$
    + return $D_n$
]

The complexity here is $Omicron(n dot k)$. This can be easily done in $Omicron(n)$ using prefix sum instead of the second loop.

== Grasshopper with cell cost

Now, each cell the grasshopper can hop on has a cost.

#figure(
  caption: [Cell costs $c$ for the minimum-cost grasshopper problem.],
  align(center, diag-array(
    ($0$, $3$, $2$, $6$, $7$, $1$, $5$, $4$, $3$, $0$),
    label: $c$,
    cell-width: 2.1em,
    cell-height: 1.65em,
    highlights: ("0": diag-fill-blue, "9": diag-fill-orange),
    pointers: (
      (index: 0, label: [start], color: c_blue, side: "bottom"),
      (index: 9, label: [goal], color: c_orange.darken(30%), side: "bottom"),
    ),
  ))
) <fig-grasshopper-cost-in>

You want to go from the leftmost to the rightmost element spending the fewest coins.

We do the same as before, splitting the different paths into sets.

If you want to reach the $n^("th")$ cell then the last jump was:
+ from $(n-1)^("th")$ cell
+ from $(n-2)^("th")$ cell

$
  D[n] eq.def "minimum cost to reach the cell" n
$

$
  D[n] = underbrace(min, "optimal cost")(underbrace(D[n-1], 1), underbrace(D[n-2], 2)) + underbrace(c[n], "cost of cell" n)
$

Let's see the result for our example:

#figure(
  caption: [Minimum accumulated cost $D[i]$ to reach each cell (optimal path highlighted, cost $13$).],
  align(center, diag-dp-table(
    ($c$, $D$),
    range(10).map(i => $#i$),
    (
      ($0$, $3$, $2$, $6$, $7$, $1$, $5$, $4$, $3$, $0$),
      ($0$, $3$, $2$, $8$, $9$, $9$, $14$, $13$, $16$, $13$),
    ),
    corner: $i$,
    cell-width: 1.9em,
    cell-height: 1.45em,
    highlights: ("1,0": diag-fill-blue, "1,2": diag-fill-blue, "1,3": diag-fill-blue, "1,5": diag-fill-blue, "1,7": diag-fill-blue, "1,9": diag-fill-orange),
    bold-cells: ("1,0", "1,2", "1,3", "1,5", "1,7", "1,9"),
  )),
) <fig-grasshopper-cost-dp>

#pseudocode-alg(title: "Grasshopper with Cell Cost")[
  + fun grasshopper_cost :: n:int -> c:[int] -> int
    + D = [int; n + 1]
    + $D_0 = c_0$
    + if $n gt.eq.slant 1$
      + $D_1 = c_0 + c_1$
    + *for* i = 2..n
      + $D_i = min(D_(i - 1), D_(i - 2)) + c_i$
    + return $D_n$
]

== Grasshopper with cell cost + $k$ jumps

The idea is the same, except instead of taking the minimum of the 2 previous cells, we take the minimum of the $k$ previous cells:

$
  D[n] eq.def "minimum cost to reach the cell" n
$

$
  D[n] = min_(i in bracket.stroked.l 1,k bracket.stroked.r) (D[n-i]) + c[n]
$

#pseudocode-alg(title: "Grasshopper with Cost and k Jumps")[
  + fun grasshopper_k_jump :: n:int -> k:int -> c:[int] -> int
    + D = [$+infinity$; n + 1]
    + $D_0 = c_0$
    + *for* i = 1..n
      + *for* j = 1..k
        + if $i - j gt.eq.slant 0$
          + $D_i = min(D_i, D_(i - j) + c_i)$
    + return $D_n$
]

The complexity here is also $Omicron(n dot k)$. Again, this can be improved to $Omicron(n)$ using sliding windows and maintaining its minimum.

Now that we know the cost of the optimal path, we want to get the path itself.

The idea is to start from the $n^("th")$ cell and check where we came from. Then we repeat that for our result until we arrive on the first cell.

Analysing that, we see that we are just running the algorithm backward. So what we want to do is maintain another array, let's call it $P$, where:

$
  P[n] eq.def "predecessor of" n "on an optimal path"
$

For our previous example (with $k = 2$), we get:

#figure(
  caption: [Minimum cost array $D$ and predecessor array $P$ for path reconstruction (optimal: $0 arrow.r 2 arrow.r 3 arrow.r 5 arrow.r 7 arrow.r 9$, cost $13$).],
  align(center, diag-dp-table(
    ($c$, $D$, $P$),
    range(10).map(i => $#i$),
    (
      ($0$, $3$, $2$, $6$, $7$, $1$, $5$, $4$, $3$, $0$),
      ($0$, $3$, $2$, $8$, $9$, $9$, $14$, $13$, $16$, $13$),
      ($-1$, $0$, $0$, $2$, $2$, $3$, $5$, $5$, $7$, $7$),
    ),
    corner: $i$,
    cell-width: 1.9em,
    cell-height: 1.45em,
    highlights: ("1,0": diag-fill-blue, "1,2": diag-fill-blue, "1,3": diag-fill-blue, "1,5": diag-fill-blue, "1,7": diag-fill-blue, "1,9": diag-fill-orange),
    bold-cells: ("1,0", "1,2", "1,3", "1,5", "1,7", "1,9"),
  )),
) <fig-grasshopper-path>

To get our path when we have $P$, we start from $n$ and follow $P$ step by step until reaching $-1$.

#pseudocode-alg(title: "Grasshopper Path Reconstruction")[
  + fun grasshopper_path :: n:int -> k:int -> c:[int] -> (int, [int])
    + D = [$+infinity$; n + 1]
    + P = [-1; n + 1]
    + $D_0 = c_0, P_0 = -1$
    + *for* i = 1..n
      + *for* j = 1..k
        + if $i - j gt.eq.slant 0$
          + if $D_(i - j) + c_i < D_i$
            + $D_i = D_(i - j) + c_i$
            + $P_i = i - j$
    + x = n
    + path = []
    + *while* x $!=$ -1
      + add path x
      + $x = P_x$
    + return ($D_n$, path |> reverse)
]

== Turtle on a $2D$ grid

#figure(
  caption: [2D grid with cell values and computed max-salad DP table (optimal total = $29$).],
  align(center, diag-panel(
    columns: 2,
    divider: true,
    gutter: 1.5em,
    (
      [Input Grid],
      table(
        columns: (1.8em,) * 4,
        rows: 1.55em,
        align: center + horizon,
        stroke: 0.6pt + luma(140),
        fill: (x, y) => if x == 0 and y == 0 { diag-fill-blue } else if x == 3 and y == 4 { diag-fill-red } else { white },
        text(size: 8pt, fill: c_blue)[$circle$], [3], [2], [3],
        [1], [6], [5], [7],
        [2], [3], [1], [2],
        [8], [2], [1], [6],
        [3], [2], [1], text(size: 8pt, fill: c_red)[$times$],
      ),
    ),
    (
      [Computed DP ($D[i, j]$)],
      diag-dp-table(
        ($0$, $1$, $2$, $3$, $4$), ($0$, $1$, $2$, $3$),
        (
          ($0$, $3$, $5$, $8$),
          ($1$, $9$, $14$, $21$),
          ($3$, $12$, $15$, $23$),
          ($11$, $14$, $16$, $29$),
          ($14$, $16$, $17$, $29$),
        ),
        corner: $D$,
        cell-width: 1.9em,
        cell-height: 1.4em,
        highlights: ("0,0": diag-fill-blue, "0,1": diag-fill-blue, "1,1": diag-fill-blue, "1,2": diag-fill-blue, "1,3": diag-fill-blue, "2,3": diag-fill-blue, "3,3": diag-fill-blue, "4,3": diag-fill-orange),
        bold-cells: ("4,3",),
      ),
    ),
  )),
) <fig-turtle-grid>

We have a turtle on the upper-left corner of a $2D$ grid. This turtle wants to go to the bottom-right corner. She can only go down or right. On each cell there is an amount of salad. (The start and end cells, marked with symbols in the figure, contain $0$ salad --- as implied by the computed DP table.)

What is the maximum amount of salad the turtle can eat on her path?

The basic idea is the same as the previous problems. We want to maintain an array that contains the maximum for each cell.

Here we are in $2D$. Our array will then also be in $2D$:

$
  D[i,j] eq.def "max sum to reach cell" (i,j)
$

If we are on the cell $(i,j)$ we either come from:
- $(i-1,j)$
- $(i,j-1)$

We then need to take the maximum between the optimal path to $(i-1, j)$ and $(i, j-1)$ and add the current cell's value $a[i, j]$:

$
  D[i, j] = max(D[i - 1, j], D[i, j - 1]) + a[i, j]
$

with base cases $D[0, 0] = a[0, 0]$, $D[i, 0] = D[i - 1, 0] + a[i, 0]$ (for $i > 0$), and $D[0, j] = D[0, j - 1] + a[0, j]$ (for $j > 0$).

The code is the same but with $2$ loops.

You can actually do the same as this grid problem in any acyclic graph.

#figure(
  caption: [Dynamic programming generalised to an acyclic directed graph (DAG).],
  align(center, diagram(
    mark-scale: 52%,
    spacing: (2.1em, 1.5em),
    diag-tree-node((0, 0.5), [`0`], name: <d0>, size: 1.4em, fill: diag-fill-blue, stroke: 0.85pt + c_blue),
    diag-tree-node((1, 0), [`1`], name: <d1>, size: 1.4em),
    diag-tree-node((1, 1), [`2`], name: <d2>, size: 1.4em),
    diag-tree-node((2, 0.5), [`3`], name: <d3>, size: 1.4em),
    diag-tree-node((3, 0), [`4`], name: <d4>, size: 1.4em),
    diag-tree-node((3, 1), [`5`], name: <d5>, size: 1.4em),
    diag-tree-node((4, 0.5), [`6`], name: <d6>, size: 1.4em, fill: diag-fill-orange, stroke: 0.85pt + c_orange.darken(25%)),
    edge(<d0>, <d1>, "->"), edge(<d0>, <d2>, "->"),
    edge(<d1>, <d3>, "->"), edge(<d2>, <d3>, "->"),
    edge(<d1>, <d4>, "->"), edge(<d2>, <d5>, "->"),
    edge(<d3>, <d4>, "->"), edge(<d3>, <d5>, "->"),
    edge(<d4>, <d6>, "->"), edge(<d5>, <d6>, "->"),
  )),
) <fig-dp-dag>

We will talk about them during semester 3.

== Grasshopper with jump restrictions

Here we keep the same base rule as before---each jump has length $ell$ with $1 lt.eq.slant ell lt.eq.slant k$, where $k$ is the maximum jump length---but we add a constraint:
- if the $r^"th"$ jump has length $ell$, then the $(r+1)^"th"$ jump must have length at least $ell$ (non-decreasing).


#figure(
  caption: [Non-decreasing jump length constraint between consecutive jumps.],
  align(center, diagram(
    mark-scale: 52%,
    spacing: (3.4em, 1.4em),
    node((0, 0), [$dots.h$], name: <gr0>, shape: shapes.rect, corner-radius: 3pt, width: 2.4em, height: 1.75em, inset: 0pt, fill: diag-fill-muted, stroke: 0.7pt + diag-muted),
    node((1.4, 0), [$n - j$], name: <gr1>, shape: shapes.rect, corner-radius: 3pt, width: 3.8em, height: 1.75em, inset: 0pt, fill: diag-fill-blue, stroke: 0.8pt + c_blue),
    node((2.8, 0), [$n$], name: <gr2>, shape: shapes.rect, corner-radius: 3pt, width: 2.4em, height: 1.75em, inset: 0pt, fill: diag-fill-orange, stroke: 0.8pt + c_orange.darken(25%)),
    edge(<gr0>, <gr1>, "->", bend: -38deg, stroke: 0.85pt + c_blue, label: text(size: 8pt, fill: c_blue)[$lt.eq.slant j$], label-sep: 4pt),
    edge(<gr1>, <gr2>, "->", bend: -38deg, stroke: 0.85pt + c_red, label: text(size: 8pt, fill: c_red)[$j lt.eq.slant k$], label-sep: 4pt),
  ))
) <fig-grasshopper-restrict>

There are $2$ ways to think about this:
- if we arrive on the $n^"th"$ cell with a jump of length $j lt.eq.slant k$:
  - it means we came from cell $(n-j)$ and the previous jump to $(n-j)$ was of length $lt.eq.slant j$
  We have 2 parameters for our problem:
  - landing cell
  - length of the last jump
- let's view our start and end cell as a state. We want to describe our states with as few variables as possible.

  Here we have 2 of them:
  - where do we stand
  - what was our last jump

$
  D[n, h] eq.def "number of paths to cell" n "with last jump" lt.eq.slant h quad (1 lt.eq.slant h lt.eq.slant k)
$

$
  D[n, h] = sum_(j=1)^h D[n-j,j]
$

#pseudocode-alg(title: "Grasshopper with Jump Restrictions")[
  + fun grasshopper :: n:int -> k:int -> int
    + D = [0; n + 1, k + 1]
    + *for* h = 1..k
      + $D_(0, h) = 1$
    + *for* i = 1..n
      + *for* h = 1..k
        + *for* j = 1..h
          + if $i - j gt.eq.slant 0$
            + $D_(i, h)$ += $D_(i - j, j)$
    + return $D_(n, k)$
]

Here we have $Omicron(n dot k^2)$ (i.e. $Omicron(n^3)$ when $k = n$), which we can improve to $Omicron(n dot k)$ (or $Omicron(n^2)$).

The same algorithm construction can be made for any optimisation problem of minimal cost.
