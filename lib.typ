
// This style is for internal research notes.
// It is modeled roughly after the Dagstuhl LIPIcs style, https://submission.dagstuhl.de/documentation/authors

#import "@preview/pergamon:0.7.1": *
#import "@preview/showybox:2.0.4": showybox
#import "@preview/deixis:0.2.0": short as dx
#import "@preview/codly:1.3.0": *
#import "@preview/codly-languages:0.1.1": *
#import "@preview/lovelace:0.3.0": *

#let sans = ("New Computer Modern Sans", "Libertinus Serif")
#let sans-weight = 800
#let serif = "Libertinus Serif"

#let text-size = 11pt

#let darkgreen = green.darken(20%)
#let darkblue = blue.darken(20%)

#let fcite = format-citation-authoryear()
#let fref = format-reference(
  name-format: "{given} {family}",
  format-quotes: it => it,
  print-date-after-authors: true,
  reference-label: fcite.reference-label,
  suppress-fields: (
    "*": ("month", "day",),
    "inproceedings": ("editor", "publisher", "pages", "location")
  ),
  eval-scope: ("todo": x => text(fill: red, x)),
  bibstring: ("in": "In"),
  bibstring-style: "long",
)

#let print-bananote-bibliography() = {
  print-bibliography(
    format-reference: fref,
    sorting: "nyt",
    label-generator: fcite.label-generator,
  )
}

#let bananote(
  title: none,
  lang: "en",
  authors: (),
  date: datetime.today(),
  version: none,
  highlight-by: (),
  banana-color: yellow,
  equation-numbering: none,
  enum-numbering: "1.a)",
  margin: (x: 2.5cm, y: 3cm),
  doc
) = {
  set enum(numbering: enum-numbering)
  set text(font: serif, size: text-size, lang: lang)
  set page(margin: margin, numbering: "1")
  set par(first-line-indent: 0em, spacing: 1.4em, justify: true, leading: 0.7em)

  // DEIXIS
  show: dx.setup-notes

  // CODLY
  show: codly-init.with()

  codly(
    radius: 0pt,
    zebra-fill: none,
    languages: codly-languages,
  )


  dx.configure(
    stroke: (
      inline-mark: 0pt,
      inset-note: 0.5pt + banana-color,
      rest: red + 1pt
    ),
    fill: (
      inline-mark: banana-color.lighten(70%),
      region-mark: banana-color.lighten(70%)
    ),
    radius: 0pt
  )

  // TITLE AND AUTHORS
  if title != none {
    text(font: sans, size: 17pt, weight: sans-weight, title)
    parbreak()
  }

  for (i, author) in authors.enumerate() {
    let name = if type(author) == array { author.at(0) } else { author }
    let affiliation = if type(author) == array and author.len() > 1 { author.at(1) } else { "" }


    text(size: text-size, weight: "bold", name)
    if i == 0 and date != none {
      h(1fr)
      date.display("[day] [month repr:long] [year]")
    }

    if affiliation == none and i > 1 and version == none [
    ] else {
      linebreak()
      affiliation
      if i == 0 and version != none {
        h(1fr)
        [Version #version]
      }
    }
    parbreak()
  }

  // FORMAT HEADINGS
  set heading(numbering: "1.1 ")
  let heading-size = 12pt
  show heading.where(level: 1): it => {
    v(2em, weak: true)

    block(below: 1em)[ // block ensures that title and yellow box stay together on pagebreaks
      #place(dx:-3mm-2em, dy:-3.5pt)[
        #box(width: 2em)[
            #context {
              align(right)[
                  #box(fill: banana-color, width: 1em, height: 1em)[
                    #if it.numbering != none {
                      align(center+horizon,
                        text(font: sans, weight: sans-weight, size: heading-size, [#counter(heading).get().first()])
                      )
                    }
                  ]
              ]
            }
        ]
      ]

      #text(font: sans, weight: sans-weight, size: heading-size, it.body)
    ]
    // v(-0.2em)
  }

  show heading.where(level: 2): set text(font: sans, weight: sans-weight, size: heading-size)
  show heading.where(level: 2): set block(below: 1em, above: 2em)
  show heading.where(level: 3): set text(font: sans, weight: sans-weight)
  show heading.where(level: 4): it => text(font: sans, weight: sans-weight, size: text-size)[*#it.body.*]

  // DEFAULT FORMATS FOR TABLES AND FIGURES
  show table.cell.where(y: 0): set block(fill: banana-color)
  show table.cell.where(y: 0): set text(weight: "bold")
  set table(stroke: 0.5pt + banana-color)

  set figure(placement: top)

  // SOME STYLES
  show regex("=([^=]+)="): it => highlight(it.text.slice(1, -1), fill: banana-color.lighten(70%), extent: 2pt)
  set math.equation(numbering: equation-numbering)

  // PERGAMON
  let maybe-highlight(reference) = {
    if type(highlight-by) == array {
      highlight-by.any(name => name in family-names(reference.fields.labelname))
    } else {
      highlight-by in family-names(reference.fields.labelname)
    }
  }

  show link: set text(darkblue) // for non-citations
  show ref: set text(darkblue)
  show link: it => if-citation(it, value => {
    let color = if maybe-highlight(value.reference) { darkgreen } else { darkblue }
    set text(fill: color)
    it
  })

  refsection(format-citation: fcite.format-citation, doc)
}

#let abstract(title: "Abstract", body) = {
  v(2em)
  block[
    #line(length: 100%)
    #place(dx: 2em, dy: -1em, box(
      fill: white,
      inset: 6pt,
      text(font: sans, weight: sans-weight)[#title]
    ))
  ]
  v(-0.2em)

  body

  v(-0.1em)
  line(length: 100%)
  v(0.5em)
}

// Box
#let box(
  title: none,
  footer: "",
  color: yellow,
  radius: 2pt,
  stroke: 1pt,
  inset: 8pt,
  width: auto,
  body,
) = {
  showybox(
    title-style: (
      boxed-style: (
        anchor: (x: left, y: horizon),
        radius: 0pt
      ),
      color: black
    ),
    frame: (
        title-color: color,
        body-color: color.lighten(90%),
        footer-color: color.lighten(90%),
        border-color: color.darken(00%),
        radius: 0pt,
        thickness: stroke
      ),
    breakable: true,
    width: width,
    align: center,
    title: title,
    footer: footer
  )[
    #body
  ]
}

#let pseudocode(title: "", body) = figure(
  kind: "algorithm",
  supplement: "Algorithme",
  caption: title,

  pseudocode-list(
    // target: 100%,
    booktabs: true,
    title: title + h(1fr),
    line-numbering: none,
    indentation: 1.4em,
    line-gap: 0.8em,
    hooks: .5em,
    body,
  ),
)
