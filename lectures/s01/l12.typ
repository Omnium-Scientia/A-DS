#import "/lib/helpers.typ": *

#cite(label("ads-s1-e12"), form: none)

Knapsack problem is a fundamental problem in computer science. You can encounter it in many situations and real-life problems.

It is then an important thing to know how to recognise those problems and know what the options are to solve them.

== Problem statement

You have $n$ items.

Each item has a weight and a cost: $forall i in bracket.stroked.l 0,n-1 bracket.stroked.r | I_i -> (w_i, c_i)$

You also have a knapsack of capacity $S$.

Your objective is to put items in the knapsack in order to maximise its cost while not exceeding its capacity:

$
  cases(
    sum_i w_i lt.eq.slant S,
    sum_i c_i "is maximised"
  )
$

This optimisation problem is NP-hard (its decision version is NP-complete; we will discuss and define these complexity classes more in the last lecture of semester 2). For now, let's just say that no polynomial-time algorithm is known for this problem in general (though exact solutions exist in exponential time, e.g. $Omicron(2^n)$).

If there is no additional constraint, it is unlikely to be solvable in polynomial time.

But, with additional constraints it is possible.

== No cost

$
  forall i, c_i = w_i
$

Then we want:

$
  cases(
    sum_i w_i lt.eq.slant S,
    sum_i w_i "is maximised"
  )
$

This is still NP-hard (NP-complete as a decision problem).

But what we can do is:

$
  D[i,j] eq.def "it is possible to have subset of" I[0..i-1] "with" sum w = j
$

+ the set contains $i-1$:
  $D[i,j] = D[i-1,j-w_(i-1)]$
+ the set does not contain $i-1$:
  $D[i,j] = D[i-1,j]$

At the end (with base cases $D[0, 0] = "true"$ and $D[0, j] = "false"$ for $j > 0$):
$
  D[i,j] = cases(
    D[i-1, j-w_(i-1)] or D[i-1, j] & "if" j gt.eq.slant w_(i-1),
    D[i-1, j] & "otherwise"
  )
$

Example:

$
  w & = 5, 3, 2, 3 \
  S & = 9
$

#figure(
  caption: [Subset-sum DP table for $w = [5, 3, 2, 3]$ and capacity $S = 9$.],
  align(center, diag-dp-table(
    ([$emptyset$], [$w_0 = 5$], [$w_1 = 3$], [$w_2 = 2$], [$w_3 = 3$]),
    range(10).map(s => $#s$),
    (
      ([T], [F], [F], [F], [F], [F], [F], [F], [F], [F]),
      ([T], [F], [F], [F], [F], [T], [F], [F], [F], [F]),
      ([T], [F], [F], [T], [F], [T], [F], [F], [T], [F]),
      ([T], [F], [T], [T], [F], [T], [F], [T], [T], [F]),
      ([T], [F], [T], [T], [F], [T], [T], [T], [T], [F]),
    ),
    corner: text(size: 8pt)[$i$ / $j$],
    cell-width: 1.9em,
    cell-height: 1.55em,
    highlights: (
      "0,0": diag-fill-blue,
      "1,5": diag-fill-blue,
      "2,3": diag-fill-blue,
      "2,8": diag-fill-blue,
      "3,2": diag-fill-blue,
      "3,7": diag-fill-blue,
      "4,6": diag-fill-blue,
      "4,8": diag-fill-orange,
    ),
    bold-cells: ("4,8",),
  )),
) <fig-knapsack-bool>

$
  "T" = "true" \/ "F" = "false"
$

To maximise the weight, we take the rightmost `T` element in the last row.

To get what we put in our maximised set, we retrace our steps.

== Cost, all integers

$
  forall i, w_i in NN, S in NN, S lt.tilde 10^6
$

To solve this problem, we use the same technique as for the previous section. But, instead of true or false, we put our cost in the cell.

$
  D[i,j] eq.def max_(M subset.eq [0..i-1] \ sum_(k in M) w_k = j) sum_(k in M) c_k
$

We use the same approach (with base cases $D[0, 0] = 0$ and $D[0, j] = -infinity$ for $j > 0$):
+ the set contains $i-1$ (if $j gt.eq.slant w_(i-1)$)
  $
    D[i-1,j-w_(i-1)] + c_(i-1)
  $
+ the set does not contain $i-1$
  $
    D[i-1,j]
  $

$
  D[i,j] = cases(
    max(D[i-1,j-w_(i-1)] + c_(i-1), D[i-1,j]) & "if" j gt.eq.slant w_(i-1),
    D[i-1,j] & "otherwise"
  )
$

Example:

$
  w & = 5, 3, 2, 3 \
  c & = 3, 2, 5, 3 \
  S & = 9
$

#figure(
  caption: [0-1 Knapsack DP table for $w = [5, 3, 2, 3]$, $c = [3, 2, 5, 3]$, and $S = 9$ (blue: newly improved cells per row; orange: optimal traceback path yielding cost $10$).],
  align(center, diag-dp-table(
    ([$emptyset$], [$(5, 3)$], [$(3, 2)$], [$(2, 5)$], [$(3, 3)$]),
    range(10).map(s => $#s$),
    (
      (
        [$0$],
        [$-infinity$],
        [$-infinity$],
        [$-infinity$],
        [$-infinity$],
        [$-infinity$],
        [$-infinity$],
        [$-infinity$],
        [$-infinity$],
        [$-infinity$],
      ),
      (
        [$0$],
        [$-infinity$],
        [$-infinity$],
        [$-infinity$],
        [$-infinity$],
        [$3$],
        [$-infinity$],
        [$-infinity$],
        [$-infinity$],
        [$-infinity$],
      ),
      (
        [$0$],
        [$-infinity$],
        [$-infinity$],
        [$2$],
        [$-infinity$],
        [$3$],
        [$-infinity$],
        [$-infinity$],
        [$5$],
        [$-infinity$],
      ),
      ([$0$], [$-infinity$], [$5$], [$2$], [$-infinity$], [$7$], [$-infinity$], [$8$], [$5$], [$-infinity$]),
      ([$0$], [$-infinity$], [$5$], [$3$], [$-infinity$], [$8$], [$5$], [$8$], [$10$], [$-infinity$]),
    ),
    corner: text(size: 8pt)[$i$ / $j$],
    cell-width: 1.9em,
    cell-height: 1.55em,
    body-size: 8pt,
    highlights: (
      "0,0": diag-fill-orange,
      "1,0": diag-fill-orange,
      "1,5": diag-fill-blue,
      "2,3": diag-fill-orange,
      "2,8": diag-fill-blue,
      "3,2": diag-fill-blue,
      "3,5": diag-fill-orange,
      "3,7": diag-fill-blue,
      "4,3": diag-fill-blue,
      "4,5": diag-fill-blue,
      "4,6": diag-fill-blue,
      "4,8": diag-fill-orange,
    ),
    bold-cells: ("0,0", "1,0", "2,3", "3,5", "4,8"),
  )),
) <fig-knapsack-cost>

Our answer is $limits(max)_j D[n,j]$

To get all our chosen elements, we retrace our steps.

Our algorithm complexity is $Omicron(n dot S)$.

In those cases, we can use the fact that since any chosen subset's weight sum is $lt.eq.slant S$ and $S$ is small, the total weight we need to track is also small. And since we only have integers, there are not too many cases to handle. This allows us to have an array of size $S$. The fact that $S$ is small is really important since $S$ is part of our complexity.

== Small integer costs

$
  sum_i c_i -> "small" \ c_i - "integers"
$

This is part of the homework tasks. The idea is basically the same, but instead of having the weight as the state of our dynamic programming we have the costs.

== $n$ is very small

$
  2^n - "small enough" \ n tilde.eq 25
$

The idea here is since $n$ is small, the solution will be the naive one. We iterate over all the possible subsets.

To achieve that, we want to enumerate all the subsets.

We want to make a bijection between:

$
  "subset of" bracket.stroked.l 0, n-1 bracket.stroked.r <-> bracket.stroked.l 0, 2^n - 1 bracket.stroked.r
$

We are going to use the bit in our number to enumerate our subsets.

$
  X = {1,2,4} <-> X = 0010110_2 = 22_10
$

Let's try to implement all the common subset operations with these integers.

=== Singleton

$
  X = {i} <-> X = 1 "<<" i = 2^i
$

=== Union

The $i^"th"$ bit of our number is $1$ if and only if the $i^"th"$ bit of at least one of the two sets we are taking the union of is $1$.

This is the bit-wise or:
$
  X union Y <-> X bar.v Y
$

=== Intersection

$
  X inter Y <-> X \& Y
$

Elements that are in $X$ and $Y$. The $i^"th"$ bit of our resulting set is set to $1$ if both $i^"th"$ bits are set to $1$ for $X$ and $Y$. This is the bit-wise and.

=== Difference

We want all the elements of $X$ that are not in $Y$.

In the general case: $X \\ Y <-> X \& (tilde Y)$

If $Y subset.eq X$: $X \\ Y <-> X - Y "or" X "^" Y$

=== Element belonging to the subset

$
  i in X <-> (X \& (1 "<<" i)) > 0 "or" ((X ">>" i) \& 1) > 0
$

From now, iterating over all subsets is just iterating from $0$ to $2^n - 1$.

#pseudocode-alg(title: "Knapsack (Subset Enumeration)")[
  + fun knapsack :: w:[int] -> c:[int] -> S:int -> int
    + n = $|w|$
    + ans = 0
    + *for* X = 0..$2^n - 1$
      + sw = 0
      + sc = 0
      + *for* i = 0..n - 1
        + if (X & (`1 << i`)) > 0
          + sc += $c_i$
          + sw += $w_i$
      + if sw $lt.eq.slant$ S
        + ans = $max("sc", "ans")$
    + return ans
]

Our complexity here is $Omicron(2^n dot n)$. We want to optimise that complexity (the $2^n$ part especially).

=== Meet in the middle optimisation

$
  underbrace(underbracket(#text(fill: c_blue)[$0 med 0 med 0 med 0 med dots.c$], n/2) underbracket(#text(fill: c_red)[$dots.c med 0 med 0 med 0 med 0$], n/2), n) quad : quad #text(fill: c_blue)[$X$], space.med #text(fill: c_red)[$Y$]
$

We want to iterate over $X$ and $Y$ separately.

$
  (1) quad cases(
    sum_(i in X) w_i + sum_(i in Y) w_i lt.eq.slant S,
    sum_(i in X) c_i + sum_(i in Y) c_i -> "maximised"
  )
$

We do not want to iterate over all $X$ and $Y$ or our optimisation will be worth nothing.

We want the optimal $Y$ for each $X$.

Let's see: if we fix the value of $X$, what constraint do we have on $Y$ from $(1)$?

$
  (2) quad cases(
    sum_(i in Y) w_i lt.eq.slant S - sum_(i in X) w_i,
    sum_(i in Y) c_i -> "maximised"
  )
$

Our new objective is to solve $(2)$ for $Y$ without going through every possible $Y$. To achieve that, we make a sorted array of $Y$, sorted by $sum_(i in Y) w_i$. We can then separate this array into two parts:

$
  [Y_0, dots.c, Y_i, Y_(i+1), dots.c, Y_(2^(n/2) - 1)] -> forall j in bracket.stroked.l 0, i bracket.stroked.r, quad sum_(k in Y_j) w_k lt.eq.slant S - sum_(k in X) w_k
$

We can find this prefix using binary search, and precomputing the prefix maxima of $sum_(k in Y_j) c_k$ lets us query the max value over $[0..i]$ in $Omicron(1)$.

With this optimisation, our complexity is now $Omicron(2^(n/2) dot n)$.

== Multi-knapsack

$
  n - "items" \ "weights": w_i \ S
$

We want to minimise the number of knapsacks needed to hold all items.

Example:

#grid(
  align: center,
  columns: (50%, 50%),
  $
    w & = 2, 5, 3, 1, 4, 8 \
    S & = 9
  $,
  $
    K_1 & = {5, 2} \
    K_2 & = {8, 1} \
    K_3 & = {3, 4}
  $,
)

$
  forall i, quad sum_(w in K_i) w lt.eq.slant S
$

For this kind of problem, even if integers are small, it is hard to solve because we want to remember all knapsack values, not only 1.

We define our algorithm state by:

$
  D[X] eq.def "min number of knapsacks to put all elements in" X
$

$
  D[X] = limits(min)_(Y subset.eq X, Y != emptyset \ sum_(w in Y) w lt.eq.slant S)(1 + D[X \\ Y])
$

#pseudocode-alg(title: "Multi-Knapsack (Naive)")[
  + fun multi_knapsack_naive :: w:[int] -> S:int -> int
    + n = $|w|$
    + D = [$+infinity$; $2^n$]
    + $D_0 = 0$
    + *for* X = 1..$2^n - 1$
      + *for* Y = 1..$2^n - 1$
        + if $Y subset.eq X$ && $sum_(i in Y) w_i lt.eq.slant S$ #alg-comment[can precompute the sum]
          + $D_X = min(D_X, D_(X - Y) + 1)$
    + return $D_(2^n - 1)$
]

This algorithm runs in $Omicron(4^n)$. Which is bad.

Let's optimise our algorithm by iterating only over the $Y$ that are a subset of $X$.

#pseudocode-alg(title: "Multi-Knapsack (Subset Iteration)")[
  + fun multi_knapsack_subsets :: w:[int] -> S:int -> int
    + n = $|w|$
    + D = [$+infinity$; $2^n$]
    + $D_0 = 0$
    + *for* X = 1..$2^n - 1$
      + *for* Y $subset.eq$ X, $Y != emptyset$
        + if $sum_(i in Y) w_i lt.eq.slant S$
          + $D_X = min(D_X, D_(X - Y) + 1)$
    + return $D_(2^n - 1)$
]

Here we go through all pairs $(X,Y)$ such that $Y subset.eq X$.

We only have 3 possible cases:
- the element is in neither $X$ nor $Y$
- the element is in $X$ but not $Y$
- the element is in $X$ and $Y$
We then have only $Omicron(3^n)$ possibilities to go through.

With this optimisation, our complexity goes from $Omicron(4^n)$ to $Omicron(3^n)$.

The idea to iterate over all the subsets of $X$ is to begin with $Y = X$ and then by decreasing $Y$ from $X$ to $0$, we get all of its subsets.

$
   X = & 1 0 0 1 0 1 1 0 \
  Y -> & 1 0 0 1 0 1 1 0 \
       & 1 0 0 1 0 1 0 0 \
       & 1 0 0 1 0 0 1 0 \
       & 1 0 0 1 0 0 0 0 \
       & 1 0 0 0 0 1 1 0 \
       & dots.v \
       & 0 0 0 0 0 0 0 0
$

To go from one iteration of $Y$ to another:

#figure(
  kind: image,
  caption: [Bitmask submask iteration step $Y' = (Y - 1) \& X$.],
  align(center, stack(
    dir: ttb,
    spacing: 0.55em,
    diag-bitmask((1, 0, 1, 1, 0, 1, 0), label: $X =$, highlights: (
      "0": diag-fill-blue,
      "2": diag-fill-blue,
      "3": diag-fill-blue,
      "5": diag-fill-blue,
    )),
    diag-bitmask((1, 0, 1, 1, 0, 1, 0), label: $Y =$, highlights: (
      "0": diag-fill-blue,
      "2": diag-fill-blue,
      "3": diag-fill-blue,
      "5": diag-fill-orange,
    )),
    diag-bitmask((1, 0, 1, 1, 0, 0, 0), label: $Y' =$, highlights: (
      "0": diag-fill-blue,
      "2": diag-fill-blue,
      "3": diag-fill-blue,
      "5": diag-fill-red,
    )),
    text(size: 8.5pt, fill: c_red)[$Y' = (Y - 1) \& X$],
  )),
) <fig-bitmask-submask>

Iterating with this formula for $Y$ will give all the subsets of $X$.

#pseudocode-alg(title: "Multi-Knapsack (Bitmask Subsets)")[
  + fun multi_knapsack_bitmask :: w:[int] -> S:int -> int
    + n = $|w|$
    + D = [$+infinity$; $2^n$]
    + $D_0 = 0$
    + *for* X = 1..$2^n - 1$
      + *for* Y = X; Y > 0; Y = (Y - 1) & X
        + if $sum_(i in Y) w_i lt.eq.slant S$
          + $D_X = min(D_X, D_(X - Y) + 1)$
    + return $D_(2^n - 1)$
]

This is quite a universal technique when we want to split a set into subsets maintaining a property.

But in this specific problem, we can do even better. Our number of states is $Omicron(2^n)$ but our overall complexity is $Omicron(3^n)$. This happens because we have too many transitions between our states.

Instead of adding elements in groups, we want to add them 1 by 1.

We have $A$ knapsacks and only 1 of them is not full. We add elements one by one to it and keep track of its weight $B$. When this knapsack is full, we create a new empty one.

Our state is:

$
  D[X] eq.def (A,B)
$

- Here, we want to optimise both $A$ and $B$. Usually this is not possible. It is here because we want to minimise the pair. We optimise $A$ and then $B$.

  Compare $(A_1,B_1)$ and $(A_2,B_2)$:
  - $A_1 lt.eq.slant A_2, B_1 lt.eq.slant B_2 => (A_1,B_1) lt.eq.slant (A_2,B_2)$
  - $A_1 < A_2, B_1 > B_2 => (A_1,B_1) lt.eq.slant (A_2,B_2)$,
    because $(A_1,B_1) lt.eq.slant (A_1 + 1, 0) lt.eq.slant (A_2,B_2)$
  // Do the schema

  In short, we have two parameters to optimise but they do not have the same priority.

With base case $D[emptyset] = (1, 0)$, in our transition we consider every element $i in X$, coming from $(A, B) = D[X \\ {i}]$, and take the lexicographic minimum over all $i in X$:
- If $(B + w_i) lt.eq.slant S$, candidate is $(A, B + w_i)$
- Else $(B + w_i) > S$, candidate is $(A + 1, w_i)$

$
  D[X] = min_(i in X) cases(
    (A, B + w_i) & "if" B + w_i lt.eq.slant S,
    (A + 1, w_i) & "if" B + w_i > S
  ) quad "where" (A, B) = D[X \\ {i}]
$

_Notes: we assume $forall i, w_i lt.eq.slant S$ (an item heavier than $S$ can never fit, so no solution exists). Also, the base case $D[emptyset] = (1, 0)$ means the empty set "uses" one empty knapsack, so for $n = 0$ the answer would read $1$ instead of $0$ --- irrelevant in practice but worth knowing._

Our number of incoming transitions into a state is now at most $n$ (one per element $i in X$) instead of $2^n$.

With this technique, we obtain a complexity of $Omicron(2^n dot n)$. The final answer is the $A$ component of $D[{0..n-1}]$ (i.e. $D[2^n - 1]$).
