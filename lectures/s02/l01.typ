#import "/lib/helpers.typ": *

#cite(label("ads-s2-e1"), form: none)

You want to solve the following problem:
- You have an array of $a$ size $n$.
- You want to perform the following operation on your array:
  - `set(i,v)`: set the $i^("th")$ element to the value $v$.
  - `op(l,r)`: perform the operation `op` on the segment $[l,r[$.

== Sum segment tree <S2L1S11>

Let's begin with `op = sum` where $"sum"(l,r) = sum_(i = l)^(r-1) a[i]$.

Segment trees are binary tree where:
- each leaf is an element of $a$
- each parent is (in the case of sum), the sum of its 2 children.

Example with $a[5;1;3;2;6;2;4;7]$:

#let y = 1
#let (N, H, I, Q, R, S, T, L, M, O, P, U, V, W, Y) = (
    (-1.5, 0),
    (-2.75, y),
    (-0.25, y),
    (-3.25, 2 * y),
    (-2.25, 2 * y),
    (-0.75, 2 * y),
    (0.25, 2 * y),
    (-3.5, 3 * y),
    (-3, 3 * y),
    (-2.5, 3 * y),
    (-2, 3 * y),
    (-1, 3 * y),
    (-0.5, 3 * y),
    (0, 3 * y),
    (0.5, 3 * y),
)
#align(center, diagram(
  node(N, $30$),

  node(H, $11$),
  node(I, $19$),

  node(Q, $6$),
  node(R, $5$),
  node(S, $8$),
  node(T, $11$),

  node(L, $5$),
  node(M, $1$),
  node(O, $3$),
  node(P, $2$),
  node(U, $6$),
  node(V, $2$),
  node(W, $4$),
  node(Y, $7$),

  edge(N, H, "-"),
  edge(N, I, "-"),

  edge(H, Q, "-"),
  edge(H, R, "-"),
  edge(I, S, "-"),
  edge(I, T, "-"),

  edge(Q, L, "-"),
  edge(Q, M, "-"),
  edge(R, O, "-"),
  edge(R, P, "-"),
  edge(S, U, "-"),
  edge(S, V, "-"),
  edge(T, W, "-"),
  edge(T, Y, "-"),
))

_Note: Here, we work with tree where $n = 2^k$. We can also imagine non-balanced tree as:_

#align(center, diagram(
  let y = 0.75,
  let (I, Q, R) = (
    (-0.25, 2 * y),
    (-3.25, 2 * y),
    (-2.25, 2 * y),
  ),

  node(N, $circle$),

  node(H, $circle$),
  node(I, $circle$),

  node(Q, $circle$),
  node(R, $circle$),

  edge(N, H, "-"),
  edge(N, I, "-"),

  edge(H, Q, "-"),
  edge(H, R, "-"),
))

_We will not consider them in this lecture but they work well too, they are just less convenient to use for educational purpose._

Why we can do that? Because in the case of $n != 2^k$ we can always add empty element so we have $n' = 2^k < 2n$ leaves. Since we are going to work mostly on asymptotic this will not matter that much.

The number of nodes in our segment tree will be $2n - 1$.

The height of our segment tree is $log_2 n$. With that, both our `set` and `sum` complexity will be $Omicron(log n)$.

How the tree work? Each node of our tree is accountable for the sum of a segment. So each leaf is accountable for the sum of 1 element and the root of the tree is accountable for the sum of the whole segment.

== Set operation

- We change the leaf.
- We change each node accountable for a sum that contain our leaf.

This represent 1 node per layer and we go from leaf to root so we have at much $log_2 n$ sum to do. Set then as a complexity of $Omicron(log n)$ (which, for now does not appear as something good because set operation are $Omicron(1)$ complexity in classical array).

Recall the tree example we gave in @S2L1S11, let's change last 2 by 5 `set(5,5)`:

#let y = 1
#let (I, Q, R) = (
    (-0.25, y),
    (-3.25, 2 * y),
    (-2.25, 2 * y),
  )
#align(center, diagram(
  node(N, text(red)[$33$]),

  node(H, $11$),
  node(I, text(red)[$22$]),

  node(Q, $6$),
  node(R, $5$),
  node(S, text(red)[$11$]),
  node(T, $11$),

  node(L, $5$),
  node(M, $1$),
  node(O, $3$),
  node(P, $2$),
  node(U, $6$),
  node(V, text(red)[$5$]),
  node(W, $4$),
  node(Y, $7$),

  edge(N, H, "-"),
  edge(N, I, "<-", stroke: red),

  edge(H, Q, "-"),
  edge(H, R, "-"),
  edge(I, S, "<-", stroke: red),
  edge(I, T, "-"),

  edge(Q, L, "-"),
  edge(Q, M, "-"),
  edge(R, O, "-"),
  edge(R, P, "-"),
  edge(S, U, "-"),
  edge(S, V, "<-", stroke: red),
  edge(T, W, "-"),
  edge(T, Y, "-"),
))

== Sum operation

The objective to take pre-calculated segments to combine then and make our sum.

The question is now : how to get each segment of the sum in $Omicron(log n)$ time?

The idea is to make a recursion from root to leaf to find the ones that are in our segment sum. But since doing that would make us recurse on all the tree, we need to add 2 optimisations:
- If the current node is the sum of a segment that do not overlap with our wanted segment, we return early.
- If the current node is the sum of a segment that is completely in our wanted range, we add it to the result and return early.

With those optimisation, almost all of the calls result in one of our optimisation. Indeed, in our segment tree, none of our segment overlap. So in each layer, we have at most 1 segment that contain our left border and also one that contain our right border. So in each layer, we have at most 2 segments continuing the recursion.

Since we have $log_2 n$ layer in our tree, we have no more than $2 dot log n$ segment of recursion and there is at most $2 dot log n + 1$ nodes that return. This means that we have at most $4 dot log n$ operations in our sum, so we have $T("sum") = Omicron(log n)$.

== Implementation

```
class Node {
    Node *left,
    Node *right,
    int value,
    (int, int) segment
}
```

This implementation work but is not the most efficient because of the number of class instantiation.

We are going to use a different one, we assign indexes to nodes the following way (an indexing we previously used):

#align(center, diagram(
  node(N, $x$),
  node(H, $2x + 1$),
  node(I, $2x + 2$),

  edge(N, H, "-"),
  edge(N, I, "-"),
))

With this structure, we can put our array in an array. We also need to know what are the borders of our segments, instead of storing them, we will compute them on the fly.

$
  x attach(arrow.long, t: "borders") [l x, r x] \
  2 dot x + 1 attach(arrow.long, t: "borders") [l x, l x + floor((r x - l x) / 2)] \
  2 dot x + 2 attach(arrow.long, t: "borders") [l x + floor((r x - l x) / 2), r x]
$

For set, we have the following recursive procedure with the parameters:
- $i$, the node we change the value of.
- $v$, the value we what to change $i$ to.
- $x$, the current node.
- $l x, r x$, its borders ($l x$ included, $r x$ excluded).

#pseudocode-alg(title: "Sum Segment Tree Set")[
  + fun set :: T:SegTree -> i:int -> v:int -> x:int -> lx:int -> rx:int -> void
    + if rx - lx == 1
      + $T."tree"_x = v$
      + return
    + m = $l x + floor((r x - l x) / 2)$
    + if $i < m$
      + set T i v ($2x + 1$) lx m
    + else
      + set T i v ($2x + 2$) m rx
    + $T."tree"_x = T."tree"_(2x + 1) + T."tree"_(2x + 2)$
]

For sum, we have:
- $l, r$, left and right borders we want the sum of.
- $x$, the current node.
- $l x, r x$, the current borders.

#pseudocode-alg(title: "Sum Segment Tree Query")[
  + fun sum :: T:SegTree -> l:int -> r:int -> x:int -> lx:int -> rx:int -> int
    + if $l gt.eq.slant r x$ || $l x gt.eq.slant r$ #alg-comment[segment outside of the range]
      + return 0
    + if $l lt.eq.slant l x$ && $r gt.eq.slant r x$ #alg-comment[segment totally in the range]
      + return $T."tree"_x$
    + m = $l x + floor((r x - l x) / 2)$
    + $s_1$ = sum T l r ($2x + 1$) lx m
    + $s_2$ = sum T l r ($2x + 2$) m rx
    + return $s_1 + s_2$
]

== Other functions for operations

If it were only for sum, the usefulness of this data structure would not be that great, lets see how to implement other operations.

=== Minimum

We want to compute the minimum on a segment. Both of the operation work the same but we do minimum instead of sum:

#pseudocode-alg(title: "Min Segment Tree Set")[
  + fun set :: T:SegTree -> i:int -> v:int -> x:int -> lx:int -> rx:int -> void
    + if rx - lx == 1
      + $T."tree"_x = v$
      + return
    + m = $l x + floor((r x - l x) / 2)$
    + if $i < m$
      + set T i v ($2x + 1$) lx m
    + else
      + set T i v ($2x + 2$) m rx
    + $T."tree"_x = min(T."tree"_(2x + 1), T."tree"_(2x + 2))$
]

#pseudocode-alg(title: "Min Segment Tree Query")[
  + fun minimum :: T:SegTree -> l:int -> r:int -> x:int -> lx:int -> rx:int -> int
    + if $l gt.eq.slant r x$ || $l x gt.eq.slant r$ #alg-comment[segment outside of the range]
      + return $+infinity$
    + if $l lt.eq.slant l x$ && $r gt.eq.slant r x$ #alg-comment[segment totally in the range]
      + return $T."tree"_x$
    + m = $l x + floor((r x - l x) / 2)$
    + $m_1$ = minimum T l r ($2x + 1$) lx m
    + $m_2$ = minimum T l r ($2x + 2$) m rx
    + return $min(m_1, m_2)$
]

More than `min`, we can  imagine making the structure generic taking a custom function in parameter. The only real limitation to the operations we can use in a segment tree is that is shall be associative ($a times.o (b times.o c) = (a times.o b) times.o c$).

== Persistent segment tree

We defined persistent data structure in _Semester 1, Lecture 7_ for linked list. We are going to apply that to segment trees.

The only operation that changes our structure is `set`. When we make a set, we clone the node we change and give it the wanted value. After that, we go up in the tree cloning each upper node and updating their result.

Example:
$
  a[6 | 5 | 8 | 11] -> V_1 \
  "set"(2,11) \
  a[ | 5 | 11 | 11] -> V_2 \
$

#align(center, diagram(
  let y = 1,
  let (N, A, H, I, B, Q, R, S, T, C) = (
    (-1.5, 0),
    (-1, 0),
    (-2.75, y),
    (-0.25, y),
    (0.25, y),
    (-3.25, 2 * y),
    (-2.25, 2 * y),
    (-0.75, 2 * y),
    (0.25, 2 * y),
    (-0.25, 2 * y),
  ),

  node(N, $30$),
  node(A, text(red)[$33$]),

  node(H, $11$),
  node(I, $19$),
  node(B, text(red)[$22$]),

  node(Q, $6$),
  node(R, $5$),
  node(S, $8$),
  node(T, $11$),
  node(C, text(red)[$11$]),

  edge(N, H, "-"),
  edge(N, I, "-"),
  edge(A, B, "-", stroke: red),
  edge(A, H, "-", stroke: red, bend: 25deg),

  edge(H, Q, "-"),
  edge(H, R, "-"),
  edge(I, S, "-"),
  edge(I, T, "-"),
  edge(B, C, "-", stroke: red),
  edge(B, T, "-", stroke: red),
))

For each new version we want to keep track off, we add $log n$ new nodes. Then we can do operations on both of the version, just by calling 1 tree root or the other. This is a persistent data structure.

To implement this, you need to use the class version of the tree because we need pointer to the nodes to make it work.

This will be useful in some problems that we will see in the later Lectures.
