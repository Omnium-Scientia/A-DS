#import "/lib/helpers.typ": *
#import "/lib/theme.typ": font-mono

These notes use a single, unified pseudocode convention across both semesters so that every algorithm reads as an executable specification---with explicit types, explicit state, unambiguous division and bitwise precedence, and zero hidden globals.

== Signatures & Types

Every routine opens with a curried signature showing parameter names, types, and the return type (`void` for procedures that mutate state without returning a value):

#pseudocode-alg-nt(title: [Signature Form])[
  - fun name :: arg1:Type1 -> arg2:Type2 -> RetType
]

#table(
  columns: (auto, 1fr),
  inset: 6pt,
  stroke: 0.5pt + luma(160),
  align: (left, left),
  [*Type syntax*], [*Meaning*],
  [`int`, `float`, `bool`, `bit`], [Primitive scalar types (passed by value)],
  [`[T]`], [Dynamic or view array of elements of type `T`],
  [`[T; n]`], [Fixed-size allocation of `n` elements of type `T`],
  [`[v; n]`, `[v; n, m]`], [1D array of length `n` or $n times m$ grid initialised with value `v`],
  [`(T1, T2)`], [Pair with fields `.first` and `.second` (or pattern-matched `(x, y)`)],
  [`T?`, `null`], [Optional value that may hold either a `T` or `null`],
  [`(A -> B)`], [Function or predicate value taking `A` and returning `B`],
  [`struct Name`], [Record grouping named fields (e.g. `Heap`, `Node`, `DSU`, `SegTree`)],
)

== Explicit State & Mutability

Algorithms never rely on implicit global variables or an ambient length `n`:
- *Explicit state passing:* Every array, data structure, graph, or predicate read or mutated by a function is passed explicitly in its signature---for example `A:[int]`, `H:Heap`, `S:Stack`, `Q:Queue`, `L:LinkedList`, `D:DSU`, `T:HashTable`, `B:BloomFilter`, `T:SegTree`, or `good:(int -> bool)`.
- *Passing semantics:* Scalars (`int`, `float`, `bool`, `bit`) are passed by value; arrays and struct, node, or graph handles are passed by reference so in-place mutations are visible to the caller.
- *Explicit sizes:* Array, string, and set lengths use mathematical cardinality (e.g. $|A|$, $|w|$, $|G.V|$), while stateful data structures expose explicit counter fields (`H.size`, `S.n`, `S.cap`, `D.n`, `T.m`).
- *Local allocations & constructors:* Dynamic-programming tables and scratch arrays (`D`, `P`, `C`, `path`) are allocated and initialised explicitly inside the function body. Stateful structures are created via brace record constructors (`new Heap { a: [int; n], size: 0 }`) or bare `new Node`.

#pseudocode-alg-nt(title: [Explicit State & Local Table Example])[
  - fun filter_prefix :: A:[int] -> good:(int -> bool) -> [int]
    - n = $|A|$
    - D = [0; n]
    - k = 0
    - *for* i = 0..n - 1
      - *if* good $A_i$
        - $D_k$ = $A_i$
        - k += 1
    - return $D_(0..k - 1)$
]

== Function Application, Piping & Mathematical Expressions

Following the curried signature style, core algorithmic and data-structure calls use *OCaml-style juxtaposition* without call parentheses:

- *Juxtaposition:* A function or data-structure operation is applied by writing its name followed by space-separated arguments---for example `swap A_i A_j`, `insert H A_i`, `F (n - 1)`, `random l (r - 1)`, or `set T i v (2x + 1) lx m`. Application binds tighter than binary arithmetic and comparison operators, so `find D X == find D Y` parses as `(find D X) == (find D Y)` and `find D X + 1` parses as `(find D X) + 1`.
- *When parentheses appear:* Parentheses are used *only* to group compound sub-expressions passed as a single argument (`F (n - 1)`, `random l (r - 1)`, `set T i v (2x + 1) lx m`), override operator precedence (`(X & (1 << i)) > 0`), form tuples (`(k, v)`), or write standard mathematical functions inside `$...$`.
- *Forward pipe `|>`:* The OCaml pipe operator chains operations left-to-right: `x |> f` denotes `f x`, and `x |> f a` denotes `f a x` (passing the left-hand value as the *last* argument, matching curried signatures). It is left-associative (`x |> f |> g` means `g (f x)`) and binds looser than function application and arithmetic.
- *Mathematical notation for side operations:* Simple mathematical operations and side-piece expressions not part of an algorithm's core logic---integer floor and ceiling division ($floor(a / b)$, $ceil(a / b)$), cardinality ($|A|$), extrema ($min(a, b)$, $max(a, b)$), modulo ($a mod b$), powers ($i^2$, $2^n$), and side summations ($sum_(i in Y) w_i$)---are written directly in mathematical notation (`$...$`, rendered in `STIX Two Math`) rather than as word functions like `div`, `len`, or `sum`. Use proper stacked fractions inside `floor(...)` and `ceil(...)` (e.g. $floor((r - l) / 2)$), reserving compact inline `\/` only for tight illustrative snippets.

#pseudocode-alg-nt(title: [Parentheseless Application & Pipe Chaining])[
  - fun drain_reverse :: Q:TwoStackQueue -> path:[int] -> [int]
    - *while* !(empty Q.s2)
      - Q.s2 |> pop |> push Q.s1
    - return path |> reverse
]

== Indexing, Intervals & Slicing

- *Zero-based indexing:* Every array of length `n` is indexed over `0..n - 1` (mathematically $bracket.stroked.l 0, n - 1 bracket.stroked.r$).
- *Subscript notation vs prose:* Inside pseudocode math expressions, array and table accesses use subscripts ($A_i$, $D_(i, j)$), whereas running prose uses square brackets (`a[i]`, `D[i, j]`).
- *Slices:* Inclusive sub-arrays are written $A_(a..b)$ (containing $A_a, A_(a + 1), dots, A_b$).
- *Loops:* #text(font: font-mono, size: 0.92em)[*for* i = a..b] iterates inclusively from `a` up to `b`; #text(font: font-mono, size: 0.92em)[*for* i = b *downto* a] iterates inclusively downwards; #text(font: font-mono, size: 0.92em)[*for* x $in$ C] iterates over elements of collection `C`. If `a > b` in an upward loop (or `b < a` in #text(font: font-mono, size: 0.92em)[*downto*]), the loop executes zero times.
- *Divide-and-conquer ranges:* Recursive range parameters `(l, r)` denote the half-open interval `[l, r)`---that is, `a[l..r - 1]` of length `r - l`, with empty base case `r - l <= 1` and midpoint $m = l + floor((r - l) / 2)$.
- *Iterative two-pointer searches:* unlike divide-and-conquer ranges, iterative searches (e.g. naive binary search) may use inclusive bounds `(l, r)` with `l = 0, r = n - 1` and loop condition `r - l + 1 >= 1` --- always check the loop invariant stated next to the algorithm to know which convention is in use.

== Operators & Precedence

#table(
  columns: (auto, 1fr),
  inset: 6pt,
  stroke: 0.5pt + luma(160),
  align: (left, left),
  [*Category*], [*Operators & rules*],
  [Assignment], [`=`, `+=`, `-=`, `*=`. Never use `++` or `--`; write `i += 1` on its own line (and keep `+=` outside Typst `$...$` math, or quote it as `"+="`).],
  [Division & math], [$floor(a / b)$ and $ceil(a / b)$ denote integer floor and ceiling division (using proper stacked fractions); `/` (or $a \/ b$) denotes real division; $a mod b$ denotes modulo. Simple side operations use standard mathematical notation ($|A|$, $min(a, b)$, $max(a, b)$, $sum_(i in Y) w_i$, $i^2$).],
  [Comparison], [`==`, `!=`, `<`, `>`, $lt.eq.slant$, $gt.eq.slant$ (see Typst tokens below).],
  [Bitwise], [`&`, `|`, `^`, `~`, `<<`, `>>`. Always parenthesise bitwise sub-expressions when mixed with comparisons, e.g. `(X & (1 << i)) > 0`.],
  [Logical], [`&&`, `||`, `!` with standard short-circuit evaluation.],
  [Piping], [`|>` chains values left-to-right (`x |> f a` denotes `f a x`); left-associative, below application and above `,` and `return`.],
)

#pseudocode-alg-nt(title: [Integer Division & Bitwise Precedence])[
  - fun mid_and_bit :: l:int -> r:int -> X:int -> i:int -> (int, bool)
    - m = $l + floor((r - l) / 2)$
    - set = (X & (`1 << i`)) > 0
    - return (m, set)
]

== Control Flow, Line Numbering & Typst Authoring

- *Numbering:* Numbered algorithms (`pseudocode-alg`) number *every* line with `+` (including the `fun` signature, #text(font: font-mono, size: 0.92em)[*if*] / #text(font: font-mono, size: 0.92em)[*else*] branches, loops, and `return`). Unnumbered illustration snippets (`pseudocode-alg-nt`) use `-` on every line so they do not increment the algorithm counter.
- *Math-mode subscripts followed by `(`:* Always insert a space before `(` after a letter subscript---for example `$f_t (x)$` or `$h_i (x)$`---so Typst renders the subscript on the function name rather than absorbing `(x)` into the subscript.
- *Typst tokens in math:* Quote bitwise/assignment operators inside `$...$` (`"<<"`, `"^"`, `"+="`) so Typst does not interpret `<<` as a label or `^` as a superscript; use `---` in prose (and `dash.em` in math), `lt.eq.slant` / `gt.eq.slant` for inequalities, and `RR_+^*` for the positive reals $(0, +infinity)$.
