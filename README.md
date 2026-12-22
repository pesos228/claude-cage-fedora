# Claude Cage for Fedora (community RPM)

Standalone packaging experiment for Fedora x86_64. This is not an official Fedora or [Claude Cage](https://github.com/Lee-xeo/Claude-Cage) release. No changes to Cage's networking, authentication or guest image.

## [Download the latest Fedora RPM](../../releases/latest)

GitHub Actions checks the latest **stable** upstream release every six hours, on pushes to `main` and on manual runs. Existing public tags are skipped. The workflow checks GitHub asset digests against upstream `SHA256SUMS`, repackages the official Linux binaries inside Fedora 45, installs the resulting RPM in the disposable container and runs smoke checks. It does not boot a VM or test sign-in. A separate job uploads the RPM, checksums and matching Mihomo source to **GitHub Releases**. No packages are committed to Git. If upstream changes the asset layout or digests are missing, publication stops.

## Build as a normal user

Install build tools: `sudo dnf install rpm-build redhat-rpm-config desktop-file-utils binutils tar zstd cpio curl gtk3 json-glib webkit2gtk4.1`. The desktop libraries are needed for the self-test. To reproduce the automatic mode locally, use `bash ci/upstream.sh > .manifest` with authenticated GitHub CLI and jq, then `./build.sh upstream .manifest`.

- `./build.sh release` (default): download the pinned official v0.2.8 Debian archive and the corresponding Mihomo source, check SHA-256, then repackage the application. No dpkg, Debian scripts or APT updater. For offline use put both release assets in `.cache/`.
- `./build.sh source ../Claude-Cage`: run upstream's `scripts/build-linux.sh` in a trusted checkout, then package the resulting app. Requires GCC, make, pkgconf, Go, Node.js, npm, uv, gtk3-devel, json-glib-devel and webkit2gtk4.1-devel, plus network for upstream dependencies. Upstream bundles a prebuilt Mihomo. This mode is experimental.
- `./build.sh staged ../Claude-Cage`: use the existing `_output/linux-amd64/app/` from that checkout and matching source tarball in `_output/linux-deps/`. Only use a trusted build: `%check` executes the staged program.

The build validates the desktop file and web assets, runs the desktop self-test, and checks that RPM processing did not change the three upstream executables. `dist/` contains the unsigned local RPM, the matching Mihomo source archive and a checksum list. Keep the corresponding source with the RPM when sharing. To update the release pins, verify the release checksums and change both filenames/versions and hashes in `build.sh`.

## Local use

Close Cage and stop its environment before changing installations. Inspect with `rpm -qpR dist/<file>.rpm`. Use `sudo dnf install ./dist/<file>.rpm` with the exact file name. For updates install the newer RPM with DNF. Remove with `sudo dnf remove claude-cage`. Home-directory state is not part of the RPM. Don't run the portable and installed copies together against the same profile.

Launch **Cage** or `cage-desktop` as a regular user. `claude-cage agent host.inspect` checks KVM and UEFI. The package uses `/usr/libexec/claude-cage/` and leaves `/usr/bin/cage` to the unrelated Wayland compositor. QEMU, OVMF and other runtime dependencies come from Fedora. The guest is still Debian 13. A real guest boot needs access to `/dev/kvm` and a configured upstream proxy.
