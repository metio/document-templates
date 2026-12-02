// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD
// expect: never a float

#import "/src/totals.typ": totals
#totals(((description: "Float", quantity: 1.5, price: "12.50", vat: "19"),))
