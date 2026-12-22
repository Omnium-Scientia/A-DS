// Colorblind-safe palette from https://colorbrewer2.org/#type=diverging&scheme=RdYlBu&n=4
#let c_red = rgb(215, 25, 28)
#let c_orange = rgb(253, 174, 97)
#let c_lblue = rgb(171, 217, 233)
#let c_blue = rgb(44, 123, 182)

#let font-body = "STIX Two Text"
#let font-math = "STIX Two Math"
#let font-mono = "JuliaMono"
#let font-heading = "Atkinson Hyperlegible Next"

#let color-heading = rgb("#111111")
#let color-rule = rgb("#18284f")
#let color-link = rgb("#555555")

#let apply-base-theme(body-size: 10pt, body) = {
  set par(
    justify: true,
    leading: 0.60em,
    spacing: 1.2em,
    first-line-indent: 0pt,
  )

  set text(font: font-body, size: body-size)
  show math.equation: set text(font: font-math)
  show sym.lt.eq: sym.lt.eq.slant
  show sym.gt.eq: sym.gt.eq.slant
  show raw: set text(font: font-mono, size: 0.92em)
  show "|>": box(text(features: (calt: 0, liga: 0, rlig: 0))[|>])

  show link: it => underline(
    offset: 2.5pt,
    stroke: 1pt + color-link,
    it,
  )

  show heading: set text(font: font-heading, weight: "bold", fill: color-heading)

  body
}

#let style-h1(it) = {
  it
  v(0.3em, weak: true)
  line(length: 100%, stroke: 0.50pt + color-rule)
  v(0.5em, weak: true)
}
