// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD

// The layout of a bilingual contract with ten clauses, checked through
// introspection: the sub-clause text starts after the number column, the
// widest number fits in it, the annexes follow the signature block on pages of
// their own and are cited in the language of the citing text.

#import "/lib.typ": annex, bi, contract, indented, party, sub-items

#let width = 11mm
#let margin = 25mm

#show: contract.with(
  lang: "de",
  second-lang: "en",
  number-width: width,
  title: ("Vertrag", "Agreement"),
  parties: (party("A", role: ("Partei", "Party")), party("B")),
  annexes: (
    annex(label: <one>, ("Eins", "One"))[#table(
      columns: (30mm, 1fr),
      [a], [b],
    )],
    annex(label: <two>, ("Zwei", "Two"))[x],
  ),
)

#for n in range(1, 11) [
  = #bi[Klausel #n][Clause #n]
  == #bi[#context [#metadata(here().position()) <text-start>]Text][Text]
]

== #bi[Siehe @one.][See @two.] <cites>

#context {
  let starts = query(<text-start>)
  assert.eq(starts.len(), 10)
  for s in starts {
    assert(
      calc.abs((s.value.x - margin - width).to-absolute()) < 0.1pt,
      message: "sub-clause text starts at " + repr(s.value.x),
    )
  }
  let widest = measure(text(size: 10pt, "10.1"))
  assert(widest.width < width - 1.5mm, message: "10.1 does not fit")
  let annexes = query(figure.where(kind: "annex"))
  assert.eq(annexes.len(), 2)
  let last-clause = query(heading).last().location().page()
  assert(annexes.first().location().page() > last-clause)
  assert(annexes.last().location().page() > annexes.first().location().page())
  [#metadata((
    annexes: annexes.len(),
    first-annex-page: annexes.first().location().page(),
    text-start: repr(starts.first().value.x),
  )) <checked>]
}
