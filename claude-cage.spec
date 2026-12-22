%global debug_package %{nil}
%global _build_id_links none
# Keep the verified upstream executables byte-identical.
%global __brp_strip %{nil}
%global __brp_strip_comment_note %{nil}
%global __brp_strip_static_archive %{nil}
Name:           claude-cage
Version:        %{cage_version}
Release:        1%{?dist}
Summary:        Isolated coding workspace (community Fedora packaging)
License:        MIT AND GPL-3.0-only
URL:            https://github.com/Lee-xeo/Claude-Cage
ExclusiveArch:  x86_64
BuildRequires:  desktop-file-utils
Requires:       webkit2gtk4.1 >= 2.40
Requires:       gtk3, json-glib, glib2, ca-certificates, systemd, xdg-utils
Requires:       qemu-system-x86-core, qemu-img, edk2-ovmf, openssh-clients, iproute, git-core
Recommends:     libnotify
Recommends:     (zenity or kdialog)

%description
Claude Cage desktop workspace with a Debian guest and Mihomo.
Unofficial Fedora package. Update with DNF, not the Debian updater.

%install
install -d %{buildroot}%{_libexecdir}/%{name} %{buildroot}%{_bindir}
cp -a %{_sourcedir}/app/. %{buildroot}%{_libexecdir}/%{name}/
ln -s ../libexec/%{name}/cage %{buildroot}%{_bindir}/claude-cage
ln -s ../libexec/%{name}/cage-desktop %{buildroot}%{_bindir}/cage-desktop
install -Dm644 %{_sourcedir}/io.github.lee_xeo.Cage.desktop %{buildroot}%{_datadir}/applications/io.github.lee_xeo.Cage.desktop
install -Dm644 %{_sourcedir}/logo.png %{buildroot}%{_datadir}/icons/hicolor/512x512/apps/io.github.lee_xeo.Cage.png

%check
desktop-file-validate %{buildroot}%{_datadir}/applications/io.github.lee_xeo.Cage.desktop
%{buildroot}%{_bindir}/cage-desktop --self-test
%{buildroot}%{_bindir}/claude-cage verify-web-assets

%files
%{_bindir}/claude-cage
%{_bindir}/cage-desktop
%{_libexecdir}/%{name}/
%{_datadir}/applications/io.github.lee_xeo.Cage.desktop
%{_datadir}/icons/hicolor/512x512/apps/io.github.lee_xeo.Cage.png
