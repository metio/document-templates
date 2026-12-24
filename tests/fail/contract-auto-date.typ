// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD
// expect: a contract takes no automatic date

#import "/lib.typ": contract, party
#show: contract.with(title: "T", date: auto, parties: (party("A"), party("B")))
