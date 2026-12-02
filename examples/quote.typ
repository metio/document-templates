// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD

#import "/lib.typ": quote
#import "sender.typ": sender

#quote(
  lang: "en",
  sender: sender,
  recipient: (
    "Sample Works Ltd",
    "Attn. Jane Example",
    "1 Test Lane",
    "Exampleton EX1 2YZ",
    "United Kingdom",
  ),
  number: "Q-2026-031",
  date: datetime(year: 2026, month: 12, day: 2),
  valid-until: datetime(year: 2027, month: 1, day: 31),
  salutation: [Dear Ms Example,],
  intro: [thank you for your enquiry. We are pleased to quote as follows:],
  items: (
    (
      description: "Workshop safety audit",
      quantity: "1.5",
      unit: "days",
      price: "960.00",
      vat: "19",
    ),
    (
      description: "Audit report, printed and bound",
      quantity: "2",
      unit: "pcs",
      price: "18.75",
      vat: "19",
    ),
    (description: "Travel, flat rate", price: "240.00", vat: "19"),
  ),
  outro: [We look forward to working with you.],
  closing: [Kind regards],
  signature: [Erika Mustermann],
)
