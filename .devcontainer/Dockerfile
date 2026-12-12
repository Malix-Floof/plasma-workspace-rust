# SPDX-FileCopyrightText: None
# SPDX-License-Identifier: CC0-1.0
#
# Build environment for plasma-workspace, based on OpenSUSE Tumbleweed
# (Qt 6.12, KDE Frameworks 6.32) — same distro the official KDE CI uses.
#
# Used by both GitHub Codespaces (.devcontainer/devcontainer.json) and the
# GitHub Actions pipeline (.github/workflows/ci.yml).

FROM opensuse/tumbleweed:latest

ENV LANG=en_US.UTF-8 \
    LC_ALL=en_US.UTF-8 \
    # Use mold as default linker (2-5x faster C++ linking)
    CC=clang \
    CXX=clang++ \
    LDFLAGS="-fuse-ld=mold" \
    # sccache for Rust incremental compilation
    RUSTC_WRAPPER=sccache \
    SCCACHE_DIR=/tmp/sccache

# Unprivileged build user (used by Codespaces).
RUN useradd -d /home/builder -u 1000 --user-group --create-home builder \
 && mkdir -p /etc/sudoers.d \
 && echo 'builder ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/builder \
 && chmod 0440 /etc/sudoers.d/builder

# Layer 1: System update (rarely changes, cached separately)
RUN zypper --non-interactive --gpg-auto-import-keys refresh \
 && zypper --non-interactive --gpg-auto-import-keys dup \
 && zypper clean --all

# Layer 2: Build tooling + fast linkers + cache tools
RUN zypper --non-interactive --gpg-auto-import-keys install -t pattern devel_C_C++ \
 && zypper --non-interactive --gpg-auto-import-keys install \
       cmake ninja ccache git git-lfs curl wget file findutils sudo \
       procps psmisc which bzip2 xz tar gzip bison flex rsync \
       mold sccache clang zstd rust cargo libomp-devel \
 && zypper clean --all

# Layer 3: Qt 6.12 modules
RUN zypper --non-interactive --gpg-auto-import-keys install \
      qt6-core-devel qt6-concurrent-devel qt6-dbus-devel \
      qt6-network-devel qt6-sql-devel qt6-printsupport-devel \
      qt6-gui-devel qt6-gui-private-devel \
      qt6-widgets-devel qt6-widgets-private-devel \
      qt6-quick-devel qt6-quickwidgets-devel \
      qt6-shadertools-devel qt6-positioning-devel \
      qt6-location-devel qt6-svg-devel qt6-wayland-devel \
      qt6-waylandclient-private-devel \
      qt6-tools-devel qt6-test-devel \
      qt6-base-common-devel qt6-declarative-imports \
      qt6-declarative-tools \
 && zypper clean --all

# Layer 4: KDE Frameworks 6 (6.32)
RUN zypper --non-interactive --gpg-auto-import-keys install \
      kf6-kcoreaddons-devel kf6-kconfig-devel kf6-kconfigwidgets-devel \
      kf6-ki18n-devel kf6-kcodecs-devel kf6-karchive-devel \
      kf6-kauth-devel kf6-kcrash-devel kf6-kdbusaddons-devel \
      kf6-kglobalaccel-devel kf6-kguiaddons-devel kf6-kholidays-devel \
      kf6-kidletime-devel kf6-kitemmodels-devel kf6-kjobwidgets-devel \
      kf6-kio-devel kf6-knewstuff-devel kf6-knotifications-devel \
      kf6-kpackage-devel kf6-kparts-devel kf6-kpeople-devel \
      kf6-kplotting-devel kf6-kpty-devel kf6-krunner-devel \
      kf6-kservice-devel kf6-ktexteditor-devel kf6-ktextwidgets-devel \
      kf6-kunitconversion-devel kf6-kwindowsystem-devel \
      kf6-kxmlgui-devel kf6-solid-devel kf6-sonnet-devel \
      kf6-threadweaver-devel kf6-kdeclarative-devel \
      kf6-ksvg-devel kf6-kcolorscheme-devel \
      kf6-kstatusnotifieritem-devel kf6-kiconthemes-devel \
      kf6-kuserfeedback-devel kf6-kquickcharts-devel \
      kf6-kirigami-devel \
      kf6-kcmutils-devel kf6-kfilemetadata-devel kf6-baloo-devel \
      kf6-kwallet-devel \
      kf6-networkmanager-qt-devel \
      kf6-kded-devel kf6-prison-devel \
 && zypper clean --all

# Layer 5: Plasma libs + other deps
RUN zypper --non-interactive --gpg-auto-import-keys install \
      libplasma6-devel plasma6-activities-devel kwin6-devel kscreenlocker6-devel knighttime6-devel union6-devel libksysguard6-devel \
      plasma6-activities-stats-devel \
      kwayland6-devel libkscreen6-devel layer-shell-qt6-devel plasma-wayland-protocols \
      qcoro-qt6-devel kirigami-addons6-devel \
      libqalculate-devel libkexiv2-qt6-devel \
      libpolkit-qt6-1-devel packagekitqt6-devel \
      libayatana-appindicator3-devel libcanberra-devel \
      fontconfig-devel freetype2-devel libicu-devel zlib-ng-compat-devel \
      libmount-devel systemd-devel dbus-1-devel \
      wayland-devel wayland-protocols-devel xwayland-devel \
      libxkbcommon-devel \
      libX11-devel libXtst-devel libXcursor-devel libXi-devel \
      libXrandr-devel libXfixes-devel libXrender-devel libXft-devel \
      libXinerama-devel libXcomposite-devel libXdamage-devel \
      libXext-devel libSM-devel libICE-devel libXpresent-devel \
      libxcb-devel xcb-util-devel xcb-util-keysyms-devel xcb-util-cursor-devel \
      xcb-util-wm-devel xcb-util-image-devel xcb-util-renderutil-devel \
      libxshmfence-devel libglvnd-devel libdrm-devel \
      xvfb-run openbox xdotool python313-python-dbusmock \
      hicolor-icon-theme \
 && zypper clean --all

USER builder
WORKDIR /home/builder