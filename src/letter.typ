// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD

// A business letter on A4 in the layout of DIN 5008. Form B is the default:
// its 45 mm letterhead leaves room for the mark and the sender, and it is the
// form most German business stationery uses. Form A moves the address field up
// to 27 mm and the fold marks with it. Folded at its fold marks, either form
// puts the address field behind the window of a DL or C6/5 window envelope
// (DIN 680), whose window sits 20 mm from the left and 15 mm from the bottom.

#import "theme.typ": (
  base, date as format-date, display, fonts, muted, palette, sizes, wordmark,
  words-for,
)

// Positions from the top left corner of the sheet, in millimetres, per form.
#let forms = (
  A: (
    head: 27mm,
    address-top: 27mm,
    info-top: 32mm,
    folds: (87mm, 192mm),
  ),
  B: (
    head: 45mm,
    address-top: 45mm,
    info-top: 50mm,
    folds: (105mm, 210mm),
  ),
)

// The address field is 85 mm by 45 mm, 20 mm from the left edge: 5 mm for the
// return address, 12.7 mm for the endorsement zone and 27.3 mm, six lines, for
// the address itself.
#let address-field = (
  left: 20mm,
  width: 85mm,
  height: 45mm,
  return-zone: 5mm,
  endorsement: 12.7mm,
)
#let info-field = (left: 125mm, width: 75mm)
#let margins = (left: 25mm, right: 20mm, top: 20mm, bottom: 32mm)
#let hole-mark = 148.5mm

/// The lines of the sender's address, joined by `separator`.
#let _joined(lines, separator) = (
  lines.filter(l => l != none and l != "").join(separator)
)

/// The default footer: the sender's address, contact, bank and legal details
/// in up to four columns, from what `sender` provides.
#let default-footer(sender, lang) = {
  let w = words-for(lang)
  let column(..lines) = {
    let present = lines.pos().filter(l => l != none and l != "")
    if present.len() == 0 { none } else { present.join(linebreak()) }
  }
  (
    column(strong(sender.name), ..sender.at("address", default: ())),
    column(
      ..if "phone" in sender { (w.phone + " " + sender.phone,) },
      ..if "email" in sender { (sender.email,) },
      ..if "web" in sender { (sender.web,) },
    ),
    column(
      ..if "bank" in sender { (sender.bank,) },
      ..if "iban" in sender {
        ("IBAN\u{00A0}" + sender.iban.replace(" ", "\u{00A0}"),)
      },
      ..if "bic" in sender { ("BIC " + sender.bic,) },
    ),
    column(
      ..sender.at("legal", default: ()),
      ..if "tax-id" in sender { (w.tax-id + " " + sender.tax-id,) },
      ..if "tax-no" in sender { (w.tax-no + " " + sender.tax-no,) },
    ),
  ).filter(c => c != none)
}

/// Fold and hole marks at the left edge.
#let _marks(form) = {
  for y in form.folds {
    place(top + left, dx: 4mm, dy: y, line(
      length: 4mm,
      stroke: 0.4pt + palette.muted,
    ))
  }
  place(top + left, dx: 4mm, dy: hole-mark, line(
    length: 6mm,
    stroke: 0.4pt + palette.muted,
  ))
}

/// The address field: return address, endorsements and the recipient.
#let _address(form, return-address, endorsement, recipient) = place(
  top + left,
  dx: address-field.left,
  dy: form.address-top,
  block(
    width: address-field.width,
    height: address-field.height,
    inset: (left: 5mm),
    {
      block(height: address-field.return-zone, above: 0pt, below: 0pt, {
        set align(bottom)
        if return-address != none {
          text(size: 6.5pt, fill: palette.muted, return-address)
        }
      })
      block(height: address-field.endorsement, above: 0pt, below: 0pt, {
        set align(bottom)
        if endorsement != none { text(size: sizes.small, endorsement) }
      })
      block(above: 0pt, {
        set par(leading: 0.45em, spacing: 0.45em)
        recipient
      })
    },
  ),
)

/// The information block to the right of the address field.
#let _info(form, rows) = place(
  top + left,
  dx: info-field.left,
  dy: form.info-top,
  block(width: info-field.width, {
    set text(size: sizes.small)
    grid(
      columns: (auto, 1fr),
      column-gutter: 4mm,
      row-gutter: 1.6mm,
      ..rows
        .map(((label, value)) => (text(fill: palette.muted, label), value))
        .flatten()
    )
  }),
)

/// The letterhead in the head of the first page.
#let _letterhead(form, sender, logo) = place(
  top + left,
  dx: margins.left,
  dy: 0mm,
  block(width: 210mm - margins.left - margins.right, height: form.head, {
    set align(right + horizon)
    wordmark(sender.name, logo: logo, size: if form.head > 30mm { 12mm } else {
      9mm
    })
  }),
)

/// A letter in the layout of DIN 5008.
///
/// - sender: a dictionary with `name`, `address` (an array of lines) and
///   optionally `phone`, `email`, `web`, `bank`, `iban`, `bic`, `tax-id`,
///   `tax-no` and `legal` (an array of lines such as the register entry).
/// - recipient: the address, as content or an array of lines, at most six.
/// - info: label and value pairs for the information block; the date is added
///   last unless `date` is `none`.
#let letter(
  sender: (:),
  recipient: (),
  return-address: auto,
  endorsement: none,
  info: (),
  date: auto,
  subject: none,
  salutation: none,
  closing: none,
  signature: none,
  enclosures: (),
  form: "B",
  lang: "de",
  logo: auto,
  footer: auto,
  marks: true,
  body,
) = {
  assert(form in forms, message: "form must be \"A\" or \"B\"")
  let geometry = forms.at(form)
  let w = words-for(lang)
  let date-text = if date == auto {
    format-date(datetime.today(), lang: lang)
  } else if date == none { none } else {
    format-date(date, lang: lang)
  }
  let rows = info + if date-text == none { () } else { ((w.date, date-text),) }
  let return-line = if return-address == auto {
    _joined((sender.name, ..sender.at("address", default: ())), " · ")
  } else { return-address }
  let recipient-content = if type(recipient) == array {
    assert(
      recipient.len() <= 6,
      message: "the address zone holds at most six lines",
    )
    recipient.join(linebreak())
  } else { recipient }
  let footer-columns = if footer == auto { default-footer(sender, lang) } else {
    footer
  }

  set document(
    title: if subject == none { sender.name } else { subject },
    author: sender.name,
  )
  set page(
    paper: "a4",
    margin: margins,
    background: context if here().page() == 1 {
      if marks { _marks(geometry) }
      _letterhead(geometry, sender, logo)
      _address(geometry, return-line, endorsement, recipient-content)
      _info(geometry, rows)
    } else { if marks { _marks(geometry) } },
    header: context {
      let total = counter(page).final().first()
      if here().page() > 1 {
        set align(right)
        muted[#sender.name · #w.page #counter(page).display() #w.of #total]
      }
    },
    footer: context {
      let total = counter(page).final().first()
      set text(size: 7pt, fill: palette.muted)
      set par(leading: 0.4em)
      if total > 1 and here().page() == 1 {
        align(right, [#w.page 1 #w.of #total])
        v(1mm)
      }
      line(length: 100%, stroke: 0.4pt + palette.rule)
      v(1mm)
      grid(columns: (auto,)
          * footer-columns.len(), column-gutter: 1fr, ..footer-columns)
    },
  )
  show: base.with(lang: lang)
  set par(justify: false)

  // The text starts two lines below the address field.
  v(geometry.address-top + address-field.height + 8.46mm - margins.top)
  if subject != none {
    block(below: 8.46mm, text(font: fonts.sans-strong, subject))
  }
  if salutation != none {
    block(below: 1.1em, salutation)
  }
  body
  if closing != none {
    block(above: 1.4em, breakable: false, {
      closing
      v(12mm)
      if signature != none { signature }
    })
  }
  if enclosures.len() > 0 {
    block(above: 1.6em, breakable: false, {
      text(font: fonts.sans-strong, w.enclosures)
      linebreak()
      enclosures.join(linebreak())
    })
  }
}
