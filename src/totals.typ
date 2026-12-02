// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD

// The arithmetic of an invoice or quote, apart from its layout, so tests can
// check it without rendering a page.
//
// Prices are net unit prices. Each line's net amount is quantity times unit
// price, rounded to cents. The VAT of each rate is computed once, on the sum of
// the net amounts at that rate, and rounded to cents, as § 14 (4) No. 8 UStG
// lets an invoice state it per rate. The gross amount is the net total plus the
// VAT of every rate, so the printed figures always add up.

#import "money.typ": cents, number, plain, to-decimal

/// Checks one line item and returns it with decimals in place of its inputs
/// and its net amount under `net`.
#let check-line(item, index) = {
  let where = "line item " + str(index + 1)
  assert(type(item) == dictionary, message: where + " must be a dictionary")
  for key in item.keys() {
    assert(
      key in ("description", "quantity", "unit", "price", "vat", "note"),
      message: where + " has the unknown key \"" + key + "\"",
    )
  }
  assert("description" in item, message: where + " needs a description")
  assert("price" in item, message: where + " needs a price")
  assert(
    "vat" in item,
    message: where + " needs a vat rate in percent, such as \"19\"",
  )
  let quantity = to-decimal(
    item.at("quantity", default: 1),
    what: where + " quantity",
  )
  let price = to-decimal(item.price, what: where + " price")
  let vat = to-decimal(item.vat, what: where + " vat")
  assert(
    vat >= decimal("0") and vat < decimal("100"),
    message: where + " vat must be a percentage from 0 to below 100",
  )
  (
    description: item.description,
    quantity: quantity,
    unit: item.at("unit", default: none),
    price: price,
    vat: vat,
    note: item.at("note", default: none),
    net: cents(quantity * price),
  )
}

/// The totals of a list of line items: the checked `lines`, one entry per VAT
/// rate in `rates` (rate, net, vat), and `net`, `vat` and `gross`, all as
/// decimals rounded to cents.
#let totals(items) = {
  assert(
    type(items) == array and items.len() > 0,
    message: "items must be a non-empty array of line items",
  )
  let lines = items.enumerate().map(((index, item)) => check-line(item, index))
  let rates = lines.map(l => l.vat).dedup().sorted()
  let groups = rates.map(rate => {
    let net = lines.filter(l => l.vat == rate).map(l => l.net).sum()
    (rate: rate, net: net, vat: cents(net * rate / decimal("100")))
  })
  let net = groups.map(g => g.net).sum()
  let vat = groups.map(g => g.vat).sum()
  (lines: lines, rates: groups, net: net, vat: vat, gross: net + vat)
}

/// The totals as plain strings, the form golden tests compare.
#let totals-plain(items) = {
  let t = totals(items)
  (
    lines: t.lines.map(l => plain(l.net)),
    rates: t.rates.map(g => (
      rate: number(g.rate, lang: "en"),
      net: plain(g.net),
      vat: plain(g.vat),
    )),
    net: plain(t.net),
    vat: plain(t.vat),
    gross: plain(t.gross),
  )
}
