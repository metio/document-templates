// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD

// Ten lines of 0.10 sum to exactly 1.00, which binary floats miss.
#import "/src/totals.typ": totals-plain

#metadata(totals-plain(
  range(10).map(_ => (description: "Dime", price: "0.10", vat: "19")),
)) <totals>
