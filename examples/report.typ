// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD

#import "/lib.typ": callout, report

#show: report.with(
  title: "Workshop Equipment Review 2026",
  subtitle: "Condition, failures and the maintenance plan for 2027",
  authors: ("Erika Mustermann", "Max Beispiel"),
  organization: "Fernweh Werkstatt GmbH",
  date: datetime(year: 2026, month: 12, day: 2),
)

= Summary

Every lifting platform passed its annual inspection, while two of the five
compressors failed at least once in 2026. Replacing the oldest compressor
before the second quarter of 2027 removes most of the downtime recorded this
year. @failures lists the failures by machine, and @plan the visits proposed
for 2027.

#callout(kind: "warn", title: "Action needed")[
  Compressor K-3 is past its rated service life. Order its replacement by the
  end of January 2027.
]

= Condition of the equipment

== Lifting platforms

All four platforms passed the inspection under DGUV Regel 100-500. The wear of
the support arms stays within the manufacturer's limits.

== Compressors <compressors>

#figure(
  table(
    columns: (auto, 1fr, auto, auto),
    align: (left, left, right, right),
    table.header[Machine][Location][Failures][Downtime (h)],
    [K-1], [Hall A], [0], [0],
    [K-2], [Hall A], [1], [6],
    [K-3], [Hall B], [4], [31],
    [K-4], [Hall B], [0], [0],
    [K-5], [Paint shop], [0], [0],
  ),
  caption: [Compressor failures in 2026],
) <failures>

The failures of K-3 all trace back to its pressure switch, which the
manufacturer no longer supplies.

= Maintenance plan <plan>

The plan below is generated from the inventory with a short script. It
schedules each machine in the quarter after its last inspection.

#figure(
  ```python
  from datetime import date

  def next_visit(last: date) -> date:
      quarter = (last.month - 1) // 3 + 1
      year, quarter = (last.year + 1, 1) if quarter == 4 else (last.year, quarter + 1)
      return date(year, 3 * quarter - 2, 1)
  ```,
  caption: [The rule that schedules the next visit],
)

Running the rule for the inventory of `inventory.csv` gives four visits, one
per quarter.

= Marks of the projects

Reports may carry the marks of the projects they describe. @mark shows the
mark of Jsonnet-as-a-Service as an example of a vector figure.

#figure(
  image("assets/jaas-logo.svg", width: 22mm),
  caption: [The mark of Jsonnet-as-a-Service, drawn in the pages design],
) <mark>
