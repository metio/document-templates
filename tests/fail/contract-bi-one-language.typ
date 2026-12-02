// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD
// expect: bi needs a bilingual contract

#import "/lib.typ": bi, contract, party
#show: contract.with(title: "T", parties: (party("A"), party("B")))
= #bi[Gegenstand][Subject]
