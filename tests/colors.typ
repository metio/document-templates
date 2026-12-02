// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD

// Compiles only when src/colors.typ holds exactly the colours of the theme's
// tokens.json, read here directly and independently of dev/gen-colors.sh.
#import "/src/colors.typ": dark, light, scale

#let tokens = (
  json("/vendor/metio-hugo-theme/assets/pages/tokens.json").color.tokens
)
#let by-name = tokens.map(t => (t.name, t.value)).to-dict()
#let resolve(value) = if value.starts-with("{") {
  resolve(by-name.at(value.slice(1, -1)))
} else { value }

#let plain = tokens.filter(t => type(t.value) == str)
#let themed = tokens.filter(t => type(t.value) == dictionary)
#assert.eq(scale.keys(), plain.map(t => t.name))
#assert.eq(light.keys(), themed.map(t => t.name))
#assert.eq(dark.keys(), themed.map(t => t.name))
#for t in plain { assert.eq(scale.at(t.name), rgb(t.value), message: t.name) }
#for t in themed {
  assert.eq(
    light.at(t.name),
    rgb(resolve(t.value.light)),
    message: t.name + " (light)",
  )
  assert.eq(
    dark.at(t.name),
    rgb(resolve(t.value.dark)),
    message: t.name + " (dark)",
  )
}
#metadata(plain.len() + 2 * themed.len()) <checked>
