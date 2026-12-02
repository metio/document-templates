#!/usr/bin/env sh
# SPDX-FileCopyrightText: The document-templates Authors
# SPDX-License-Identifier: 0BSD
#
# Installs the templates as the Typst package @local/metio-documents:<version>,
# with the version typst.toml names. Typst finds local packages below its data
# directory; pass another directory to install there instead, and give it to
# typst with --package-path.
#
# Usage: dev/install-package.sh [PACKAGE-DIR]
set -eu

root="$(cd "$(dirname "$0")/.." && pwd)"
if [ -n "${1:-}" ]; then
  packages="$1"
else
  case "$(uname -s)" in
    Darwin) packages="${HOME}/Library/Application Support/typst/packages" ;;
    *) packages="${XDG_DATA_HOME:-${HOME}/.local/share}/typst/packages" ;;
  esac
fi

name="$(sed -n 's/^name = "\(.*\)"$/\1/p' "${root}/typst.toml")"
version="$(sed -n 's/^version = "\(.*\)"$/\1/p' "${root}/typst.toml")"
target="${packages}/local/${name}/${version}"

rm -rf "${target}"
mkdir -p "${target}"
cp "${root}/typst.toml" "${root}/lib.typ" "${root}/LICENSE" "${target}/"
cp -R "${root}/src" "${target}/src"
echo "installed @local/${name}:${version} into ${target}"
echo "compile with: typst compile --font-path ${root}/fonts --ignore-system-fonts FILE.typ"
