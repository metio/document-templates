// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD

// The print form of the pages design: which token each part of a printed page
// takes, the type families and sizes, and the pieces every template shares.
//
// Paper is not a screen, so the palette departs from the screen theme where
// ink and toner demand it, and always picks an existing token rather than a
// new colour:
// - The page is not filled. The screen ground `paper` would print a grey tint
//   over the whole sheet.
// - Body text is grey-900 (17.8:1 on white), darker than the screen's grey-700,
//   because a laser printer screens a mid grey into dots and small text then
//   prints with ragged edges. Near-black prints almost solid.
// - Muted text is grey-600 (7.7:1), one step darker than the screen's grey-500,
//   since it is set at 8 pt in footers and the information block.
// - Hairlines are grey-300; the screen's grey-100 all but vanishes on paper.
// - Code blocks sit on grey-050 with a navy-700 rule, instead of the screen's
//   full navy field, which would spend a block of ink per listing and band on
//   office printers. The syntax colours are made for that navy field and lack
//   contrast on white, so code prints in one colour.
// - Peach appears only on navy, in the mark, as the tokens prescribe.

#import "colors.typ": light, scale

#let palette = (
  text: scale.grey-900,
  heading: light.heading, // navy-700
  muted: scale.grey-600,
  accent: light.accent, // navy-600, links
  rule: scale.grey-300,
  rule-strong: light.heading,
  table-head: scale.navy-050,
  sunken: light.sunken, // grey-050
  code-rule: scale.navy-700,
  mark-field: scale.navy-700,
  mark-line: scale.peach-300,
  on-navy: light.hero-fg,
  on-navy-muted: light.hero-muted,
  status: (
    ok: (fg: light.status-ok-fg, bg: light.status-ok-bg),
    warn: (fg: light.status-warn-fg, bg: light.status-warn-bg),
    bad: (fg: light.status-bad-fg, bg: light.status-bad-bg),
    info: (fg: light.status-info-fg, bg: light.status-info-bg),
  ),
)

// The families of the pages design. IBM Plex Sans names its SemiBold cut
// "IBM Plex Sans SmBld" in the name table Typst reads, so strong text switches
// family to reach weight 600.
#let fonts = (
  display: "Jost*",
  sans: "IBM Plex Sans",
  sans-strong: "IBM Plex Sans SmBld",
  mono: "JetBrains Mono",
)

// Sizes for print, scaled from the screen's type scale (16 px body) to a
// 10 pt body, which suits A4 at reading distance.
#let sizes = (
  small: 8pt,
  body: 10pt,
  lead: 11.5pt,
  h3: 11pt,
  h2: 14pt,
  h1: 22pt,
  title: 30pt,
  code: 8.5pt,
)

/// The text, paragraph and inline settings every template starts from.
#let base(lang: "de", body) = {
  set text(
    font: fonts.sans,
    size: sizes.body,
    fill: palette.text,
    lang: lang,
    fallback: false,
  )
  set par(leading: 0.62em, spacing: 1.1em)
  show strong: set text(font: fonts.sans-strong)
  show link: set text(fill: palette.accent)
  // Ligatures off: on paper "->" and "==" must read as the characters typed.
  show raw: set text(
    font: fonts.mono,
    size: sizes.code,
    ligatures: false,
    features: (calt: 0),
  )
  show raw.where(block: false): it => box(
    fill: palette.sunken,
    inset: (x: 2pt),
    outset: (y: 2pt),
    radius: 1.5pt,
    it,
  )
  show raw.where(block: true): it => block(
    width: 100%,
    fill: palette.sunken,
    stroke: (left: 1.5pt + palette.code-rule),
    inset: (x: 8pt, y: 7pt),
    breakable: true,
    it,
  )
  set raw(theme: none)
  body
}

/// A heading in the display face.
#let display(size: sizes.h2, weight: 500, fill: palette.heading, body) = text(
  font: fonts.display,
  size: size,
  weight: weight,
  fill: fill,
  body,
)

/// A muted line of small text.
#let muted(body) = text(size: sizes.small, fill: palette.muted, body)

/// The default mark: a navy tile with peach linework and the first letter of
/// the name, after the tiles of the metio project marks. Pass `logo` to a
/// template to use a real mark instead.
#let mark(name, size: 12mm) = box(
  width: size,
  height: size,
  radius: size * 0.22,
  fill: palette.mark-field,
  clip: true,
  {
    place(center + horizon, circle(
      radius: size * 0.33,
      stroke: 0.6pt + palette.mark-line,
    ))
    place(center + horizon, text(
      font: fonts.display,
      weight: 500,
      size: size * 0.42,
      fill: palette.mark-line,
      upper(name.clusters().first()),
    ))
  },
)

/// The name beside its mark, lowercase like the wordmark of the pages design.
#let wordmark(name, logo: auto, size: 12mm, fill: palette.heading) = {
  let tile = if logo == auto { mark(name, size: size) } else if logo == none {
    none
  } else {
    box(height: size, logo)
  }
  grid(
    columns: if tile == none { 1 } else { 2 },
    column-gutter: 3mm,
    align: horizon,
    ..if tile == none { () } else { (tile,) },
    text(
      font: fonts.display,
      weight: 500,
      size: size * 0.5,
      tracking: 0.04em,
      fill: fill,
      lower(name),
    ),
  )
}

/// A callout in the status colours of the pages design.
#let callout(kind: "info", title: none, body) = {
  let colors = palette.status.at(kind)
  block(
    width: 100%,
    fill: colors.bg,
    stroke: (left: 2pt + colors.fg),
    inset: 8pt,
    radius: (right: 2pt),
    {
      if title != none {
        text(font: fonts.sans-strong, fill: colors.fg, title)
        linebreak()
      }
      body
    },
  )
}

/// Labels per language. A template looks up its words here, so a document can
/// switch language with one parameter.
#let words = (
  de: (
    page: "Seite",
    of: "von",
    invoice: "Rechnung",
    quote: "Angebot",
    invoice-no: "Rechnungsnummer",
    quote-no: "Angebotsnummer",
    customer-no: "Kundennummer",
    date: "Datum",
    delivery-date: "Leistungsdatum",
    due: "Fällig am",
    valid-until: "Gültig bis",
    pos: "Pos.",
    description: "Beschreibung",
    quantity: "Menge",
    unit-price: "Einzelpreis",
    vat: "USt.",
    amount: "Betrag",
    net: "Nettobetrag",
    vat-of: "Umsatzsteuer",
    on: "auf",
    gross: "Gesamtbetrag",
    payment: "Zahlung",
    payee: "Empfänger",
    reference: "Verwendungszweck",
    tax-id: "USt-IdNr.",
    tax-no: "Steuernummer",
    your-ref: "Ihr Zeichen",
    our-ref: "Unser Zeichen",
    contact: "Ansprechpartner",
    phone: "Telefon",
    email: "E-Mail",
    enclosures: "Anlagen",
    contents: "Inhalt",
    between: "zwischen",
    "and": "und",
    parties: "Vertragsparteien",
    place-date: "Ort, Datum",
    signature: "Unterschrift",
    memo: "Memo",
    to: "An",
    from: "Von",
    cc: "Kopie",
    subject: "Betreff",
    figure: "Abbildung",
    table: "Tabelle",
    listing: "Listing",
    clause: "§",
    preamble: "Präambel",
    annex: "Anlage",
    draft: "ENTWURF",
  ),
  en: (
    page: "Page",
    of: "of",
    invoice: "Invoice",
    quote: "Quote",
    invoice-no: "Invoice number",
    quote-no: "Quote number",
    customer-no: "Customer number",
    date: "Date",
    delivery-date: "Date of service",
    due: "Due on",
    valid-until: "Valid until",
    pos: "No.",
    description: "Description",
    quantity: "Qty",
    unit-price: "Unit price",
    vat: "VAT",
    amount: "Amount",
    net: "Net amount",
    vat-of: "VAT",
    on: "on",
    gross: "Total",
    payment: "Payment",
    payee: "Payee",
    reference: "Reference",
    tax-id: "VAT ID",
    tax-no: "Tax number",
    your-ref: "Your reference",
    our-ref: "Our reference",
    contact: "Contact",
    phone: "Phone",
    email: "Email",
    enclosures: "Enclosures",
    contents: "Contents",
    between: "between",
    "and": "and",
    parties: "Parties",
    place-date: "Place, date",
    signature: "Signature",
    memo: "Memo",
    to: "To",
    from: "From",
    cc: "Cc",
    subject: "Subject",
    figure: "Figure",
    table: "Table",
    listing: "Listing",
    clause: "Section",
    preamble: "Preamble",
    annex: "Annex",
    draft: "DRAFT",
  ),
)

#let words-for(lang) = words.at(lang, default: words.en)

/// Formats a date: "2. Dezember 2026" in German, "2 December 2026" in English.
/// Strings pass through unchanged.
#let date(value, lang: "de") = {
  if type(value) == str { return value }
  let months = if lang == "de" {
    (
      "Januar",
      "Februar",
      "März",
      "April",
      "Mai",
      "Juni",
      "Juli",
      "August",
      "September",
      "Oktober",
      "November",
      "Dezember",
    )
  } else {
    (
      "January",
      "February",
      "March",
      "April",
      "May",
      "June",
      "July",
      "August",
      "September",
      "October",
      "November",
      "December",
    )
  }
  let month = months.at(value.month() - 1)
  if lang == "de" {
    str(value.day()) + ". " + month + " " + str(value.year())
  } else {
    str(value.day()) + " " + month + " " + str(value.year())
  }
}
