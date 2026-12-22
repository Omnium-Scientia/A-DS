#import "/lib/helpers.typ": *

#cite(label("ads-s1-e7"), form: none)

Until now, we have only used our RAM model.

In this lecture, we introduce a new computational model: Pointer Machine.

== Pointer machine

In this model, all our data is stored in some nodes.

#figure(
  caption: [Pointer machine memory model with nodes $X$ and $Y$.],
  align(center, diagram(
    mark-scale: 52%,
    spacing: (2.8em, 1.4em),
    diag-linked-node((0, 0), ([$a = 5$], [$b = 7$], [$p = Y$]), name: <pmX>, width: 4.5em, fill: diag-fill-blue, stroke: 0.85pt + c_blue, tag: [node $X$], tag-color: c_blue),
    diag-linked-node((2.2, 0), ([$a = 9$], [$b = 12$], [$p = "null"$]), name: <pmY>, width: 4.9em, fill: diag-fill-orange, stroke: 0.85pt + c_orange.darken(25%), tag: [node $Y$], tag-color: c_orange.darken(35%)),
    edge(<pmX>, <pmY>, "->", shift: -15.5pt, stroke: 0.85pt + black),
  ))
) <fig-ptr-machine>

The pointer $p$ can point to nothing, itself...

Main differences between pointer machine and RAM model:
- In the pointer machine model, we do not have arrays.
- We only have nodes, and each node has a constant number of pointers.

With those limitations, one may ask why we would use this model. This will be discussed later in detail, but sometimes a simpler model is better; for now we want to build a structure that allows us not to use any arrays.

== Linked list <linked-list>

=== Singly linked list

==== Definition

We have a number of nodes; each node contains 1 element of the list and a pointer to the next element of the list.

#figure(
  kind: image,
  caption: [Singly linked list structure.],
  align(center, diagram(
    mark-scale: 50%,
    spacing: (2.3em, 1.4em),
    node((-0.95, 0), text(size: 8pt, weight: "bold", fill: c_blue)[`first`], name: <sf>, stroke: none, inset: 2pt),
    for i in range(3) {
      diag-linked-node((i * 1.45, 0), ([#text(fill: c_red)[data]], [next]), name: std.label("sd-" + str(i)), width: 2.7em)
      if i > 0 {
        edge(std.label("sd-" + str(i - 1)), std.label("sd-" + str(i)), "->", shift: -7.5pt, stroke: 0.75pt + black)
      }
    },
    edge(<sf>, <sd-0>, "->", stroke: 0.8pt + c_blue),
    node((3 * 1.45 - 0.15, 0), text(size: 8pt, fill: diag-muted)[`null`], name: <sn>, stroke: none, inset: 2pt),
    edge(<sd-2>, <sn>, "->", shift: -7.5pt, stroke: 0.75pt + diag-muted),
  ))
) <fig-sll-def>

==== Iterate over the list

#pseudocode-alg(title: "List Print")[
  + fun print :: first:Node -> void
    + x = first
    + *while* x $!=$ null
      + print x.data
      + x = x.next
]

Complexity: $Omicron(n)$ $->$ #text(fill: c_blue)[same as array].

==== Get the $i^"th"$ element

#pseudocode-alg(title: "List Get")[
  + fun get :: first:Node -> i:int -> Node?
    + x = first
    + j = 0
    + *while* j < i && x $!=$ null
      + x = x.next
      + j += 1
    + if j == i
      + return x
    + return null
]

Complexity: $Omicron(n)$ $->$ #text(fill: c_blue)[slower than array].

==== Insert element

#figure(
  caption: [Inserting node $Z$ after node $X$ in a singly linked list.],
  align(center, diagram(
    mark-scale: 50%,
    spacing: (2.3em, 1.7em),
    diag-linked-node((0, 0), ([$X$], [next]), name: <si1>, width: 2.7em),
    diag-linked-node((2.2, 0), ([$Y$], [next]), name: <si2>, width: 2.7em),
    diag-linked-node((1.1, 1.35), ([$Z$], [next]), name: <sia>, width: 2.7em, fill: diag-fill-blue, stroke: 0.85pt + c_blue, tag: [new], tag-side: "bottom", tag-color: c_blue),
    edge(<si1>, <si2>, "->", stroke: diag-stroke-deleted, label: text(size: 7.5pt, fill: diag-muted)[replaced]),
    edge(<si1>, <sia>, "->", bend: -15deg, stroke: diag-stroke-new),
    edge(<sia>, <si2>, "->", bend: -15deg, stroke: diag-stroke-new),
  )),
) <fig-sll-insert>

#pseudocode-alg(title: "Singly Linked List Insert After")[
  + fun insert_after :: x:Node -> z:Node -> void
    + y = x.next
    + z.next = y
    + x.next = z
]

Complexity: $Omicron(1)$ $->$ #text(fill: c_blue)[faster than array].

The only difficulty here is that we need a pointer to $x$.

==== Remove an element

#figure(
  caption: [Removing node $X$ from a singly linked list.],
  align(center, diagram(
    mark-scale: 50%,
    spacing: (2.6em, 1.85em),
    diag-linked-node((0, 0), ([$P$], [next]), name: <sr1>, width: 2.7em),
    diag-linked-node((1.2, 1.1), ([$X$], [next]), name: <sr2>, width: 2.7em, fill: diag-fill-muted, stroke: diag-stroke-deleted, tag: [freed], tag-side: "bottom", tag-color: diag-muted),
    diag-linked-node((2.4, 0), ([$N$], [next]), name: <sr3>, width: 2.7em),
    edge(<sr1>, <sr2>, "->", stroke: diag-stroke-deleted),
    edge(<sr2>, <sr3>, "->", stroke: diag-stroke-deleted),
    edge(<sr1>, <sr3>, "->", bend: -28deg, stroke: diag-stroke-new, label: text(size: 7.5pt, fill: c_red)[bypass], label-sep: 4pt),
  )),
) <fig-sll-remove>

To remove X, we need to have a pointer to the previous element. To ensure that property, we use a doubly linked list.

=== Doubly linked list

#figure(
  kind: image,
  caption: [Doubly linked list with `next` and `prev` pointers.],
  align(center, cetz.canvas({
    import cetz.draw: *
    let w = 1.25
    let h = 0.46
    let gap = 0.90
    content((-0.92, 2.5 * h), text(size: 8pt, weight: "bold", fill: c_blue)[`first`])
    line((-0.56, 2.5 * h), (0.0, 2.5 * h), mark: (end: "stealth", fill: c_blue, size: 0.12), stroke: 0.8pt + c_blue)
    content((-0.92, 0.5 * h), text(size: 8pt, fill: diag-muted)[`null`])
    line((0.0, 0.5 * h), (-0.56, 0.5 * h), mark: (end: "stealth", fill: diag-muted, size: 0.12), stroke: 0.7pt + diag-muted)
    for i in range(3) {
      let x0 = i * (w + gap)
      rect((x0, 0.0), (x0 + w, 3 * h), fill: white, stroke: 0.75pt + black)
      line((x0, h), (x0 + w, h), stroke: 0.75pt + black)
      line((x0, 2 * h), (x0 + w, 2 * h), stroke: 0.75pt + black)
      content((x0 + w / 2, 2.5 * h), text(size: 8.5pt, fill: c_red)[data])
      content((x0 + w / 2, 1.5 * h), text(size: 8.5pt)[next])
      content((x0 + w / 2, 0.5 * h), text(size: 8.5pt, fill: c_blue)[prev])
      if i > 0 {
        let px = (i - 1) * (w + gap) + w
        line((px, 1.5 * h), (x0, 1.5 * h), mark: (end: "stealth", fill: black, size: 0.12), stroke: 0.75pt + black)
        line((x0, 0.5 * h), (px, 0.5 * h), mark: (end: "stealth", fill: c_blue, size: 0.12), stroke: 0.75pt + c_blue)
      }
    }
    let rx = 2 * (w + gap) + w
    line((rx, 1.5 * h), (rx + 0.56, 1.5 * h), mark: (end: "stealth", fill: diag-muted, size: 0.12), stroke: 0.75pt + diag-muted)
    content((rx + 0.90, 1.5 * h), text(size: 8pt, fill: diag-muted)[`null`])
  }))
) <fig-dll-def>

We add a second pointer in each node that points to the previous element.

==== Insert after

#pseudocode-alg(title: "Doubly Linked List Insert After")[
  + fun insert_after :: x:Node -> z:Node -> void
    + y = x.next
    + z.next = y
    + z.prev = x
    + x.next = z
    + if y $!=$ null
      + y.prev = z
]

Complexity: $Omicron(1)$ $->$ #text(fill: c_blue)[faster than array].

==== Remove

#pseudocode-alg(title: "Doubly Linked List Remove")[
  + fun remove :: L:LinkedList -> x:Node -> void
    + y = x.prev
    + z = x.next
    + if z $!=$ null
      + z.prev = y
    + if y $!=$ null
      + y.next = z
    + if x == L.first
      + L.first = z
]

We can see that even for a simple operation, we have many `if`-statements, which is a problem because we need to test all of them.

==== Simplify the structure

#figure(
  caption: [Doubly linked list simplified with two boundary sentinel nodes.],
  align(center, diagram(
    mark-scale: 50%,
    spacing: (2.6em, 1.55em),
    diag-linked-node((0, 0), ([`head`], [---]), name: <dh>, width: 2.9em, fill: diag-fill-blue, stroke: 0.85pt + c_blue),
    diag-linked-node((1.5, 0), ([`1`], [p / n]), name: <d1>, width: 2.9em),
    diag-linked-node((3.0, 0), ([`2`], [p / n]), name: <d2>, width: 2.9em),
    diag-linked-node((4.5, 0), ([`tail`], [---]), name: <dt>, width: 2.9em, fill: diag-fill-blue, stroke: 0.85pt + c_blue),
    edge(<dh>, <d1>, "<->", stroke: 0.8pt + c_blue),
    edge(<d1>, <d2>, "<->", stroke: 0.8pt + black),
    edge(<d2>, <dt>, "<->", stroke: 0.8pt + c_blue),
  )),
) <fig-dll-two-sentinels>

We add two sentinel elements to the linked list (`head` and `tail`), which allows us to get rid of our `if`-statements: because the sentinels are never removed, every real node in the middle always has non-null `prev` and `next` pointers.

We can simplify the data structure a little more:
- Instead of adding two elements, we add only one sentinel and link both ends to it.

#figure(
  kind: image,
  caption: [Circular doubly linked list using a single sentinel node.],
  align(center, diagram(
    mark-scale: 50%,
    spacing: (2.3em, 1.55em),
    node((2.25, -2.05), text(size: 8pt, weight: "bold", fill: c_blue)[`list`], name: <cl>, stroke: none, inset: 2pt),
    diag-linked-node((2.25, -1.15), ([sentinel], [next \ prev]), name: <cs>, width: 4.4em, fill: diag-fill-blue, stroke: 0.85pt + c_blue),
    edge(<cl>, <cs>, "->", stroke: 0.8pt + c_blue),
    for i in range(4) {
      diag-linked-node((i * 1.5, 0.3), ([#text(weight: "medium")[#(i + 1)]], [p / n]), name: std.label("cd-" + str(i)), width: 2.7em)
      if i > 0 {
        edge(std.label("cd-" + str(i - 1)), std.label("cd-" + str(i)), "<->", stroke: 0.75pt + black)
      }
    },
    edge(<cs>, <cd-0>, "<->", bend: -32deg, stroke: 0.8pt + c_blue, label: text(size: 7.5pt, fill: c_blue)[`next`], label-side: left),
    edge(<cs>, <cd-3>, "<->", bend: 32deg, stroke: 0.8pt + c_blue, label: text(size: 7.5pt, fill: c_blue)[`prev`], label-side: right),
  ))
) <fig-dll-circular>

==== Concatenate 2 linked lists

#figure(
  caption: [Concatenating two circular doubly linked lists in $Omicron(1)$ time.],
  align(center, stack(
    dir: ttb,
    spacing: 0.65em,
    diagram(
      mark-scale: 55%,
      spacing: (2.3em, 1.5em),
      diag-linked-node((0, 0), ([`l1`], [sent.]), name: <cs1>, width: 2.7em, fill: diag-fill-blue, stroke: 0.85pt + c_blue),
      diag-linked-node((1.3, 0), ([`1`], [L1]), name: <c1>, width: 2.5em, fill: diag-fill-blue, stroke: 0.8pt + c_blue),
      diag-linked-node((2.6, 0), ([`2`], [L1]), name: <c2>, width: 2.5em, fill: diag-fill-blue, stroke: 0.8pt + c_blue),
      diag-linked-node((4.1, 0), ([`3`], [L2]), name: <c3>, width: 2.5em, fill: diag-fill-orange, stroke: 0.8pt + c_orange.darken(25%)),
      diag-linked-node((5.4, 0), ([`4`], [L2]), name: <c4>, width: 2.5em, fill: diag-fill-orange, stroke: 0.8pt + c_orange.darken(25%)),
      diag-linked-node((4.75, -1.35), ([`l2`], [sent.]), name: <cs2>, width: 2.7em, fill: diag-fill-muted, stroke: diag-stroke-deleted, tag: [bypassed], tag-color: diag-muted),
      edge(<cs1>, <c1>, "<->", stroke: 0.8pt + c_blue),
      edge(<c1>, <c2>, "<->", stroke: 0.8pt + c_blue),
      edge(<c3>, <c4>, "<->", stroke: 0.8pt + c_orange.darken(25%)),
      edge(<c2>, <cs1>, "<->", bend: -34deg, stroke: diag-stroke-deleted),
      edge(<cs2>, <c3>, "<->", stroke: diag-stroke-deleted),
      edge(<cs2>, <c4>, "<->", stroke: diag-stroke-deleted),
      edge(<c2>, <c3>, "<->", stroke: diag-stroke-new),
      edge(<c4>, <cs1>, "<->", bend: 34deg, stroke: diag-stroke-new, label: text(size: 7.5pt, fill: c_red)[splice $Omicron(1)$]),
    ),
    diag-legend((
      (kind: "fill", color: diag-fill-blue, label: [List $L_1$]),
      (kind: "fill", color: diag-fill-orange, label: [List $L_2$]),
      (kind: "line", color: c_red, label: [New spliced links]),
      (kind: "dashed", color: diag-muted, label: [Replaced circular links]),
    )),
  )),
) <fig-dll-concat>

#pseudocode-alg(title: "Circular List Concat")[
  + fun concat :: l1:Node -> l2:Node -> void
    + if l2.next == l2
      + return
    + l2.next.prev = l1.prev
    + l1.prev.next = l2.next
    + l1.prev = l2.prev
    + l1.prev.next = l1
    + l2.next = l2
    + l2.prev = l2
]

The same goes for the splitting...

#pseudocode-alg(title: "Circular List Split")[
  + fun split :: l1:Node -> x:Node -> Node
    + l2 = new Node
    + if x.next == l1
      + l2.next = l2
      + l2.prev = l2
      + return l2
    + l2.next = x.next
    + l2.prev = l1.prev
    + l1.prev = x
    + x.next = l1
    + l2.next.prev = l2
    + l2.prev.next = l2
    + return l2
]

== Stack

#figure(
  kind: image,
  caption: [Stack implemented as a singly linked list pointing downward from `top`.],
  align(center, diagram(
    mark-scale: 50%,
    spacing: (2.2em, 1.5em),
    for i in range(4) {
      diag-linked-node((i * 1.45, 0), ([` `], [next]), name: std.label("ls-" + str(i)), width: 2.3em)
      if i > 0 {
        edge(std.label("ls-" + str(i)), std.label("ls-" + str(i - 1)), "->", shift: 7.5pt, stroke: 0.75pt + black)
      }
    },
    node((4.25 * 1.45, 0), text(size: 8pt, weight: "bold", fill: c_blue)[`top`], name: <lstop>, stroke: none, inset: 2pt),
    edge(<lstop>, <ls-3>, "->", stroke: 0.8pt + c_blue),
  ))
) <fig-ll-stack>

A singly linked list is sufficient to implement a stack because the only thing we need is to go from the top to the bottom.

=== Let's implement the stack operations

We represent a linked stack by `LinkedStack { top: Node }` (with `top` initially `null`).

==== Push

#figure(
  caption: [Pushing node $X$ onto a linked stack.],
  align(center, diagram(
    mark-scale: 50%,
    spacing: (2.2em, 1.5em),
    for i in range(4) {
      diag-linked-node((i * 1.45, 0), ([` `], [next]), name: std.label("sp-" + str(i)), width: 2.3em)
      if i > 0 {
        edge(std.label("sp-" + str(i)), std.label("sp-" + str(i - 1)), "->", shift: 7.5pt, stroke: 0.75pt + black)
      }
    },
    diag-linked-node((4 * 1.45, 0), ([#text(fill: c_red, weight: "bold")[$X$]], [next]), name: <spx>, width: 2.3em, fill: diag-fill-red, stroke: 0.9pt + c_red),
    edge(<spx>, <sp-3>, "->", shift: 7.5pt, stroke: diag-stroke-new),
    node((3 * 1.45, -1.15), text(size: 8pt, fill: diag-muted)[old `top`], name: <oldtop>, stroke: none, inset: 2pt),
    edge(<oldtop>, <sp-3>, "->", stroke: diag-stroke-deleted),
    node((4 * 1.45, -1.15), text(size: 8pt, fill: c_red, weight: "bold")[`top`], name: <newtop>, stroke: none, inset: 2pt),
    edge(<newtop>, <spx>, "->", stroke: diag-stroke-new),
  ))
) <fig-ll-stack-push>

#pseudocode-alg(title: "Linked Stack Push")[
  + fun push :: S:LinkedStack -> x:Node -> void
    + x.next = S.top
    + S.top = x
]

==== Pop

#figure(
  kind: image,
  caption: [Popping the top node from a linked stack.],
  align(center, diagram(
    mark-scale: 50%,
    spacing: (2.2em, 1.5em),
    for i in range(4) {
      diag-linked-node((i * 1.45, 0), ([` `], [next]), name: std.label("spp-" + str(i)), width: 2.3em)
      if i > 0 {
        edge(std.label("spp-" + str(i)), std.label("spp-" + str(i - 1)), "->", shift: 7.5pt, stroke: 0.75pt + black)
      }
    },
    diag-linked-node((4 * 1.45, 0), ([` `], [next]), name: <spp4>, width: 2.3em, fill: diag-fill-muted, stroke: diag-stroke-deleted, tag: [popped], tag-side: "bottom", tag-color: c_red),
    edge(<spp4>, <spp-3>, "->", shift: 7.5pt, stroke: diag-stroke-deleted),
    node((4 * 1.45, -1.15), text(size: 8pt, fill: diag-muted)[old `top`], name: <sppot>, stroke: none, inset: 2pt),
    edge(<sppot>, <spp4>, "->", stroke: diag-stroke-deleted),
    node((3 * 1.45, -1.15), text(size: 8pt, fill: c_red, weight: "bold")[`top`], name: <sppnt>, stroke: none, inset: 2pt),
    edge(<sppnt>, <spp-3>, "->", stroke: diag-stroke-new),
  ))
) <fig-ll-stack-pop>

#pseudocode-alg(title: "Linked Stack Pop")[
  + fun pop :: S:LinkedStack -> Node?
    + if S.top == null
      + return null
    + ans = S.top
    + S.top = S.top.next
    + return ans
]

== Queue

#figure(
  kind: image,
  caption: [Queue implemented as a singly linked list with `head` and `tail` pointers.],
  align(center, diagram(
    mark-scale: 50%,
    spacing: (2.2em, 1.5em),
    node((-1.15, 0), text(size: 8pt, weight: "bold", fill: c_blue)[`head`], name: <lqh>, stroke: none, inset: 2pt),
    for i in range(4) {
      diag-linked-node((i * 1.45, 0), ([` `], [next]), name: std.label("lq-" + str(i)), width: 2.3em)
      if i > 0 {
        edge(std.label("lq-" + str(i - 1)), std.label("lq-" + str(i)), "->", shift: -7.5pt, stroke: 0.75pt + black)
      }
    },
    edge(<lqh>, <lq-0>, "->", stroke: 0.8pt + c_blue),
    node((4.15 * 1.45, 0), text(size: 8pt, weight: "bold", fill: c_orange.darken(30%))[`tail`], name: <lqt>, stroke: none, inset: 2pt),
    edge(<lqt>, <lq-3>, "->", stroke: 0.8pt + c_orange.darken(25%)),
  ))
) <fig-ll-queue>

Again, a singly linked list is sufficient here, since we only need to be able to go from `head` to `tail`. The tricky part here is handling an empty queue.

Handling an empty queue, 2 ways to do it:
- When the queue is empty, both of our pointers are `null`.
- We use the trick from the linked list simplification and add an extra sentinel node that serves to handle the empty queue.

From now on, we use the null pointer option, representing a linked queue by `LinkedQueue { head: Node, tail: Node }`.

=== Add function

==== Empty case

#figure(
  kind: image,
  caption: [Adding an element to an initially empty linked queue.],
  align(center, diagram(
    mark-scale: 50%,
    spacing: (2.4em, 1.5em),
    node((-1.2, 0), text(size: 8pt, weight: "bold", fill: c_red)[`head`], name: <eqh>, stroke: none, inset: 2pt),
    diag-linked-node((0, 0), ([#text(fill: c_red, weight: "bold")[$X$]], [next]), name: <eqn>, width: 2.3em, fill: diag-fill-red, stroke: 0.9pt + c_red),
    node((1.2, 0), text(size: 8pt, weight: "bold", fill: c_red)[`tail`], name: <eqt>, stroke: none, inset: 2pt),
    edge(<eqh>, <eqn>, "->", stroke: diag-stroke-new),
    edge(<eqt>, <eqn>, "->", stroke: diag-stroke-new),
  ))
) <fig-ll-queue-add-empty>

==== Non-empty case

#figure(
  caption: [Appending node $X$ to the tail of a non-empty linked queue.],
  align(center, diagram(
    mark-scale: 50%,
    spacing: (2.2em, 1.5em),
    node((-1.15, 0), text(size: 8pt, weight: "bold")[`head`], name: <qhead>, stroke: none, inset: 2pt),
    for i in range(3) {
      diag-linked-node((i * 1.45, 0), ([` `], [next]), name: std.label("qa-" + str(i)), width: 2.3em)
      if i > 0 {
        edge(std.label("qa-" + str(i - 1)), std.label("qa-" + str(i)), "->", shift: -7.5pt, stroke: 0.75pt + black)
      }
    },
    edge(<qhead>, <qa-0>, "->", stroke: 0.75pt + black),
    diag-linked-node((3 * 1.45, 0), ([#text(fill: c_red, weight: "bold")[$X$]], [next]), name: <qax>, width: 2.3em, fill: diag-fill-red, stroke: 0.9pt + c_red),
    edge(<qa-2>, <qax>, "->", shift: -7.5pt, stroke: diag-stroke-new),
    node((2 * 1.45, -1.15), text(size: 8pt, fill: diag-muted)[old `tail`], name: <oldtail>, stroke: none, inset: 2pt),
    edge(<oldtail>, <qa-2>, "->", stroke: diag-stroke-deleted),
    node((3 * 1.45, -1.15), text(size: 8pt, fill: c_red, weight: "bold")[`tail`], name: <newtail>, stroke: none, inset: 2pt),
    edge(<newtail>, <qax>, "->", stroke: diag-stroke-new),
  ))
) <fig-ll-queue-add>

#pseudocode-alg(title: "Linked Queue Add")[
  + fun add :: Q:LinkedQueue -> x:Node -> void
    + x.next = null
    + if Q.head == null
      + Q.head = Q.tail = x
    + else
      + Q.tail.next = x
      + Q.tail = x
]

=== Remove

#figure(
  kind: image,
  caption: [Removing the front element from a linked queue.],
  align(center, diagram(
    mark-scale: 50%,
    spacing: (2.2em, 1.5em),
    diag-linked-node((0, 0), ([` `], [next]), name: <qr0>, width: 2.3em, fill: diag-fill-muted, stroke: diag-stroke-deleted, tag: [removed], tag-side: "bottom", tag-color: c_red),
    for i in range(1, 5) {
      diag-linked-node((i * 1.45, 0), ([` `], [next]), name: std.label("qr-" + str(i)), width: 2.3em)
      if i == 1 {
        edge(<qr0>, <qr-1>, "->", shift: -7.5pt, stroke: diag-stroke-deleted)
      } else {
        edge(std.label("qr-" + str(i - 1)), std.label("qr-" + str(i)), "->", shift: -7.5pt, stroke: 0.75pt + black)
      }
    },
    node((0, -1.15), text(size: 8pt, fill: diag-muted)[old `head`], name: <qro>, stroke: none, inset: 2pt),
    edge(<qro>, <qr0>, "->", stroke: diag-stroke-deleted),
    node((1.45, -1.15), text(size: 8pt, fill: c_red, weight: "bold")[`head`], name: <qrn>, stroke: none, inset: 2pt),
    edge(<qrn>, <qr-1>, "->", stroke: diag-stroke-new),
    node((5.15 * 1.45, 0), text(size: 8pt, weight: "bold", fill: c_orange.darken(30%))[`tail`], name: <qrt>, stroke: none, inset: 2pt),
    edge(<qrt>, <qr-4>, "->", stroke: 0.8pt + c_orange.darken(25%)),
  ))
) <fig-ll-queue-remove>

#pseudocode-alg(title: "Linked Queue Remove")[
  + fun remove :: Q:LinkedQueue -> Node?
    + if Q.head == null
      + return null
    + ans = Q.head
    + if Q.head == Q.tail
      + Q.head = Q.tail = null
    + else
      + Q.head = Q.head.next
    + return ans
]

== Why pointer machine?

Sometimes when we use a simpler computational model, it is simpler to analyse.

It is easier to check what part of the data structure is affected by the algorithm.

=== Example

In the RAM model, you can change our array only by giving indexes. In the pointer machine model, you are obliged to have a pointer to the node to actually change it, which makes it easier to check which elements have access to our node.

For a node, you just need to have a list that contains all the pointers to this node and know at each instant which element has access to it.

This proves to be an important feature, in garbage collection for example. When you create an object with a program, it is linked to other objects. By tracking these references, you can detect when an object is no longer reachable from the program's roots and delete it safely.

This can also be useful in the case of multiple threads making concurrent calls to the same object when you want to be sure that only 1 thread at a time can modify your data.

== Persistent data structures

You have a data structure (any data structure). This data structure has a state; you make an operation on that data structure which changes its state.

Commonly, you forget the base state and keep track only of the new one.

In a persistent data structure, you want to maintain all states and be able to access previous states.

Why? In some algorithms it can be useful to keep the previous state in mind and have a persistent data structure (we will talk about persistent trees in semester 2).

To simply fathom this idea, you can think of it as a version control system such as git.

Almost all data structures in the pointer machine model with $Omicron(1)$ in-degree per node can be made persistent with only $Omicron(1)$ amortised time and space overhead per update @driscoll-persistence.

=== Persistent stack

#let _pnode(pos, ch, nm, red-hl: false) = node(
  pos,
  text(size: 8.5pt, weight: if red-hl { "bold" } else { "medium" }, fill: if red-hl { c_red } else { black })[#ch],
  name: nm,
  shape: shapes.rect,
  width: 1.9em,
  height: 1.9em,
  stroke: if red-hl { 0.9pt + c_red } else { 0.75pt + black },
  fill: if red-hl { diag-fill-red } else { white },
  corner-radius: 2pt,
)

#let _pver-node(pos, lbl, nm, red-hl: false) = node(
  pos,
  text(size: 8pt, lbl),
  name: nm,
  shape: shapes.ellipse,
  inset: 4pt,
  stroke: if red-hl { 0.9pt + c_red } else { 0.75pt + black },
  fill: if red-hl { diag-fill-red } else { white },
)

#figure(
  kind: image,
  caption: [Persistent stack initial version v.1 (`[A, B, C, D]`).],
  align(center, diagram(
    mark-scale: 50%,
    spacing: (2.2em, 1.35em),
    for (i, ch) in ("A", "B", "C", "D").enumerate() {
      _pnode((i * 1.15, 0), ch, std.label("pv1-" + ch))
      if i > 0 {
        let prev = ("A", "B", "C", "D").at(i - 1)
        edge(std.label("pv1-" + ch), std.label("pv1-" + prev), "->", stroke: 0.75pt + black)
      }
    },
    node((4.2 * 1.15, 0), text(size: 7.5pt, fill: c_blue, weight: "bold")[`top 1`], name: <pv1t>, stroke: none, inset: 2pt),
    edge(<pv1t>, <pv1-D>, "->", stroke: 0.8pt + c_blue),
  ))
) <fig-pstack-v1>

#figure(
  kind: image,
  caption: [Persistent stack version v.2 after `push(E)`.],
  diag-panel(
    columns: 1,
    row-gutter: 1.35em,
    ([Version history],
    align(center, diagram(
      mark-scale: 52%,
      spacing: (2.8em, 1.4em),
      _pver-node((0, 0), `v.1`, <p2v1>),
      _pver-node((1.4, 0), `v.2`, <p2v2>, red-hl: true),
      edge(<p2v1>, <p2v2>, "->", stroke: diag-stroke-new, label: text(size: 7.5pt, fill: c_red)[`push(E)`]),
    ))),
    ([Shared persistent node structure],
    align(center, diagram(
      mark-scale: 50%,
      spacing: (2.2em, 1.35em),
      for (i, ch) in ("A", "B", "C", "D").enumerate() {
        _pnode((i * 1.15, 0), ch, std.label("pv2-" + ch))
        if i > 0 {
          let prev = ("A", "B", "C", "D").at(i - 1)
          edge(std.label("pv2-" + ch), std.label("pv2-" + prev), "->", stroke: 0.75pt + black)
        }
      },
      _pnode((4 * 1.15, 0), "E", <pv2-E>, red-hl: true),
      edge(<pv2-E>, <pv2-D>, "->", stroke: diag-stroke-new),
      node((3 * 1.15, -1.05), text(size: 7.5pt)[`top 1`], name: <pv2t1>, stroke: none, inset: 1pt),
      node((4 * 1.15, -1.05), text(size: 7.5pt, fill: c_red, weight: "bold")[`top 2`], name: <pv2t2>, stroke: none, inset: 1pt),
      edge(<pv2t1>, <pv2-D>, "->", stroke: 0.7pt + black),
      edge(<pv2t2>, <pv2-E>, "->", stroke: diag-stroke-new),
    ))),
  )
) <fig-pstack-v2>

#figure(
  kind: image,
  caption: [Persistent stack version v.3 after `pop()`.],
  diag-panel(
    columns: 1,
    row-gutter: 1.35em,
    ([Version history],
    align(center, diagram(
      mark-scale: 52%,
      spacing: (2.8em, 1.4em),
      _pver-node((0, 0), `v.1`, <p3v1>),
      _pver-node((1.4, 0), `v.2`, <p3v2>),
      _pver-node((2.8, 0), `v.3`, <p3v3>, red-hl: true),
      edge(<p3v1>, <p3v2>, "->", label: text(size: 7.5pt)[`push(E)`]),
      edge(<p3v2>, <p3v3>, "->", stroke: diag-stroke-new, label: text(size: 7.5pt, fill: c_red)[`pop()`]),
    ))),
    ([Shared persistent node structure],
    align(center, diagram(
      mark-scale: 50%,
      spacing: (2.2em, 1.35em),
      for (i, ch) in ("A", "B", "C", "D", "E").enumerate() {
        _pnode((i * 1.15, 0), ch, std.label("pv3-" + ch))
        if i > 0 {
          let prev = ("A", "B", "C", "D", "E").at(i - 1)
          edge(std.label("pv3-" + ch), std.label("pv3-" + prev), "->", stroke: 0.75pt + black)
        }
      },
      node((3 * 1.15, -1.05), text(size: 7.5pt)[`top 1`], name: <pv3t1>, stroke: none, inset: 1pt),
      node((4 * 1.15, -1.05), text(size: 7.5pt)[`top 2`], name: <pv3t2>, stroke: none, inset: 1pt),
      node((3 * 1.15, 1.05), text(size: 7.5pt, fill: c_red, weight: "bold")[`top 3`], name: <pv3t3>, stroke: none, inset: 1pt),
      edge(<pv3t1>, <pv3-D>, "->", stroke: 0.7pt + black),
      edge(<pv3t2>, <pv3-E>, "->", stroke: 0.7pt + black),
      edge(<pv3t3>, <pv3-D>, "->", stroke: diag-stroke-new),
    ))),
  )
) <fig-pstack-v3>

We can push $F$ after $v.2$:

#figure(
  caption: [Persistent stack branching into version v.4 by pushing $F$ onto v.2.],
  diag-panel(
    columns: 1,
    row-gutter: 1.35em,
    ([Version history],
    align(center, diagram(
      mark-scale: 52%,
      spacing: (2.8em, 1.4em),
      for (pos, lbl, nm, st, fl) in (
        ((0, 0), `v.1`, <pv1>, 0.75pt + black, white),
        ((1.4, 0), `v.2`, <pv2>, 0.75pt + black, white),
        ((2.8, -0.55), `v.3`, <pv3>, 0.75pt + black, white),
        ((2.8, 0.55), `v.4`, <pv4>, 0.9pt + c_red, diag-fill-red),
      ) {
        node(pos, text(size: 8pt, lbl), name: nm, shape: shapes.ellipse, inset: 4pt, stroke: st, fill: fl)
      },
      edge(<pv1>, <pv2>, "->", label: text(size: 7.5pt)[`push(E)`]),
      edge(<pv2>, <pv3>, "->", label: text(size: 7.5pt)[`pop()`]),
      edge(<pv2>, <pv4>, "->", stroke: diag-stroke-new, label: text(size: 7.5pt, fill: c_red)[`push(F)`], label-side: right),
    ))),
    ([Shared persistent node structure],
    align(center, diagram(
      mark-scale: 50%,
      spacing: (2.2em, 1.35em),
      for (i, ch) in ("A", "B", "C", "D", "E").enumerate() {
        node((i * 1.15, 0), text(size: 8.5pt, weight: "medium")[#ch], name: std.label("ps-" + ch), shape: shapes.rect, width: 1.9em, height: 1.9em, stroke: 0.75pt + black, fill: white, corner-radius: 2pt)
        if i > 0 {
          let prev = ("A", "B", "C", "D", "E").at(i - 1)
          edge(std.label("ps-" + ch), std.label("ps-" + prev), "->", stroke: 0.75pt + black)
        }
      },
      node((5 * 1.15, 0), text(size: 8.5pt, weight: "bold", fill: c_red)[F], name: <ps-F>, shape: shapes.rect, width: 1.9em, height: 1.9em, stroke: 0.9pt + c_red, fill: diag-fill-red, corner-radius: 2pt),
      edge(<ps-F>, <ps-E>, "->", stroke: diag-stroke-new),
      node((3 * 1.15, -1.05), text(size: 7.5pt)[`top 1`], name: <pt1>, stroke: none, inset: 1pt),
      node((4 * 1.15, -1.05), text(size: 7.5pt)[`top 2`], name: <pt2>, stroke: none, inset: 1pt),
      node((3 * 1.15, 1.05), text(size: 7.5pt)[`top 3`], name: <pt3>, stroke: none, inset: 1pt),
      node((5 * 1.15, 1.05), text(size: 7.5pt, fill: c_red, weight: "bold")[`top 4`], name: <pt4>, stroke: none, inset: 1pt),
      edge(<pt1>, <ps-D>, "->", stroke: 0.7pt + black),
      edge(<pt2>, <ps-E>, "->", stroke: 0.7pt + black),
      edge(<pt3>, <ps-D>, "->", stroke: 0.7pt + black),
      edge(<pt4>, <ps-F>, "->", stroke: diag-stroke-new),
    ))),
  )
) <fig-pstack-v4>

Now we push $G$ after $v.3$:

#figure(
  kind: image,
  caption: [Persistent stack branching into version v.5 by pushing $G$ onto v.3.],
  diag-panel(
    columns: 1,
    row-gutter: 1.35em,
    ([Version history],
    align(center, diagram(
      mark-scale: 52%,
      spacing: (2.6em, 1.35em),
      _pver-node((0, 0), `v.1`, <p5v1>),
      _pver-node((1.3, 0), `v.2`, <p5v2>),
      _pver-node((2.6, -0.5), `v.3`, <p5v3>),
      _pver-node((2.6, 0.5), `v.4`, <p5v4>),
      _pver-node((3.9, -0.5), `v.5`, <p5v5>, red-hl: true),
      edge(<p5v1>, <p5v2>, "->", label: text(size: 7.5pt)[`push(E)`]),
      edge(<p5v2>, <p5v3>, "->", label: text(size: 7.5pt)[`pop()`]),
      edge(<p5v2>, <p5v4>, "->", label: text(size: 7.5pt)[`push(F)`], label-side: right),
      edge(<p5v3>, <p5v5>, "->", stroke: diag-stroke-new, label: text(size: 7.5pt, fill: c_red)[`push(G)`]),
    ))),
    ([Shared persistent node structure],
    align(center, diagram(
      mark-scale: 50%,
      spacing: (2.2em, 1.35em),
      for (i, ch) in ("A", "B", "C", "D").enumerate() {
        _pnode((i * 1.15, 0), ch, std.label("pv5-" + ch))
        if i > 0 {
          let prev = ("A", "B", "C", "D").at(i - 1)
          edge(std.label("pv5-" + ch), std.label("pv5-" + prev), "->", stroke: 0.75pt + black)
        }
      },
      _pnode((4 * 1.15, -0.5), "E", <pv5-E>),
      _pnode((5 * 1.15, -0.5), "F", <pv5-F>),
      _pnode((4 * 1.15, 0.5), "G", <pv5-G>, red-hl: true),
      edge(<pv5-E>, <pv5-D>, "->", stroke: 0.75pt + black),
      edge(<pv5-F>, <pv5-E>, "->", stroke: 0.75pt + black),
      edge(<pv5-G>, <pv5-D>, "->", stroke: diag-stroke-new),
      node((3 * 1.15, -1.35), text(size: 7.5pt)[`top 1`, `top 3`], name: <pv5t1>, stroke: none, inset: 1pt),
      node((4 * 1.15, -1.35), text(size: 7.5pt)[`top 2`], name: <pv5t2>, stroke: none, inset: 1pt),
      node((5 * 1.15, -1.35), text(size: 7.5pt)[`top 4`], name: <pv5t4>, stroke: none, inset: 1pt),
      node((5 * 1.15, 0.5), text(size: 7.5pt, fill: c_red, weight: "bold")[`top 5`], name: <pv5t5>, stroke: none, inset: 1pt),
      edge(<pv5t1>, <pv5-D>, "->", stroke: 0.7pt + black),
      edge(<pv5t2>, <pv5-E>, "->", stroke: 0.7pt + black),
      edge(<pv5t4>, <pv5-F>, "->", stroke: 0.7pt + black),
      edge(<pv5t5>, <pv5-G>, "->", stroke: diag-stroke-new),
    ))),
  )
) <fig-pstack-v5>

To use a version, you need to have the pointer to $"top" v.i$. You can, for example, save those pointers in a list.

_Note: You only need to keep track of the versions you need, not necessarily all of them._

=== Persistent queue

Let's try the idea of the stack for the queue, at first sight, there is not much of a difference.

But actually, there is a difference. Let's try to use the same technique and see what goes wrong:

#figure(
  kind: image,
  caption: [Persistent queue initial version v.1 (`[A, B, C, D]`).],
  align(center, diagram(
    mark-scale: 50%,
    spacing: (2.2em, 1.35em),
    node((-1.1, 0), text(size: 7.5pt, fill: c_blue, weight: "bold")[`head 1`], name: <pq1h>, stroke: none, inset: 2pt),
    for (i, ch) in ("A", "B", "C", "D").enumerate() {
      _pnode((i * 1.15, 0), ch, std.label("pq1-" + ch))
      if i > 0 {
        let prev = ("A", "B", "C", "D").at(i - 1)
        edge(std.label("pq1-" + prev), std.label("pq1-" + ch), "->", stroke: 0.75pt + black)
      }
    },
    edge(<pq1h>, <pq1-A>, "->", stroke: 0.8pt + c_blue),
    node((4.15 * 1.15, 0), text(size: 7.5pt, fill: c_orange.darken(30%), weight: "bold")[`tail 1`], name: <pq1t>, stroke: none, inset: 2pt),
    edge(<pq1t>, <pq1-D>, "->", stroke: 0.8pt + c_orange.darken(25%)),
  ))
) <fig-pqueue-v1>

#figure(
  kind: image,
  caption: [Persistent queue version v.2 after `add(E)`.],
  diag-panel(
    columns: 1,
    row-gutter: 1.35em,
    ([Version history],
    align(center, diagram(
      mark-scale: 52%,
      spacing: (2.8em, 1.35em),
      _pver-node((0, 0), `v.1`, <q2v1>),
      _pver-node((1.4, 0), `v.2`, <q2v2>, red-hl: true),
      edge(<q2v1>, <q2v2>, "->", stroke: diag-stroke-new, label: text(size: 7.5pt, fill: c_red)[`add(E)`]),
    ))),
    ([Shared persistent node structure],
    align(center, diagram(
      mark-scale: 50%,
      spacing: (2.2em, 1.25em),
      for (i, ch) in ("A", "B", "C", "D").enumerate() {
        _pnode((i * 1.15, 0), ch, std.label("pq2-" + ch))
        if i > 0 {
          let prev = ("A", "B", "C", "D").at(i - 1)
          edge(std.label("pq2-" + prev), std.label("pq2-" + ch), "->", stroke: 0.75pt + black)
        }
      },
      _pnode((4 * 1.15, 0), "E", <pq2-E>, red-hl: true),
      edge(<pq2-D>, <pq2-E>, "->", stroke: diag-stroke-new),
      node((-1.15, -0.45), text(size: 7.5pt)[`head 1`], name: <pq2h1>, stroke: none, inset: 1pt),
      node((-1.15, 0.45), text(size: 7.5pt, fill: c_red)[`head 2`], name: <pq2h2>, stroke: none, inset: 1pt),
      edge(<pq2h1>, <pq2-A>, "->", stroke: 0.7pt + black),
      edge(<pq2h2>, <pq2-A>, "->", stroke: diag-stroke-new),
      node((3 * 1.15, -1.05), text(size: 7.5pt)[`tail 1`], name: <pq2t1>, stroke: none, inset: 1pt),
      node((4 * 1.15, -1.05), text(size: 7.5pt, fill: c_red, weight: "bold")[`tail 2`], name: <pq2t2>, stroke: none, inset: 1pt),
      edge(<pq2t1>, <pq2-D>, "->", stroke: 0.7pt + black),
      edge(<pq2t2>, <pq2-E>, "->", stroke: diag-stroke-new),
    ))),
  )
) <fig-pqueue-v2>

Until now, everything works the same, let's try to add another element after $v.1$:

#figure(
  kind: image,
  caption: [Branching `add(F)` on v.1 creates a `D.next` pointer conflict.],
  diag-panel(
    columns: 1,
    row-gutter: 1.35em,
    ([Version history],
    align(center, diagram(
      mark-scale: 52%,
      spacing: (2.8em, 1.3em),
      node((0, 0), text(size: 8pt)[`v.1`], name: <qv1>, shape: shapes.ellipse, inset: 4pt, stroke: 0.75pt + black, fill: white),
      node((1.5, -0.5), text(size: 8pt)[`v.2`], name: <qv2>, shape: shapes.ellipse, inset: 4pt, stroke: 0.75pt + black, fill: white),
      node((1.5, 0.5), text(size: 8pt)[`v.3`], name: <qv3>, shape: shapes.ellipse, inset: 4pt, stroke: 0.9pt + c_red, fill: diag-fill-red),
      edge(<qv1>, <qv2>, "->", label: text(size: 7.5pt)[`add(E)`]),
      edge(<qv1>, <qv3>, "->", stroke: diag-stroke-new, label: text(size: 7.5pt, fill: c_red)[`add(F)`], label-side: right),
    ))),
    ([Pointer conflict on `D.next`],
    align(center, diagram(
      mark-scale: 50%,
      spacing: (2.2em, 1.25em),
      for (i, ch) in ("A", "B", "C", "D").enumerate() {
        node((i * 1.15, 0), text(size: 8.5pt, weight: "medium")[#ch], name: std.label("pq-" + ch), shape: shapes.rect, width: 1.9em, height: 1.9em, stroke: 0.75pt + black, fill: white, corner-radius: 2pt)
        if i > 0 {
          let prev = ("A", "B", "C", "D").at(i - 1)
          edge(std.label("pq-" + prev), std.label("pq-" + ch), "->", stroke: 0.75pt + black)
        }
      },
      node((4 * 1.15, -0.55), text(size: 8.5pt, weight: "medium")[E], name: <pq-E>, shape: shapes.rect, width: 1.9em, height: 1.9em, stroke: 0.75pt + black, fill: white, corner-radius: 2pt),
      node((4 * 1.15, 0.55), text(size: 8.5pt, weight: "bold", fill: c_red)[F], name: <pq-F>, shape: shapes.rect, width: 1.9em, height: 1.9em, stroke: 0.9pt + c_red, fill: diag-fill-red, corner-radius: 2pt),
      edge(<pq-D>, <pq-E>, "->", stroke: 0.75pt + black),
      edge(<pq-D>, <pq-F>, "->", stroke: diag-stroke-new),
      node((-1.15, -0.65), text(size: 7.5pt)[`head 1`], name: <qh1>, stroke: none, inset: 1pt),
      node((-1.15, 0), text(size: 7.5pt)[`head 2`], name: <qh2>, stroke: none, inset: 1pt),
      node((-1.15, 0.65), text(size: 7.5pt, fill: c_red)[`head 3`], name: <qh3>, stroke: none, inset: 1pt),
      edge(<qh1>, <pq-A>, "->", stroke: 0.7pt + black),
      edge(<qh2>, <pq-A>, "->", stroke: 0.7pt + black),
      edge(<qh3>, <pq-A>, "->", stroke: diag-stroke-new),
      node((3 * 1.15, 1.05), text(size: 7.5pt)[`tail 1`], name: <qt1>, stroke: none, inset: 1pt),
      node((6.1, -0.55), text(size: 7.5pt)[`tail 2`], name: <qt2>, stroke: none, inset: 1pt),
      node((6.1, 0.55), text(size: 7.5pt, fill: c_red, weight: "bold")[`tail 3`], name: <qt3>, stroke: none, inset: 1pt),
      edge(<qt1>, <pq-D>, "->", stroke: 0.7pt + black),
      edge(<qt2>, <pq-E>, "->", stroke: 0.7pt + black),
      edge(<qt3>, <pq-F>, "->", stroke: diag-stroke-new),
    ))),
  )
) <fig-pqueue-conflict>

And from now on we have a problem, which is that we cannot have multiple values for $D."next"$. This is why we cannot use the same technique to create our persistent queue structure as for our persistent stack.

There are various ways to solve this problem:
- One of the easiest is to build a queue on top of stacks. In the previous lecture, we talked about making a queue out of 2 stacks in @2-stack.

  Let's use that:
  - You can take 2 persistent stacks and it will solve the problem.

  But it will be slow because our queue made of 2 stacks has a constant amortised time complexity only, and when you have a constant amortised time complexity, you cannot just make a persistent data structure of constant amortised time complexity.

  Indeed, for example if you are at a version $v.i$ and you want to make an operation:

  #figure(
    caption: [Single expensive amortised operation moving from $v.i$ to $v.(i+1)$.],
    align(center, diagram(
      mark-scale: 52%,
      spacing: (2.8em, 1.3em),
      node((-0.9, 0), [], name: <pa0>, stroke: none, inset: 0pt),
      node((0, 0), text(size: 8.5pt)[$v.i$], name: <pa1>, shape: shapes.pill, inset: 5pt, fill: diag-fill-blue, stroke: 0.8pt + c_blue),
      node((2.1, 0), text(size: 8.5pt)[$v.(i+1)$], name: <pa2>, shape: shapes.pill, inset: 5pt, fill: diag-fill-red, stroke: 0.85pt + c_red),
      edge(<pa0>, <pa1>, "-->", stroke: 0.75pt + diag-muted),
      edge(<pa1>, <pa2>, "->", stroke: diag-stroke-new, label: text(size: 7.5pt, fill: c_red)[long operation]),
    ))
  ) <fig-pers-amort-single>

  Normally our long operation is compensated by a decrease of $phi.alt$. But in a persistent data structure, you can go back to $v.i$ and do as many long operations as you want.

  #figure(
    caption: [Branching from $v.i$ allows repeating expensive operations without potential reset.],
    align(center, diagram(
      mark-scale: 52%,
      spacing: (2.8em, 1.3em),
      node((-0.9, 0), [], name: <pb0>, stroke: none, inset: 0pt),
      node((0, 0), text(size: 8.5pt)[$v.i$], name: <pb1>, shape: shapes.pill, inset: 5pt, fill: diag-fill-blue, stroke: 0.8pt + c_blue),
      node((2.2, -0.55), text(size: 8.5pt)[$v.(i+1)$], name: <pb2>, shape: shapes.pill, inset: 4.5pt, fill: diag-fill-red, stroke: 0.85pt + c_red),
      node((2.2, 0), $dots.v$, stroke: none),
      node((2.2, 0.55), text(size: 8.5pt)[$v.(i+k)$], name: <pb3>, shape: shapes.pill, inset: 4.5pt, fill: diag-fill-red, stroke: 0.85pt + c_red),
      edge(<pb0>, <pb1>, "-->", stroke: 0.75pt + diag-muted),
      edge(<pb1>, <pb2>, "->", stroke: diag-stroke-new, label: text(size: 7.5pt, fill: c_red)[long operation]),
      edge(<pb1>, <pb3>, "->", stroke: diag-stroke-new, label: text(size: 7.5pt, fill: c_red)[long operation], label-side: right),
    ))
  ) <fig-pers-amort-branch>

  Hence the amortised time cannot be compensated by $phi.alt$.

  The way to solve this problem is to build a queue out of 6 stacks with worst-case $Omicron(1)$ complexity (the Hood--Melville real-time queue @hood-melville-queue; see also @okasaki-pfds). // TODO: add link to 6 stacks queue when done.

=== Partially persistent data structure

A data structure is said to be partially persistent when you can access all the older states but make operations only on the last version. We have a linear ordering of our versions.

==== Partially persistent linked lists

The authorised operations are:
- $"add_after"(x,y)$
- $"remove"(x)$ (handled symmetrically to $"add_after"$; omitted below)
- $"iterate"(v)$ (iterating over version $v$)

===== Add after

#figure(
  caption: [Partially persistent doubly linked list before `add_after(X, Y)`.],
  align(center, diagram(
    mark-scale: 50%,
    spacing: (2.2em, 1.4em),
    node((-0.95, 0), [$dots.h$], name: <ppbL>, stroke: none, inset: 2pt),
    diag-linked-node((0, 0), ([` `],), name: <ppb0>, width: 2.3em),
    diag-linked-node((1.35, 0), ([$X$],), name: <ppbX>, width: 2.3em, fill: diag-fill-blue, stroke: 0.85pt + c_blue),
    diag-linked-node((2.7, 0), ([$Z$],), name: <ppbZ>, width: 2.3em, fill: diag-fill-blue, stroke: 0.85pt + c_blue),
    diag-linked-node((4.05, 0), ([` `],), name: <ppb3>, width: 2.3em),
    node((5.0, 0), [$dots.h$], name: <ppbR>, stroke: none, inset: 2pt),
    edge(<ppbL>, <ppb0>, "<->", stroke: 0.7pt + diag-muted, dash: "dashed"),
    edge(<ppb0>, <ppbX>, "<->", stroke: 0.75pt + black),
    edge(<ppbX>, <ppbZ>, "<->", stroke: 0.75pt + black),
    edge(<ppbZ>, <ppb3>, "<->", stroke: 0.75pt + black),
    edge(<ppb3>, <ppbR>, "<->", stroke: 0.7pt + diag-muted, dash: "dashed"),
  ))
) <fig-pp-dll-before>

#figure(
  caption: [Version transition $i -> i+1$ on `add_after(X, Y)`.],
  align(center, diagram(
    mark-scale: 52%,
    spacing: (2.8em, 1.3em),
    node((-0.9, 0), [], name: <pps0>, stroke: none, inset: 0pt),
    node((0, 0), text(size: 8.5pt)[$i$], name: <pps1>, shape: shapes.pill, inset: 5pt, fill: diag-fill-blue, stroke: 0.8pt + c_blue),
    node((2.0, 0), text(size: 8.5pt)[$i + 1$], name: <pps2>, shape: shapes.pill, inset: 5pt, fill: diag-fill-red, stroke: 0.85pt + c_red),
    edge(<pps0>, <pps1>, "-->", stroke: 0.75pt + diag-muted),
    edge(<pps1>, <pps2>, "->", stroke: diag-stroke-new, label: text(size: 7.5pt, fill: c_red)[`add_after(X, Y)`]),
  ))
) <fig-pp-dll-step>

After the adding operation, we want to be able to access both versions $i$ and $i+1$. In order to achieve that we are going to maintain 2 versions of our nodes $X$ and $Z$.

#figure(
  caption: [Maintaining two versions of nodes $X$ and $Z$ across the insertion of $Y$.],
  align(center, diagram(
    mark-scale: 50%,
    spacing: (2.2em, 1.45em),
    node((-0.95, 0), [$dots.h$], name: <ppfL>, stroke: none, inset: 2pt),
    diag-linked-node((0, 0), ([` `],), name: <ppf0>, width: 2.3em),
    diag-fat-node((1.45, -0.32), text(fill: c_red, weight: "bold")[$X'$], [$X$], name: <ppfX>, width: 2.5em, stroke: 0.9pt + c_red, top-fill: diag-fill-red, bot-fill: white),
    diag-linked-node((2.75, -0.78), (text(fill: c_red, weight: "bold")[$Y$],), name: <ppfY>, width: 2.3em, stroke: 0.9pt + c_red, fill: diag-fill-red),
    diag-fat-node((4.05, -0.32), text(fill: c_red, weight: "bold")[$Z'$], [$Z$], name: <ppfZ>, width: 2.5em, stroke: 0.9pt + c_red, top-fill: diag-fill-red, bot-fill: white),
    diag-linked-node((5.5, 0), ([` `],), name: <ppf3>, width: 2.3em),
    node((6.45, 0), [$dots.h$], name: <ppfR>, stroke: none, inset: 2pt),
    edge(<ppfL>, <ppf0>, "<->", stroke: 0.7pt + diag-muted, dash: "dashed"),
    edge(<ppf0>, <ppfX>, "<->", stroke: 0.75pt + black),
    edge(<ppfX>, <ppfZ>, "<->", shift: -7pt, stroke: 0.75pt + black),
    edge(<ppfZ>, <ppf3>, "<->", stroke: 0.75pt + black),
    edge(<ppf3>, <ppfR>, "<->", stroke: 0.7pt + diag-muted, dash: "dashed"),
    edge(<ppfX>, <ppfY>, "<->", stroke: diag-stroke-new),
    edge(<ppfY>, <ppfZ>, "<->", stroke: diag-stroke-new),
  ))
) <fig-pp-dll-fat>

The idea is to go through $X,Z$ while iterating version $i$ and $X',Y,Z'$ while iterating version $i+1$.

How do we check which version of element $X$ to use when we go along the list?
- We maintain the cutoff version number in the node (i.e., if the queried version is $gt.eq.slant i + 1$, we go through $X'$; otherwise we go through $X$).

We do this for all nodes that have multiple versions.

How to apply this idea in a real pointer machine?
- With a big $X$ node:

#figure(
  kind: image,
  caption: [Fat-node representation combining two versions of $X$ inside one node.],
  align(center, diagram(
    mark-scale: 52%,
    diag-linked-node(
      (0, 0),
      (
        text(weight: "bold")[`version` (cutoff)],
        [`data 1` / `prev 1` / `next 1`],
        text(fill: c_red)[`data 2` / `prev 2` / `next 2`],
      ),
      width: 11.2em,
      fill: luma(248),
      stroke: 0.85pt + black,
      tag: [node $X$],
      tag-color: c_blue,
    ),
  ))
) <fig-fat-node-inline>

- With 2 $X$ nodes and a version node:

#figure(
  kind: image,
  caption: [Indirection-node representation routing by version to $X$ or $X'$.],
  align(center, diagram(
    mark-scale: 52%,
    spacing: (2.8em, 1.35em),
    diag-linked-node((0, 0), (text(weight: "bold")[`Version`], [cutoff]), name: <fnsV>, width: 4.5em, fill: diag-fill-blue, stroke: 0.85pt + c_blue),
    diag-linked-node((1.85, -0.65), ([$X$], [v1]), name: <fnsX>, width: 2.8em),
    diag-linked-node((1.85, 0.65), (text(fill: c_red, weight: "bold")[$X'$], [v2]), name: <fnsXp>, width: 2.8em, fill: diag-fill-red, stroke: 0.9pt + c_red),
    edge(<fnsV>, <fnsX>, "->", stroke: 0.8pt + black),
    edge(<fnsV>, <fnsXp>, "->", stroke: diag-stroke-new),
  ))
) <fig-fat-node-split>

We can actually do that because we will never have more than 2 versions of a node. Otherwise we would have a list of $m$ node versions, and it would be impossible to find the right version in $Omicron(1)$ ($Omicron(log m)$ being the best with a balanced binary tree).

But if we add a new node between $Y$ and $Z$ in our example we will need a third version of $Z$. Therefore, to add a node $Y$ between $X$ and $Z$, we will do the following:

- if $X$ has only 1 version, we create a second version for $X$
- else
  - we allocate a new copy $X_"new"$ of $X$, and update $X$'s predecessor so it points to $X_"new"$ (since the predecessor cannot store a third pointer in-place).

We repeat this process backwards along predecessors until we reach a node that only has 1 version, and we do the same for node $Z$ going forward along successors.

If we reach an end of the list, we simply record the new head (or tail) pointer for the new version.

This gives us the following result:

#figure(
  caption: [Cascading node copying when full two-version nodes split around insertion of $Y$.],
  stack(
    dir: ttb,
    spacing: 0.75em,
    align(center, diagram(
      mark-scale: 50%,
      spacing: (2.0em, 1.35em),
      // Top row: existing fat nodes (1 free-slot boundary node on each side, 2 full two-version nodes toward X..Z)
      diag-fat-node((0, 0), [v1], [#text(fill: c_red)[v2]], name: <fnL0>, width: 2.35em, stroke: 0.9pt + c_red, bot-fill: diag-fill-red),
      diag-fat-node((1.35, 0), [v1], [v2], name: <fnL1>, width: 2.35em, bot-fill: diag-fill-muted),
      diag-fat-node((2.6, 0), [$X$], [v2], name: <fnX>, width: 2.35em, bot-fill: diag-fill-muted),
      diag-fat-node((4.2, 0), [$Z$], [v2], name: <fnZ>, width: 2.35em, bot-fill: diag-fill-muted),
      diag-fat-node((5.45, 0), [v1], [v2], name: <fnR1>, width: 2.35em, bot-fill: diag-fill-muted),
      diag-fat-node((6.8, 0), [v1], [#text(fill: c_red)[v2]], name: <fnR0>, width: 2.35em, stroke: 0.9pt + c_red, bot-fill: diag-fill-red),
      // Top-row doubly linked edges (dashed across omitted chain)
      edge(<fnL0>, <fnL1>, "<->", stroke: 0.7pt + diag-muted, dash: "dashed"),
      edge(<fnL1>, <fnX>, "<->", stroke: 0.75pt + black),
      edge(<fnX>, <fnZ>, "<->", stroke: 0.75pt + black),
      edge(<fnZ>, <fnR1>, "<->", stroke: 0.75pt + black),
      edge(<fnR1>, <fnR0>, "<->", stroke: 0.7pt + diag-muted, dash: "dashed"),
      // Bottom row: newly copied chain with inserted Y
      diag-linked-node((1.35, 1.55), (text(fill: c_red)[copy],), name: <cpL1>, width: 2.35em, stroke: 0.9pt + c_red, fill: diag-fill-red),
      diag-linked-node((2.5, 1.55), (text(fill: c_red, weight: "bold")[$X'$],), name: <cpX>, width: 2.2em, stroke: 0.9pt + c_red, fill: diag-fill-red),
      diag-linked-node((3.4, 1.55), (text(fill: c_red, weight: "bold")[$Y$],), name: <cpY>, width: 2.2em, stroke: 0.9pt + c_red, fill: diag-fill-red),
      diag-linked-node((4.3, 1.55), (text(fill: c_red, weight: "bold")[$Z'$],), name: <cpZ>, width: 2.2em, stroke: 0.9pt + c_red, fill: diag-fill-red),
      diag-linked-node((5.45, 1.55), (text(fill: c_red)[copy],), name: <cpR1>, width: 2.35em, stroke: 0.9pt + c_red, fill: diag-fill-red),
      edge(<fnL0>, <cpL1>, "<->", stroke: diag-stroke-new, dash: "dashed"),
      edge(<cpL1>, <cpX>, "<->", stroke: diag-stroke-new),
      edge(<cpX>, <cpY>, "<->", stroke: diag-stroke-new),
      edge(<cpY>, <cpZ>, "<->", stroke: diag-stroke-new),
      edge(<cpZ>, <cpR1>, "<->", stroke: diag-stroke-new),
      edge(<cpR1>, <fnR0>, "<->", stroke: diag-stroke-new, dash: "dashed"),
    )),
    diag-legend((
      (kind: "fill", color: diag-fill-muted, label: [Full 2-version node (must copy)]),
      (kind: "fill", color: diag-fill-red, label: [Updated boundary version / copied node & $Y$]),
    )),
  )
) <fig-pp-dll-cascade>

*Time complexity:*

Obviously, in a case where all our nodes have two versions: $T("add_after") = Omicron(n)$.

But let's prove that since our linked list is partially persistent: $tilde(T)("add_after") = Omicron(1)$.

$phi.alt$ definition:
- Our long operation is making a new node when one has already 2 versions.
- we need our $phi.alt$ to decrease when we are doing our long operation.

$phi.alt =$ number of live fat nodes (nodes in the latest version with 2 versions)

If you are making $k$ copies:
- $T = k + c$ (where $c = Omicron(1)$ covers inserting $Y$ and updating the 2 boundary nodes), $Delta phi.alt = -k + 2$ ($+2$ for the boundary nodes on the left and the right).

We then have: $ tilde(T) = T + Delta phi.alt = c + 2 = Omicron(1) $
