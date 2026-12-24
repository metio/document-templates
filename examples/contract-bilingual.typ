// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD

#import "/lib.typ": annex, bi, contract, indented, party, sub-items

#show: contract.with(
  lang: "de",
  second-lang: "en",
  draft: true,
  number-width: 11mm,
  title: ("Werkstattvertrag", "Workshop Agreement"),
  date: datetime(year: 2026, month: 12, day: 2),
  parties: (
    party(
      "Fernweh Werkstatt GmbH",
      address: ("Musterstraße 12", "12345 Musterstadt"),
      represented-by: (
        "vertreten durch die Geschäftsführerin Erika Mustermann",
        "represented by its managing director Erika Mustermann",
      ),
      role: ("Auftragnehmerin", "the Contractor"),
      place: "Musterstadt",
    ),
    party(
      "Probehaus AG",
      address: ("Am Testfeld 7", "54321 Probstadt"),
      represented-by: (
        "vertreten durch das Vorstandsmitglied Max Beispiel",
        "represented by its executive board member Max Beispiel",
      ),
      role: ("Auftraggeberin", "the Client"),
      place: "Probstadt",
    ),
  ),
  preamble: (
    [Die Auftraggeberin betreibt in Probstadt eine Lehrwerkstatt. Die Parteien regeln mit diesem Vertrag, wie die Auftragnehmerin deren Maschinen wartet. Maßgeblich ist der deutsche Text; der englische ist eine Übersetzung.],
    [The Client runs a training workshop in Probstadt. With this agreement the parties settle how the Contractor services its machines. The German text is binding; the English text is a translation.],
  ),
  annexes: (
    annex(label: <machines>, ("Maschinen", "Machines"))[
      #table(
        columns: (auto, 1fr, auto, auto),
        [Nr. · No.],
        [Maschine · Machine],
        [Seriennummer · Serial number],
        [Baujahr · Year],

        [1], [Bandsäge BS-400 · Band saw BS-400], [FW-24-0117], [2024],
        [2],
        [Säulenbohrmaschine SB-32 · Column drill SB-32],
        [FW-24-0168],
        [2024],
      )
    ],
    annex(label: <prices>, ("Preise", "Prices"))[
      #table(
        columns: (1fr, auto),
        [Leistung · Service], [EUR],
        [Wartungsbesuch · Maintenance visit], [1.240,00],
        [Stunde außerhalb der Wartung · Hour outside maintenance], [96,00],
      )
    ],
  ),
)

= #bi[Gegenstand][Subject] <subject>

== #bi[Die Auftragnehmerin wartet die Maschinen nach @machines.][The Contractor services the machines listed in @machines.] <scope>

== #bi[Reparaturen über @scope hinaus bedürfen eines gesonderten Auftrags.][Repairs beyond @scope need a separate order.]

= #bi[Besuche][Visits]

== #bi[Während eines Besuchs][During a visit the Client] <duties>
#sub-items(
  (
    [gewährt die Auftraggeberin Zugang zu den Maschinen,],
    [grants access to the machines,],
  ),
  ([benennt sie eine Ansprechperson und], [names a contact person, and]),
  (
    [schaltet sie die Maschinen vorher ab.],
    [switches the machines off beforehand.],
  ),
)
#indented[Verletzt sie eine dieser Pflichten, darf die Auftragnehmerin den Besuch verschieben.][If the Client breaches one of these duties, the Contractor may postpone the visit.]

= #bi[Vergütung][Fees]

== #bi[Die Preise ergeben sich aus @prices.][The prices follow from @prices.] <fees>

= #bi[Abnahme][Acceptance]

== #bi[Die Auftraggeberin bestätigt jeden Besuch in Textform.][The Client confirms each visit in text form.]

= #bi[Haftung][Liability]

== #bi[Für Vorsatz und grobe Fahrlässigkeit haftet die Auftragnehmerin unbeschränkt.][The Contractor is liable without limitation for intent and gross negligence.]

= #bi[Versicherung][Insurance]

== #bi[Die Auftragnehmerin unterhält eine Betriebshaftpflichtversicherung.][The Contractor maintains business liability insurance.]

= #bi[Vertraulichkeit][Confidentiality]

== #bi[Die Parteien behandeln Betriebsgeheimnisse der anderen vertraulich.][Each party keeps the other's trade secrets confidential.]

= #bi[Datenschutz][Data protection]

== #bi[Personenbezogene Daten verarbeitet die Auftragnehmerin nur nach Weisung.][The Contractor processes personal data only on instruction.]

= #bi[Laufzeit][Term]

== #bi[Der Vertrag läuft ein Jahr und verlängert sich jeweils um ein Jahr.][The agreement runs for one year and renews by one year at a time.]

= #bi[Schlussbestimmungen][Final provisions]

== #bi[Änderungen bedürfen der Textform.][Amendments require text form.] <amendments>

== #bi[Die Pflichten nach @duties gelten auch für Besuche nach @fees.][The duties under @duties also apply to visits under @fees.]
