// SPDX-FileCopyrightText: The document-templates Authors
// SPDX-License-Identifier: 0BSD

// Exact money arithmetic on Typst's decimal type. A float never enters a
// computation: amounts arrive as strings, integers or decimals, and every other
// type is refused, because a float such as 0.1 is not the amount its digits
// show.

/// Converts a string, integer or decimal to a decimal and refuses anything
/// else. `what` names the value in the error message.
#let to-decimal(value, what: "amount") = {
  if type(value) == decimal { return value }
  if type(value) == int { return decimal(value) }
  if type(value) == str {
    let text = value.trim()
    assert(
      text.match(regex("^[+-]?[0-9]+(\.[0-9]+)?$")) != none,
      message: what
        + " must be written with digits and an optional decimal point, such as \"12.50\", got \""
        + value
        + "\"",
    )
    return decimal(text)
  }
  panic(
    what
      + " must be a string, an integer or a decimal, never a "
      + str(type(value))
      + "; write it as a string such as \"12.50\"",
  )
}

/// Rounds to whole cents, half away from zero, the commercial rounding German
/// invoices use.
#let cents(amount) = calc.round(to-decimal(amount), digits: 2)

/// The amount as plain ASCII with exactly two decimals and a leading "-" when
/// negative, such as "-1234.50". Golden tests compare this form.
#let plain(amount) = {
  let value = cents(amount)
  let negative = value < decimal("0")
  let digits = str(calc.abs(value))
  let parts = digits.split(".")
  let whole = parts.at(0)
  let fraction = if parts.len() > 1 { parts.at(1) } else { "" }
  fraction = (fraction + "00").slice(0, 2)
  (if negative { "-" } else { "" }) + whole + "." + fraction
}

/// Groups the digits of a non-negative whole number in threes.
#let _group(whole, separator) = {
  let out = ""
  let count = 0
  for digit in whole.clusters().rev() {
    if count > 0 and calc.rem(count, 3) == 0 { out = separator + out }
    out = digit + out
    count += 1
  }
  out
}

/// Separators and currency placement per language.
#let _styles = (
  de: (thousands: ".", decimal: ",", before: false),
  en: (thousands: ",", decimal: ".", before: true),
)

/// Formats an amount for reading, such as "1.234,50 €" in German and
/// "€1,234.50" in English. Negative amounts carry a typographic minus.
#let format(amount, currency: "€", lang: "de") = {
  let style = _styles.at(lang, default: _styles.en)
  let text = plain(amount)
  let negative = text.starts-with("-")
  if negative { text = text.slice(1) }
  let (whole, fraction) = text.split(".")
  let number = _group(whole, style.thousands) + style.decimal + fraction
  let sign = if negative { "\u{2212}" } else { "" }
  if currency == none or currency == "" {
    sign + number
  } else if style.before {
    sign + currency + number
  } else {
    sign + number + "\u{202F}" + currency
  }
}

/// Formats a quantity or rate without forcing two decimals: "2", "1,5", "0,25".
#let number(value, lang: "de") = {
  let style = _styles.at(lang, default: _styles.en)
  let text = str(calc.abs(to-decimal(value, what: "number")))
  let negative = to-decimal(value, what: "number") < decimal("0")
  let parts = text.split(".")
  let whole = _group(parts.at(0), style.thousands)
  let fraction = if parts.len() > 1 { parts.at(1).trim("0", at: end) } else {
    ""
  }
  (
    (if negative { "\u{2212}" } else { "" })
      + whole
      + (if fraction == "" { "" } else { style.decimal + fraction })
  )
}
