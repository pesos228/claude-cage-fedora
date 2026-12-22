#!/usr/bin/env bash
set -euo pipefail
umask 022
root=$(cd "$(dirname "$0")" && pwd -P)
[[ $(uname -m) == x86_64 && $EUID != 0 ]] || { echo 'Run as a regular user on x86_64.' >&2; exit 1; }
temp=$(mktemp -d)
trap 'rm -rf -- "$temp"' EXIT
src=$temp/SOURCES
mkdir -p "$src/app" "$root/dist" "$root/.cache"
asset() {
  local name=$1 hash=$2 file="$root/.cache/$1"
  if [[ ! -f $file ]]; then
    curl -fLsS --retry 2 --proto '=https' --proto-redir '=https' "https://github.com/Lee-xeo/Claude-Cage/releases/download/v$version/$name" -o "$temp/$name"
    printf '%s  %s\n' "$hash" "$temp/$name" | sha256sum -c -
    mv "$temp/$name" "$file"
  fi
  printf '%s  %s\n' "$hash" "$file" | sha256sum -c -
}
case ${1:-release} in
  release|upstream)
    version=0.2.8
    archive=mihomo-v1.19.35-source.tar.gz
    deb_sha=27c0331f95eccf7a85a733da2daafa2f2130d9fb4674a677dc8cd8823c0c1eb4
    source_sha=e12ba99db5c0d551c32d1701e86e06827942c2e87e675570cdcffacc08fa5647
    if [[ ${1:-} == upstream ]]; then
      read -r version archive deb_sha source_sha < "${2:?Expected a manifest from ci/upstream.sh}"
      [[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ && $archive =~ ^mihomo-v[0-9]+\.[0-9]+\.[0-9]+-source\.tar\.gz$ ]]
      [[ $deb_sha =~ ^[a-f0-9]{64}$ && $source_sha =~ ^[a-f0-9]{64}$ ]]
    fi
    deb=Cage-$version-linux-amd64.deb
    asset "$deb" "$deb_sha"
    asset "$archive" "$source_sha"
    ar p "$root/.cache/$deb" data.tar.zst | tar --zstd -xf - -C "$temp" ./usr/lib/claude-cage ./usr/share/applications ./usr/share/icons
    cp -a "$temp/usr/lib/claude-cage/." "$src/app/"
    rm -f "$src/app/install-update"
    cp "$temp/usr/share/applications/io.github.lee_xeo.Cage.desktop" "$src/"
    cp "$temp/usr/share/icons/hicolor/512x512/apps/io.github.lee_xeo.Cage.png" "$src/logo.png"
    source_tar=$root/.cache/$archive
    ;;
  source|staged)
    repo=$(realpath "${2:-$root/../Claude-Cage}")
    if [[ $1 == source ]]; then bash "$repo/scripts/build-linux.sh"; fi
    version=$(cat "$repo/VERSION")
    cp -a "$repo/_output/linux-amd64/app/." "$src/app/"
    cp "$repo/packaging/linux/io.github.lee_xeo.Cage.desktop" "$repo/logo.png" "$src/"
    archive=mihomo-$(cd "$repo" && node scripts/proxy-core.mjs get version)-source.tar.gz
    source_tar=$repo/_output/linux-deps/$archive
    test -s "$source_tar"
    ;;
  *) echo "Usage: $0 [release | upstream MANIFEST | source PATH | staged PATH]" >&2; exit 2 ;;
esac
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[a-zA-Z0-9.]+)?$ && $(cat "$src/app/VERSION") == "$version" ]]
chmod -R u+rwX,go+rX,go-w "$src/app"
rpmbuild -bb --define "_topdir $temp" --define "cage_version ${version/-/\~}" "$root/claude-cage.spec"
rpmfile=$(find "$temp/RPMS" -name 'claude-cage-*.rpm' -print -quit)
mkdir "$temp/check"
rpm2cpio "$rpmfile" | (cd "$temp/check" && cpio -idm --quiet)
for bin in cage cage-desktop mihomo; do
  cmp "$src/app/$bin" "$temp/check/usr/libexec/claude-cage/$bin"
done
cp "$rpmfile" "$source_tar" "$root/dist/"
(cd "$root/dist" && sha256sum "${rpmfile##*/}" "$archive" > "SHA256SUMS-$version")
echo "Built $root/dist/${rpmfile##*/}"
