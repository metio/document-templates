// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD

// The fictional sender every example uses. The company, its people, its
// addresses and its bank details do not exist: the domain is reserved by
// RFC 2606, and the IBAN, BIC and tax numbers are placeholders that no bank
// or tax office issues.

#let sender = (
  name: "Fernweh Werkstatt GmbH",
  address: ("Musterstraße 12", "12345 Musterstadt"),
  phone: "+49 30 0000000",
  email: "post@fernweh.example",
  web: "fernweh.example",
  bank: "Beispielbank Musterstadt",
  iban: "DE00 0000 0000 0000 0000 00",
  bic: "BEISDEXXXXX",
  tax-id: "DE000000000",
  legal: (
    "Amtsgericht Musterstadt HRB 00000",
    "Geschäftsführung: Erika Mustermann",
  ),
)
