// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD
// expect: the role of a party needs a pair (left, right) in a bilingual contract

#import "/lib.typ": contract, party
#show: contract.with(
  second-lang: "en",
  title: ("Vertrag", "Agreement"),
  parties: (party("A", role: "Partei"), party("B")),
)
