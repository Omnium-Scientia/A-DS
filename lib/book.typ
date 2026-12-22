#import "/lib/theme.typ": apply-base-theme, color-heading, font-heading, style-h1

#let book(
  entry-key: str,
  annex: none,
  body,
) = {
  let date = datetime.today().display()

  // Get parameters from yaml file
  let data = yaml("/config/yaml/courses.yml")
  let entry = data.at(entry-key, default: none)
  if entry == none { panic("Could not find entry " + entry-key + " in the YAML file.") }

  let title = entry.at("title", default: "Untitled")
  let subtitle = entry.at("subtitle", default: none)
  let abstract = entry.at("abstract", default: none)

  // Set document
  let lectures = entry.at("content", default: none)
  let authors = entry.at("authors", default: ()).dedup()
  set document(
    title: [#title, #subtitle],
    author: authors.map(author => author.name),
    description: [#abstract],
    date: datetime.today(),
  )

  // Set lang
  set text(
    lang: "en",
    region: "gb",
  )

  // Set page layout
  set page(
    paper: "a4",
    margin: (x: 1.5cm, y: 2cm),
    footer: none,
  )

  show: apply-base-theme.with(body-size: 10pt)
  set figure(gap: 0.85em)

  // Headings style
  set heading(
    depth: 4,
    numbering: "1.1",
  )
  show heading: it => {
    if it.numbering == none { return it }
    let levels = counter(heading).at(it.location())
    let num_text = numbering(it.numbering, ..levels)
    let prefix = if it.level == 1 {
      if it.numbering == "A.1" { "Annex " } else { "Lecture " }
    } else { "" }

    block(above: 1.5em, below: 1em)[
      #prefix#num_text --- #it.body
    ]
  }
  show heading.where(level: 1): style-h1

  // Show title
  v(8em)
  line(length: 100%, stroke: 1pt + color-heading)
  v(1em)
  align(center, text(weight: "bold", size: 22pt, font: font-heading)[#title \ #subtitle])
  v(1em)
  line(length: 100%, stroke: 1pt + color-heading)

  // Abstract
  v(1em)
  align(center, text(size: 12pt)[#abstract])
  v(1em)
  line(length: 100%, stroke: 1pt + color-heading)

  // Date
  align(center + bottom, text(size: 12pt, font: font-heading)[
    #date
  ])
  line(length: 100%, stroke: 1pt + color-heading)

  // Show authors
  pagebreak()
  align(left, text(font: font-heading, size: 12pt)[
    Authors and contributors:
  ])
  v(0.3em, weak: true)
  line(length: 100%, stroke: 1pt + color-heading)

  let author_block(authors) = {
    let num_cols = calc.min(authors.len(), 3)

    grid(
      columns: (1fr,) * num_cols,
      gutter: 1.5em,
      ..authors.map(author => {
        set align(center)
        block(width: 100%)[
          #text(font: font-heading)[#author.name] \
          #if author.organisation != none [
            #text(size: 10pt, font: font-heading)[#author.organisation] \
          ]
          #if author.contact != none [
            #text(size: 10pt, fill: rgb("#444444"), font: font-heading)[#author.contact]
          ]
        ]
      })
    )
  }
  author_block(authors)
  pagebreak()

  // Infos
  align(left + horizon, text(font: font-heading, size: 12pt)[
    This document is part of the *Omnium Scientia* project and its source code is available freely at #link("https://github.com/Omnium-Scientia/A-DS") under the *CC-BY-4.0 license*. \
    It is updated regularly with new information, corrections, and improvements; to find the latest version, please check the repository releases. \

    If you have a comment, an observation, or find an error, please reach out to us via the project GitHub or send a mail to \[contact at buzzybis.com\]. \
    As this project is open to contributions, you are encouraged to propose fixes for observed issues or suggest additional content relevant to a chapter. Contributions are encouraged but shall be justified using logical or mathematical arguments or by referring to existing literature.

    // Draft attribution wording — pending Pavel Marvin's feedback; adjust per his preference before publishing.
    This course is based on the A&DS video course by Pavel Marvin.
  ])
  align(right, line(length: 60%, stroke: 1pt + rgb("#000000")))
  pagebreak()

  // Table of contents
  show outline.entry: it => {
    show underline: it => it.body
    let custom-inner = [
      #it.body()
      #box(width: 1fr, it.fill)
      #it.page()
    ]
    link(it.element.location())[
      #it.indented(it.prefix(), custom-inner)
    ]
  }
  outline(
    title: "Table of Contents",
    depth: 2,
    indent: 1.6em,
  )
  pagebreak()

  counter(page).update(1)

  let sorted = lectures.sorted(key: l => l.chapter)
  for (idx, lecture) in sorted.enumerate() [
    #if idx > 0 [ #pagebreak() ]
    #let chapter = str(lecture.chapter)
    #set page(
      paper: "a4",
      margin: (x: 1.5cm, y: 1.5cm),
      header: [
        #align(left, text(
          font: font-heading,
          size: 10pt,
        )[Lecture #chapter: #lecture.title])
        #v(0.5em, weak: true)
        #line(length: 100%)
      ],
      footer: context [
        #let current = counter(page).get().first()
        #let main_end = counter(page).at(<end-of-main>).first()

        #line(length: 100%)
        #v(0.5em, weak: true)
        #align(left, text(size: 10pt, font: font-heading)[#date #h(1fr) #current -- #main_end])
      ],
    )

    = #lecture.title

    #let inc = "/lectures/" + lecture.file + ".typ"
    #include inc
    #if idx == sorted.len() - 1 [
      #body
      #if annex == none [ #metadata(none) <end-of-main> ]
    ]
  ]
  if sorted.len() == 0 [
    #body
    #if annex == none [ #metadata(none) <end-of-main> ]
  ]

  if annex != none [
    #pagebreak()
    #set page(
      paper: "a4",
      margin: (x: 1.5cm, y: 1.5cm),
      header: [
        #align(left, text(
          font: font-heading,
          size: 10pt,
        )[Annex A: #annex.title])
        #v(0.5em, weak: true)
        #line(length: 100%)
      ],
      footer: context [
        #let current = counter(page).get().first()
        #let main_end = counter(page).at(<end-of-main>).first()

        #line(length: 100%)
        #v(0.5em, weak: true)
        #align(left, text(size: 10pt, font: font-heading)[#date #h(1fr) #current -- #main_end])
      ],
    )
    #counter(heading).update(0)
    #set heading(numbering: "A.1")
    = #annex.title
    #include annex.file
    #metadata(none) <end-of-main>
  ]

  // Bibliography
  set page(
    paper: "a4",
    margin: (x: 1.5cm, y: 1.5cm),
    header: [
      #align(left, text(
        font: font-heading,
        size: 10pt,
      )[References])
      #v(0.5em, weak: true)
      #line(length: 100%)
    ],
    footer: none,
  )
  pagebreak(weak: true)
  bibliography("/bib.yml", style: "ieee")
}
