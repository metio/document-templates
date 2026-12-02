// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD
// expect: unknown key "total"

#import "/src/totals.typ": totals
#totals((
  (description: "Typed total", price: "12.50", vat: "19", total: "14.88"),
))
