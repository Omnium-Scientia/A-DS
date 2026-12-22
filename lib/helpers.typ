#import "@preview/fletcher:0.5.8": *
#import "@preview/lovelace:0.3.1": line-label, pseudocode-list
#import "/lib/theme.typ": c_blue, c_lblue, c_orange, c_red, font-mono
#import "/lib/diagrams.typ": *

#let pseudocode-alg(title: str, body) = {
  figure(
    kind: "algorithm",
    supplement: smallcaps[Algorithm],
    {
      set text(font: font-mono)
      show raw: set text(size: 1em)
      show "->": sym.arrow.r
      show "|>": box(text(features: (calt: 0, liga: 0, rlig: 0))[|>])
      pseudocode-list(
        indentation: 1em,
        hooks: 0.5em,
        booktabs: true,
        numbered-title: smallcaps[#title],
        body,
      )
    },
  )
}

#let pseudocode-alg-nt(title: str, body) = {
  figure(
    kind: "pseudocode-snippet",
    supplement: none,
    {
      set text(font: font-mono)
      show raw: set text(size: 1em)
      show "->": sym.arrow.r
      show "|>": box(text(features: (calt: 0, liga: 0, rlig: 0))[|>])
      pseudocode-list(
        indentation: 1em,
        hooks: 0.5em,
        booktabs: true,
        title: smallcaps[#title],
        body,
      )
    },
  )
}

#let alg-comment(body) = {
  h(1em)
  text(fill: rgb("#666666"), style: "italic")[\/\/ #body]
}
