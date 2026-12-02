// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD

// A report with a title page and a table of contents, and a memo, its short
// variant, which starts with a header block instead of a title page.

#import "theme.typ": (
  base, date as format-date, display, fonts, muted, palette, sizes, wordmark,
  words-for,
)

/// Headings, figures, tables and listings in the pages design, shared by the
/// report and the memo.
#let _body-style(lang: "en", numbered: true, body) = {
  let w = words-for(lang)
  set heading(numbering: if numbered { "1.1" } else { none })
  show heading.where(level: 1): it => {
    block(above: 2em, below: 1em, breakable: false, {
      line(length: 100%, stroke: 0.4pt + palette.rule)
      v(3mm)
      display(size: sizes.h2, {
        if it.numbering != none {
          counter(heading).display(it.numbering)
          h(0.6em)
        }
        it.body
      })
    })
  }
  show heading.where(level: 2): it => block(
    above: 1.5em,
    below: 0.7em,
    breakable: false,
    display(
      size: sizes.h3 + 1pt,
      {
        if it.numbering != none {
          counter(heading).display(it.numbering)
          h(0.5em)
        }
        it.body
      },
    ),
  )
  show heading.where(level: 3): it => block(above: 1.2em, below: 0.6em, text(
    font: fonts.sans-strong,
    it.body,
  ))
  set figure(numbering: "1")
  show figure.where(kind: image): set figure(supplement: w.figure)
  show figure.where(kind: table): set figure(supplement: w.table)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: raw): set figure(supplement: w.listing)
  show figure.caption: it => text(size: sizes.small, fill: palette.muted, {
    text(
      font: fonts.sans-strong,
      fill: palette.muted,
      [#it.supplement #it.counter.display(it.numbering)],
    )
    it.separator
    it.body
  })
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
  set list(marker: text(fill: palette.heading, "–"))
  body
}

/// A report: a title page with the title, subtitle, authors, date and mark, a
/// table of contents, then the body with numbered headings.
#let report(
  title: none,
  subtitle: none,
  authors: (),
  organization: none,
  date: auto,
  logo: auto,
  lang: "en",
  outline-title: auto,
  body,
) = {
  let w = words-for(lang)
  let date-text = if date == none { none } else {
    format-date(if date == auto { datetime.today() } else { date }, lang: lang)
  }
  set document(title: title, author: authors)
  set page(
    paper: "a4",
    margin: (left: 25mm, right: 25mm, top: 25mm, bottom: 25mm),
    header: context if here().page() > 1 {
      set text(size: sizes.small, fill: palette.muted)
      grid(
        columns: (1fr, auto),
        title, if organization != none { organization },
      )
    },
    footer: context if here().page() > 1 {
      set align(right)
      muted[#w.page #counter(page).display() #w.of #(
          counter(page).final().first()
        )]
    },
  )
  show: base.with(lang: lang)
  set par(justify: true)

  // The title page: a navy band at the head with the mark, as the hero of the
  // pages design, and the title in the display face below it. The band is
  // 40 mm high, the one solid field of ink in the document.
  page(margin: 0mm, header: none, footer: none, {
    block(
      width: 100%,
      height: 40mm,
      fill: palette.mark-field,
      inset: (x: 25mm, y: 14mm),
      {
        if organization != none {
          wordmark(organization, logo: logo, size: 12mm, fill: palette.on-navy)
        }
      },
    )
    block(inset: (x: 25mm, top: 24mm), {
      display(size: sizes.title, weight: 300, title)
      if subtitle != none {
        v(4mm)
        text(size: sizes.lead, fill: palette.muted, subtitle)
      }
      v(14mm)
      line(length: 30mm, stroke: 1.2pt + palette.heading)
      v(6mm)
      if authors.len() > 0 { text(font: fonts.sans-strong, authors.join(", ")) }
      if date-text != none {
        linebreak()
        text(fill: palette.muted, date-text)
      }
    })
  })
  counter(page).update(1)

  outline(
    title: if outline-title == auto { w.contents } else { outline-title },
    indent: auto,
  )
  pagebreak()
  show: _body-style.with(lang: lang)
  body
}

/// A memo: a short internal note with a header block naming its recipients,
/// sender, date and subject, and unnumbered headings.
#let memo(
  to: (),
  from: none,
  cc: (),
  date: auto,
  subject: none,
  organization: none,
  logo: auto,
  lang: "en",
  body,
) = {
  let w = words-for(lang)
  let as-list(x) = if type(x) == array { x.join(", ") } else { x }
  set document(title: subject)
  set page(
    paper: "a4",
    margin: (left: 25mm, right: 25mm, top: 22mm, bottom: 22mm),
    footer: context if counter(page).final().first() > 1 {
      set align(right)
      muted[#w.page #counter(page).display() #w.of #(
          counter(page).final().first()
        )]
    },
  )
  show: base.with(lang: lang)
  grid(
    columns: (1fr, auto),
    align: (left + bottom, right + bottom),
    display(size: sizes.h1, weight: 300, w.memo),
    if organization != none { wordmark(organization, logo: logo, size: 9mm) },
  )
  v(4mm)
  block(
    width: 100%,
    inset: (y: 3mm),
    stroke: (top: 1.2pt + palette.heading, bottom: 0.4pt + palette.rule),
    {
      set text(size: sizes.body)
      let rows = (
        (w.to, as-list(to)),
        (w.from, from),
        ..if cc != () and cc != none { ((w.cc, as-list(cc)),) },
        (
          w.date,
          format-date(
            if date == auto { datetime.today() } else { date },
            lang: lang,
          ),
        ),
        (w.subject, text(font: fonts.sans-strong, subject)),
      )
      grid(
        columns: (22mm, 1fr),
        row-gutter: 2.2mm,
        ..rows
          .map(((label, value)) => (text(fill: palette.muted, label), value))
          .flatten()
      )
    },
  )
  v(4mm)
  show: _body-style.with(lang: lang, numbered: false)
  body
}
