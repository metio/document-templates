// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD

#import "/lib.typ": annex, contract, indented, party, sub-items

#show: contract.with(
  lang: "en",
  title: "Maintenance Agreement",
  date: datetime(year: 2026, month: 12, day: 2),
  place: "Musterstadt",
  parties: (
    party(
      "Fernweh Werkstatt GmbH",
      address: ("Musterstraße 12", "12345 Musterstadt", "Germany"),
      represented-by: "represented by its managing director Erika Mustermann",
      role: "the Contractor",
      date: datetime(year: 2026, month: 12, day: 2),
    ),
    party(
      "Probehaus AG",
      address: ("Am Testfeld 7", "54321 Probstadt", "Germany"),
      represented-by: "represented by its executive board member Max Beispiel",
      role: "the Client",
      place: "Probstadt",
      date: datetime(year: 2026, month: 12, day: 4),
    ),
  ),
  preamble: [
    The Client runs a training workshop in Probstadt whose machines the Contractor supplied in 2024. The parties want the machines serviced on a fixed schedule and agree as follows.
  ],
  annexes: (
    annex(label: <equipment>)[Equipment][
      #table(
        columns: (auto, 1fr, auto, auto),
        [No.], [Machine], [Serial number], [Year],
        [1], [Band saw BS-400], [FW-24-0117], [2024],
        [2], [Column drill SB-32], [FW-24-0168], [2024],
        [3], [Belt grinder BG-150], [FW-24-0203], [2024],
      )
    ],
  ),
)

= Subject of the agreement <subject>

== The Contractor maintains the workshop equipment listed in @equipment at the Client's site in Probstadt. <scope>

== Repairs beyond the maintenance described in @scope need a separate order in text form. <repairs>

= Maintenance visits <visits>

== The Contractor visits the site once per calendar quarter. The parties agree each date at least four weeks in advance.

== During the agreed visit the Client <access>
#sub-items(
  [grants access to the equipment,],
  [names a contact person on site, and],
  [switches off and secures the machines named in @equipment before the visit starts.],
)
#indented[The Contractor may postpone a visit when one of these duties is not met.]

== A visit the Client cancels less than five working days before its date is charged as set out in @fees. <cancellation>

= Fees and payment <fees>

== Each visit is charged at a flat rate of EUR 1,240.00 plus statutory VAT. <rate>

== Parts and consumables are charged at the prices of the Contractor's price list in force on the day of the visit.

== Invoices are payable within 14 days of receipt without deduction. Cancellations under @cancellation are charged at half the rate of @rate.

= Liability <liability>

== The Contractor is liable without limitation for intent and gross negligence and for injury to life, body or health.

== For slight negligence the Contractor is liable only for the breach of an essential contractual obligation, limited to the damage typical and foreseeable when the agreement was made. Repairs ordered under @repairs are covered by the same rules.

= Term and termination <term>

== The agreement starts on 1 January 2027 and runs for one year. It renews by one year at a time unless either party terminates it with three months' notice to the end of a term.

== The right of either party to terminate for good cause remains unaffected, in particular when the Client repeatedly refuses access under @access.

= Final provisions

== Changes and additions to this agreement need text form. This applies to a waiver of the text form requirement as well.

== Should a provision of this agreement be invalid, the remaining provisions stay in force. The parties will replace the invalid provision with a valid one that comes closest to its economic purpose.

== The agreement is governed by the law of the Federal Republic of Germany. Place of jurisdiction is Musterstadt.
