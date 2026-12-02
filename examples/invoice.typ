// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD

#import "/lib.typ": invoice
#import "sender.typ": sender

#invoice(
  sender: sender,
  recipient: (
    "Probehaus AG",
    "Buchhaltung",
    "Am Testfeld 7",
    "54321 Probstadt",
  ),
  number: "2026-0142",
  customer: "K-1007",
  date: datetime(year: 2026, month: 12, day: 2),
  service-date: "November 2026",
  due: datetime(year: 2026, month: 12, day: 16),
  salutation: [Sehr geehrte Damen und Herren,],
  intro: [für die im November 2026 erbrachten Leistungen berechnen wir:],
  items: (
    (
      description: "Wartung Hebebühnen",
      quantity: "4",
      unit: "Std.",
      price: "86.50",
      vat: "19",
    ),
    (
      description: "Druckluftfilter, Satz",
      quantity: "3",
      unit: "Stk.",
      price: "24.90",
      vat: "19",
    ),
    (
      description: "Anfahrt Probstadt",
      price: "45.00",
      vat: "19",
      note: "Pauschale je Einsatz",
    ),
    (
      description: "Fachbuch „Werkstattsicherheit“",
      quantity: "2",
      unit: "Stk.",
      price: "38.32",
      vat: "7",
    ),
  ),
  outro: [Vielen Dank für Ihren Auftrag.],
  closing: [Mit freundlichen Grüßen],
  signature: [Erika Mustermann],
)
