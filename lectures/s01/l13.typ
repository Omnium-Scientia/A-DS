#import "/lib/helpers.typ": *

#cite(label("ads-s1-e13"), form: none)

== Dynamic programming on subsets

This is when you do dynamic programming and the parameter of your program is a subset.

$
  D[X] - X "is a subset"
$

We already talked a little about this in Lecture 12.

=== Travelling salesman problem

You have a graph; each vertex represents a town, and each edge represents a road between two towns.

Example:

#figure(
  caption: [Weighted road network for the Travelling Salesman problem starting at $S$.],
  align(center, diagram(
    mark-scale: 55%,
    spacing: (2.25em, 2.15em),
    diag-tree-node((1, 1), [`0`], name: <n0>, size: 1.35em),
    diag-tree-node((1, 0), [`1`], name: <n1>, size: 1.35em),
    diag-tree-node((0, 0), [`S`], name: <n2>, size: 1.4em, fill: diag-fill-red, stroke: 0.95pt + c_red),
    diag-tree-node((0, 2), [`3`], name: <n3>, size: 1.35em),
    diag-tree-node((1, 2), [`4`], name: <n4>, size: 1.35em),
    diag-tree-node((2, 1), [`5`], name: <n5>, size: 1.35em),
    diag-tree-node((3, 2), [`6`], name: <n6>, size: 1.35em),
    diag-tree-node((3, 0), [`7`], name: <n7>, size: 1.35em),
    edge(<n0>, <n2>, label: $4$, label-side: left),
    edge(<n0>, <n3>, label: $2$, label-side: right),
    edge(<n0>, <n4>, label: $2$, label-side: right, label-pos: 0.52),
    edge(<n0>, <n5>, label: $3$, label-side: left, label-pos: 0.48),
    edge(<n1>, <n2>, label: $7$),
    edge(<n1>, <n5>, label: $5$, label-side: left),
    edge(<n1>, <n7>, label: $6$, label-side: left),
    edge(<n2>, <n3>, label: $3$, label-side: right),
    edge(<n3>, <n4>, label: $5$, label-side: right),
    edge(<n4>, <n5>, label: $3$, label-side: right, label-pos: 0.54),
    edge(<n4>, <n6>, label: $8$, label-side: right),
    edge(<n5>, <n7>, label: $7$, label-side: right),
    edge(<n6>, <n7>, label: $5$, label-side: right),
  )),
) <fig-tsp-graph>

Goal: you start from #text(fill: c_red)[$S$] and you need to visit all the cities once (a Hamiltonian path, without returning to $S$) while minimising your travelling distance.

#figure(
  caption: [Optimal Hamiltonian path from $S$ with total distance $26$.],
  align(center, diagram(
    mark-scale: 55%,
    spacing: (2.25em, 2.15em),
    diag-tree-node((1, 1), [`0`], name: <t0>, size: 1.35em, fill: diag-fill-blue, stroke: 0.85pt + c_blue),
    diag-tree-node((1, 0), [`1`], name: <t1>, size: 1.35em, fill: diag-fill-blue, stroke: 0.85pt + c_blue),
    diag-tree-node((0, 0), [`S`], name: <t2>, size: 1.4em, fill: diag-fill-red, stroke: 0.95pt + c_red),
    diag-tree-node((0, 2), [`3`], name: <t3>, size: 1.35em, fill: diag-fill-blue, stroke: 0.85pt + c_blue),
    diag-tree-node((1, 2), [`4`], name: <t4>, size: 1.35em, fill: diag-fill-blue, stroke: 0.85pt + c_blue),
    diag-tree-node((2, 1), [`5`], name: <t5>, size: 1.35em, fill: diag-fill-blue, stroke: 0.85pt + c_blue),
    diag-tree-node((3, 2), [`6`], name: <t6>, size: 1.35em, fill: diag-fill-blue, stroke: 0.85pt + c_blue),
    diag-tree-node((3, 0), [`7`], name: <t7>, size: 1.35em, fill: diag-fill-blue, stroke: 0.85pt + c_blue),
    edge(<t0>, <t2>, stroke: 0.6pt + luma(160), label: $4$, label-side: left),
    edge(<t3>, <t0>, "->", stroke: 1.25pt + c_blue, label: $2$, label-side: left),
    edge(<t0>, <t4>, "->", stroke: 1.25pt + c_blue, label: $2$, label-side: right, label-pos: 0.52),
    edge(<t0>, <t5>, stroke: 0.6pt + luma(160), label: $3$, label-side: left, label-pos: 0.48),
    edge(<t1>, <t2>, stroke: 0.6pt + luma(160), label: $7$),
    edge(<t5>, <t1>, "->", stroke: 1.25pt + c_blue, label: $5$, label-side: right),
    edge(<t1>, <t7>, "->", stroke: 1.25pt + c_blue, label: $6$, label-side: left),
    edge(<t2>, <t3>, "->", stroke: 1.25pt + c_blue, label: $3$, label-side: right),
    edge(<t3>, <t4>, stroke: 0.6pt + luma(160), label: $5$, label-side: right),
    edge(<t4>, <t5>, "->", stroke: 1.25pt + c_blue, label: $3$, label-side: right, label-pos: 0.54),
    edge(<t4>, <t6>, stroke: 0.6pt + luma(160), label: $8$, label-side: right),
    edge(<t5>, <t7>, stroke: 0.6pt + luma(160), label: $7$, label-side: right),
    edge(<t7>, <t6>, "->", stroke: 1.25pt + c_blue, label: $5$, label-side: left),
  )),
) <fig-tsp-tour>

Here our travelling distance is $26$.

This is a common graph problem, and it is known to be NP-hard (with an NP-complete decision version) like the knapsack problem (again, we will talk about complexity classes in S02L15). For now, we just keep in mind that it means we do not have an efficient solution.

But we can make a working algorithm with complexity $Omicron(2^n dot m)$ (or $Omicron(2^n dot n^2)$ on dense graphs), where $n$ is the number of vertices and $m$ the number of edges (which is much better than the naive algorithm working in $Omicron(n!)$) to find a solution. And we remember from the previous lecture that algorithms with complexity $Omicron(2^n dot n)$ (and $Omicron(2^n dot n^2)$ for slightly smaller $n$, e.g. $n tilde.eq 20$) are usable with small $n$.

When we are running our program, we construct our solution going from one vertex to another. When we arrive at a vertex, the state of our algorithm is the following:
- we have visited a subset $X$ of $G$'s vertices (where $G$ is the set of all graph vertices).
- the path we took has some total length (cost).
- our path ends at vertex $V$.

From that we have:

$
  D[X,V] eq.def "the minimal cost (shortest path) to visit subset" X "while ending on" V
$

Now, we need to define our transitions between 2 states. To do that, you can either find all the previous states or all the next states. Let's look forward in this case and find all our next states.

When we are on $V$, we can use an edge to go to vertex $U$.
$
  (X,V) -> (X union {U}, U)
$

We can do this for each $U$ that we can reach from $V$ and that is not already in $X$.

#pseudocode-alg(title: "Travelling Salesman")[
  + fun travelling_salesman :: S:int -> graph:Graph -> int
    + n = $|"graph".V|$
    + D = [$+infinity$; $2^n$, n]
    + $D_(1 "<<" S, S) = 0$
    + *for* X = 0..$2^n - 1$
      + *for* V = 0..n - 1
        + if $D_(X, V) == +infinity$
          + continue
        + *for* (V $->$ U) $in$ out V
          + if (X & (`1 << U`)) == 0 #alg-comment[U not in X]
            + Y = X + (`1 << U`)
            + $D_(Y, U) = min(D_(Y, U), D_(X, V) + "len"(V, U))$
    + ans = $+infinity$
    + *for* V = 0..n - 1
      + ans = $min("ans", D_((1 "<<" n) - 1, V))$
    + return ans
]

This is an example of a problem that you can solve using dynamic programming on a subset. These kinds of problems are represented by dynamic programming states that depend on a subset of objects (here our visited vertices).

== Dynamic programming on profiles (Domino tiling)

We have a rectangle of size $n times m$. We fill this rectangle with small rectangles of size $1 times 2$.

The objective is to count the number of ways to fill this rectangle with $1 times 2$ rectangles.

Example with $n=6, m=7$:

#figure(
  caption: [Domino tiling of a $6 times 7$ grid using $1 times 2$ tiles (vertical vs. horizontal).],
  align(center, stack(
    dir: ttb,
    spacing: 0.55em,
    cetz.canvas({
      import cetz.draw: *
      let s = 0.55
      let doms = (
        (0, 0, 1, 2, true), (0, 2, 1, 2, true), (0, 4, 1, 2, true),
        (1, 0, 2, 1, false), (1, 1, 1, 2, true), (2, 1, 1, 2, true), (1, 3, 2, 1, false), (1, 4, 2, 1, false), (1, 5, 2, 1, false),
        (3, 0, 1, 2, true), (4, 0, 1, 2, true), (3, 2, 2, 1, false), (3, 3, 2, 1, false), (3, 4, 1, 2, true), (4, 4, 1, 2, true),
        (5, 0, 2, 1, false), (5, 1, 2, 1, false), (5, 2, 2, 1, false), (5, 3, 1, 2, true), (6, 3, 1, 2, true), (5, 5, 2, 1, false),
      )
      for (x, y, w, h, vert) in doms {
        let bg = if vert { diag-fill-blue } else { diag-fill-orange }
        rect((x * s, y * s), ((x + w) * s, (y + h) * s), fill: bg, stroke: 0.75pt + c_blue.darken(10%))
      }
      rect((0, 0), (7 * s, 6 * s), stroke: 1.0pt + black)
    }),
    diag-legend((
      (kind: "fill", color: diag-fill-blue, label: [Vertical $2 times 1$ domino]),
      (kind: "fill", color: diag-fill-orange, label: [Horizontal $1 times 2$ domino]),
    )),
  )),
) <fig-domino-example>

_Note: The number of domino tilings of an $n times m$ grid can in fact be computed in polynomial time via Kasteleyn's Pfaffian/determinant method on planar graphs (yielding a closed-form trigonometric product) @kasteleyn-dimers, but that algebraic approach is much more involved and beyond our scope here._

Here, what we want to do is to fill the rectangle column by column from left to right.

=== Full profile approach

#figure(
  caption: [Column boundary profile encoding straddling dominoes (`profile = 010010`).],
  align(center, cetz.canvas({
    import cetz.draw: *
    let s = 0.55
    rect((0, 0), (9 * s, 6 * s), fill: white, stroke: 0.9pt + black)
    for x in range(1, 9) { line((x * s, 0), (x * s, 6 * s), stroke: 0.35pt + diag-grid) }
    for y in range(1, 6) { line((0, y * s), (9 * s, y * s), stroke: 0.35pt + diag-grid) }
    rect((0, 0), (4 * s, 6 * s), fill: diag-fill-blue.transparentize(35%), stroke: none)
    rect((3 * s, 0 * s), (5 * s, 1 * s), fill: diag-fill-blue, stroke: 0.75pt + c_blue)
    rect((4 * s, 2 * s), (5 * s, 4 * s), fill: diag-fill-blue, stroke: 0.75pt + c_blue)
    rect((3 * s, 5 * s), (5 * s, 6 * s), fill: diag-fill-blue, stroke: 0.75pt + c_blue)
    rect((4 * s, 1 * s), (6 * s, 2 * s), fill: diag-fill-orange, stroke: 0.85pt + c_orange.darken(30%))
    rect((4 * s, 4 * s), (6 * s, 5 * s), fill: diag-fill-orange, stroke: 0.85pt + c_orange.darken(30%))
    line((5 * s, 0), (5 * s, 1 * s), (6 * s, 1 * s), (6 * s, 2 * s), (5 * s, 2 * s), (5 * s, 4 * s), (6 * s, 4 * s), (6 * s, 5 * s), (5 * s, 5 * s), (5 * s, 6 * s), stroke: 2.0pt + c_blue)
    for (row, bit) in ((5, `0`), (4, `1`), (3, `0`), (2, `0`), (1, `1`), (0, `0`)) {
      let col = if bit == `1` { c_orange.darken(40%) } else { c_blue }
      content((6.55 * s, (row + 0.5) * s), text(size: 7.5pt, weight: "bold", fill: col)[#bit])
    }
    content((0.5 * s, -0.35), text(size: 8pt)[$0$])
    content((4.5 * s, -0.35), text(size: 8pt)[$i - 1$])
  })),
) <fig-domino-profile>

$
  #text(10pt, fill: c_blue)[$"profile" = 010010$]
$

At this state, we have filled column $0$ to $i-1$. To fill column $i$, we want to know which tiles are straddling columns $i-1$ and $i$.

We want to remember the profile of the blue line. To do that, we use a bit sequence:
- $0$ means that the tile is not straddling
- $1$ means that the tile is straddling

We encode those bits as the number $p$ and we can define our state as:

$
  D[i,p] eq.def "number of ways to fill the first" i "columns with the profile" p
$

Now that we have our dynamic programming state, let's find our transitions.

#figure(
  caption: [Column transition from profile $p = 010010$ to compatible profile $q = 100001$.],
  align(center, cetz.canvas({
    import cetz.draw: *
    let s = 0.50
    let cols = 7
    let rows = 6
    // Light background grid
    for r in range(rows) {
      for c in range(cols) {
        let bg = if c < 3 {
          diag-fill-blue
        } else {
          white
        }
        rect((c * s, r * s), ((c + 1) * s, (r + 1) * s), fill: bg, stroke: 0.35pt + luma(215))
      }
    }
    // Incoming straddlers from column i - 1 into column i matching p = 010010
    rect((2 * s, 1 * s), (4 * s, 2 * s), fill: diag-fill-blue, stroke: 0.75pt + c_blue)
    rect((2 * s, 4 * s), (4 * s, 5 * s), fill: diag-fill-blue, stroke: 0.75pt + c_blue)
    // Transition dominoes placed to fill column i (and extend to q = 100001)
    rect((3 * s, 5 * s), (5 * s, 6 * s), fill: diag-fill-orange, stroke: 0.75pt + black)
    rect((3 * s, 2 * s), (4 * s, 4 * s), fill: diag-fill-blue, stroke: 0.75pt + black)
    rect((3 * s, 0 * s), (5 * s, 1 * s), fill: diag-fill-orange, stroke: 0.75pt + black)
    // Outer board frame
    rect((0, 0), (cols * s, rows * s), stroke: 0.85pt + black)
    // Old profile p (blue stepped line ending column i - 1)
    line(
      (3 * s - 0.02, 0),
      (3 * s - 0.02, 1 * s),
      (4 * s - 0.02, 1 * s),
      (4 * s - 0.02, 2 * s),
      (3 * s - 0.02, 2 * s),
      (3 * s - 0.02, 4 * s),
      (4 * s - 0.02, 4 * s),
      (4 * s - 0.02, 5 * s),
      (3 * s - 0.02, 5 * s),
      (3 * s - 0.02, 6 * s),
      stroke: 1.55pt + c_blue,
    )
    // New profile q (red stepped line ending column i)
    line(
      (5 * s + 0.02, 0),
      (5 * s + 0.02, 1 * s),
      (4 * s + 0.02, 1 * s),
      (4 * s + 0.02, 5 * s),
      (5 * s + 0.02, 5 * s),
      (5 * s + 0.02, 6 * s),
      stroke: 1.55pt + c_red,
    )
    content((0.5 * s, -0.32), text(size: 8pt)[$0$])
    content((2.5 * s, -0.32), text(size: 8pt)[$i - 1$])
    content((3.5 * s, -0.32), text(size: 8pt)[$i$])
    content((4.5 * s, -0.32), text(size: 8pt)[$i + 1$])
  }))
) <fig-domino-transition>

$
  #text(10pt, fill: c_blue)[$p = 010010$], quad #text(10pt, fill: c_red)[$q = 100001$]
$

$
  (i,p) -> (i+1,q)
$

To check if we can go from profile $p$ to $q$:
- When we have 2 profiles, there is a space between the 2 profiles. If this space can be filled by our tiles, then we can go from profile $p$ to $q$.

Our first state is $0$ column filled and then an empty profile $-> D[0,0] = 1$.

#pseudocode-alg(title: "Domino Tiling (Full Profile)")[
  + fun domino_tiling_full :: n:int -> m:int -> int
    + D = [0; m + 1, $2^n$]
    + $D_(0, 0) = 1$
    + *for* i = 0..m - 1
      + *for* p = 0..$2^n - 1$
        + *for* q = 0..$2^n - 1$
          + if comp p q n
            + $D_(i + 1, q)$ += $D_(i, p)$
    + return $D_(m, 0)$
]

When $i = m-1$ we do not need to iterate over all $q$ just $0$.

Check that we can go from $p$ to $q$:
- if $b_(i,p) = 0, b_(i,q) = 1$ you have to put a horizontal tile
- if $b_(i,p) = 0, b_(i,q) = 0$ you have to put a vertical tile

If there is a solution, it is unique. But in some cases we might not be able to put a tile, for example when we want to put a vertical tile, we need two consecutive bits to have the same configuration. If we do not have that we cannot go from $p$ to $q$.

To achieve the `comp` function, we could iterate over the bits. But let's use bitwise operations to achieve that in constant time. Let's enumerate our possible states for the bits of $p$ and $q$ ($b_(i,p) eq.def "the" i^"th" "bit of profile" p$):
- $b_(i,p) = b_(i,q) = 1$, we cannot go from $p$ to $q$.
  - to ensure that we do not have this state, we want $p \& q = 0$
- $b_(i,p) = 1, b_(i,q) = 0$, we can go from $p$ to $q$ and we do not need to put a tile.
- $b_(i,p) = 0, b_(i,q) = 1$, we can go from $p$ to $q$ and we need to put a horizontal tile.

- $b_(i,p) = 0, b_(i,q) = 0$, we can go from $p$ to $q$ and we need to put a vertical tile.

  But to do that, we need two consecutive rows with this state. This means that we need:
  - $(b_(i,p) = 0, b_(i,q) = 0) and (b_(i+1,p) = 0, b_(i+1,q) = 0)$
  - or $(b_(i,p) = 0, b_(i,q) = 0) and (b_(i-1,p) = 0, b_(i-1,q) = 0)$
  to be able to put a vertical tile.

  We compute (masked to the $n$ rows): $x = (tilde p \& tilde q) \& ((1 "<<" n) - 1)$
  $
    x = 00111101100110
  $

  Where a $1$ in $x$ means that we have $b_(i,p) = 0, b_(i,q) = 0$. Now, we need to check if all our $1$s can be split into adjacent pairs (one vertical tile per pair). The trick is to divide $x$ by $3$, because a pair of adjacent $1$s is $11_2 = 3_10$: if the $1$s are pairable, then $x$ is a sum of shifted $3$s, hence $x mod 3 = 0$.

  $
      x & = 00111101100110 \
    x/3 & = 00010100100010
  $

  So, if $x mod 3 != 0$, it means that we cannot divide all our $1$s into pairs.

  Then, we want to check that $y = x/3$ does not have two consecutive $1$s. To do that we check that $y \& (y "<<" 1) = 0$ (rejecting if $y \& (y "<<" 1) != 0$). This second check is necessary because divisibility by $3$ alone is not sufficient (counter-example: $x = 1001_2 = 9$ is divisible by $3$ but its $1$s are not pairable). The reason it works: if $y$ has no adjacent $1$s, then $3y = y + (y "<<" 1)$ produces no carries, so $x = y | (y "<<" 1)$ and every $1$ of $y$ yields an adjacent pair of $1$s in $x$; conversely, any pairable $x$ gives such a $y$.

We have our `comp` function working in $Omicron(1)$:

#pseudocode-alg(title: "Profile Compatibility")[
  + fun comp :: p:int -> q:int -> n:int -> bool
    + if (p & q) $!=$ 0
      + return false
    + x = (`~p & ~q`) & (`(1 << n) - 1`)
    + if $x mod 3 != 0$
      + return false
    + y = $floor(x / 3)$
    + if (y & (`y << 1`)) $!=$ 0
      + return false
    + return true
]

Now let's check our overall complexity for our solution. It is the product of our for-loops since $T("comp") = Omicron(1)$:

$
  T("solution") = Omicron(m dot 4^n)
$

Using a technique we previously used, we can decrease our complexity: instead of iterating over all possible profiles and checking if they are compatible, we can iterate only over the compatible ones. This would decrease our complexity to less than $Omicron(m dot 3^n)$ (we get rid of profiles containing $b_(i,p) = b_(i,q) = 1$ and those containing $b_(i,p) = 0, b_(i,q) = 0$ not in pairs).

=== Broken profile approach

The objective here is to reduce our time and code complexity.

We face a problem that we already encountered once: we have too many transitions between 2 states and this makes our complexity explode. We need to redefine our states and their transitions. Until now, when we were going from $i-1$ to $i$, we were adding $n$ squares to our column. From now on, we want to add only 1 square to our column from one state to another.

We have filled the first $i$ columns ($0..i-1$) and the first $j$ cells of column $i$.

Again, we keep track of the straddling tiles:

$
  D[i,j,p] eq.def & "number of ways to fill the first" i "columns" \
                  & + j "squares with profile" p
$

Our state looks a bit complicated, but we are going to have much simpler transitions.

#figure(
  caption: [Broken-profile DP advancing one cell $(i, j) -> (i, j+1)$.],
  align(center, cetz.canvas({
    import cetz.draw: *
    let s = 0.58
    rect((0, 0), (6 * s, 4 * s), fill: white, stroke: 0.9pt + black)
    rect((0, 0), (3 * s, 4 * s), fill: diag-fill-blue, stroke: none)
    rect((3 * s, 2 * s), (4 * s, 4 * s), fill: diag-fill-blue, stroke: none)
    rect((3 * s, 1 * s), (4 * s, 2 * s), fill: diag-fill-red, stroke: 0.9pt + c_red)
    content((3.5 * s, 1.5 * s), text(size: 6.5pt, weight: "bold", fill: c_red)[`(i,j)`])
    for x in range(1, 6) { line((x * s, 0), (x * s, 4 * s), stroke: 0.45pt + luma(150)) }
    for y in range(1, 4) { line((0, y * s), (6 * s, y * s), stroke: 0.45pt + luma(150)) }
    rect((0, 0), (6 * s, 4 * s), stroke: 0.9pt + black)
    line((4 * s, 4 * s), (4 * s, 2 * s), (3 * s, 2 * s), (3 * s, 0), stroke: 2.0pt + c_blue)
    line((4 * s, 2 * s), (4 * s, 1 * s), (3 * s, 1 * s), stroke: 2.0pt + c_red)
    content((0.5 * s, -0.35), text(size: 8pt)[$0$])
    content((3.5 * s, -0.35), text(size: 8pt)[$i$])
    content((-0.35, 1.5 * s), text(size: 8pt)[$j$])
  })),
) <fig-domino-broken>

$
  (i,j) -> (i,j+1)
$

There are 2 possibilities for $(i,j)$:
+ The square we want to fill is already filled (either by a horizontal tile straddling from column $i - 1$ or by a vertical tile extending down from $(i, j - 1)$).

  It means that $b_(j,p) = 1$; it becomes $0$ in the profile $q$ ($b_(j,q) = 0$). The next state is:
  $
    b_(j,p) = 1 quad ==> quad (i,j,p) -> (i,j+1,q) quad "where" b_(j,q) = 0
  $
+ It is empty, then 2 choices:
  - put a horizontal tile:
  $
    b_(j,p) = 0 quad ==> quad (i,j,p) -> (i,j+1,q) quad "where" b_(j,q) = 1
  $
  - put a vertical tile. To do that, we need $j < n - 1$ and $b_(j+1,p) = 0$:
  $
    j < n - 1, space.med b_(j,p) = 0, space.med b_(j+1,p) = 0 quad ==> quad (i,j,p) -> (i,j+1,q) quad "where" b_(j,q) = 0 and b_(j+1,q) = 1
  $

#pseudocode-alg(title: "Domino Tiling (Broken Profile)")[
  + fun domino_tiling_broken :: n:int -> m:int -> int
    + D = [0; m + 1, n + 1, $2^n$]
    + $D_(0, 0, 0) = 1$
    + *for* i = 0..m - 1
      + *for* j = 0..n - 1
        + *for* p = 0..$2^n - 1$
          + if (p & (`1 << j`)) $!=$ 0
            + q = p - (`1 << j`)
            + $D_(i, j + 1, q)$ += $D_(i, j, p)$
          + else
            + q = p + (`1 << j`)
            + $D_(i, j + 1, q)$ += $D_(i, j, p)$
            + if $j < n - 1$ && (p & (`1 << (j + 1)`)) == 0
              + q = p + (`1 << (j + 1)`)
              + $D_(i, j + 1, q)$ += $D_(i, j, p)$
      + *for* p = 0..$2^n - 1$
        + $D_(i + 1, 0, p) = D_(i, n, p)$ #alg-comment[Transition from i -> i + 1]
    + return $D_(m, 0, 0)$
]

Our overall complexity is $Omicron(n dot m dot 2^n)$

These techniques are useful when you build a solution layer by layer only using the previous layer. Mostly in $2D$ grid problems that we fill row by row or column by column.

Here we counted the number of ways to fill the grid, but we can imagine optimisation problems too, where for example each square has a cost and the manner of filling it costs less or more.

== A second problem on profiles (Grid colouring)

#figure(
  caption: [$n times m$ grid to be coloured black and white.],
  align(center, cetz.canvas({
    import cetz.draw: *
    let s = 0.42
    let cols = 10
    let rows = 5
    for r in range(rows) {
      for c in range(cols) {
        rect((c * s, r * s), ((c + 1) * s, (r + 1) * s), fill: white, stroke: 0.45pt + luma(165))
      }
    }
    rect((0, 0), (cols * s, rows * s), stroke: 0.85pt + black)
    content((-0.32, rows * s / 2), text(size: 8.5pt, fill: diag-muted)[$n$])
    content((cols * s / 2, -0.32), text(size: 8.5pt, fill: diag-muted)[$m$])
  }))
) <fig-grid-color-empty>

We have an $n times m$ grid. Our objective is to count the number of valid black-and-white colourings of the $n times m$ grid --- colouring each $1 times 1$ square black or white --- such that no monochromatic $2 times 2$ subgrid exists (neither of these patterns occurs):

#figure(
  kind: image,
  caption: [Forbidden monochromatic $2 times 2$ patterns (all black or all white).],
  align(center, diag-panel(
    columns: 2,
    divider: true,
    gutter: 2.0em,
    (
      [Forbidden All-Black $2 times 2$],
      table(columns: (1.35em, 1.35em), rows: 1.35em, stroke: 0.8pt + black, fill: luma(35), [], [], [], []),
    ),
    (
      [Forbidden All-White $2 times 2$],
      table(columns: (1.35em, 1.35em), rows: 1.35em, stroke: 0.8pt + black, fill: white, [], [], [], []),
    ),
  )),
) <fig-grid-color-forbidden>

Here, we can see that if we are colouring column by column, we only need to know the state of the last coloured column to fill the new one.

Using the broken profile approach, we do:

#figure(
  kind: image,
  caption: [Broken profile of length $n + 1$ tracking the 3 checked $2 times 2$ neighbours of $(i, j)$.],
  align(center, stack(
    dir: ttb,
    spacing: 0.55em,
    cetz.canvas({
      import cetz.draw: *
      let s = 0.62
      rect((0, 0), (6 * s, 4 * s), fill: white, stroke: 0.9pt + black)
      rect((0, 0), (3 * s, 4 * s), fill: diag-fill-blue, stroke: none)
      rect((3 * s, 2 * s), (4 * s, 4 * s), fill: diag-fill-blue, stroke: none)
      for (nx, ny) in ((2, 1), (2, 2), (3, 2)) {
        rect((nx * s, ny * s), ((nx + 1) * s, (ny + 1) * s), fill: diag-fill-orange, stroke: none)
      }
      rect((3 * s, 1 * s), (4 * s, 2 * s), fill: diag-fill-red, stroke: none)
      for x in range(1, 6) { line((x * s, 0), (x * s, 4 * s), stroke: 0.45pt + luma(145)) }
      for y in range(1, 4) { line((0, y * s), (6 * s, y * s), stroke: 0.45pt + luma(145)) }
      rect((0, 0), (6 * s, 4 * s), stroke: 0.9pt + black)
      content((3.5 * s, 1.5 * s), text(size: 7pt, weight: "bold", fill: c_red)[`(i,j)`])
      line((2 * s, 0), (2 * s, 3 * s), (3 * s, 3 * s), (3 * s, 4 * s), stroke: 1.1pt + diag-muted)
      line((4 * s, 4 * s), (4 * s, 2 * s), (3 * s, 2 * s), (3 * s, 0), stroke: 2.0pt + c_blue)
      line((4 * s, 2 * s), (4 * s, 1 * s), (3 * s, 1 * s), stroke: 2.0pt + c_red)
      content((0.5 * s, -0.35), text(size: 8pt)[$0$])
      content((3.5 * s, -0.35), text(size: 8pt)[$i$])
      content((-0.35, 1.5 * s), text(size: 8pt)[$j$])
      line((2.0 * s, -0.62), (4.0 * s, -0.62), mark: (start: "stealth", end: "stealth", fill: c_blue, size: 0.12), stroke: 0.8pt + c_blue)
      content((3.0 * s, -0.92), text(size: 8pt, fill: c_blue)[profile $p$ ($n + 1$ cells)])
    }),
    diag-legend((
      (kind: "fill", color: diag-fill-blue, label: [Already coloured]),
      (kind: "fill", color: diag-fill-orange, label: [3 checked $2 times 2$ neighbours]),
      (kind: "fill", color: diag-fill-red, label: [Current cell `(i, j)`]),
      (kind: "line", color: c_blue, label: [Profile $p$ (between grey & blue lines)]),
    )),
  )),
) <fig-grid-color-profile>

- If all three adjacent squares are the same colour, then we have no other choice than colouring our current square with the other colour.
- Else, we can do both.

The algorithm is basically the same, but $p$ is of length $n+1$ because we need to keep track of the diagonal neighbour at position $(i-1,j-1)$.
