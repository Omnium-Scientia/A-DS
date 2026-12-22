#import "/lib/helpers.typ": *

#cite(label("ads-s1-e14"), form: none)

Hash tables are really important data structures. They are randomised and can cause problems in some situations. We will see when to use them and when not to.

There are 2 major data structures that are based on hash tables:
- `set`: as the name suggests, this is a set of objects. Its base operations are:
  - `add(x)`
  - `remove(x)`
  - `contain(x)`
- `map`: these are objects mapping a key to a value; we access values with the key. Its base operations are:
  - `put(k,v)`
  - `get(k)`

Those are widely used primitive data structures.

== Simple implementations

=== Small-range integer keys

$
  "key" in bracket.stroked.l 0, m-1 bracket.stroked.r, quad m "small"
$

We use the key as an index of an array `a` (stored in `DirectMap { a: [V] }`):

#grid(
  columns: (1fr, 1fr),
  pseudocode-alg(title: "Direct Map Put")[
    + fun put :: T:DirectMap -> k:int -> v:V -> void
      + $T.a_k = v$
  ],
  pseudocode-alg(title: "Direct Map Get")[
    + fun get :: T:DirectMap -> k:int -> V
      + return $T.a_k$
  ],
)

This is the simplest case to implement `map`s.

=== Big-range integer keys

$
  "key" in bracket.stroked.l 0, U-1 bracket.stroked.r, quad U "big"
$

What we can do is make a function that takes a big integer and returns a small one. Then we use this result as a key in our array.

$
  h cases(
    delim: bar,
    bracket.stroked.l 0\,U-1 bracket.stroked.r -> bracket.stroked.l 0\,m-1 bracket.stroked.r,
    k |-> k % m
  )
$

With `HashMap { a: [V], h: (K -> int) }`, we can now do:

#grid(
  columns: (1fr, 1fr),
  pseudocode-alg(title: "Hash Map Put")[
    + fun put :: T:HashMap -> k:K -> v:V -> void
      + i = T.h k
      + $T.a_i = v$
  ],
  pseudocode-alg(title: "Hash Map Get")[
    + fun get :: T:HashMap -> k:K -> V
      + i = T.h k
      + return $T.a_i$
  ],
)

Example:

#align(center, diag-array(([], [], [], [], []), label: $a$, cell-width: 2.0em, cell-height: 1.5em))

`put(37,3)` $->$ `h(37) = 2`

#align(center, diag-array(([], [], [$3$], [], []), label: $a$, cell-width: 2.0em, cell-height: 1.5em, highlights: (
  "2": diag-fill-blue,
)))

`get(37)` $->$ `h(37) = 2` $->$ `3`

Since the function $h$ is the same for one hash table for both functions $"put"$ and $"get"$, we end on the same index. This is the basic idea of hashing.

But our current implementation suffers from one big problem:
- Collision: when we have: $x,y in bracket.stroked.l 0\,n-1 bracket.stroked.r, x != y and h(x) = h(y)$

For example with our previous example we have: $37 != 52 and h(37) = h(52) = 2$

So we can get wrong results from collisions.

To patch that problem, instead of putting only the value in our array, we put the pair $("key","value")$. So that when we have a collision we can check for key equality.

There is still one thing to change: now we can ensure that we will not return a wrong answer, but we can store only 1 pair at a given index. To fix that, we store a list of pairs instead so we can save multiple values at the same index.

Example:

#figure(
  caption: [Separate chaining hash table storing colliding keys $37$ and $52$ at bucket $2$.],
  align(center, diag-hash-chaining(
    ((), (), (`(37, 3)`, `(52, 5)`), (), ()),
    label: $a$,
    highlight: 2,
  )),
) <fig-hash-chaining>

#pseudocode-alg(title: "Chaining Put")[
  + fun put :: T:ChainingHash -> k:K -> v:V -> void
    + i = T.h k
    + b = $T.a_i$
    + *for* j = 0..$|b| - 1$
      + if $b_j."first" == k$
        + $b_j = (k, v)$
        + return
    + add b (k, v)
]

Here `put` checks existing keys in the bucket $T.a_(T.h(k))$ and updates the value $v$ if $k$ is already present, so duplicate keys are never inserted.

#pseudocode-alg(title: "Chaining Get")[
  + fun get :: T:ChainingHash -> k:K -> V?
    + i = T.h k
    + *for* (x, y) $in$ $T.a_i$
      + if x == k
        + return y
    + return null
]

Both `get` and `put` have a worst-case linear complexity $Omicron(n)$ (where $n$ is the number of stored keys).

Since our fixed function $h$ is deterministic, there is no collision probability on a worst-case input and most of our values can map to the same index.

Suppose we instead choose a uniformly random function $h$ into $[0, m - 1]$ over $n$ stored keys. Since there are $binom(n, 2) tilde.eq n^2 / 2$ pairs of stored keys and each pair collides with probability $1/m$, the expected number of collisions is $binom(n, 2) / m$. By Markov's inequality, $m gt.eq.slant n(n - 1)$ is sufficient to get $PP("no collision") gt.eq.slant 1/2$; conversely, by the birthday-paradox bound $PP("no collision") = product_(k=0)^(n-1) (1 - k/m) lt.eq.slant e^(-n(n-1)/(2m))$, achieving zero collisions with constant probability also makes $m = Omega(n^2)$ necessary:

$
  binom(n, 2) / m lt.eq.slant 1/2 quad ==> quad m = Omega(n^2)
$

This forces us to allocate an array of size $Theta(n^2)$ to guarantee no collisions (whereas keeping expected chain length $Omicron(1)$ only needs $m = Theta(n)$, as shown next), which is impractical when $n$ is not small.

== Random hash functions

What we then want is to use a random function from all $h bar bracket.stroked.l 0,U-1 bracket.stroked.r -> bracket.stroked.l 0,m-1 bracket.stroked.r$. Which gives us $m^U$ possibilities.

For a fixed key $k$, the expected complexity of `get` is:

$
  EE(T("get"(k))) & = 1 + EE(|{x in "table", x != k : h(k) = h(x)}|) \
                  & lt.eq.slant 1 + n/m quad "because" k != x ==> PP(h(k) = h(x)) = 1/m
$

So if $m tilde.eq n -> T("get") = Omicron(1)$

But we need to choose one of $m^U$ functions, which is far too large to represent or store directly. So, in practice, you do not have a completely random hash function. What we do is take a set of good functions (a universal family) from our possible ones, and pick one uniformly at random.

Our Carter-Wegman function family is the following, we call it $H$ (for a prime $p > max("key")$ so every key lies in $bracket.stroked.l 0, p-1 bracket.stroked.r$):

$
  H eq.def {
    h_(A, B) cases(
      delim: bar,
      bracket.stroked.l 0\, p-1 bracket.stroked.r -> bracket.stroked.l 0\, m-1 bracket.stroked.r,
      k |-> ((A dot k + B) % p) % m,
    ) : A in bracket.stroked.l 1, p-1 bracket.stroked.r, space.med B in bracket.stroked.l 0, p-1 bracket.stroked.r
  }
$

To pick a function, we choose $p$ once and sample $A in bracket.stroked.l 1, p-1 bracket.stroked.r$ and $B in bracket.stroked.l 0, p-1 bracket.stroked.r$ uniformly. Let's check that our collision probability is still $lt.eq.slant 1/m$, ensuring $T("get") = Omicron(1)$.

In the previous proof, the property ensuring $T("get") = Omicron(1)$ is:

$
  forall x != y, quad PP(h(x) = h(y)) lt.eq.slant 1/m
$

Let $r = (A x + B) % p$ and $s = (A y + B) % p$. Since $p$ is prime, $x != y$ in $bracket.stroked.l 0, p-1 bracket.stroked.r$, and $A != 0$, we must have $r != s$. Conversely, for every ordered pair $(r, s)$ with $r != s$ in $bracket.stroked.l 0, p-1 bracket.stroked.r$, the linear system

$
  cases(
    A x + B eq.triple r [p],
    A y + B eq.triple s [p]
  )
$

has a unique solution $(A, B) in bracket.stroked.l 1, p-1 bracket.stroked.r times bracket.stroked.l 0, p-1 bracket.stroked.r$, because $A eq.triple (r - s) dot (x - y)^(-1) [p]$ and $B eq.triple r - A x [p]$. Thus there is a bijection between the $p(p - 1)$ choices of $(A, B)$ and the $p(p - 1)$ distinct ordered pairs $(r, s)$ ($r != s$).

Now a collision $h_(A,B)(x) = h_(A,B)(y)$ means $r % m = s % m$. For each of the $p$ possible values of $r$, how many $s != r$ satisfy $s eq.triple r [m]$? Since $bracket.stroked.l 0, p-1 bracket.stroked.r$ contains at most $floor((p-1)/m) + 1$ values congruent to $r$ modulo $m$, excluding $s = r$ leaves at most $floor((p-1)/m) lt.eq.slant (p-1)/m$ values of $s$:

$
  PP(h_(A, B)(x) = h_(A, B)(y)) lt.eq.slant underbrace(p dot (p - 1) / m, #text([colliding pairs $(r, s)$])) / underbrace(p(p - 1), #text([choices of $(A, B)$])) = 1/m
$

So, we have proved that $forall x != y, PP(h(x) = h(y)) lt.eq.slant 1/m$.

Then we still have $T("get") = Omicron(1)$ with our new function set.

Attention, working with hash functions is a dangerous thing; indeed in our case we only have one property to satisfy to have $T("get") = Omicron(1)$. But be careful when working with other data structures, because the properties to satisfy could be different, more complex, and multiple.

== Open addressing

Open addressing is a different solution to the collision problem.

The idea is the following: instead of treating the collision by making a list of couples at the same index (as shown in @fig-hash-chaining), we put the collided element into the first empty cell to the right of the collided one:

#figure(
  caption: [Open addressing with linear probing resolving $h(52) = h(37) = 2$ into slot $3$.],
  align(center, diagram(
    mark-scale: 52%,
    spacing: (3.9em, 1.4em),
    for (i, val, bg) in (
      (0, [], white),
      (1, [], white),
      (2, `(37, 3)`, diag-fill-blue),
      (3, `(52, 5)`, diag-fill-red),
      (4, [], white),
    ) {
      node(
        (i, 0),
        text(size: 8pt, val),
        name: std.label("lp" + str(i)),
        shape: shapes.rect,
        width: 3.7em,
        height: 1.6em,
        fill: bg,
        stroke: 0.75pt + black,
      )
      node((i, 0.85), text(size: 7.5pt, fill: diag-muted)[$#i$], stroke: none)
    },
    edge(<lp2>, <lp3>, "->", bend: -42deg, stroke: 0.85pt + c_red, label: text(size: 7.5pt, fill: c_red)[probe +1]),
  )),
) <fig-hash-linear-probing>

#pseudocode-alg(title: "Open Addressing Put")[
  + fun put :: T:OpenAddrHash -> k:K -> v:V -> void
    + i = T.h k
    + steps = 0
    + *while* steps < T.m && $T.a_i !=$ null
      + if $T.a_i."first" == k$
        + $T.a_i = (k, v)$
        + return
      + i = $(i + 1) mod T.m$
      + steps += 1
    + if steps == T.m
      + error "table full"
    + $T.a_i = (k, v)$
]

To get a key, we have two possibilities:
- The key is in the table.
- We find an empty cell (or inspect all `T.m` slots) before finding our searched key, which means that our key is not in the table.

#pseudocode-alg(title: "Open Addressing Get")[
  + fun get :: T:OpenAddrHash -> k:K -> V?
    + i = T.h k
    + steps = 0
    + *while* steps < T.m && $T.a_i !=$ null
      + if $T.a_i."first" == k$
        + return $T.a_i."second"$
      + i = $(i + 1) mod T.m$
      + steps += 1
    + return null
]

Array size and complexity:
- $n "elements" - "array of size" m=n$

  This does not work well: when the table is full there is no empty slot left, so an unsuccessful `get` probes all $m$ slots ($Omicron(m)$) instead of stopping early at an empty cell.
- let's try with $n "elements" - "array of size" m=2n$

  Approximately half of our array is empty so $PP(a[i]="null") = 1/2$.

  So, the probability of making $i$ steps before finding (or not) our key is:

  $
    PP("number of steps" = i) = 1/2^i
  $

  So:

  $
    EE("number of steps") = sum_(i=1)^infinity i dot 1/2^i = 2
  $

  This is actually not totally true because our probabilities are not independent. This is because of clustering:

  #figure(
    caption: [Primary clustering run of contiguous occupied slots in linear probing (orange: existing cluster; red: newly inserted key extending the cluster).],
    align(center, diag-array(
      ([], [], [], `×`, `×`, `×`, `×`, `×`, [], []),
      indices: auto,
      label: $a$,
      cell-width: 1.75em,
      cell-height: 1.5em,
      highlights: (
        "3": diag-fill-orange,
        "4": diag-fill-orange,
        "5": diag-fill-orange,
        "6": diag-fill-orange,
        "7": diag-fill-red,
      ),
      pointers: ((index: 7, label: [new key], color: c_red, side: "top"),),
    )),
  ) <fig-hash-clustering>

  In this case, the probability of putting our next value in the cluster increases because of how the previous values are arranged in the array, so the independence assumption above does not actually prove constant time. Nevertheless, Knuth's exact analysis of linear probing @knuth-taocp3 (Section 6.4) shows that as long as the load factor $alpha = n / m < 1$ is bounded away from $1$, the expected number of probes is approximately $1/2 (1 + 1 / (1 - alpha))$ for a successful lookup and $1/2 (1 + 1 / (1 - alpha)^2)$ for an unsuccessful lookup (or insertion), so:

  $
    EE[T("get")] = Omicron(1)
  $

How to avoid clustering?
- When we iterate to the right, we change the size of the steps. The change needs to follow a function; what is important is to use the same jump function for the `put` and `get` functions.

  The probe offset at step $i$ can be:
  - Incremental / triangular probing: step sizes $1, 2, 3, dots.c$ (probe offsets $1, 3, 6, dots.c$)
  - Quadratic probing: $i^"th"$ probe at $(h(k) + i^2) % m$, i.e. offsets $1, 4, 9, dots.c$ (step jumps $1, 3, 5, dots.c$)
  - Double hashing: select a second hash function $h_2$ created alongside the first, with step length $h_2(k)$ (requiring $h_2(k) != 0$ and $gcd(h_2(k), m) = 1$, e.g. choosing $m$ prime and $h_2(k) in bracket.stroked.l 1, m-1 bracket.stroked.r$, so every probe sequence visits all $m$ slots and never loops).

  But if this function makes us take big jumps, our function will be less cache-efficient.

  It is a tradeoff.

Why use open addressing when the previous technique seems to work just fine?
- Memory efficiency:
  - No other lists
  - No other pointers
- Useful for caching because we iterate on a contiguous block of memory

In practice this technique can be more efficient than the first one.

== Hash table poisoning

The only random point that ensures the working of our algorithms is the moment we choose a hash function randomly from our set.

If someone were able to find what function we use, they would be able to create keys that all collide in order to make our hash table algorithms inefficient.

To detect such attacks, we monitor the bucket sizes in our hash map. Although any single bucket has $Omicron(1)$ expected length, with $n$ random insertions the longest chain is $Theta(log n \/ log log n)$ with high probability, so if a chain exceeds a threshold around $c log n$ (for a chosen constant $c$), it signals likely hash poisoning.

If we detect such an overly long chain, what we can do is pick another hash function and recreate the hash table with a new function.

== Dynamic hash table

In practice, we rarely know how many elements we are going to put in our hash table.

To grow the table dynamically, whenever the load factor $alpha = n / m$ exceeds a constant threshold (e.g. $alpha gt.eq.slant 1 / 2$ or $3 / 4$), we double the table size $m$, pick a new hash function, and rehash all elements into the larger table.

Just like a dynamic array, a resize takes $Omicron(n)$ in the worst case, while the amortised cost per operation remains $Omicron(1)$.
