// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD
// expect: never a float

#import "/src/totals.typ": totals
#totals(((description: "Float", price: 12.5, vat: "19"),))
