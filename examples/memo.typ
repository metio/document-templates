// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD

#import "/lib.typ": memo

#show: memo.with(
  to: ("Workshop team", "Purchasing"),
  from: "Erika Mustermann",
  cc: "Max Beispiel",
  date: datetime(year: 2026, month: 12, day: 2),
  subject: "Replacing compressor K-3 in January",
  organization: "Fernweh Werkstatt GmbH",
)

Compressor K-3 in Hall B failed four times this year and its pressure switch is
no longer available. We replace it in the week of 18 January 2027.

= What changes

- Hall B runs on K-4 alone for two days. Plan paint work for Hall A that week.
- Purchasing orders the replacement by 15 January; the quote is filed as
  `Q-2026-031`.

= What stays the same

The maintenance visits of the first quarter take place as planned.
