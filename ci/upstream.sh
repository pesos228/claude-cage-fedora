#!/usr/bin/env bash
# Write one validated manifest line, never shell commands or arbitrary asset URLs.
set -euo pipefail
repo=Lee-xeo/Claude-Cage
release=$(gh api "repos/$repo/releases/latest")
tag=$(jq -er 'select(.draft == false and .prerelease == false) | .tag_name' <<<"$release")
[[ $tag =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo 'Unexpected stable tag' >&2; exit 1; }
deb=Cage-${tag#v}-linux-amd64.deb
archive=$(jq -er '[.assets[].name | select(test("^mihomo-v[0-9]+[.][0-9]+[.][0-9]+-source[.]tar[.]gz$"))] | select(length == 1) | .[0]' <<<"$release")
digest() {
  jq -er --arg name "$1" '[.assets[] | select(.name == $name and .state == "uploaded")] | select(length == 1) | .[0].digest | select(test("^sha256:[0-9a-f]{64}$")) | .[7:]' <<<"$release"
}
deb_sha=$(digest "$deb")
source_sha=$(digest "$archive")
sums=$(mktemp)
trap 'rm -f -- "$sums"' EXIT
curl -fsSL --proto '=https' --proto-redir '=https' --retry 3 "https://github.com/$repo/releases/download/$tag/SHA256SUMS" -o "$sums"
sum_sha=$(digest SHA256SUMS)
printf '%s  %s\n' "$sum_sha" "$sums" | sha256sum --check --status
grep -Fxq "$deb_sha  $deb" "$sums"
grep -Fxq "$source_sha  $archive" "$sums"
printf '%s %s %s %s\n' "${tag#v}" "$archive" "$deb_sha" "$source_sha"
