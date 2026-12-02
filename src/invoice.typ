// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD

// An invoice, or with `kind: "quote"` a quote, as a DIN 5008 letter whose body
// is the table of line items, the totals and the payment details. Every figure
// is computed from the line items by totals.typ; none is typed in.

#import "letter.typ": letter
#import "money.typ": format, number
#import "theme.typ": (
  date as format-date, fonts, muted, palette, sizes, words-for,
)
#import "totals.typ": totals

/// The table of line items followed by the totals.
#let items-table(computed, currency: "€", lang: "de") = {
  let w = words-for(lang)
  let money(x) = format(x, currency: currency, lang: lang)
  let rate(x) = number(x, lang: lang) + "\u{202F}%"
  let mixed = computed.rates.len() > 1
  let head(body) = text(
    font: fonts.sans-strong,
    size: sizes.small,
    fill: palette.heading,
    body,
  )
  let rows = computed
    .lines
    .enumerate()
    .map(((index, l)) => (
      str(index + 1),
      {
        l.description
        if l.note != none {
          linebreak()
          muted(l.note)
        }
      },
      number(l.quantity, lang: lang)
        + if l.unit != none { "\u{00A0}" + l.unit },
      money(l.price),
      rate(l.vat),
      money(l.net),
    ))
    .flatten()
  table(
    columns: (auto, 1fr, auto, auto, auto, auto),
    align: (right, left, right, right, right, right),
    stroke: (x, y) => (
      bottom: if y == 0 { 0.8pt + palette.rule-strong } else {
        0.4pt + palette.rule
      },
    ),
    fill: (x, y) => if y == 0 { palette.table-head },
    inset: (x: 4pt, y: 5pt),
    table.header(
      head(w.pos),
      head(w.description),
      head(w.quantity),
      head(w.unit-price),
      head(w.vat),
      head(w.amount),
    ),
    ..rows,
  )
  v(2mm)
  align(right, block(width: 62%, {
    let line(label, value, strong-text: false) = (
      if strong-text { text(font: fonts.sans-strong, label) } else { label },
      if strong-text { text(font: fonts.sans-strong, value) } else { value },
    )
    grid(
      columns: (1fr, auto),
      column-gutter: 6mm,
      inset: (y: 1.1mm),
      align: (left, right),
      ..line(w.net, money(computed.net)),
      ..computed
        .rates
        .map(g => {
          let label = (
            w.vat-of
              + " "
              + rate(g.rate)
              + if mixed { " " + w.on + " " + money(g.net) }
          )
          line(label, money(g.vat))
        })
        .flatten(),
      grid.hline(stroke: 0.8pt + palette.rule-strong),
      grid.cell(colspan: 2, v(0.6mm)),
      ..line(w.gross, money(computed.gross), strong-text: true),
    )
  }))
}

/// An invoice or quote.
///
/// - number: the invoice or quote number.
/// - items: the line items, each a dictionary with `description`, `price`
///   (net unit price as a string such as "120.00"), `vat` (percent, such as
///   "19"), and optionally `quantity` (default 1), `unit` and `note`.
/// - due: the due date of an invoice; valid-until: the validity of a quote.
/// - service-date: the date or period of the service, which § 14 UStG asks for.
/// - payment: shown below the totals; `auto` builds the transfer details from
///   the sender's bank, IBAN and BIC.
/// - All other arguments go to `letter`.
#let invoice(
  kind: "invoice",
  number: none,
  customer: none,
  items: (),
  currency: "€",
  due: none,
  valid-until: none,
  service-date: none,
  intro: none,
  payment: auto,
  outro: none,
  sender: (:),
  info: (),
  lang: "de",
  ..letter-args,
) = {
  assert(
    kind in ("invoice", "quote"),
    message: "kind must be \"invoice\" or \"quote\"",
  )
  assert(number != none, message: "an " + kind + " needs a number")
  let w = words-for(lang)
  let computed = totals(items)
  let date-text(d) = format-date(d, lang: lang)
  let rows = (
    (if kind == "invoice" { w.invoice-no } else { w.quote-no }, str(number)),
    ..if customer != none { ((w.customer-no, str(customer)),) },
    ..if service-date != none { ((w.delivery-date, date-text(service-date)),) },
    ..info,
  )
  let payment-content = if payment == auto and kind == "invoice" {
    let lines = (
      if due != none { [#w.due: #strong(date-text(due))] },
      [#w.payee: #sender.name],
      if "iban" in sender { [IBAN: #sender.iban] },
      if "bic" in sender {
        [BIC: #sender.bic] + if "bank" in sender { [ (#sender.bank)] }
      },
      [#w.reference: #number],
    ).filter(l => l != none)
    block(breakable: false, {
      text(font: fonts.sans-strong, fill: palette.heading, w.payment)
      linebreak()
      lines.join(linebreak())
    })
  } else if payment == auto { none } else { payment }

  let subject = if kind == "invoice" { w.invoice + " " + str(number) } else {
    w.quote + " " + str(number)
  }
  letter(
    sender: sender,
    info: rows,
    subject: subject,
    lang: lang,
    ..letter-args,
    {
      if intro != none { block(below: 1.2em, intro) }
      items-table(computed, currency: currency, lang: lang)
      if kind == "quote" and valid-until != none {
        v(4mm)
        [#w.valid-until: #strong(date-text(valid-until))]
      }
      if payment-content != none {
        v(5mm)
        payment-content
      }
      if outro != none { block(above: 1.4em, outro) }
      // The computed figures, for tools that read them back with `typst query`.
      [#metadata((
        kind: kind,
        number: str(number),
        net: str(computed.net),
        vat: str(computed.vat),
        gross: str(computed.gross),
      )) <invoice-totals>]
    },
  )
}

/// A quote: an invoice with `kind: "quote"`, a validity date and no payment
/// details.
#let quote(..args) = invoice(kind: "quote", ..args)
