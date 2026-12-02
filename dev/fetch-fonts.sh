#!/usr/bin/env sh
# SPDX-FileCopyrightText: The document-templates Authors
# SPDX-License-Identifier: 0BSD
#
# Downloads the fonts in fonts/ again from their pinned upstream sources and
# checks them against fonts/SHA256SUMS. The theme ships only web subsets, so
# the full fonts come from the upstream projects:
#
#   Jost           indestructible-type/Jost at commit 35f141c, fonts/otf/
#   IBM Plex Sans  IBM/plex release @ibm/plex-sans@1.3.6, ibm-plex-sans.zip,
#                  whose GitHub digest is sha256:a52bd405…6a5de1
#   JetBrains Mono JetBrains/JetBrainsMono tag v2.304 (commit cd5227b),
#                  fonts/ttf/
#
# Usage: dev/fetch-fonts.sh [DIR]   (downloads into DIR, a new temporary
#                                    directory by default, and never into fonts/)
set -eu

root="$(cd "$(dirname "$0")/.." && pwd)"
work="${1:-$(mktemp -d)}"
mkdir -p "${work}/jost" "${work}/ibm-plex-sans" "${work}/jetbrains-mono"

jost=https://raw.githubusercontent.com/indestructible-type/Jost/35f141c970538f1ed0f235789c19156b3ce2a762
curl -sSfL -o "${work}/jost/Jost-300-Light.otf" "${jost}/fonts/otf/Jost-300-Light.otf"
curl -sSfL -o "${work}/jost/Jost-500-Medium.otf" "${jost}/fonts/otf/Jost-500-Medium.otf"
curl -sSfL -o "${work}/jost/OFL.txt" "${jost}/OFL.txt"

plex_zip="${work}/ibm-plex-sans.zip"
curl -sSfL -o "${plex_zip}" "https://github.com/IBM/plex/releases/download/%40ibm%2Fplex-sans%401.3.6/ibm-plex-sans.zip"
echo "a52bd405930040a6bfdb5c8aff67f1b7205538999986e2186d8f8895ca6a5de1  ${plex_zip}" | sha256sum -c -
for cut in Regular Italic SemiBold SemiBoldItalic; do
  unzip -p "${plex_zip}" "ibm-plex-sans/fonts/complete/otf/IBMPlexSans-${cut}.otf" > "${work}/ibm-plex-sans/IBMPlexSans-${cut}.otf"
done
unzip -p "${plex_zip}" "ibm-plex-sans/LICENSE.txt" > "${work}/ibm-plex-sans/LICENSE.txt"

jbm=https://raw.githubusercontent.com/JetBrains/JetBrainsMono/cd5227bd1f61dff3bbd6c814ceaf7ffd95e947d9
curl -sSfL -o "${work}/jetbrains-mono/JetBrainsMono-Regular.ttf" "${jbm}/fonts/ttf/JetBrainsMono-Regular.ttf"
curl -sSfL -o "${work}/jetbrains-mono/OFL.txt" "${jbm}/OFL.txt"

cd "${work}"
sha256sum -c "${root}/fonts/SHA256SUMS"
echo "every font in ${work} matches fonts/SHA256SUMS"
