// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD

// A contract or agreement: a title, the parties, numbered clauses and
// sub-clauses that other clauses cite by label, and a signature block per
// party.
//
// Clauses are level-1 headings and sub-clauses level-2 headings, numbered
// "§ 1" and "1.1" in German and "1." and "1.1" in English. A clause labelled
// `<term>` is cited with `@term`, which prints "§ 3" or "Section 3", and a
// sub-clause with "§ 3.2" or "Section 3.2".

#import "theme.typ": (
  base, date as format-date, display, fonts, muted, palette, sizes, words-for,
)

/// A party of the contract: its name, address lines and the role it takes,
/// such as "Auftraggeber" or "the Client".
#let party(name, address: (), role: none, represented-by: none) = (
  name: name,
  address: address,
  role: role,
  represented-by: represented-by,
)

/// The signature block: one column per party, with a line for place and date
/// and a line for the signature.
#let signatures(parties, lang: "de", place: none) = {
  let w = words-for(lang)
  block(breakable: false, above: 14mm, grid(
    columns: (1fr,) * parties.len(),
    column-gutter: 12mm,
    ..parties.map(p => {
      set text(size: sizes.small)
      if place != none { place } else { v(1em) }
      v(1mm)
      line(length: 100%, stroke: 0.5pt + palette.text)
      muted(w.place-date)
      v(16mm)
      line(length: 100%, stroke: 0.5pt + palette.text)
      text(font: fonts.sans-strong, p.name)
      if p.represented-by != none {
        linebreak()
        p.represented-by
      }
      if p.role != none {
        linebreak()
        muted(p.role)
      }
    })
  ))
}

/// A contract.
///
/// - title: such as "Dienstleistungsvertrag" or "Service Agreement".
/// - parties: an array of `party(...)`, usually two.
/// - date: shown below the title; `none` leaves it out.
/// - place: printed above each signature line, such as "Berlin".
#let contract(
  title: none,
  parties: (),
  date: auto,
  place: none,
  lang: "de",
  body,
) = {
  assert(parties.len() >= 2, message: "a contract needs at least two parties")
  let w = words-for(lang)
  set document(title: title)
  set page(
    paper: "a4",
    margin: (left: 25mm, right: 25mm, top: 25mm, bottom: 25mm),
    footer: context {
      set text(size: sizes.small, fill: palette.muted)
      grid(
        columns: (1fr, auto),
        title,
        [#w.page #counter(page).display() #w.of #counter(page).final().first()],
      )
    },
  )
  show: base.with(lang: lang)
  set par(justify: true)

  set heading(numbering: (..n) => {
    let parts = n.pos()
    if parts.len() == 1 {
      if lang == "de" { "§ " + str(parts.first()) } else {
        str(parts.first()) + "."
      }
    } else { parts.map(str).join(".") }
  })
  show heading.where(level: 1): it => block(
    above: 1.8em,
    below: 0.9em,
    breakable: false,
    display(
      size: sizes.h3 + 1pt,
      {
        counter(heading).display(it.numbering)
        h(0.6em)
        it.body
      },
    ),
  )
  // A sub-clause is a numbered paragraph: its number hangs in the margin
  // column and its text is set like running text.
  show heading.where(level: 2): it => block(
    above: 0.9em,
    below: 0.9em,
    sticky: false,
    grid(
      columns: (9mm, 1fr),
      text(fill: palette.muted, counter(heading).display(it.numbering)),
      {
        set text(
          font: fonts.sans,
          weight: 400,
          size: sizes.body,
          fill: palette.text,
        )
        set par(justify: true)
        it.body
      },
    ),
  )
  // Citations read "§ 3" or "Section 3", "§ 3.2" or "Section 3.2".
  show ref: it => {
    let el = it.element
    if el != none and el.func() == heading {
      let numbers = counter(heading).at(el.location())
      let label = numbers.map(str).join(".")
      link(el.location(), if lang == "de" { "§\u{00A0}" + label } else {
        w.clause + "\u{00A0}" + label
      })
    } else { it }
  }

  align(center, {
    display(size: sizes.h1, weight: 300, title)
    if date != none {
      v(2mm)
      muted(format-date(
        if date == auto { datetime.today() } else { date },
        lang: lang,
      ))
    }
  })
  v(8mm)
  align(center, text(fill: palette.muted, w.between))
  v(2mm)
  for (index, p) in parties.enumerate() {
    if index > 0 {
      v(2mm)
      align(center, text(fill: palette.muted, w.at("and")))
      v(2mm)
    }
    align(center, {
      text(font: fonts.sans-strong, p.name)
      if p.address.len() > 0 {
        linebreak()
        p.address.join(", ")
      }
      if p.represented-by != none {
        linebreak()
        muted(p.represented-by)
      }
      if p.role != none {
        linebreak()
        [– #p.role –]
      }
    })
  }
  v(6mm)
  line(length: 100%, stroke: 0.4pt + palette.rule)
  body
  signatures(parties, lang: lang, place: place)
}
