<!--
SPDX-FileCopyrightText: The document-templates Authors
SPDX-License-Identifier: 0BSD
-->

# document-templates

Typst templates for metio's business documents, set in the pages design of [metio-hugo-theme](https://github.com/metio/metio-hugo-theme):

| Template | What it makes | Example |
| --- | --- | --- |
| `letter` | A business letter in the DIN 5008 layout, Form B or Form A, whose address field fits a DL or C6/5 window envelope | [`examples/letter.typ`](examples/letter.typ) |
| `invoice` | An invoice with line items, net, VAT per rate and gross, the due date and the payment details | [`examples/invoice.typ`](examples/invoice.typ) |
| `quote` | The same with a validity date and without payment details | [`examples/quote.typ`](examples/quote.typ) |
| `contract` | A contract with its parties, a preamble, numbered clauses and sub-clauses that cite each other, a signature block and annexes, in one language or two side by side | [`examples/contract.typ`](examples/contract.typ), [`examples/contract-bilingual.typ`](examples/contract-bilingual.typ) |
| `report` | A report with a title page, a table of contents, numbered headings, code, tables and figures | [`examples/report.typ`](examples/report.typ) |
| `memo` | A short internal memo with a header block | [`examples/memo.typ`](examples/memo.typ) |

The merge queue compiles the examples of every change, and the `examples` artifact of its Verify run holds the PDFs. `breto run test` writes the same PDFs to `build/`. The examples use a fictional company: its addresses, IBAN and tax numbers are placeholders.

## Using the templates

The templates need Typst 0.15.1 or later and the fonts in [`fonts/`](fonts). Pass that directory with `--font-path`. With `--ignore-system-fonts` the output does not depend on the fonts of the machine that compiles it:

```sh
typst compile --font-path fonts --ignore-system-fonts letter.typ
```

### From a path

A repository that keeps its documents next to their sources can add this repository as a git submodule, which Renovate keeps current like the theme submodules of the metio websites, and import the templates by path. The project root has to contain the submodule:

```typ
#import "/vendor/document-templates/lib.typ": letter
```

```sh
typst compile --root . --font-path vendor/document-templates/fonts --ignore-system-fonts letters/offer.typ
```

### As a local package

`dev/install-package.sh` copies the templates into Typst's local package directory as `@local/metio-documents` with the version in [`typst.toml`](typst.toml). Pass a directory to install somewhere else and give that directory to Typst with `--package-path`:

```sh
dev/install-package.sh
typst compile --font-path ~/git/github.com/metio/document-templates/fonts --ignore-system-fonts invoice.typ
```

```typ
#import "@local/metio-documents:0.1.0": invoice
```

A Typst package cannot carry fonts, so the font path is needed either way.

## Letters

```typ
#import "/lib.typ": letter

#show: letter.with(
  sender: (
    name: "Example GmbH",
    address: ("Musterstraße 12", "12345 Musterstadt"),
    phone: "+49 30 0000000",
    email: "post@example.org",
    bank: "Example Bank",
    iban: "DE00 0000 0000 0000 0000 00",
    bic: "EXAMPLEXXXX",
    tax-id: "DE000000000",
    legal: ("Amtsgericht Musterstadt HRB 00000",),
  ),
  recipient: ("Probehaus AG", "Am Testfeld 7", "54321 Probstadt"),
  info: (("Ihr Zeichen", "mb-0815"), ("Unser Zeichen", "em")),
  date: datetime(year: 2026, month: 12, day: 2),
  subject: "Wartung im ersten Quartal",
  salutation: [Sehr geehrte Damen und Herren,],
  closing: [Mit freundlichen Grüßen],
  signature: [Erika Mustermann],
)

The text of the letter.
```

`form: "A"` selects Form A, whose address field starts at 27 mm instead of 45 mm. Fold marks and the hole mark are printed at the left edge; `marks: false` leaves them out. `logo` takes any content, such as `image("mark.svg")`, in place of the drawn tile; `none` leaves only the name. The footer lists the sender's address, contact, bank and legal details from `sender`, and `footer` replaces it with your own columns. `lang: "en"` switches the labels to English.

## Invoices and quotes

Line items carry their amounts as strings, integers or decimals, never as floats, and the template refuses a float with an error. Each line's net amount, the VAT of each rate, the net total and the gross amount are computed from the items with Typst's `decimal` type:

```typ
#import "/lib.typ": invoice

#invoice(
  sender: sender, // the dictionary from the letter above
  recipient: ("Probehaus AG", "Am Testfeld 7", "54321 Probstadt"),
  number: "2026-0142",
  service-date: "November 2026",
  due: datetime(year: 2026, month: 12, day: 16),
  items: (
    (description: "Wartung", quantity: "4", unit: "Std.", price: "86.50", vat: "19"),
    (description: "Fachbuch", quantity: "2", price: "38.32", vat: "7"),
  ),
)
```

Prices are net unit prices. A line's net amount is quantity times price, rounded to cents half away from zero. The VAT of a rate is computed once on the sum of the net amounts at that rate and rounded to cents, and the gross amount is the net total plus the VAT of every rate, so the printed figures add up. `quote(...)` takes the same arguments plus `valid-until`. `totals(items)` returns the same figures as decimals for use outside the template, and the rendered document carries them as `<invoice-totals>` metadata:

```sh
typst eval 'query(<invoice-totals>).first().value' --in examples/invoice.typ --root . --font-path fonts
```

## Contracts

Level-1 headings are clauses and level-2 headings sub-clauses. A label on either makes it citable, and `@label` prints "§ 3.2" in German and "Section 3.2" in English. See [`examples/contract.typ`](examples/contract.typ).

| Parameter or helper | What it does |
| --- | --- |
| `preamble: […]` | Sets a preamble or recitals under the heading "Präambel" or "Preamble" before the first clause. |
| `annexes: (annex(label: <rights>)[Title][…], …)` | Sets each annex on a page of its own after the signature block. `@rights` prints "Anlage 1" or "Annex 1". Tables keep the columns they are given and take the table style of the template. |
| `party(…, place: …, date: …)` | Prints the place and date of that party above its signature line. Each line of `address` is set on its own line. |
| `date:` | A datetime or text below the title. There is no automatic date: today's date would change with every build, and the same source would no longer give the same PDF. |
| `number-width: 11mm` | The column the sub-clause numbers hang in. The default of 9 mm fits "9.9"; from clause 10 on, use 11 mm. |
| `justify: false` | Sets paragraphs ragged-right. The default justifies one language and sets two languages ragged-right. |
| `draft: true` | Prints "ENTWURF" or "DRAFT" across every page; a text replaces the word. |
| `sub-items[…][…]` | A lettered list inside a sub-clause, indented to its text. |
| `indented[…]` | Text below a sub-clause, indented to its text. |

With `second-lang: "en"` a contract is bilingual: the language of `lang` on the left, English on the right, row by row in one PDF. The title, the preamble, the roles of the parties and the annex titles then take a pair `("…", "…")`, a clause or sub-clause is `== #bi[…][…]`, and `sub-items` and `indented` take one item per language. Clause citations keep the form of the printed numbers in both columns; annex citations follow the language of the column. See [`examples/contract-bilingual.typ`](examples/contract-bilingual.typ).

## Reports and memos

`report` opens with a title page and a table of contents. Figures, tables and listings get numbered captions in the pages design, and `callout(kind: "warn", title: …)[…]` draws a callout in the status colours (`info`, `ok`, `warn`, `bad`). `memo` is the short form with a header block and unnumbered headings.

## Colours and print

[`src/colors.typ`](src/colors.typ) is generated from `assets/pages/tokens.json` of the theme, which this repository holds as the submodule `vendor/metio-hugo-theme`. After a change to the tokens, run `dev/gen-colors.sh`. The tests fail while the file and the tokens disagree.

[`src/theme.typ`](src/theme.typ) maps the tokens to paper. The page has no ground colour, body text is grey-900 and muted text grey-600, both darker than on screen so that small type prints solid, hairlines are grey-300, and code blocks sit on grey-050 with a navy rule instead of the screen's navy field. Peach appears only on navy, in the mark and on the report's title band.

## Development

The toolchain comes from breto: `.breto.edn` names the `@typst` group of [metio/toolchains](https://github.com/metio/toolchains), which pins typst and typstyle and locks their downloads, and `@lint`. Clone with `--recurse-submodules`, or run `git submodule update --init`, then:

| Command | What it does |
| --- | --- |
| `breto run test` | Checks the colours against the tokens, the invoice arithmetic against the golden files in `tests/totals/`, the layout of a bilingual contract in `tests/contract/`, the inputs the templates refuse in `tests/fail/`, compiles every example into `build/` and compares page 1 of each with its reference image in `tests/visual/`. |
| `dev/test.sh --update` | Writes the golden files and reference images anew. Review the diff before committing it. |
| `breto run fmt` | Formats the Typst sources with typstyle. |
| `breto run ci-typst` | The formatting check and the tests, as CI runs them. |
| `breto run ci-lint` | The shared lints. |
| `dev/gen-colors.sh` | Writes `src/colors.typ` from the theme's tokens. |
| `dev/fetch-fonts.sh` | Downloads the fonts again from their pinned upstream sources and checks them against `fonts/SHA256SUMS`. |

The reference images are rendered at 40 ppi and compared byte for byte, so a new Typst release or a font change needs `dev/test.sh --update` and a look at the images.

## License

The templates are [0BSD](LICENSES/0BSD.txt). The fonts in `fonts/` are under the [SIL Open Font License 1.1](LICENSES/OFL-1.1.txt): Jost by the Jost Project Authors, IBM Plex Sans by IBM and JetBrains Mono by the JetBrains Mono Project Authors.
