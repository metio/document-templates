// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD

// A contract or agreement: a title, the parties, an optional preamble,
// numbered clauses and sub-clauses that other clauses cite by label, a
// signature block per party and annexes after it.
//
// Clauses are level-1 headings and sub-clauses level-2 headings, numbered
// "§ 1" and "1.1" in German and "1." and "1.1" in English. A clause labelled
// `<term>` is cited with `@term`, which prints "§ 3" or "Section 3", and a
// sub-clause with "§ 3.2" or "Section 3.2". An annex labelled `<rights>`
// prints "Anlage 1" or "Annex 1".
//
// With `second-lang` the contract is bilingual: the language of `lang` on the
// left, the second language on the right, row by row. Every text the template
// sets itself (title, roles, preamble, annex titles, the labels of the
// signature block) then takes a pair `(left, right)`, and the body sets its
// rows with `bi`, `sub-items` and `indented`.

#import "theme.typ": (
  base, date as format-date, display, fonts, muted, palette, sizes, words-for,
)

// The layout the helpers below read: they are called from the body, where the
// parameters of `contract` are out of reach.
#let _layout = state("metio-contract-layout", (
  lang: "de",
  second-lang: none,
  number-width: 9mm,
  gutter: 5mm,
))

#let _is-pair(value) = type(value) == array and value.len() == 2

#let _check-pair(value, what, second-lang) = {
  if second-lang != none and value != none {
    assert(
      _is-pair(value),
      message: what + " needs a pair (left, right) in a bilingual contract",
    )
  } else if second-lang == none {
    assert(
      type(value) != array,
      message: what
        + " takes a pair (left, right) only in a bilingual contract; set second-lang",
    )
  }
}

#let _right(second-lang, body) = text(lang: second-lang, body)

// A pair on one line, "links · right", for places too narrow for two columns.
#let _inline(value, second-lang) = if _is-pair(value) {
  [#value.at(0) · #_right(second-lang, value.at(1))]
} else { value }

#let _word(key, lang, second-lang) = if second-lang == none {
  words-for(lang).at(key)
} else {
  (words-for(lang).at(key), words-for(second-lang).at(key))
}

#let _date(value, lang, second-lang) = {
  assert(
    value != auto,
    message: "a contract takes no automatic date: today's date changes with every build and makes the PDF irreproducible; pass a datetime, text or none",
  )
  if value == none { return none }
  if type(value) == datetime {
    if second-lang == none { format-date(value, lang: lang) } else {
      (format-date(value, lang: lang), format-date(value, lang: second-lang))
    }
  } else { value }
}

// Two columns of the bilingual layout with explicit settings, for the parts
// `contract` sets itself.
#let _columns(left, right, second-lang, gutter) = grid(
  columns: (1fr, 1fr),
  column-gutter: gutter,
  left, _right(second-lang, right),
)

/// One row of a bilingual contract: the first language on the left, the
/// second on the right, aligned at the top. As the body of a heading it makes
/// a bilingual clause title or sub-clause, and `@label` cites it in both
/// columns alike.
#let bi(left, right) = context {
  let layout = _layout.get()
  assert(
    layout.second-lang != none,
    message: "bi needs a bilingual contract; set second-lang",
  )
  _columns(left, right, layout.second-lang, layout.gutter)
}

/// Text below a sub-clause, indented to the text of the sub-clause. Pass one
/// body, or two in a bilingual contract.
#let indented(..bodies) = context {
  let layout = _layout.get()
  let bodies = bodies.pos()
  pad(left: layout.number-width, if layout.second-lang == none {
    assert(bodies.len() == 1, message: "indented takes one body")
    bodies.first()
  } else {
    assert(
      bodies.len() == 2,
      message: "indented takes two bodies in a bilingual contract",
    )
    _columns(..bodies, layout.second-lang, layout.gutter)
  })
}

/// A lettered list inside a sub-clause, indented to its text: "a)", "b)", …
/// Each item is content, or a pair `(left, right)` in a bilingual contract,
/// where each item sits beside its translation.
#let sub-items(numbering: "a)", ..items) = context {
  let layout = _layout.get()
  let items = items.pos()
  let marker-width = 6mm
  let row(label, body) = grid(
    columns: (marker-width, 1fr),
    label, body,
  )
  pad(left: layout.number-width, grid(
    columns: if layout.second-lang == none { (1fr,) } else { (1fr, 1fr) },
    column-gutter: layout.gutter,
    row-gutter: 0.65em,
    ..items
      .enumerate()
      .map(((index, item)) => {
        let label = std.numbering(numbering, index + 1)
        if layout.second-lang == none {
          assert(
            type(item) != array,
            message: "sub-items takes pairs only in a bilingual contract",
          )
          (row(label, item),)
        } else {
          assert(
            _is-pair(item),
            message: "each item of sub-items needs a pair (left, right) in a bilingual contract",
          )
          (
            row(label, item.at(0)),
            _right(layout.second-lang, row(label, item.at(1))),
          )
        }
      })
      .flatten(),
  ))
}

/// A party of the contract.
///
/// - name: the name, as it is signed.
/// - address: lines of address or other details, each set on its own line.
/// - role: the role it takes, such as "Auftraggeber" or "the Client".
/// - represented-by: who signs for it.
/// - place, date: printed above its signature line; they override the place
///   of the contract for this party. `date` takes a datetime or text.
#let party(
  name,
  address: (),
  role: none,
  represented-by: none,
  place: none,
  date: none,
) = (
  name: name,
  address: address,
  role: role,
  represented-by: represented-by,
  place: place,
  date: date,
)

/// An annex, set on a page of its own after the signature block.
///
/// - title: its title, or a pair in a bilingual contract. The number and the
///   word "Anlage" or "Annex" come before it.
/// - label: makes `@label` print "Anlage 1" or "Annex 1".
#let annex(title, label: none, body) = (title: title, label: label, body: body)

/// The signature block: one column per party, with a line for place and date
/// and a line for the signature.
#let signatures(parties, lang: "de", second-lang: none, place: none) = {
  let place-date = _inline(_word("place-date", lang, second-lang), second-lang)
  block(breakable: false, above: 14mm, grid(
    columns: (1fr,) * parties.len(),
    column-gutter: 12mm,
    ..parties.map(p => {
      set text(size: sizes.small)
      let where = if p.place != none { p.place } else { place }
      let when = _date(p.date, lang, none)
      let filled = (where, when).filter(x => x != none)
      if filled.len() > 0 { filled.join(", ") } else { v(1em) }
      v(1mm)
      line(length: 100%, stroke: 0.5pt + palette.text)
      muted(place-date)
      v(16mm)
      line(length: 100%, stroke: 0.5pt + palette.text)
      text(font: fonts.sans-strong, p.name)
      if p.represented-by != none {
        linebreak()
        _inline(p.represented-by, second-lang)
      }
      if p.role != none {
        linebreak()
        muted(_inline(p.role, second-lang))
      }
    })
  ))
}

/// A contract.
///
/// - title: such as "Dienstleistungsvertrag" or "Service Agreement".
/// - parties: an array of `party(...)`, usually two.
/// - date: shown below the title, a datetime or text; `none` leaves it out.
///   There is no automatic date.
/// - place: printed above each signature line, such as "Berlin".
/// - lang: the language of the contract, or of its left column.
/// - second-lang: the language of the right column; `none` sets one language.
/// - preamble: content set before the first clause under the heading
///   "Präambel" or "Preamble", such as recitals.
/// - annexes: an array of `annex(...)`, set after the signature block.
/// - number-width: the column the sub-clause numbers hang in. 9 mm fits
///   "9.9"; two-digit clause numbers need about 11 mm.
/// - justify: justified paragraphs; `auto` justifies one language and sets
///   two columns ragged-right, where justified half-width lines stretch the
///   spaces beyond reading.
/// - draft: `true` or a text prints a watermark on every page.
#let contract(
  title: none,
  parties: (),
  date: none,
  place: none,
  lang: "de",
  second-lang: none,
  preamble: none,
  annexes: (),
  number-width: 9mm,
  justify: auto,
  draft: false,
  body,
) = {
  assert(parties.len() >= 2, message: "a contract needs at least two parties")
  assert(
    second-lang != lang,
    message: "second-lang must differ from lang",
  )
  _check-pair(title, "title", second-lang)
  _check-pair(preamble, "preamble", second-lang)
  for a in annexes {
    _check-pair(a.title, "the title of an annex", second-lang)
  }
  for p in parties {
    _check-pair(p.role, "the role of a party", second-lang)
    _check-pair(p.represented-by, "represented-by", second-lang)
  }
  let gutter = 5mm
  let justify = if justify == auto { second-lang == none } else { justify }
  let w = words-for(lang)
  let both(key) = _word(key, lang, second-lang)
  let inline(value) = _inline(value, second-lang)
  // Sets a pair in two columns, or a single value as it is.
  let split(value, each: x => x) = if second-lang == none { each(value) } else {
    _columns(each(value.at(0)), each(value.at(1)), second-lang, gutter)
  }
  let date = _date(date, lang, second-lang)
  let watermark = if draft == true { inline(both("draft")) } else if (
    draft == false or draft == none
  ) { none } else { inline(draft) }

  set document(title: if _is-pair(title) {
    title.join(" · ")
  } else { title })
  set page(
    paper: "a4",
    margin: (left: 25mm, right: 25mm, top: 25mm, bottom: 25mm),
    background: if watermark != none {
      rotate(-54.7deg, display(
        size: 64pt,
        weight: 500,
        fill: palette.status.bad.fg.transparentize(88%),
        watermark,
      ))
    },
    footer: context {
      set text(size: sizes.small, fill: palette.muted)
      grid(
        columns: (1fr, auto),
        column-gutter: 6mm,
        inline(title),
        [#w.page #counter(page).display() #w.of #counter(page).final().first()],
      )
    },
  )
  show: base.with(lang: lang)
  set par(justify: justify)
  _layout.update((
    lang: lang,
    second-lang: second-lang,
    number-width: number-width,
    gutter: gutter,
  ))

  set table(
    stroke: (x, y) => (
      bottom: if y == 0 { 0.8pt + palette.rule-strong } else {
        0.4pt + palette.rule
      },
    ),
    fill: (x, y) => if y == 0 { palette.table-head },
    inset: (x: 5pt, y: 5pt),
  )
  show table.cell.where(y: 0): set text(
    font: fonts.sans-strong,
    size: sizes.small,
    fill: palette.heading,
  )

  set heading(numbering: (..n) => {
    let parts = n.pos()
    if parts.len() == 1 {
      if lang == "de" { "§ " + str(parts.first()) } else {
        str(parts.first()) + "."
      }
    } else { parts.map(str).join(".") }
  })
  // One language sets the number before the title; two languages hang it in
  // the number column, so both titles line up with their columns below.
  show heading.where(level: 1): it => block(
    above: 1.8em,
    below: 0.9em,
    breakable: false,
    sticky: true,
    display(size: sizes.h3 + 1pt, if second-lang == none {
      counter(heading).display(it.numbering)
      h(0.6em)
      it.body
    } else {
      grid(
        columns: (number-width, 1fr),
        counter(heading).display(it.numbering), it.body,
      )
    }),
  )
  // A sub-clause is a numbered paragraph: its number hangs in the margin
  // column and its text is set like running text.
  show heading.where(level: 2): it => block(
    above: 0.9em,
    below: 0.9em,
    sticky: false,
    grid(
      columns: (number-width, 1fr),
      text(fill: palette.muted, counter(heading).display(it.numbering)),
      {
        set text(
          font: fonts.sans,
          weight: 400,
          size: sizes.body,
          fill: palette.text,
        )
        set par(justify: justify)
        it.body
      },
    ),
  )
  // Citations read "§ 3" or "Section 3", "§ 3.2" or "Section 3.2", in the
  // form of the printed clause numbers in either column. An annex reads
  // "Anlage 1" or "Annex 1" in the language of the text that cites it.
  show ref: it => {
    let el = it.element
    if el != none and el.func() == heading {
      let numbers = counter(heading).at(el.location())
      let label = numbers.map(str).join(".")
      link(el.location(), if lang == "de" { "§\u{00A0}" + label } else {
        w.clause + "\u{00A0}" + label
      })
    } else if el != none and el.func() == figure and el.kind == "annex" {
      let number = counter(figure.where(kind: "annex"))
        .at(el.location())
        .first()
      link(
        el.location(),
        words-for(text.lang).at("annex", default: w.annex)
          + "\u{00A0}"
          + str(number),
      )
    } else { it }
  }
  // The figure of an annex holds its title as metadata and sets the heading
  // of the annex page; it exists so that `@label` finds the annex.
  show figure.where(kind: "annex"): it => {
    let number = it.counter.display(it.numbering)
    let title = it.body.value
    let heading(word, title) = display(
      size: sizes.h2,
      weight: 500,
      [#word #number: #title],
    )
    block(below: 6mm, width: 100%, align(left, if second-lang == none {
      heading(w.annex, title)
    } else {
      _columns(
        heading(w.annex, title.at(0)),
        heading(words-for(second-lang).annex, title.at(1)),
        second-lang,
        gutter,
      )
    }))
  }

  align(center, {
    split(title, each: t => display(size: sizes.h1, weight: 300, t))
    if date != none {
      v(2mm)
      split(date, each: muted)
    }
  })
  v(8mm)
  align(center, text(fill: palette.muted, inline(both("between"))))
  v(2mm)
  for (index, p) in parties.enumerate() {
    if index > 0 {
      v(2mm)
      align(center, text(fill: palette.muted, inline(both("and"))))
      v(2mm)
    }
    align(center, {
      text(font: fonts.sans-strong, p.name)
      for line in p.address {
        linebreak()
        line
      }
      if p.represented-by != none {
        linebreak()
        muted(inline(p.represented-by))
      }
      if p.role != none {
        linebreak()
        [– #inline(p.role) –]
      }
    })
  }
  v(6mm)
  line(length: 100%, stroke: 0.4pt + palette.rule)
  if preamble != none {
    v(4mm)
    let section(word, text) = {
      block(below: 0.9em, sticky: true, display(
        size: sizes.h3 + 1pt,
        word,
      ))
      text
    }
    if second-lang == none { section(w.preamble, preamble) } else {
      _columns(
        section(w.preamble, preamble.at(0)),
        section(words-for(second-lang).preamble, preamble.at(1)),
        second-lang,
        gutter,
      )
    }
  }
  body
  signatures(parties, lang: lang, second-lang: second-lang, place: place)
  for a in annexes {
    pagebreak(weak: true)
    [#figure(
        kind: "annex",
        supplement: w.annex,
        numbering: "1",
        outlined: false,
        metadata(a.title),
      )#if a.label != none { a.label }]
    a.body
  }
}
