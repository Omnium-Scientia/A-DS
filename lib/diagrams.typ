#import "@preview/fletcher:0.5.8": *
#import "/lib/theme.typ": c_blue, c_lblue, c_orange, c_red, font-body, font-mono

// Semantic palette built on theme.typ (ColorBrewer RdYlBu)
#let diag-primary = c_blue
#let diag-tint = c_lblue
#let diag-accent = c_red
#let diag-secondary = c_orange
#let diag-muted = rgb("#777777")
#let diag-grid = rgb("#d4d4d4")

#let diag-fill-blue = c_lblue.lighten(55%)
#let diag-fill-red = c_red.lighten(82%)
#let diag-fill-orange = c_orange.lighten(65%)
#let diag-fill-muted = luma(242)

#let diag-stroke-deleted = (paint: rgb("#888888"), dash: "dashed", thickness: 0.75pt)
#let diag-stroke-new = (paint: c_red, thickness: 1.1pt)
#let diag-stroke-active = (paint: c_blue, thickness: 1.1pt)

/// Renders a 1D array strip with bordered cells, optional indices, left label,
/// per-cell highlights, dashed sentinel slots, and pointer arrows.
#let diag-array(
  cells,
  indices: auto,
  label: none,
  pointers: (),
  cell-width: 2.3em,
  cell-height: 1.8em,
  highlights: (:),
  dashed: (),
  body-size: 9pt,
) = {
  let n = cells.len()
  let idx-list = if indices == auto {
    range(n).map(i => $#i$)
  } else {
    indices
  }

  diagram(
    mark-scale: 58%,
    spacing: (cell-width, 1.55em),
    if label != none {
      node((-0.85, 0), text(size: body-size, label), stroke: none, inset: 0pt)
    },
    for i in range(n) {
      let key = str(i)
      let cell-fill = highlights.at(key, default: white)
      let cell-stroke = if i in dashed {
        (paint: diag-muted, dash: "dashed", thickness: 0.7pt)
      } else {
        0.75pt + black
      }
      node(
        (i, 0),
        text(size: body-size, cells.at(i)),
        name: std.label("arr-" + key),
        shape: shapes.rect,
        width: cell-width,
        height: cell-height,
        inset: 0pt,
        fill: cell-fill,
        stroke: cell-stroke,
      )
      if idx-list != none and i < idx-list.len() {
        node((i, 0.92), text(size: 7.5pt, fill: diag-muted, idx-list.at(i)), stroke: none, inset: 0pt)
      }
    },
    for p in pointers {
      let col = p.at("color", default: diag-accent)
      let side = p.at("side", default: "bottom")
      let lside = p.at("label-side", default: "end")
      let idx = p.at("index")
      let target = std.label("arr-" + str(idx))
      let lbl = text(size: 8.5pt, fill: col, p.at("label"))
      if side == "top" {
        if lside == "left" or lside == "right" {
          let ls = if lside == "left" { right } else { left }
          edge((idx, -1.2), target, "->", stroke: 0.85pt + col, label: lbl, label-side: ls, label-pos: 0.38)
        } else {
          edge((idx, -1.15), target, "->", stroke: 0.85pt + col)
          node((idx, -1.62), lbl, stroke: none, inset: 0pt)
        }
      } else if idx-list != none and idx < idx-list.len() {
        if lside == "left" or lside == "right" {
          let ls = if lside == "left" { left } else { right }
          edge((idx, 1.95), (idx, 1.18), "->", stroke: 0.85pt + col, label: lbl, label-side: ls, label-pos: 0.35)
        } else {
          edge((idx, 1.95), (idx, 1.18), "->", stroke: 0.85pt + col)
          node((idx, 2.25), lbl, stroke: none, inset: 0pt)
        }
      } else {
        if lside == "left" or lside == "right" {
          let ls = if lside == "left" { left } else { right }
          edge((idx, 1.45), target, "->", stroke: 0.85pt + col, label: lbl, label-side: ls, label-pos: 0.35)
        } else {
          edge((idx, 1.38), target, "->", stroke: 0.85pt + col)
          node((idx, 1.85), lbl, stroke: none, inset: 0pt)
        }
      }
    },
  )
}

/// Draws a multi-compartment linked-list / pointer-machine node inside a Fletcher diagram.
#let diag-linked-node(
  pos,
  fields,
  name: none,
  tag: none,
  tag-side: "top",
  tag-color: c_red,
  stroke: 0.75pt + black,
  fill: white,
  width: 3.4em,
  body-size: 8.5pt,
) = {
  let box-body = block(
    width: width,
    stroke: stroke,
    fill: fill,
    inset: 0pt,
    table(
      columns: (1fr,),
      inset: (x: 4pt, y: 3.5pt),
      align: center + horizon,
      stroke: (x, y) => if y > 0 { (top: stroke) } else { none },
      ..fields.map(f => text(size: body-size, f)),
    ),
  )
  node(pos, box-body, name: name, inset: 0pt, stroke: none, shape: shapes.rect)
  if tag != none {
    let dy = if tag-side == "top" { -0.78 } else { 0.78 }
    node(
      (pos.at(0), pos.at(1) + dy),
      text(size: 8pt, weight: "bold", fill: tag-color, tag),
      stroke: none,
      inset: 1pt,
    )
  }
}

/// Draws a two-version persistent fat node inside a Fletcher diagram.
#let diag-fat-node(
  pos,
  top-content,
  bot-content,
  name: none,
  tag: none,
  tag-color: black,
  stroke: 0.85pt + black,
  fill: luma(246),
  inner-stroke: 0.7pt + black,
  top-fill: white,
  bot-fill: diag-fill-red,
  width: 3.8em,
) = {
  let box-body = block(
    width: width,
    stroke: stroke,
    fill: fill,
    radius: 3pt,
    inset: 3.5pt,
    stack(
      spacing: 3pt,
      block(width: 100%, stroke: inner-stroke, fill: top-fill, inset: 3pt, align(center, text(size: 8pt, top-content))),
      block(width: 100%, stroke: inner-stroke, fill: bot-fill, inset: 3pt, align(center, text(size: 8pt, bot-content))),
    ),
  )
  node(pos, box-body, name: name, inset: 0pt, stroke: none, shape: shapes.rect)
  if tag != none {
    node((pos.at(0), pos.at(1) - 0.85), text(size: 8pt, weight: "bold", fill: tag-color, tag), stroke: none, inset: 1pt)
  }
}

/// Fixed-size circular tree/heap node with optional external index/rank badge.
#let diag-tree-node(
  pos,
  body,
  name: none,
  stroke: 0.85pt + black,
  fill: white,
  size: 1.9em,
  badge: none,
  badge-color: c_red,
  badge-pos: "top-right",
) = {
  node(
    pos,
    text(size: 9pt, body),
    name: name,
    shape: shapes.circle,
    width: size,
    height: size,
    inset: 0pt,
    stroke: stroke,
    fill: fill,
  )
  if badge != none {
    let (bx, by) = if badge-pos == "top" {
      (pos.at(0), pos.at(1) - 0.60)
    } else if badge-pos == "top-left" {
      (pos.at(0) - 0.44, pos.at(1) - 0.44)
    } else {
      (pos.at(0) + 0.44, pos.at(1) - 0.44)
    }
    node(
      (bx, by),
      text(size: 7.5pt, weight: "bold", fill: badge-color, badge),
      stroke: none,
      inset: 0pt,
    )
  }
}

/// Uniform circular coin token for amortized accounting diagrams.
#let diag-coin(
  pos,
  value,
  fill: diag-fill-orange,
  stroke: 0.9pt + c_orange.darken(25%),
  size: 1.55em,
) = {
  node(
    pos,
    text(size: 8pt, weight: "bold", fill: c_orange.darken(45%), [#value]),
    shape: shapes.circle,
    width: size,
    height: size,
    inset: 0pt,
    fill: fill,
    stroke: stroke,
  )
}

/// Shaded 2D dynamic programming table with per-cell highlights and bold cells.
#let diag-dp-table(
  row-headers,
  col-headers,
  rows,
  corner: $D$,
  highlights: (:),
  bold-cells: (),
  cell-width: 2.15em,
  cell-height: 1.7em,
  body-size: 8.5pt,
) = {
  let cols = col-headers.len() + 1
  set text(size: body-size)
  table(
    columns: (auto,) + (cell-width,) * (cols - 1),
    rows: cell-height,
    inset: (x: 4pt, y: 2pt),
    align: center + horizon,
    stroke: 0.6pt + luma(140),
    fill: (x, y) => {
      if x == 0 or y == 0 {
        diag-fill-muted
      } else {
        let key = str(y - 1) + "," + str(x - 1)
        highlights.at(key, default: white)
      }
    },
    text(weight: "semibold", corner),
    ..col-headers.map(h => text(weight: "semibold", h)),
    ..range(rows.len()).map(r => (
      text(weight: "semibold", row-headers.at(r)),
      ..range(rows.at(r).len()).map(c => {
        let key = str(r) + "," + str(c)
        let val = rows.at(r).at(c)
        if key in bold-cells { strong(val) } else { val }
      }),
    )).flatten(),
  )
}

/// Crisp monospace bit-cell strip replacing math-mode underbracket hacks.
#let diag-bitmask(
  bits,
  label: none,
  highlights: (:),
  cell-size: 1.45em,
) = {
  let n = bits.len()
  let strip = box(table(
    columns: (cell-size,) * n,
    rows: cell-size,
    align: center + horizon,
    stroke: 0.6pt + luma(130),
    fill: (x, y) => highlights.at(str(x), default: white),
    ..bits.map(b => text(font: font-mono, size: 8.5pt, [#b])),
  ))
  if label != none {
    grid(
      columns: (auto, auto),
      column-gutter: 0.6em,
      align: horizon,
      text(size: 9pt, label),
      strip,
    )
  } else {
    strip
  }
}

/// Sorting network diagram with tight horizontal wires, O-> comparators,
/// optional vertical stage boundaries, and optional Time axis.
#let diag-sorting-net(
  wires,
  comparators,
  wire-labels: auto,
  stages: (),
  x-step: 0.85,
  y-step: 0.62,
  min-x: 0,
  max-x: auto,
  show-time: true,
) = {
  let end-x = if max-x != auto {
    max-x
  } else if comparators.len() == 0 {
    2
  } else {
    calc.max(..comparators.map(c => c.at(0))) + 1
  }
  let labels = if wire-labels == auto {
    range(wires).map(i => $a_#i$)
  } else {
    wire-labels
  }

  diagram(
    mark-scale: 52%,
    spacing: (x-step * 2.5em, y-step * 2.5em),
    for w in range(wires) {
      if labels != none {
        node((min-x - 0.7, w), text(size: 8.5pt, labels.at(w)), stroke: none, inset: 0pt)
      }
      edge((min-x, w), (end-x, w), "-", stroke: 0.65pt + black)
    },
    for sx in stages {
      edge((sx, -0.35), (sx, wires - 0.65), "--", stroke: 0.7pt + diag-muted)
    },
    for comp in comparators {
      let cx = comp.at(0)
      let t = comp.at(1)
      let b = comp.at(2)
      let col = if comp.len() > 3 { comp.at(3) } else { diag-primary }
      edge((cx, t), (cx, b), "O->", stroke: 0.8pt + col)
    },
    if show-time {
      edge((min-x, wires - 0.25), (end-x, wires - 0.25), "->", stroke: 0.6pt + diag-muted, label: text(size: 8pt, fill: diag-muted)[Time], label-side: right)
    },
  )
}

/// Hash table with separate-chaining bucket lists.
#let diag-hash-chaining(
  buckets,
  label: $a$,
  highlight: none,
) = {
  let n = buckets.len()
  diagram(
    mark-scale: 55%,
    spacing: (2.4em, 1.85em),
    node((-0.6, (n - 1) / 2), text(size: 9pt, label), stroke: none, inset: 0pt),
    for i in range(n) {
      let b-fill = if highlight == i { diag-fill-red } else { diag-fill-muted }
      let chain = buckets.at(i)
      node(
        (0, i),
        text(size: 8.5pt, $#i$),
        name: std.label("hb-" + str(i)),
        shape: shapes.rect,
        width: 2.1em,
        height: 1.65em,
        fill: b-fill,
        stroke: 0.75pt + black,
      )
      if chain.len() == 0 {
        node((1.1, i), text(size: 8pt, fill: diag-muted)[null], name: std.label("hn-" + str(i) + "-null"), stroke: none)
        edge(std.label("hb-" + str(i)), std.label("hn-" + str(i) + "-null"), "->", stroke: 0.7pt + diag-muted)
      } else {
        for j in range(chain.len()) {
          let x = 1.2 + j * 1.45
          let cur = std.label("hn-" + str(i) + "-" + str(j))
          let prev = if j == 0 { std.label("hb-" + str(i)) } else { std.label("hn-" + str(i) + "-" + str(j - 1)) }
          let c-fill = if highlight == i { diag-fill-red } else { white }
          node(
            (x, i),
            text(size: 8pt, chain.at(j)),
            name: cur,
            shape: shapes.rect,
            inset: 4pt,
            fill: c-fill,
            stroke: 0.75pt + black,
            corner-radius: 2pt,
          )
          edge(prev, cur, "->", stroke: 0.75pt + black)
        }
      }
    },
  )
}

/// Side-by-side multi-panel figure layout helper.
/// Items may be `(title, content)` tuples or raw `content`.
#let diag-panel(..items, columns: 2, gutter: 1.5em, row-gutter: 0.4em, align-mode: center + top, divider: true) = {
  let rendered = items.pos().map(item => {
    if type(item) == array and item.len() == 2 {
      stack(
        dir: ttb,
        spacing: 0.75em,
        align(center, text(size: 8.5pt, weight: "bold", fill: luma(60), item.at(0))),
        align(center, item.at(1)),
      )
    } else {
      align(center, item)
    }
  })
  let col-spec = if type(columns) == int { (auto,) * columns } else { columns }
  align(
    center,
    grid(
      columns: col-spec,
      row-gutter: row-gutter,
      inset: (x: gutter / 2, y: 2pt),
      align: align-mode,
      stroke: (x, y) => if divider and x > 0 { (left: 0.7pt + luma(180)) } else { none },
      ..rendered,
    ),
  )
}

/// Compact centered horizontal legend row.
/// Entries are `(kind: "fill" | "line" | "dashed" | "circle", color: color, label: content)`.
#let diag-legend(entries) = {
  align(
    center,
    stack(
      dir: ltr,
      spacing: 1.2em,
      ..entries.map(e => {
        let k = e.at("kind", default: "fill")
        let col = e.at("color", default: diag-primary)
        let swatch = if k == "line" {
          box(baseline: -25%, line(length: 1.4em, stroke: 1.2pt + col))
        } else if k == "dashed" {
          box(baseline: -25%, line(length: 1.4em, stroke: (paint: col, dash: "dashed", thickness: 1pt)))
        } else if k == "circle" {
          box(baseline: -15%, circle(radius: 0.42em, fill: col.lighten(60%), stroke: 0.8pt + col))
        } else {
          box(baseline: -15%, rect(width: 0.9em, height: 0.9em, radius: 1.5pt, fill: col, stroke: 0.6pt + luma(90)))
        }
        stack(dir: ltr, spacing: 0.35em, swatch, text(size: 8pt, e.at("label")))
      }),
    ),
  )
}
