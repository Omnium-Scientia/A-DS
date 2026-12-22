#import "/lib/helpers.typ": *

#cite(label("ads-s1-e15"), form: none)

== Motivation

Last lecture, we saw 2 data structures:
#grid(
  columns: (30%, 30%),
  align: left,
  [
    `set`:
    - `add(x)` (also called `insert(x)`)
    - `remove(x)`
    - `contain(x)`
  ],
  [
    `map`:
    - `put(k,v)`
    - `get(k)`
  ],
)

All of these functions were working in $Omicron(1)$ on average when $limits(PP(h(x) = h(y)))_(x!=y) lt.eq.slant 1/m$.

The goal of this lecture is to make a hash table that allows us to have `get` and `contain` functions working in $Omicron(1)$ worst case instead of average.

Why? Because it happens a lot that we make a hash table at the beginning of the program and then make many `get` operations.

There are 2 techniques to do that: perfect hashing and cuckoo hashing.

== Perfect hashing

Last lecture we had:

#pseudocode-alg(title: "Hash Table Get")[
  + fun get :: T:PerfectHash -> k:K -> V?
    + i = T.h k
    + return find $T.a_i$ k
]

Since $a[i]$ was a list, our find operations had a worst case complexity of $Omicron(n)$. What we want to do is use another data structure that will allow us to have a find operation working in constant time.

And what data structure allows us to find in constant time? Yes, hash tables. Instead of lists, we will have hash tables to store our collisions.

We will use small hash tables inside a big hash table.

We need a different hash function between the big and small hash tables. If not, our optimisation would be useless. And we will use a different hash function for each small hash table.

$
  a[i] - "hash table with hash function " g_i
$

At this moment you might ask yourself:
- But what if we have a collision in $a[i]$ --- do we also put smaller hash tables in it again?
- At one point, we need to stop the hash tables Matryoshka.

What we are going to do is keep $a[i]$ collision-free. We talked about the possibility of doing that in the previous lecture: we can have a collision-free table if the array is big enough compared to the number of elements inserted.

We could not use that for our main table because the number of elements is too big, but here, since our tables are small, we can afford to do it.

$
  n_i        &= "number of elements in" a[i] \
  "size"(a[i]) &= n_i^2
$

If we do that, we have a high probability that we will not have any collision. If one occurs anyway, we get a new hash function until we do not have any collision.

Let's calculate the average number of collisions for any non-empty bucket ($n_i gt.eq.slant 1$; empty buckets have $0$ collisions trivially):

$
  EE("collision") &= ((n_i (n_i - 1)) / 2) dot 1/n_i^2 < 1/2 \
  PP("collision" gt.eq.slant 1) & lt.eq.slant EE("collision") < 1/2
$

So we will not have to try many times to find a good function $g_i$.

Since our small hash tables are collision free, our `find k in a[i]` works in $Omicron(1)$ worst case.

Now that we have a working hash table, let's see what its total size is (when the outer table has size $m = n$):

$
  "size" = sum_i n_i^2 &= "number of ordered pairs" (x, y), quad h(x) = h(y)
$

$
  EE(sum_i n_i^2) & = EE("number of ordered pairs" (x,y) : h(x) = h(y)) \
                  & = underbrace(n, n "pairs" \ "where" x = y) + EE("number of ordered pairs" (x,y) : x!=y, h(x) = h(y)) \
                  & lt.eq.slant n + n(n-1) dot 1/n \
                  & = 2n - 1 = Omicron(n)
$

By Markov's inequality, $PP(sum_i n_i^2 > 4n) lt.eq.slant (2n - 1) / (4n) < 1/2$, so redrawing the outer hash function $h$ until $sum_i n_i^2 lt.eq.slant 4n$ succeeds in $Omicron(1)$ expected trials and guarantees linear total size $Omicron(n)$.

In theory, this is a good technique, but in practice, the constant factor is much bigger than the classical way we saw in the previous lecture, plus it uses more memory. So, in practice, with the exception of special edge cases, you do not want to use it (just like Fibonacci heaps: great in theory, but mostly impractical in real-world code).

== Cuckoo hashing

We have 2 hash functions ($h_1$ and $h_2$) and 2 arrays ($a_1$ and $a_2$) with $"size"(a_1) + "size"(a_2) > "number of elements"$.

Each element has two possible placements, one in $a_1$ and one in $a_2$.

#pseudocode-alg(title: "Cuckoo Hashing Get")[
  + fun get :: T:CuckooHash -> k:K -> V?
    + $i_1$ = $T.h_1$ k
    + p1 = $(T.a_1)_(i_1)$
    + if p1 != null && p1.first == k
      + return p1.second
    + $i_2$ = $T.h_2$ k
    + p2 = $(T.a_2)_(i_2)$
    + if p2 != null && p2.first == k
      + return p2.second
    + return null
]

But how do we put elements $x$ in our tables?
- If one of the two positions, $a_1[h_1(x)]$ or $a_2[h_2(x)]$, is empty, we put $x$ in this empty position.
- When we have an element in $a_1[h_1(x)]$ and in $a_2[h_2(x)]$ (respectively $A$ and $B$):
  - Both of our possibilities are taken
  - We put $x$ at the place of $A$
  - We try to put $A$ in $a_2$ at $a_2[h_2(A)]$:
  - If an element $C$ is in there then we put $A$ at the place of $C$ and try to put $C$ in $a_1$

  And so on until we reach an empty position.

A problem here is that we can end up in a cycle:
#figure(
  caption: [Cuckoo hashing eviction cycle across tables $a_1, a_2$ and its bipartite eviction graph.],
  stack(
    dir: ttb,
    spacing: 1.1em,
    align(center, stack(
      dir: ttb,
      spacing: 0.45em,
      text(size: 8.5pt, weight: "bold", fill: luma(60))[Two-Table Eviction Cascade ($a_1 arrow.l.r a_2$)],
      diagram(
        mark-scale: 52%,
        spacing: (3.2em, 1.45em),
        node((0, -0.85), text(size: 8.5pt, weight: "bold", fill: c_blue)[$a_1$ ($h_1$)], stroke: none),
        node((2.0, -0.85), text(size: 8.5pt, weight: "bold", fill: c_orange.darken(30%))[$a_2$ ($h_2$)], stroke: none),
        node((0, 0), text(size: 8pt)[`A` $arrow.l$ `X`], name: <t1a>, shape: shapes.rect, width: 4.5em, height: 1.55em, fill: diag-fill-red, stroke: 0.85pt + c_red),
        node((0, 1), text(size: 8pt)[`C`], name: <t1c>, shape: shapes.rect, width: 4.5em, height: 1.55em, fill: diag-fill-blue, stroke: 0.75pt + c_blue),
        node((0, 2), text(size: 8pt)[`E`], name: <t1e>, shape: shapes.rect, width: 4.5em, height: 1.55em, fill: diag-fill-blue, stroke: 0.75pt + c_blue),
        node((2.0, 0), text(size: 8pt)[`B`], name: <t2b>, shape: shapes.rect, width: 4.5em, height: 1.55em, fill: diag-fill-orange, stroke: 0.75pt + c_orange.darken(25%)),
        node((2.0, 1), text(size: 8pt)[`D`], name: <t2d>, shape: shapes.rect, width: 4.5em, height: 1.55em, fill: diag-fill-orange, stroke: 0.75pt + c_orange.darken(25%)),
        edge(<t1a>, <t2b>, "->", stroke: 0.85pt + c_red),
        edge(<t2b>, <t1c>, "->", stroke: 0.85pt + c_blue),
        edge(<t1c>, <t2d>, "->", stroke: 0.85pt + c_blue),
        edge(<t2d>, <t1e>, "->", stroke: 0.85pt + c_blue),
        edge(<t1e>, (3.3, 2), (3.3, 0), <t2b>, "->", corner-radius: 8pt, stroke: 0.85pt + c_red, label: text(size: 7.5pt, fill: c_red)[cycle!], label-side: right, label-pos: 0.5),
      ),
    )),
    align(center, stack(
      dir: ttb,
      spacing: 0.45em,
      text(size: 8.5pt, weight: "bold", fill: luma(60))[Bipartite Cuckoo Cycle Graph],
      diagram(
        mark-scale: 52%,
        spacing: (2.6em, 1.55em),
        diag-tree-node((-1.7, 0.2), [`X`], name: <cx>, size: 1.55em, fill: diag-fill-red, stroke: 0.9pt + c_red),
        diag-tree-node((-0.4, 0.2), [`A`], name: <ca>, size: 1.55em, fill: diag-fill-blue),
        diag-tree-node((1.0, 0.2), [`B`], name: <cb>, size: 1.55em, fill: diag-fill-orange),
        diag-tree-node((2.4, 0.2), [`C`], name: <cc>, size: 1.55em, fill: diag-fill-blue),
        diag-tree-node((2.4, 1.6), [`D`], name: <cd>, size: 1.55em, fill: diag-fill-orange),
        diag-tree-node((1.0, 1.6), [`E`], name: <ce>, size: 1.55em, fill: diag-fill-blue),
        edge(<cx>, <ca>, "->", stroke: 0.85pt + c_red),
        edge(<ca>, <cb>, "->", stroke: 0.8pt + black),
        edge(<cb>, <cc>, "->", stroke: 0.8pt + black),
        edge(<cc>, <cd>, "->", stroke: 0.8pt + black),
        edge(<cd>, <ce>, "->", stroke: 0.8pt + black),
        edge(<ce>, <cb>, "->", stroke: 0.85pt + c_red, label: text(size: 7.5pt, fill: c_red)[back to `B`], label-side: right),
        edge(<cx>, (-1.7, 2.35), (2.4, 2.35), <cd>, "->", corner-radius: 10pt, stroke: (paint: diag-muted, dash: "dashed"), label: text(size: 7.5pt)[or `D`], label-side: left, label-pos: 0.4),
      ),
    )),
  ),
) <fig-cuckoo-cycle>

We can see in @fig-cuckoo-cycle that 6 keys (`X, A, B, C, D, E`) compete for only 5 slots: a single cycle by itself can still be satisfied (each slot holds one key), whereas a connected component with more keys than slots (equivalently, containing at least two cycles) creates an inescapable cycle.

So how do we deal with that?
- Use a cycle detection algorithm
- Keep the value of the number of changes. If this number exceeds a threshold of $Theta(log n)$ steps (e.g. a small constant multiple of $log_2 n$, or $tilde.eq 100$ in practice for typical table sizes), it means we probably have a cycle.

When we detect a cycle, we recalculate a hash function and rebuild our structures from scratch.

Now, to keep our complexity small, we want to ensure that the probability of a cycle is small.

The proof (in @cuckoo-hashing) is quite involved and relies on the property of $k$-wise independence ($k$-universality) of our function family, which means:

$
  forall "distinct" x_1, dots.c, x_k in NN, space.med forall c_1, dots.c, c_k in bracket.stroked.l 0, m-1 bracket.stroked.r, quad PP(h(x_1) = c_1, dots.c, h(x_k) = c_k) = 1/m^k
$

In our case, if our set $H$ is $Theta(log n)$-independent our probability will stay low enough.

This is complex, but what we need to grasp is that with a good hash function this works well. Just be careful in production and try to ensure that your possible functions are sufficiently good.

We can add that at the beginning we said that $"size"(a_1) + "size"(a_2) > "number of elements"$.
To keep the cycle probability low in 2-table 1-slot cuckoo hashing, the load factor must stay below $50\%$, i.e. $"size"(a_1) + "size"(a_2) > c dot "number of elements" quad "with" c > 2$.

The probability of a cycle will decrease as $c$ grows (our memory consumption grows with $c$, so it is a tradeoff).

But anyway these cycles only affect our `put` speed. Our `get` will always work in $Omicron(1)$ worst case.

== Bloom filters

We want to create a set data structure with classical operations (`add`/`insert` and `contain`).

The objective is to use as little memory as possible. Basically, the smallest amount is the memory used to remember all the elements of the set. We want to go lower than that.

One might think it is impossible, and one would be right in general. But we are going to introduce a property that makes it possible.

We are going to allow our structure to be wrong. Sometimes our structure will say $x$ is in the set, even when $x$ is not in it.

The error threshold for the `contain` operation should not be more than $epsilon$. The size of our structure will be a tradeoff of our probability.

$
  epsilon arrow.tr & ==> "size" arrow.br \
  epsilon arrow.br & ==> "size" arrow.tr
$

=== Set of 1 element

You have one element $x$ and a function that tells you if a given $y$ is equal to $x$.

#pseudocode-alg(title: "Direct Equality Check")[
  + fun equal_x :: x:T -> y:T -> bool
    + return x == y
]

To optimise the memory, we do not store $x$ but $h_x$ which is the hash of $x$.

#pseudocode-alg(title: "Hashed Equality Check")[
  + fun hashed_equal :: hx:int -> y:T -> bool
    + hy = hash y
    + return hx == hy
]

We can see that if $y$ and $x$ collide, we have a wrong answer.

But, we saw that with a good function,

$
  "for memory" = k "bits" \ limits(PP(h(x) = h(y)))_(x!=y) = 1/2^k
$

We can now see the tradeoff between memory usage and the probability of error.

=== Actual set

We have an array of bits of length $m$ and $k$ hash functions ($h_1, dots.c, h_k$).

Instead of computing and storing the hash of $x$, we do the following:
- for insert function:
  - for all $i$ in $bracket.stroked.l 1,k bracket.stroked.r$ compute $h_i (x)$.
  - for all $i$ in $bracket.stroked.l 1,k bracket.stroked.r, a[h_i (x)] = 1$
- for contain function:
  - for all $i$ in $bracket.stroked.l 1,k bracket.stroked.r$ we check that $a[h_i (x)] = 1$

#grid(
  columns: (1fr, 1fr),
  pseudocode-alg(title: "Bloom Filter Insert")[
    + fun insert :: B:BloomFilter -> x:T -> void
      + *for* i = 1..B.k
        + j = $B.h_i$ x
        + $B.a_j = 1$
  ],
  pseudocode-alg(title: "Bloom Filter Contain")[
    + fun contain :: B:BloomFilter -> x:T -> bool
      + *for* i = 1..B.k
        + j = $B.h_i$ x
        + if $B.a_j == 0$
          + return false
      + return true
  ],
)

Again, we see from where our errors can come. We can insert elements that collide with $x$ at each position $h_i (x)$. So if $forall i in bracket.stroked.l 1,k bracket.stroked.r, exists y != x, exists j in bracket.stroked.l 1,k bracket.stroked.r, space.med h_j (y) = h_i (x)$, `contain` returns `true` for $x$ when $x$ is not actually present.

Let's now fix our $k$ and $m$:
- We want $m$ such that $PP(a[i] = 1) = 1/2$ (i.e. when we pick an element at random from $a$, we have the same chance to get $0$ or $1$).

  Since for each element we add $k$ ones, we add $k dot n$ ones total.

  If we want half $1$s and half $0$s in $a$, we need $m tilde.eq 1.44 dot k dot n$ (taking collisions between ones into account, roughly $m tilde.eq 2 dot k dot n$ without collisions).

Since $PP(a[i] = 1) = 1/2$, the probability of a false positive is $1/2$ for each hash lookup.

We then have: $PP("false positive") tilde.eq 1/2^k$

And from definition we have: $PP("false positive") = epsilon$

- From that, we fix $k = log_2(1/epsilon)$

Again, we clearly see the dependence between memory usage and the error rate.

Example:

$
        n & = 10^6 quad ("big objects") \
  epsilon & tilde.eq 10^(-6) \
        k & tilde.eq 20, quad m tilde.eq 1.44 dot 20 dot 10^6 tilde.eq 2.88 dot 10^7 "bits" tilde.eq 3.6 "MB"
$

Which is very compact.

== Cuckoo filter

The idea is to combine both the Cuckoo hashing and Bloom filter ideas.

The idea is the following:
- for the `add` (`insert`) function:
  - We compute $x'$, an $f$-bit fingerprint (hash) of $x$.
  - We insert the element in the cuckoo table:
  - We compute $h_1(x)$ and $h_2(x)$,
  - but instead of putting $x$ as in cuckoo hashing, we put $x'$ in one of the arrays.
- for the `contain` (check) function:
  we check if $a_1[h_1(x)]$ or $a_2[h_2(x)]$ contains $x'$.

We have a problem here:
- During the insertion, if both places are occupied, we move one of the present elements (let's call it $A$).
- For cuckoo hashing, we were just putting $A$ in $a_2[h_2(A)]$.
- Here, we cannot do that because we cannot compute $h_2(A)$: only the fingerprint $A'$ is stored in the array.

To go around this problem (XOR is already self-inverse, and choosing the bucket count $m$ to be a power of $2$ keeps the XOR result inside $bracket.stroked.l 0, m-1 bracket.stroked.r$) we define:

$
  h_1(x) &= "hash"(x) \
  h_2(x) &= h_1(x) plus.o "hash"(x')
$

With this, when relocating an evicted fingerprint $A'$:
- If we move $A'$ from $a_1 -> a_2$:
  - we know the value of $h_1(A)$ because it is the index of $A'$ in $a_1$.
  - we can compute $"hash"(A')$ because we have $A'$.

  So we can compute $h_2(A) = h_1(A) plus.o "hash"(A')$.
- If we move $A'$ from $a_2 -> a_1$:

  We know $h_2(A)$ and can compute $"hash"(A')$, so we have: $h_1(A) = h_2(A) plus.o "hash"(A')$ by the XOR property.

Here, we define:

$
       f & gt.eq.slant log_2(1/epsilon) + 1 \
  "size" & tilde.eq (f dot n)/"load factor"
$

_Note 1: Standard Bloom filters cannot safely delete elements without false negatives, whereas Cuckoo filters support $Omicron(1)$ deletion by removing one copy of the fingerprint $x'$ from $a_1[h_1(x)]$ or $a_2[h_2(x)]$._

_Note 2: We have skipped some mathematics in this lecture (especially in the cuckoo sections), this is because the mathematics behind this are pretty hardcore and require deep knowledge._
