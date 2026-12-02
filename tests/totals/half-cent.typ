// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD

// Quantities and VAT that land on half a cent round away from zero.
#import "/src/totals.typ": totals-plain

#metadata(totals-plain((
  (description: "Half a cent up", quantity: "0.5", price: "0.05", vat: "19"),
  (
    description: "Fractional quantity",
    quantity: "1.333",
    price: "15.00",
    vat: "19",
  ),
  (description: "VAT on half a cent", price: "0.50", vat: "7"),
))) <totals>
