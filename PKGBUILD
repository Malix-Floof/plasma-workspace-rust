# Maintainer: Felix Yan <felixonmars@archlinux.org>
# Maintainer: Antonio Rojas <arojas@archlinux.org>
# Contributor: Andrea Scarpino <andrea@archlinux.org>
# Contributor: Alexey D. <lq07829icatm at rambler.ru>
#
# === Модификация: Rust-ядро taskmanager-rs для libtaskmanager ===
# - добавлен source: taskmanager-rs.tar.zst, rust-integration.patch
# - добавлен makedepend: rust (и clang для cxx-qt)
# - prepare(): распаковка крейта в rust/taskmanager-rs и применение патча
# - build(): cargo build --release + стейджинг заголовков cxx-qt + cmake
# - package(): установка libtaskmanager_rs.so в /usr/lib

pkgname=plasma-workspace
pkgver=6.8.4
_dirver=$(echo $pkgver | cut -d. -f1-3)
pkgrel=8
pkgdesc='KDE Plasma Workspace (с Rust-ядром taskmanager)'
arch=(x86_64)
url='https://kde.org/plasma-desktop/'
license=(LGPL-2.0-or-later)
depends=(accountsservice
         appstream-qt
         dbus
         fontconfig
         freetype2
         glibc
         icu
         kactivitymanagerd
         karchive
         kauth
         kbookmarks
         kcmutils
         kcolorscheme
         kcompletion
         kconfig
         kconfigwidgets
         kcoreaddons
         kcrash
         kde-cli-tools
         kdeclarative
         kded
         kdbusaddons
         kglobalaccel
         kguiaddons
         kholidays
         ki18n
         kiconthemes
         kidletime
         kio
         kio-extras
         kio-fuse
         kirigami
         kirigami-addons
         kitemmodels
         kjobwidgets
         knewstuff
         knighttime
         knotifications
         kpackage
         kparts
         kpipewire
         krunner
         kquickcharts
         kscreenlocker
         kservice
         kstatusnotifieritem
         ksvg
         ksystemstats
         ktexteditor
         ktextwidgets
         kuserfeedback
         kwallet
         kwayland
         kwidgetsaddons
         kwin
         kwindowsystem
         kxmlgui
         layer-shell-qt
         libcanberra
         libice
         libgcc
         libkexiv2
         libksysguard
         libplasma
         libqalculate
         libsm
         libstdc++
         libx11
         libxau
         libxcb
         libxcrypt
         libxft
         libxtst
         milou
         ocean-sound-theme
         plasma-activities
         plasma-activities-stats
         prison
         qt6-5compat
         qt6-base
         qt6-declarative
         qt6-location
         qt6-positioning
         qt6-svg
         qt6-tools # for qdbus
         qt6-virtualkeyboard
         sh
         solid
         systemd-libs
         union
         wayland
         xcb-util
         xcb-util-cursor
         xcb-util-image
         xcb-util-wm
         xorg-xmessage
         xorg-xrdb
         xorg-xwayland
         zlib)
makedepends=(baloo
             extra-cmake-modules
             kdoctools
             networkmanager-qt
             plasma-wayland-protocols
             qcoro
             rust
             clang)
optdepends=('appmenu-gtk-module: global menu support for some GTK3 applications'
            'baloo: Baloo search runner'
            'discover: manage applications installation from the launcher'
            'kdepim-addons: displaying PIM events in the calendar'
            'kwayland-integration: Wayland integration for Qt5 applications'
            'networkmanager-qt: IP based geolocation'
            'plasma-workspace-wallpapers: additional wallpapers'
            'plasma5-integration: use Plasma settings in Qt5 applications'
            'xdg-desktop-portal-gtk: sync font settings to Flatpak apps')
conflicts=(plasma-wayland-session
           plasma-x11-session)
groups=(plasma)
source=(https://download.kde.org/stable/plasma/$_dirver/$pkgname-$pkgver.tar.xz{,.sig}
        taskmanager-rs.tar.zst
        rust-integration.patch)
sha256sums=('3e2038802b7317ffdd11d43282e92447dd8586bb564561b95e3273879d27f918'
            'SKIP'
            'b370cdf819fa9c1c76f83d655671da86796c0b1fb6fe6321a24711bee790878f'
            '7a84e4467eecac54e38fc09cc4cddb4b6a1e2163e57e641a8436bf3904dde85c')
validpgpkeys=('E0A3EB202F8E57528E13E72FD7574483BB57B18D'  # Jonathan Esk-Riddell <jr@jriddell.org>
              '58743C0A93487794BC44ECE873C3D7758E7A544A'  # Bhushan Shah <bshah@kde.org>
              'D07BD8662C56CB291B316EB2F5675605C74E02CF'  # David Edmundson <davidedmundson@kde.org>
              '1FA881591C26B276D7A5518EEAAF29B42A678C20') # Marco Martin <notmart@gmail.com>

prepare() {
  # 1) распаковать Rust-крейт в дерево исходников
  tar --zstd -xf taskmanager-rs.tar.zst -C "$pkgname-$pkgver"
  rm -rf "$pkgname-$pkgver/rust/taskmanager-rs"
  mkdir -p "$pkgname-$pkgver/rust"
  mv "$pkgname-$pkgver/taskmanager-rs" "$pkgname-$pkgver/rust/taskmanager-rs"

  # 2) применить патч C++ (libtaskmanager)
  patch -d "$pkgname-$pkgver" -p1 < rust-integration.patch
}

build() {
  cd "$pkgname-$pkgver"

  # Параллелизм для cargo и rustc
  export CARGO_BUILD_JOBS=$(nproc)
  export RUSTFLAGS="-C codegen-units=$(nproc)"
  # sccache для инкрементальной компиляции Rust (если доступен в контейнере)
  if command -v sccache >/dev/null 2>&1; then
    export RUSTC_WRAPPER=sccache
  fi

  # 1) Rust staticlib (включает наши функции + cxx-qt-lib + cxx runtime)
  ( cd rust/taskmanager-rs && cargo build --release )

  # 2) Один rsync вместо множественных find+cp циклов
  TM_OUT=$(find rust/taskmanager-rs/target/release/build/taskmanager-rs \
            -path '*/out/cxxqtgen/src/lib.cxxqt.cpp' -type f -printf '%h\n' | head -1)
  if [ -z "$TM_OUT" ]; then
    echo "ОШИБКА: сгенерированный C++ не найден" >&2
    exit 1
  fi

  mkdir -p rust-shim/out/{cxxqtgen/src,cxxqtbuild/include,moc,cxxqtlib-gen/{src,include,shipped},cxxruntime/{src,include}}

  # cxx-qt generated sources + headers
  rsync -a --include='*/' --include='*.h' --include='*.hpp' --include='*.cpp' --include='*.cxx' --exclude='*' \
    "$TM_OUT/cxxqtgen/src/" rust-shim/out/cxxqtgen/src/
  rsync -a "$TM_OUT/cxxqtbuild/include/" rust-shim/out/cxxqtbuild/include/
  rsync -a "$TM_OUT/moc/" rust-shim/out/moc/

  # cxx-qt-lib generated (all out dirs at once)
  find rust/taskmanager-rs/target/release/build/cxx-qt-lib -type d -path '*/out' -exec \
    rsync -a {}/cxxqtgen/src/ rust-shim/out/cxxqtlib-gen/src/ \; -exec \
    rsync -a {}/cxxqtbuild/include/ rust-shim/out/cxxqtlib-gen/include/ \; 2>/dev/null || true

  # cxx-qt-lib shipped sources (core/* + qt_types.cpp)
  CXXQT_LIB_SRC=$(find "$HOME/.cargo/registry/src" -maxdepth 2 -type d -name 'cxx-qt-lib-0.10.0' | head -1)
  if [ -z "$CXXQT_LIB_SRC" ]; then
    echo "ОШИБКА: не найден исходник крейта cxx-qt-lib" >&2
    exit 1
  fi
  rsync -a --include='*/' --include='*.cpp' --exclude='*' \
    "$CXXQT_LIB_SRC/src/core/" rust-shim/out/cxxqtlib-gen/shipped/src/core/
  rsync -a "$CXXQT_LIB_SRC/src/qt_types.cpp" rust-shim/out/cxxqtlib-gen/shipped/src/ 2>/dev/null || true

  # cxx runtime (cxx.cc + headers)
  CXX_DIR=$(find "$HOME/.cargo/registry/src" -maxdepth 2 -type d -name 'cxx-1.0.206' | head -1)
  rsync -a "$CXX_DIR/src/cxx.cc" rust-shim/out/cxxruntime/src/
  rsync -a "$CXX_DIR/include/" rust-shim/out/cxxruntime/include/

  # cxx-qt runtime (init.cpp, connection.cpp)
  CXXQT_DIR=$(find "$HOME/.cargo/registry/src" -maxdepth 2 -type d -name 'cxx-qt-0.10.0' | head -1)
  rsync -a "$CXXQT_DIR/src/init.cpp" "$CXXQT_DIR/src/connection.cpp" rust-shim/out/cxxruntime/

  # staticlib
  cp rust/taskmanager-rs/target/release/libtaskmanager_rs.a rust-shim/out/

  # 3) CMake build с полным параллелизмом
  cmake -B build -S . -G Ninja \
    -DKDE_INSTALL_LIBEXECDIR=lib \
    -DGLIBC_LOCALE_GEN=OFF \
    -DBUILD_TESTING=OFF
  cmake --build build -- -j$(nproc)
}

package() {
  depends+=(plasma-integration) # Declare runtime dependency here to avoid dependency cycles at build time
  DESTDIR="$pkgdir" cmake --install build
}
