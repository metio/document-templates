// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD

#import "/lib.typ": letter
#import "sender.typ": sender

#show: letter.with(
  sender: sender,
  recipient: (
    "Probehaus AG",
    "Abteilung Einkauf",
    "Herrn Max Beispiel",
    "Am Testfeld 7",
    "54321 Probstadt",
  ),
  info: (
    ("Ihr Zeichen", "mb-0815"),
    ("Unser Zeichen", "em"),
    ("Ansprechpartner", "Erika Mustermann"),
    ("Telefon", "+49 30 0000000-12"),
    ("E-Mail", "erika@fernweh.example"),
  ),
  date: datetime(year: 2026, month: 12, day: 2),
  subject: "Wartung Ihrer Werkstattanlagen im ersten Quartal 2027",
  salutation: [Sehr geehrter Herr Beispiel,],
  closing: [Mit freundlichen Grüßen],
  signature: [Erika Mustermann \ Geschäftsführerin],
  enclosures: ("Wartungsplan Q1 2027", "Preisliste 2027"),
)

vielen Dank für Ihre Anfrage vom 25. November 2026. Gern übernehmen wir die
Wartung Ihrer Werkstattanlagen auch im kommenden Jahr. Für das erste Quartal
schlagen wir drei Termine vor, die Ihre Fertigung möglichst wenig stören:

- Montag, 11. Januar 2027: Hebebühnen und Druckluftanlage
- Mittwoch, 10. Februar 2027: Absauganlage und Brandschutztüren
- Freitag, 12. März 2027: Prüfung der ortsveränderlichen Geräte

Die Arbeiten beginnen jeweils um 7 Uhr und sind bis 12 Uhr abgeschlossen. Den
ausführlichen Wartungsplan und die Preise für 2027 finden Sie in den Anlagen.

Bitte bestätigen Sie uns die Termine bis zum 18. Dezember 2026, damit wir die
Ersatzteile rechtzeitig bestellen können. Für Rückfragen erreichen Sie mich
unter der oben genannten Rufnummer.
