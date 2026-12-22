#import "/lib/helpers.typ": *

#cite(label("ads-s1-e6"), form: none)

== Stack

=== Definition

#figure(
  caption: [Stack structure and LIFO push/pop operations.],
  align(center, diag-array(($A$, $B$, $C$, []), indices: none, cell-width: 2.5em, cell-height: 1.7em, dashed: (3,), highlights: ("2": diag-fill-blue, "3": diag-fill-orange), pointers: ((index: 2, label: [top], color: c_blue, side: "top"), (index: 2, label: [`pop()`], color: c_red, side: "bottom"), (index: 3, label: [`push(x)`], color: c_orange.darken(30%), side: "top"))))
) <fig-stack-def>

=== Usages

Stack is a very simple data structure, but it is widely used in computer science. Even if you have never implemented one, you have used a stack before.

Any recursion implementation uses the call stack.

The computer creates a stack frame to remember the values of variables for each call:
- When we call a function $f$, it pushes a new stack frame onto the call stack.
- When $f$ returns, it comes back to the previous function call by popping that frame.
- In each frame we save a pointer used as the return address in the caller to resume when this call returns.

_Note: This is not only for recursive calls but for any call to a function from a function._

=== Implementation

With an infinite-sized array:

#figure(
  caption: [Array-backed stack layout.],
  align(center, diag-array(
    ($A$, $B$, $C$, $dots.h$),
    indices: ($0$, $1$, $n - 1$, []),
    cell-width: 2.4em,
    cell-height: 1.65em,
    dashed: (3,),
    highlights: ("2": diag-fill-blue, "3": diag-fill-muted),
    pointers: ((index: 2, label: [top], color: c_blue, side: "top"),),
  ))
) <fig-stack-array>

We represent a stack explicitly as:

```
struct Stack {
    data: [int]
    n: int
    cap: int
}
```

#grid(
  columns: (1fr, 1fr),
  pseudocode-alg(title: "Stack Push")[
    + fun push :: S:Stack -> x:int -> void
      + $S."data"_(S.n) = x$
      + S.n += 1
  ],
  pseudocode-alg(title: "Stack Pop")[
    + fun pop :: S:Stack -> int
      + S.n -= 1
      + return $S."data"_(S.n)$
  ],
)

In C++, `std::vector` can serve as a stack, and `std::stack` is the standard stack adapter.

_Note: this basic `pop` assumes the stack is non-empty (no underflow check); the dynamic-array version below (Algorithm 33) returns `null` on an empty stack instead._

== Queue

=== Definition

#figure(
  caption: [Queue structure and FIFO add/remove operations.],
  align(center, diag-array(($A$, $B$, $C$, $D$, []), indices: none, cell-width: 2.5em, cell-height: 1.7em, dashed: (0, 4), highlights: ("0": diag-fill-muted, "1": diag-fill-blue, "4": diag-fill-orange), pointers: ((index: 0, label: [`remove()`], color: c_red, side: "top"), (index: 1, label: [head], color: c_blue, side: "bottom"), (index: 4, label: [`add(x)`], color: c_orange.darken(30%), side: "top"), (index: 4, label: [tail], color: c_orange.darken(30%), side: "bottom"))))
) <fig-queue-def>

_Note: Here we name the queue operations `add` and `remove`; they are also commonly called `enqueue` and `dequeue` in textbooks (or `push` and `pop` in C++/Rust)._

=== Usages

A queue is used whenever items must be processed in FIFO#footnote[First-In, First-Out (FIFO): the earliest element added to the queue is always the first one removed, like a real-world waiting line.] order.

Example:
- You have workers and tasks
- The workers are going to take the tasks from the queue and another part of the program will add tasks to the queue.

=== Implementation

We take an array of infinite size. We also need two pointers: one at the head and one at the tail, grouped in `Queue { data: [int], head: int, tail: int }`:

```
struct Queue {
    data: [int]
    head: int
    tail: int
}
```

#grid(
  columns: (1fr, 1fr),
  pseudocode-alg(title: "Queue Add")[
    + fun add :: Q:Queue -> x:int -> void
      + $Q."data"_(Q."tail") = x$
      + Q.tail += 1
  ],
  pseudocode-alg(title: "Queue Remove")[
    + fun remove :: Q:Queue -> int
      + ans = $Q."data"_(Q."head")$
      + Q.head += 1
      + return ans
  ],
)

== Deque

This data structure is just like a queue, except we can add and remove from both ends.

#figure(
  caption: [Double-ended queue (deque) operations at both ends.],
  align(center, diag-array(($A$, $B$, $C$, $D$), indices: none, cell-width: 2.5em, cell-height: 1.7em, highlights: ("0": diag-fill-blue, "3": diag-fill-orange), pointers: ((index: 0, label: align(center)[`add_front(x)` \ `remove_front()`], color: c_blue, side: "top"), (index: 3, label: align(center)[`add_back(x)` \ `remove_back()`], color: c_orange.darken(30%), side: "bottom"))))
) <fig-deque-def>

== Dynamic array

The problem with infinite arrays:
- As we can see, there is a problem in all implementations using an "infinite array", which is not actually possible.

As a workaround, for a stack and a queue, we can work with finite-sized arrays.

=== Stack

If we know the max size of our stack we can just construct an array of size max and fill it bit by bit.

=== Queue

The idea is the same: if we know the maximum size of the queue, we create an array of max size and fill it bit by bit.

But filling it is trickier since, contrary to the stack, the head can move from the $0^"th"$ index.

To get around this problem, we move `head` and `tail` modulo the maximum size.

We see here that we can use fixed-size arrays to make stacks and queues of known length.

However, we cannot work around this if we do not know the max length; it is always better to allocate memory only when we use it rather than keeping a large array almost empty much of the time.

=== Dynamic structure

Let's do it on the stack to begin with.

==== Push function

We have a stack $a$ which is full and we want to push something in it.

The simplest way to make it grow is by copying this stack into a new array with more space allocated.

The tricky question is, how to make it grow?
- $a."size" + 1$ is not a good option because it would make the push operation $Omicron(n)$ each time.
- What we are going to do is double its capacity.

#let _dynstack-strip(x0, y0, n, filled, highlight-last: false, coins: ()) = {
  import cetz.draw: *
  for i in range(n) {
    let x = x0 + i * 0.72
    let fill-col = if highlight-last and i == filled - 1 {
      diag-fill-red
    } else if i < filled {
      diag-fill-blue
    } else {
      white
    }
    rect((x, y0), (x + 0.72, y0 + 0.62), fill: fill-col, stroke: 0.75pt + black)
    if i < filled {
      let tc = if highlight-last and i == filled - 1 { c_red } else { black }
      content((x + 0.36, y0 + 0.31), text(size: 8.5pt, weight: "bold", fill: tc)[`X`])
    }
  }
  for (ci, val) in coins {
    let cx = x0 + ci * 0.72 + 0.36
    let cy = y0 + 0.31
    circle((cx, cy), radius: 0.23, fill: diag-fill-orange, stroke: 0.8pt + c_orange.darken(25%))
    content((cx, cy), text(size: 7.5pt, weight: "bold", fill: c_orange.darken(45%))[#val])
  }
}

#figure(
  caption: [Dynamic array growth by doubling capacity.],
  align(center, cetz.canvas({
    import cetz.draw: *
    _dynstack-strip(0, 2.4, 2, 2)
    content((6.3, 2.71), anchor: "west", text(size: 8pt)[`cap = 2` (full)])
    for i in range(2) {
      let x = i * 0.72 + 0.36
      line((x, 2.32), (x, 1.88), mark: (end: "stealth", fill: c_red, size: 0.14), stroke: 0.8pt + c_red)
    }
    _dynstack-strip(0, 1.2, 4, 4)
    content((6.3, 1.51), anchor: "west", text(size: 8pt)[`cap = 4` (copy 2, push 2)])
    for i in range(4) {
      let x = i * 0.72 + 0.36
      line((x, 1.12), (x, 0.68), mark: (end: "stealth", fill: c_red, size: 0.14), stroke: 0.8pt + c_red)
    }
    _dynstack-strip(0, 0.0, 8, 5, highlight-last: true)
    content((6.3, 0.31), anchor: "west", text(size: 8pt)[`cap = 8` (copy 4 + push new #text(fill: c_red)[`X`])])
  })),
) <fig-dynstack-grow>

#pseudocode-alg(title: "Dynamic Stack Push")[
  + fun push :: S:Stack -> x:int -> void
    + if S.n == S.cap
      + S.cap = $max(1, 2 dot S.n)$
      + $"data"'$ = [int; S.cap]
      + $"data"'_(0..S.n - 1) = S."data"_(0..S.n - 1)$
      + S.data = $"data"'$
    + $S."data"_(S.n) = x$
    + S.n += 1
] <alg-dynstack-push>

Our worst-case complexity is large ($Omicron(n)$).

==== Pop function

For the pop function, we could use the same pop function as before, but we could encounter the same problem as before, which is to make multiple pops and be left with an array mostly empty.

So we want to use a dynamic pop that shrinks our stack.

#pseudocode-alg(title: "Dynamic Stack Pop")[
  + fun pop :: S:Stack -> int?
    + if S.n == 0
      + return null
    + S.n -= 1
    + ans = $S."data"_(S.n)$
    + if $S.n lt.eq.slant floor((S."cap") / 4)$ && S.cap > 1
      + S.cap = $floor((S."cap") / 2)$
      + $"data"'$ = [int; S.cap]
      + $"data"'_(0..S.n - 1) = S."data"_(0..S.n - 1)$
      + S.data = $"data"'$
    + return ans
]

The question there is why we check for $(S."cap") / 4$ and not $(S."cap") / 2$.

Because if we double our stack capacity when it is full and halve it when it is half empty, we can end up in a state where chaining $"push"(x)$ and $"pop"()$ calls forces every call to create a new array.

To prevent this state, we halve the array capacity when three quarters of the stack is empty. This allows us to make a $"push"(x)$ without making the stack grow right away.

Again, our worst-case complexity is large ($Omicron(n)$).

For the push and pop functions we now have a worst-case complexity that is linear. But this complexity is not linear each time. We want to analyse the average number of computations.

This is the amortised analysis.

== Amortised analysis

$
  T("op")        & quad dash.em "real time" \
  tilde(T)("op") & quad dash.em "amortised time"
$

If we make $m$ operations:

$
  sum_i T(o_i) lt.eq.slant sum_i tilde(T)(o_i)
$

We want to prove $tilde(T)("push") = Omicron(1)$.

In order to do that, we have to show that for a sequence of $m$ push operations $o_0, dots.c, o_(m-1)$:

$
  sum_(i=0)^(m-1) T(o_i) lt.eq.slant c dot m
$

Then we will have:

$
  tilde(T)("push") = c = Omicron(1)
$

There are multiple ways to analyse amortised costs:
- The naive idea is to use the definition
- The second method is the potential function method
- The last one is the accounting method

Let's see all these techniques.

=== Definition method

Let's calculate $sum T(o_i)$ for $m$ pushes using @alg-dynstack-push:

Our assignment costs us 1 operation; repeated $m$ times, this costs us $m$ operations.

Our `if` statement costs $Omicron(n)$ and is called for $n = 1, 2, dots.c , 2^k$. Its cost is:

$
  1 + 2 + 4 + dots.c + 2^k = 2^(k+1) - 1
$

For $m$ operations, we know that $m gt.eq.slant 2^k$ because otherwise we would not have expanded the array.

$
  m gt.eq.slant 2^k => 2^(k+1) lt.eq.slant 2 dot m
$

So the total time spent on copying elements to the new array is no more than $2 dot m$.

We then have:

$
  sum T(o_i) & lt.eq.slant m + 2 dot m \
             & lt.eq.slant 3 dot m
$

Per the definition of amortised cost, we proved that:

$
  tilde(T)("push") = Omicron(1)
$

=== Potential function method

The first technique using the definition works here because the data structure is simple. But for much more complicated data structures it is unsuitable.

That is why we have other methods.

In this method, we introduce a special potential function for our data structure. This function will be a value assigned to the current state of the data structure.

==== $phi.alt$ function

Each time we make an operation, $phi.alt$ changes value.

#figure(
  caption: [Potential function evolution across a sequence of operations.],
  align(center, diagram(
    mark-scale: 52%,
    spacing: (2.3em, 1.3em),
    for (i, (lbl, is-dots)) in (
      ($phi.alt_0$, false),
      ($phi.alt_1$, false),
      ($phi.alt_2$, false),
      ($phi.alt_3$, false),
      ($dots.h$, true),
      ($phi.alt_(m-1)$, false),
      ($phi.alt_m$, false),
    ).enumerate() {
      node(
        (i * 1.15, 0),
        text(size: 8.5pt)[#lbl],
        name: std.label("pot-" + str(i)),
        shape: shapes.rect,
        corner-radius: 3pt,
        inset: 4.5pt,
        fill: if is-dots { diag-fill-muted } else { diag-fill-blue },
        stroke: if is-dots { 0.7pt + diag-muted } else { 0.8pt + c_blue },
      )
    },
    for (i, op) in ((0, $o_1$), (1, $o_2$), (2, $o_3$), (3, $o_4$), (4, $dots.h$), (5, $o_m$)) {
      edge(
        std.label("pot-" + str(i)),
        std.label("pot-" + str(i + 1)),
        "->",
        stroke: 0.75pt + black,
        label: text(size: 7.5pt, fill: c_orange.darken(35%))[#op],
        label-side: left,
      )
    },
  ))
) <fig-potential-seq>

2 properties:
- $phi.alt_0 = 0$
- $phi.alt_i gt.eq.slant 0$

Once $phi.alt$ is fixed:

$
  tilde(T)(o_i) = T(o_i) + underbrace(Delta phi.alt, phi.alt_i - phi.alt_(i-1))
$
$
  ==> sum_(i=1)^m tilde(T)(o_i) & = sum_(i=1)^m (T(o_i) + phi.alt_i - phi.alt_(i-1)) \
                                & = sum_(i=1)^m T(o_i) + underbrace((phi.alt_m - phi.alt_0), gt.eq.slant 0) \
                                & gt.eq.slant sum_(i=1)^m T(o_i)
$

Now what we need to do is to find a potential function. To achieve that we need to have intuition about what happens to our data structure between two operations.

In a slow operation:

#figure(
  caption: [Potential drop during a slow resize operation.],
  diag-panel(
    columns: 2,
    divider: true,
    gutter: 1.6em,
    align-mode: center + horizon,
    cetz.canvas({
      import cetz.draw: *
      let cw = 0.55
      let ch = 0.44
      content((-0.18, 0.95 + ch / 2), anchor: "east", text(size: 7.5pt, fill: luma(70))[before])
      content((-0.18, ch / 2), anchor: "east", text(size: 7.5pt, fill: luma(70))[after])
      for i in range(4) {
        let cx = (i + 0.5) * cw
        rect((i * cw, 0.95), ((i + 1) * cw, 0.95 + ch), fill: diag-fill-blue, stroke: 0.7pt + black)
        content((cx, 0.95 + ch / 2), text(size: 8pt)[`x`])
        line((cx, 0.90), (cx, ch + 0.05), mark: (end: "stealth", fill: c_red, size: 0.12), stroke: 0.8pt + c_red)
      }
      for i in range(8) {
        let is-filled = i < 4
        rect((i * cw, 0.0), ((i + 1) * cw, ch), fill: if is-filled { diag-fill-blue } else { white }, stroke: 0.7pt + black)
        if is-filled { content(((i + 0.5) * cw, ch / 2), text(size: 8pt)[`x`]) }
      }
    }),
    align(left)[
      $T = n => Delta phi.alt tilde.eq -n$ \
      #text(size: 8.5pt, fill: luma(70))[because we want $tilde(T)$ to be small]
    ],
  )
) <fig-potential-resize>

We observe that between our two states, the number of elements in the second half of our array goes from being full (containing $n / 2$ elements) to being empty (containing $0$ elements).

We want $phi.alt_i - phi.alt_(i-1) tilde.eq -n$:
- $phi.alt_i$ must be small
- $phi.alt_(i-1)$ must be big

When we look at our observation, we see that when $phi.alt$ is big, the right part of the array is full and when $phi.alt$ is small the right part of the array is empty.

Let's define:

$
  phi.alt = 2 dot ("nb of elements in the second half of the array")
$

- On a fast push (no resize), $T = 1$ and $Delta phi.alt lt.eq.slant 2$, so $tilde(T) = T + Delta phi.alt lt.eq.slant 3 = Omicron(1)$.
- On a slow push (resizing from $n$ to $2n$ and inserting the new element), $T = n + 1$ and $Delta phi.alt = 2 - n$, so:

$
  tilde(T) & = T + Delta phi.alt \
           & = (n + 1) + (2 - n) = 3 \
           & = Omicron(1)
$

_(To support `pop` with shrinking as well, we extend the potential to $phi.alt = abs(2n - "cap")$.)_

The amortised cost $tilde(T)$ of a single operation can sometimes be zero or negative; this simply means that the operation releases potential stored by previous operations --- the invariant $sum tilde(T) gt.eq.slant sum T$ still holds, which is what guarantees $tilde(T) = Omicron(1)$.

This is a very powerful technique, but it requires some insight on how to define the potential function.

=== Accounting method

This technique is basically the same as the previous one, but it requires less insight since it is a more visual one.

The idea is that we have an account where we can:
+ $"put_coin"(t)$ \// $tilde(T) = t$
+ $"get_coin"(t)$ \// $tilde(T) = -t$

Our account stores our time:
+ Reserve some time
+ Use some time

#pseudocode-alg(title: "Dynamic Stack Push (Accounting)")[
  + fun push :: S:Stack -> x:int -> void
    + if S.n == S.cap
      + S.cap = $max(1, 2 dot S.n)$
      + $"data"'$ = [int; S.cap]
      + get_coin S.n
      + $"data"'_(0..S.n - 1) = S."data"_(0..S.n - 1)$
      + S.data = $"data"'$
    + put_coin 2
    + $S."data"_(S.n) = x$
    + S.n += 1
]

#figure(
  caption: [Accounting coins paying for array doubling on push.],
  align(center, cetz.canvas({
    import cetz.draw: *
    _dynstack-strip(0, 1.25, 4, 4)
    for ci in (2, 3) {
      let cx = ci * 0.72 + 0.36
      circle((cx, 2.15), radius: 0.22, fill: diag-fill-orange, stroke: 0.8pt + c_orange.darken(25%))
      content((cx, 2.15), text(size: 7.5pt, weight: "bold", fill: c_orange.darken(45%))[2])
    }
    content((3.15, 2.15), anchor: "west", text(size: 7.5pt, fill: c_orange.darken(40%))[4 coins pay 4 copies])
    for i in range(4) {
      let x = i * 0.72 + 0.36
      line((x, 1.17), (x, 0.68), mark: (end: "stealth", fill: c_red, size: 0.14), stroke: 0.8pt + c_red)
    }
    _dynstack-strip(0, 0.0, 8, 4)
  })),
) <fig-accounting-push>

When our array is full, we have at least $n$ coins in our account (in fact $n + 1$ after $n$ consecutive `put_coin 2` pushes from an array of capacity $1$), which pay for copying our $n$ elements to the new array.

We use $-n$ operations with $"get_coin"(n)$ and $n$ operations after to copy our array which cost $0$ overall.

Then we use $2$ operations to $"put_coin"(2)$ and $1$ to assign $x$.

We then have $tilde(T)("push") = 3$.

We have proven multiple times that $tilde(T)("push") = Omicron(1)$; let's now prove that $tilde(T)("pop") = Omicron(1)$ with the accounting method again.

We need to save coins to create our new array while popping. We are going to save them when we do our fast pop.

#pseudocode-alg(title: "Dynamic Stack Pop (Accounting)")[
  + fun pop :: S:Stack -> int?
    + if S.n == 0
      + return null
    + S.n -= 1
    + ans = $S."data"_(S.n)$
    + if $S.n lt.eq.slant floor((S."cap") / 4)$ && S.cap > 1
      + S.cap = $floor((S."cap") / 2)$
      + $"data"'$ = [int; S.cap]
      + get_coin S.n
      + $"data"'_(0..S.n - 1) = S."data"_(0..S.n - 1)$
      + S.data = $"data"'$
    + put_coin 1
    + return ans
]

#figure(
  caption: [Accounting coins paying for array shrinking on pop.],
  align(center, cetz.canvas({
    import cetz.draw: *
    _dynstack-strip(0, 1.25, 8, 2, coins: ((2, 1), (3, 1)))
    content((3.2, 2.15), anchor: "west", text(size: 7.5pt, fill: c_orange.darken(40%))[2 coins pay 2 shrink copies])
    for i in range(2) {
      let x = i * 0.72 + 0.36
      line((x, 1.17), (x, 0.68), mark: (end: "stealth", fill: c_red, size: 0.14), stroke: 0.8pt + c_red)
    }
    _dynstack-strip(0, 0.0, 4, 2)
  })),
) <fig-accounting-pop>

$tilde(T)("pop") = 2 = Omicron(1)$

We also have constant amortised cost.

Because the account balance never goes negative, the coins saved leave a surplus ($sum tilde(T) gt.eq.slant sum T$), which guarantees $tilde(T) = Omicron(1)$.

== Queue from 2 stacks <2-stack>

We are given two stacks:

#figure(
  caption: [Two independent stacks $S_1$ and $S_2$.],
  align(center, cetz.canvas({
    import cetz.draw: *
    for (y0, lbl, col, bg) in ((1.0, $S_2$, c_orange.darken(25%), diag-fill-orange), (0.0, $S_1$, c_blue, diag-fill-blue)) {
      rect((0, y0), (2.2, y0 + 0.52), fill: bg, stroke: none)
      line((2.2, y0), (0, y0), (0, y0 + 0.52), (2.2, y0 + 0.52), stroke: 0.85pt + col)
      content((-0.45, y0 + 0.26), text(size: 9pt, weight: "bold", fill: col)[#lbl])
      bezier((2.85, y0 + 0.68), (2.22, y0 + 0.34), (2.55, y0 + 0.72), mark: (end: "stealth", fill: col, size: 0.12), stroke: 0.8pt + col)
      bezier((2.22, y0 + 0.18), (2.85, y0 - 0.16), (2.55, y0 - 0.20), mark: (end: "stealth", fill: c_red, size: 0.12), stroke: 0.8pt + c_red)
    }
  }))
) <fig-2stack-raw>

We have to somehow make a queue from these 2 stacks.

#figure(
  caption: [Target FIFO queue interface.],
  align(center, cetz.canvas({
    import cetz.draw: *
    rect((0, 0), (4.2, 0.55), fill: diag-fill-muted, stroke: none)
    line((0, 0), (4.2, 0), stroke: 0.85pt + black)
    line((0, 0.55), (4.2, 0.55), stroke: 0.85pt + black)
    content((2.1, 0.275), text(size: 8.5pt, fill: luma(70))[FIFO Queue])
    bezier((-0.05, 0.275), (-0.75, -0.15), (-0.45, 0.30), mark: (end: "stealth", fill: c_blue, size: 0.12), stroke: 0.85pt + c_blue)
    content((-1.05, -0.22), text(size: 7.5pt, fill: c_blue)[`remove`])
    bezier((4.95, 0.68), (4.25, 0.275), (4.60, 0.26), mark: (end: "stealth", fill: c_orange.darken(30%), size: 0.12), stroke: 0.85pt + c_orange.darken(30%))
    content((5.30, 0.72), text(size: 7.5pt, fill: c_orange.darken(30%))[`add`])
  }))
) <fig-2stack-target>

To make this happen, we split our queue in 2: one half is $S_1$, and the other is $S_2$.

#figure(
  caption: [Back-to-back placement of $S_1$ and $S_2$ forming a queue.],
  align(center, cetz.canvas({
    import cetz.draw: *
    rect((-2.1, 0), (-0.1, 0.55), fill: diag-fill-blue, stroke: none)
    line((-2.1, 0), (-0.1, 0), (-0.1, 0.55), (-2.1, 0.55), stroke: 0.85pt + c_blue)
    content((-1.1, 0.82), text(size: 8.5pt, weight: "bold", fill: c_blue)[$S_1$ (out)])
    rect((0.1, 0), (2.1, 0.55), fill: diag-fill-orange, stroke: none)
    line((2.1, 0), (0.1, 0), (0.1, 0.55), (2.1, 0.55), stroke: 0.85pt + c_orange.darken(25%))
    content((1.1, 0.82), text(size: 8.5pt, weight: "bold", fill: c_orange.darken(30%))[$S_2$ (in)])
  }))
) <fig-2stack-layout>

We represent this queue with `TwoStackQueue { s1: Stack, s2: Stack }`:

```
struct TwoStackQueue {
    s1: Stack
    s2: Stack
}
```

To add an element, we push onto $S_2$:

#pseudocode-alg(title: "Two-Stack Queue Add")[
  + fun add :: Q:TwoStackQueue -> x:int -> void
    + push Q.s2 x
]

#figure(
  caption: [Pushing incoming elements onto $S_2$.],
  align(center, diagram(
    mark-scale: 52%,
    spacing: (2.2em, 1.25em),
    node((0, 0), text(size: 8.5pt, weight: "bold", fill: c_blue)[$S_1$ (out)], stroke: none),
    node((0, 1), [`1`], shape: shapes.rect, width: 2.3em, height: 1.4em, fill: diag-fill-blue, stroke: 0.75pt + c_blue),
    node((0, 2), [`...`], shape: shapes.rect, width: 2.3em, height: 1.4em, fill: diag-fill-muted, stroke: 0.75pt + diag-muted),
    node((2.2, 0), text(size: 8.5pt, weight: "bold", fill: c_orange.darken(30%))[$S_2$ (in)], stroke: none),
    node((2.2, 1), [`4`], shape: shapes.rect, width: 2.3em, height: 1.4em, fill: diag-fill-orange, stroke: 0.75pt + c_orange.darken(25%)),
    node((2.2, 2), [`3`], shape: shapes.rect, width: 2.3em, height: 1.4em, fill: diag-fill-orange, stroke: 0.75pt + c_orange.darken(25%)),
    node((2.2, 3), [`2`], shape: shapes.rect, width: 2.3em, height: 1.4em, fill: diag-fill-orange, stroke: 0.75pt + c_orange.darken(25%)),
    diag-coin((2.95, 1), 1),
    diag-coin((2.95, 2), 1),
    diag-coin((2.95, 3), 1),
  ))
) <fig-2stack-add>

To remove them, we put elements of $S_2$ into $S_1$ then pop from $S_1$:

#pseudocode-alg(title: "Two-Stack Queue Remove")[
  + fun remove :: Q:TwoStackQueue -> int?
    + if empty Q.s1
      + *while* !(empty Q.s2)
        + Q.s2 |> pop |> push Q.s1
    + if !(empty Q.s1)
      + return pop Q.s1
    + else
      + return null
]

That's it, we have our queue; let's prove that $tilde(T)("remove") = Omicron(1)$ with the accounting method.

We need to save coins to pay for the transfers in `remove`.

We save 2 coins each time we add an element in $S_2$ (1 to pay for popping it from $S_2$ and 1 to pay for pushing it onto $S_1$).

#figure(
  caption: [Amortised transfer of elements from $S_2$ to $S_1$ using saved coins.],
  align(center, cetz.canvas({
    import cetz.draw: *
    let draw-cell(x, y, txt, fill-col, stroke-spec) = {
      rect((x - 0.42, y - 0.25), (x + 0.42, y + 0.25), fill: fill-col, stroke: stroke-spec)
      content((x, y), text(size: 8.5pt)[#txt])
    }
    content((-0.83, -0.45), text(size: 7.5pt, fill: c_orange.darken(35%))[saved coins])
    content((0, 2.7), text(size: 8.5pt, weight: "bold", fill: c_orange.darken(30%))[$S_2$ (`pop` top $arrow.b$ bottom)])
    content((5.2, 2.7), text(size: 8.5pt, weight: "bold", fill: c_blue)[$S_1$ (oldest `1` lands on top)])
    for (i, y, txt) in ((0, 2.1, `4`), (1, 1.4, `3`), (2, 0.7, `2`), (3, 0.0, `1`)) {
      draw-cell(0, y, txt, diag-fill-muted, (paint: diag-muted, dash: "dashed", thickness: 0.7pt))
      for cx in (-0.68, -0.98) {
        circle((cx, y), radius: 0.13, fill: diag-fill-orange, stroke: 0.75pt + c_orange.darken(25%))
        content((cx, y), text(size: 6.5pt, weight: "bold", fill: c_orange.darken(45%))[$1$])
      }
    }
    for (i, y, txt) in ((0, 2.1, `1`), (1, 1.4, `2`), (2, 0.7, `3`), (3, 0.0, `4`)) {
      draw-cell(5.2, y, txt, diag-fill-blue, 0.8pt + c_blue)
    }
    let transfers = (
      (2.1, 0.0, c_red, [1st popped]),
      (1.4, 0.7, c_orange.darken(30%), [2nd popped]),
      (0.7, 1.4, c_orange.darken(30%), [3rd popped]),
      (0.0, 2.1, c_blue, [4th (to $S_1$ top)]),
    )
    for (yb, yf, col, lbl) in transfers {
      line((0.46, yb), (4.74, yf), mark: (end: "stealth", fill: col, size: 0.13), stroke: 0.85pt + col)
      content((-1.25, yb), anchor: "east", text(size: 7.5pt, fill: col)[#lbl])
    }
  }))
) <fig-2stack-transfer>

We then have:

$
  tilde(T)("add")    &= 3 \
  tilde(T)("remove") &= 1
$
