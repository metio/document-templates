// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD

// A credit line with a negative price reduces net and VAT; amounts in the
// millions keep every cent, and integers and decimals are accepted as well as
// strings.
#import "/src/totals.typ": totals-plain

#metadata(totals-plain((
  (description: "Machine", quantity: 3, price: "1234567.89", vat: "19"),
  (description: "Trade-in credit", price: "-25000.00", vat: "19"),
  (
    description: "Exempt training",
    quantity: decimal("2"),
    price: decimal("99.99"),
    vat: 0,
  ),
))) <totals>
