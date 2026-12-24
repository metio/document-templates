// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD
// expect: title takes a pair (left, right) only in a bilingual contract

#import "/lib.typ": contract, party
#show: contract.with(
  title: ("Vertrag", "Agreement"),
  parties: (party("A"), party("B")),
)
