#import "/lib/helpers.typ": *

#cite(label("ads-s1-e11"), form: none)

== Levenshtein distance

We have two texts:

#let _py-card(title, rows) = {
  block(
    width: 100%,
    radius: 3pt,
    stroke: 0.75pt + luma(165),
    clip: true,
    inset: 0pt,
    stack(
      dir: ttb,
      block(
        width: 100%,
        fill: diag-fill-muted,
        stroke: (bottom: 0.6pt + luma(180)),
        inset: (x: 8pt, y: 4.5pt),
        text(size: 8.5pt, weight: "bold")[#smallcaps(title)],
      ),
      table(
        columns: (1.7em, 1fr),
        stroke: none,
        inset: (x: 6pt, y: 3.5pt),
        align: (right + horizon, left + horizon),
        fill: (x, y) => {
          let bg = rows.at(y).at(2)
          if x == 0 {
            if bg == none { luma(248) } else { bg }
          } else {
            bg
          }
        },
        ..rows.enumerate().map(((idx, r)) => (
          text(font: font-mono, size: 7.5pt, fill: diag-muted)[#(idx + 1)],
          {
            if r.at(0) > 0 { h(r.at(0) * 0.52em) }
            raw(lang: "py", r.at(1))
          },
        )).flatten(),
      ),
    ),
  )
}

#grid(
  columns: (1fr, 1fr),
  column-gutter: 1.2em,
  align: top,
  _py-card("File A (array sum)", (
    (0, "s = 0", diag-fill-orange),
    (0, "for i in range(n):", none),
    (4, "s += a[i]", diag-fill-orange),
    (0, "print(s)", none),
  )),
  _py-card("File B (array max)", (
    (0, "s = float('-inf')", diag-fill-orange),
    (0, "for i in range(n):", none),
    (4, "if a[i] > s:", diag-fill-blue),
    (8, "s = a[i]", diag-fill-orange),
    (0, "print(s)", none),
  )),
)

The changes between those texts are:
- line 1: `s = 0` $->$ `s = float('-inf')`
- line 3: add the line `if a[i] > s:`
- line 4: change `+=` $->$ `=`

We want to be able to look at two files and create the list of operations that we should do to file $A$ to obtain file $B$ as output.

This is not trivial since we do not have any information other than the two raw files.

There are multiple lists of changes that produce $B$ from $A$, the simplest being to erase all of file $A$ and put $B$ in its place.

The difficulty here is to get the minimal possible list of changes that produces $B$ from $A$.

=== Levenshtein distance between 2 words

You want to go from one word to another using the minimal number of operations.

Our authorised operations are:
- change letter
- add letter
- remove letter

Let's look at an example:

$
  A = "APPLE", quad B = "ALPINE"
$

#let _lev-tiles(letters, hl: (:)) = {
  box(table(
    columns: (1.4em,) * letters.len(),
    rows: 1.45em,
    inset: 0pt,
    align: center + horizon,
    stroke: (x, _) => {
      let kind = hl.at(str(x), default: "none")
      if kind == "del" { 0.85pt + c_red }
      else if kind == "rep" { 0.85pt + c_blue }
      else if kind == "ins" { 0.85pt + c_orange.darken(25%) }
      else { 0.7pt + black }
    },
    fill: (x, _) => {
      let kind = hl.at(str(x), default: "none")
      if kind == "del" { diag-fill-red }
      else if kind == "rep" { diag-fill-blue }
      else if kind == "ins" { diag-fill-orange }
      else { white }
    },
    ..letters.map(ch => text(font: font-mono, size: 8.5pt, weight: "medium")[#ch]),
  ))
}

#figure(
  kind: image,
  caption: [Edit-distance transformation from `APPLE` to `ALPINE` in 3 operations.],
  stack(
    dir: ttb,
    spacing: 0.65em,
    layout(avail => {
      let body = diagram(
        mark-scale: 52%,
        spacing: (2.0em, 1.2em),
        node((0, -0.58), text(size: 8pt, weight: "bold", fill: c_blue)[$A$ (start)], stroke: none),
        node((0, 0), _lev-tiles(("A", "P", "P", "L", "E"), hl: ("1": "del")), name: <ls0>, inset: 0pt, stroke: none),
        node((2.6, 0), _lev-tiles(("A", "L", "P", "L", "E"), hl: ("1": "rep", "3": "del")), name: <ls1>, inset: 0pt, stroke: none),
        node((5.2, 0), _lev-tiles(("A", "L", "P", "I", "E"), hl: ("3": "rep")), name: <ls2>, inset: 0pt, stroke: none),
        node((7.95, -0.58), text(size: 8pt, weight: "bold", fill: c_orange.darken(35%))[$B$ (target)], stroke: none),
        node((7.95, 0), _lev-tiles(("A", "L", "P", "I", "N", "E"), hl: ("4": "ins")), name: <ls3>, inset: 0pt, stroke: none),
        edge(<ls0>, <ls1>, "->", stroke: 0.8pt + black, label: text(size: 7.5pt, fill: c_blue)[`P` $->$ `L`], label-side: left, label-sep: 3pt),
        edge(<ls1>, <ls2>, "->", stroke: 0.8pt + black, label: text(size: 7.5pt, fill: c_blue)[`L` $->$ `I`], label-side: left, label-sep: 3pt),
        edge(<ls2>, <ls3>, "->", stroke: 0.8pt + black, label: text(size: 7.5pt, fill: c_orange.darken(35%))[`+ N`], label-side: left, label-sep: 3pt),
      )
      let b = box(width: auto, body)
      let m = measure(b)
      let s = if m.width > avail.width and m.width > 0pt { avail.width / m.width } else { 1 }
      align(center, scale(x: s * 100%, y: s * 100%, reflow: true, b))
    }),
    diag-legend((
      (kind: "fill", color: diag-fill-red, label: [Position to replace]),
      (kind: "fill", color: diag-fill-blue, label: [Replaced character]),
      (kind: "fill", color: diag-fill-orange, label: [Inserted character]),
    )),
  ),
) <fig-levenshtein-example>

We need 3 operations to get from $A$ to $B$. This is what we call the Levenshtein distance (or the edit distance).

The set of operations is not necessarily immutable from one problem to another. We just need to set it when we define it.

We now want to make an algorithm that computes that edit distance.

We have two words:

#figure(
  caption: [Prefix decomposition of strings $A$ and $B$ into $(A_(0..i-2), x)$ and $(B_(0..j-2), y)$, where $x = A_(i-1)$ and $y = B_(j-1)$.],
  align(center, diagram(
    spacing: (1.2em, 0.8em),
    node((0, 0), [$A:$], stroke: none),
    node((1.15, 0), [prefix $A_(0..i-2)$], shape: shapes.rect, width: 7.4em, height: 1.85em, inset: 3pt, fill: diag-fill-blue, stroke: 0.7pt + c_blue),
    node((2.65, 0), [$x$], shape: shapes.rect, width: 1.5em, height: 1.85em, fill: diag-fill-orange, stroke: 0.7pt + c_orange.darken(25%)),
    node((0, 1.4), [$B:$], stroke: none),
    node((1.15, 1.4), [prefix $B_(0..j-2)$], shape: shapes.rect, width: 7.4em, height: 1.85em, inset: 3pt, fill: diag-fill-blue, stroke: 0.7pt + c_blue),
    node((2.65, 1.4), [$y$], shape: shapes.rect, width: 1.5em, height: 1.85em, fill: diag-fill-red, stroke: 0.7pt + c_red),
  )),
) <fig-levenshtein-prefix>

#let _lev-strip(prefix, tail) = {
  stack(
    dir: ltr,
    spacing: 0.25em,
    rect(width: 5.2em, height: 1.5em, fill: diag-fill-blue, stroke: 0.7pt + c_blue, align(center + horizon, text(size: 8.5pt, prefix))),
    ..tail.map(c => rect(width: 1.45em, height: 1.5em, fill: c.fill, stroke: c.stroke, align(center + horizon, text(size: 8.5pt, c.body)))),
  )
}

#let _lev-case(a-tail, b-tail) = {
  align(center, grid(
    columns: (auto, auto),
    column-gutter: 0.55em,
    row-gutter: 0.4em,
    align: (right + horizon, left + horizon),
    [$A:$], _lev-strip([$A'$], a-tail),
    [$B:$], _lev-strip([$B'$], b-tail),
  ))
}

+ If the last character of $A$ and $B$ is the same $(x = y)$, we can leave it there and repeat the same problem on $A'$ and $B'$ where $A' = A[:-1]$ and $B' = B[:-1]$.

  #_lev-case(
    ((body: [$x$], fill: diag-fill-muted, stroke: diag-stroke-deleted),),
    ((body: [$y$], fill: diag-fill-muted, stroke: diag-stroke-deleted),),
  )

  We do the same as in the first dynamic programming lecture: repeat the same problem on a reduced input.

+ If $(x eq.not y)$:
  - change $(x,y)$ so that both letters are the same and then we are in situation $1$.

  #_lev-case(
    ((body: [$y$], fill: diag-fill-blue, stroke: 0.75pt + c_blue),),
    ((body: [$y$], fill: diag-fill-red, stroke: 0.7pt + c_red),),
  )

  - remove $x$, then we repeat our problem between $A'$ and $B$.

  #_lev-case(
    ((body: [$cancel(x)$], fill: diag-fill-muted, stroke: diag-stroke-deleted),),
    ((body: [$y$], fill: diag-fill-red, stroke: 0.7pt + c_red),),
  )

  - add $y$ at the end of $A$, then repeat our problem between $A$ and $B'$.

  #_lev-case(
    (
      (body: [$x$], fill: diag-fill-orange, stroke: 0.7pt + c_orange.darken(25%)),
      (body: [$y$], fill: diag-fill-blue, stroke: 0.75pt + c_blue),
    ),
    ((body: [$y$], fill: diag-fill-red, stroke: 0.7pt + c_red),),
  )

  Those are the options we have if the end letters are not the same. Each time, we reduce our problem to a smaller one of the same type, and each time the smaller problem's inputs are prefixes of $A$ and $B$.

Let's define our dynamic programming state:

$
  D[i,j] eq.def "min number of operations to produce" B[0..j-1] "from" A[0..i-1]
$

Let's define our transition value for each transition defined before (with base cases $D[i, 0] = i$ and $D[0, j] = j$):
- same ending: $D[i,j] = D[i-1,j-1]$
- change $x$ to $y$: $D[i,j] = 1 + D[i-1,j-1]$
- remove $x$: $D[i,j] = 1 + D[i-1,j]$
- add $y$: $D[i,j] = 1 + D[i,j-1]$

To get $D[i,j]$, if $x = y$ then we take this solution, else we take the minimum between every other possibility.

#pseudocode-alg(title: "Levenshtein Distance")[
  + fun levenshtein_dist :: A:string -> B:string -> int
    + D = [int; $|A| + 1$, $|B| + 1$]
    + *for* i = 0..$|A|$
      + *for* j = 0..$|B|$
        + if i == 0 || j == 0
          + $D_(i, j) = i + j$
          + continue
        + if $A_(i - 1) == B_(j - 1)$
          + $D_(i, j) = D_(i - 1, j - 1)$
        + else
          + $D_(i, j) = 1 + min(D_(i - 1, j - 1), D_(i - 1, j), D_(i, j - 1))$
    + return $D_(|A|, |B|)$
]

Let's try to run this algorithm on our previous example:
$
  A = "APPLE", quad B = "ALPINE"
$

#figure(
  caption: [Levenshtein distance DP table for `APPLE` and `ALPINE`, highlighting the optimal edit path from @fig-levenshtein-example (other optimal scripts of cost $3$ also exist).],
  align(center, diag-dp-table(
    ([0], [A:1], [P:2], [P:3], [L:4], [E:5]),
    ([0], [A:1], [L:2], [P:3], [I:4], [N:5], [E:6]),
    (
      ($0$, $1$, $2$, $3$, $4$, $5$, $6$),
      ($1$, $0$, $1$, $2$, $3$, $4$, $5$),
      ($2$, $1$, $1$, $1$, $2$, $3$, $4$),
      ($3$, $2$, $2$, $1$, $2$, $3$, $4$),
      ($4$, $3$, $2$, $2$, $2$, $3$, $4$),
      ($5$, $4$, $3$, $3$, $3$, $3$, $3$),
    ),
    corner: $D$,
    cell-width: 2.35em,
    cell-height: 1.5em,
    highlights: ("0,0": diag-fill-blue, "1,1": diag-fill-blue, "2,2": diag-fill-orange, "3,3": diag-fill-blue, "4,4": diag-fill-orange, "4,5": diag-fill-orange, "5,6": diag-fill-blue),
    bold-cells: ("0,0", "1,1", "2,2", "3,3", "4,4", "4,5", "5,6"),
  )),
) <fig-levenshtein-table>

Now, we want to not just get the minimum number of changes but also get the change-log of what operations need to be done.

The change-log can be interpreted as the path from the beginning to the end. We need to recover it.

To do that, when we evaluate our `if` conditions, we save which transition we used.

_Note: The Levenshtein distance is symmetrical, the distance to get $A$ from $B$ or $B$ from $A$ is the same._

=== Levenshtein distance between 2 files

Now we can go back to our base problem, 2 files instead of 2 words.

This is the same thing: a letter becomes a line of our file.

The algorithm we made has a complexity of $Omicron(|A| dot |B|)$. It is sufficient for practical use:
- if both of our files are not that long

If each file is really big: $|A| tilde.eq |B| tilde.eq 10^6$, our algorithm will not be good enough.

In a real world calculation, in git diff for example, we use additional heuristics to decrease complexity:
- If we have 2 big files with not too many differences, we arrange just to compute a band around the diagonal and not the whole thing.
- Sometimes it will not give you a real optimal solution; we make a trade-off between optimality and complexity.
- The algorithm works less accurately if the files are very different, but usually we use `diff` on files that have similarities.

== Word alignment and text justification

$
  "Text": underbrace(l_0 dots.c l_(m_0 - 1), w_0) quad underbrace(l_0 dots.c l_(m_1 - 1), w_1) quad underbrace(l_0 dots.c l_(m_2 - 1), w_2) quad dots.c quad underbrace(l_0 dots.c l_(m_(n-1) - 1), w_(n-1))
$

We know the length of each word. We want to print them on a sheet of width $L$.

#figure(
  caption: [Greedy line wrapping leaving an unbalanced trailing gap.],
  align(center, block(stroke: 0.75pt + c_red, inset: 6pt, radius: 2pt, stack(
    dir: ttb,
    spacing: 4pt,
    text(size: 8pt, fill: c_red, weight: "bold")[Greedy (ragged last line)],
    stack(
      dir: ltr,
      spacing: 3pt,
      rect(width: 2.2em, height: 1.4em, inset: 0pt, fill: diag-fill-blue, stroke: 0.5pt, align(center + horizon)[$w_0$]),
      rect(width: 2.2em, height: 1.4em, inset: 0pt, fill: diag-fill-blue, stroke: 0.5pt, align(center + horizon)[$w_1$]),
      rect(width: 2.2em, height: 1.4em, inset: 0pt, fill: diag-fill-blue, stroke: 0.5pt, align(center + horizon)[$w_2$]),
    ),
    stack(
      dir: ltr,
      spacing: 3pt,
      rect(width: 2.2em, height: 1.4em, inset: 0pt, fill: diag-fill-red, stroke: 0.5pt, align(center + horizon)[$w_3$]),
      rect(width: 4.7em, height: 1.4em, inset: 0pt, fill: white, stroke: (dash: "dashed", paint: c_red)),
    ),
  ))),
) <fig-justify-greedy>

We have a big gap after a greedy break. What we want is to justify the text to not have this kind of big gap.

#figure(
  caption: [Balanced DP line wrapping minimising total raggedness badness.],
  align(center, block(stroke: 0.75pt + c_blue, inset: 6pt, radius: 2pt, stack(
    dir: ttb,
    spacing: 4pt,
    text(size: 8pt, fill: c_blue, weight: "bold")[DP (balanced slack)],
    stack(
      dir: ltr,
      spacing: 3pt,
      rect(width: 2.2em, height: 1.4em, inset: 0pt, fill: diag-fill-blue, stroke: 0.5pt, align(center + horizon)[$w_0$]),
      rect(width: 2.2em, height: 1.4em, inset: 0pt, fill: diag-fill-blue, stroke: 0.5pt, align(center + horizon)[$w_1$]),
      rect(width: 2.5em, height: 1.4em, inset: 0pt, fill: white, stroke: (dash: "dashed", paint: c_blue)),
    ),
    stack(
      dir: ltr,
      spacing: 3pt,
      rect(width: 2.2em, height: 1.4em, inset: 0pt, fill: diag-fill-blue, stroke: 0.5pt, align(center + horizon)[$w_2$]),
      rect(width: 2.2em, height: 1.4em, inset: 0pt, fill: diag-fill-blue, stroke: 0.5pt, align(center + horizon)[$w_3$]),
      rect(width: 2.5em, height: 1.4em, inset: 0pt, fill: white, stroke: (dash: "dashed", paint: c_blue)),
    ),
  ))),
) <fig-justify-dp>

First we need to define a measure to know if the text is good. For example, if we call our end gap $x$, we have: $"badness" = x^3$.

Our badness function does not change the code; this function needs to be found by experimenting. We want to minimise the total badness ($min(sum "badness")$) of our text.

What we want is to take our word array and split it into segments representing our lines.

$
  underbrace(underbrace(l_0 dots.c l_(m_0 - 1), w_0) quad underbrace(l_0 dots.c l_(m_1 - 1), w_1), "line 1") quad underbrace(underbrace(l_0 dots.c l_(m_2 - 1), w_2) quad dots.c, "line 2") quad underbrace(dots.c quad underbrace(l_0 dots.c l_(m_(n-1) - 1), w_(n-1)), "line 3")
$

Let's define the function computing the badness of a segment.

If we put words from index $l$ to $r-1$ in a segment (omitting inter-word spaces or absorbing them into $w_i$) then:

$
  "bad"(l,r) = cases(
    +infinity & "if" sum_(i=l)^(r-1) w_i > L,
    (L - sum_(i=l)^(r-1) w_i)^3 & "otherwise"
  )
$

If we want to distribute the remaining gap evenly between the words on the line (for multi-word lines, $r - l > 1$):

$
  "bad"(l,r) = cases(
    +infinity & "if" sum_(i=l)^(r-1) w_i > L,
    ((L - sum_(i=l)^(r-1) w_i) / (r-l-1))^3 dot (r - l - 1) & "if" r - l > 1,
    (L - w_l)^3 & "if" r - l = 1
  )
$

Let's solve our problem:

$
  "word array": [w_0, w_1, w_2, w_3, dots.c, underbrace(w_(n-2)\, w_(n-1), "last line")]
$

We put those words in the last line and then we have the same problem without the last segment, which is a prefix of our word array.

$
  D[i] eq.def min sum "bad" quad "for" w[0..i-1]
$

#pseudocode-alg(title: "Word Justification")[
  + fun word_justification :: w:[int] -> L:int -> int
    + n = $|w|$
    + D = [$+infinity$; n + 1]
    + $D_0 = 0$
    + *for* i = 1..n
      + s = 0
      + *for* k = 1..i
        + s += $w_(i - k)$
        + if $s > L$
          + break
        + $D_i = min(D_i, D_(i - k) + (L - s)^3)$
    + return $D_n$
]

We have a complexity of $Omicron(n^2)$.

_Notes: the algorithm above uses the simple badness $(L - s)^3$ --- the distributed-gap variant presented earlier only changes the badness term in the transition. It also treats the last line like any other line; many formulations exempt the last line from badness entirely (ragged last line)._

Here we only compute the total badness. In an actual problem, we want to have the actual answer: the path. We do the same as every time, go from the end and retrace our steps back.

== Run length encoding (RLE)

Basic RLE: $"AAAB" -> 3"A"B$ (a single-character group is written without parentheses, as in the transitions below)

RLE we are going to solve:

$
  "AAABAAAB" -> 2(3"AB")
$

Given a string $S$, what is the minimum size of encoded $S$?

=== Encoding the string $S$

Let's take a look at the first character of the string $S$:
+ either $S[0]$ is a letter alone in our encoded string:
  $
    S -> S[0] + "encode"(S[1..n-1])
  $
+ it is part of a repeating group of length $x gt.eq.slant 1$ repeated $K gt.eq.slant 2$ times ($K x lt.eq.slant n$):
  $
    S: underbrace(underline(l_0 dots.c l_(x-1)) quad dots.c quad underline(l_((K-1)x) dots.c l_(K x - 1)), K "times the same group of length" x) quad dots.c quad l_(n-1) -> K("encode"(S[0..x-1])) + "encode"(S[K x..n-1])
  $

In each case, we reduce our problem to smaller subproblems of the same type:
- In the first one we reduce to $S[1..n-1]$
- In the second one, we reduce to $S[0..x-1]$ and $S[K x..n-1]$

Our state is:
$
  D[l,r] eq.def "minimum encoding length for string" S[l..r-1]
$

With base cases $D[l, l] = 0$ and $D[l, l+1] = 1$, our transitions over all valid $K gt.eq.slant 2, x gt.eq.slant 1$ ($l + K x lt.eq.slant r$, where the $K$ blocks of length $x$ are equal) are:
+ $1 + D[l+1,r]$
+ $"len"(K) + 2 + D[l,l+x] + D[l+K x,r]$ (or $"len"(K) + 1 + D[l + K, r]$ when $x = 1$, omitting parentheses)

We use the previously calculated states ($D[l+1, r]$ for case 1, or $D[l, l+x]$ and $D[l+K x, r]$ for case 2) to get the new one:

#figure(
  caption: [Interval DP dependency of $D[l, r]$ on shorter sub-intervals.],
  align(center, diagram(
    mark-scale: 52%,
    spacing: (2.8em, 1.35em),
    node((0, -0.55), box(inset: (x: 6pt, y: 3.5pt), text(size: 8.5pt)[$l, l+x$]), name: <rl1>, shape: shapes.pill, inset: 0pt, fill: diag-fill-blue, stroke: 0.8pt + c_blue),
    node((0, 0.55), box(inset: (x: 6pt, y: 3.5pt), text(size: 8.5pt)[$l+K x, r$]), name: <rl2>, shape: shapes.pill, inset: 0pt, fill: diag-fill-blue, stroke: 0.8pt + c_blue),
    node((1.55, 0), box(inset: (x: 6pt, y: 4pt), text(size: 8.5pt)[$l, r$]), name: <rlt>, shape: shapes.pill, inset: 0pt, fill: diag-fill-orange, stroke: 0.85pt + c_orange.darken(25%)),
    edge(<rl1>, (1.28, -0.14), "->", bend: 14deg, stroke: 0.8pt + black),
    edge(<rl2>, (1.28, 0.14), "->", bend: -14deg, stroke: 0.8pt + black),
  ))
) <fig-rle-dep>

We see there that, unlike our previous algorithms, we can compute our DP table, e.g., in increasing order of interval length $r - l$ (from $1$ to $n$) so that shorter sub-intervals are already solved.

And we need to assess that the $K$ repetitions of the group string are equal (using a string algorithm that we will see in Semester 3).

Again here, we compute the minimum value, so we need to take the path from the last element to get our encoded string.
