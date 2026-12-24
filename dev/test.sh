#!/usr/bin/env sh
# SPDX-FileCopyrightText: The document-templates Authors
# SPDX-License-Identifier: 0BSD
#
# The test gate: the generated colours, the invoice arithmetic, the layout of
# a bilingual contract, the inputs the templates must refuse, every example,
# and page 1 of every example against its reference image. PDFs land in build/.
#
# Usage: dev/test.sh [--update]
#   --update  rewrites the golden totals and the reference images instead of
#             comparing against them; review the diff before committing it.
set -eu

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "${root}"
update=false
[ "${1:-}" = "--update" ] && update=true

typst_flags="--root . --font-path fonts --ignore-system-fonts --ignore-embedded-fonts"
failures=0
fail() {
  echo "[FAIL] $*" >&2
  failures=$((failures + 1))
}

mkdir -p build/visual

echo "--- colours"
dev/gen-colors.sh --check || fail "src/colors.typ is out of date"
# shellcheck disable=SC2086
if checked="$(typst eval 'query(<checked>).first().value' --in tests/colors.typ ${typst_flags})"; then
  echo "[OK] tests/colors.typ: ${checked} colours match tokens.json"
else
  fail "tests/colors.typ"
fi

echo "--- invoice arithmetic"
for test in tests/totals/*.typ; do
  golden="${test%.typ}.json"
  # shellcheck disable=SC2086
  if ! actual="$(typst eval 'query(<totals>).first().value' --in "${test}" --pretty ${typst_flags})"; then
    fail "${test} does not compile"
    continue
  fi
  if [ "${update}" = true ]; then
    printf '%s\n' "${actual}" > "${golden}"
    echo "[UPDATED] ${golden}"
  elif printf '%s\n' "${actual}" | cmp -s - "${golden}"; then
    echo "[OK] ${test}"
  else
    printf '%s\n' "${actual}" | diff -u "${golden}" - >&2 || true
    fail "${test} differs from ${golden}"
  fi
done

echo "--- contract layout"
for test in tests/contract/*.typ; do
  # shellcheck disable=SC2086
  if checked="$(typst eval 'query(<checked>).first().value' --in "${test}" ${typst_flags})"; then
    echo "[OK] ${test}: ${checked}"
  else
    fail "${test}"
  fi
done

echo "--- refused inputs"
for test in tests/fail/*.typ; do
  expected="$(sed -n 's|^// expect: ||p' "${test}")"
  # shellcheck disable=SC2086
  if output="$(typst eval 'none' --in "${test}" ${typst_flags} 2>&1)"; then
    fail "${test} compiled, but must fail with: ${expected}"
  elif printf '%s' "${output}" | grep -qF -- "${expected}"; then
    echo "[OK] ${test}"
  else
    printf '%s\n' "${output}" >&2
    fail "${test} failed without: ${expected}"
  fi
done

echo "--- examples"
for example in examples/*.typ; do
  name="$(basename "${example}" .typ)"
  [ "${name}" = sender ] && continue
  # shellcheck disable=SC2086
  if typst compile ${typst_flags} --creation-timestamp 0 "${example}" "build/${name}.pdf"; then
    echo "[OK] build/${name}.pdf"
  else
    fail "${example} does not compile"
    continue
  fi
  # shellcheck disable=SC2086
  typst compile ${typst_flags} --pages 1 --ppi 40 "${example}" "build/visual/${name}.png"
  reference="tests/visual/${name}.png"
  if [ "${update}" = true ]; then
    cp "build/visual/${name}.png" "${reference}"
    echo "[UPDATED] ${reference}"
  elif cmp -s "build/visual/${name}.png" "${reference}"; then
    echo "[OK] page 1 of ${name} matches ${reference}"
  else
    fail "page 1 of ${name} differs from ${reference}; compare build/visual/${name}.png and run dev/test.sh --update if the change is intended"
  fi
done

if [ "${failures}" -gt 0 ]; then
  echo "${failures} check(s) failed" >&2
  exit 1
fi
echo "all checks passed"
