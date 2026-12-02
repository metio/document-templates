// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD

// Two VAT rates, each rounded once on its own net sum.
#import "/src/totals.typ": totals-plain

#metadata(totals-plain((
  (description: "Labour", quantity: "4", price: "86.50", vat: "19"),
  (description: "Filters", quantity: "3", price: "24.90", vat: "19"),
  (description: "Travel", price: "45.00", vat: "19"),
  (description: "Book", quantity: "2", price: "38.32", vat: "7"),
))) <totals>
