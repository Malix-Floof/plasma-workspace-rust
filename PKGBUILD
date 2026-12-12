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
pkgrel=6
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
            '8667a04d24f45003090fe0f4b344bf7af9a090b26ba899637552dbbb5f30fd93')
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

  # 1) собрать Rust-ядро (staticlib; включает наши функции и cxx-qt-lib)
  ( cd rust/taskmanager-rs && cargo build --release )

  # 2) стейджинг сгенерированного C++/заголовков cxx-qt и staticlib
  #    в rust-shim/out (CMake ссылается на ../rust-shim/out)
  GEN_SRC=$(find rust/taskmanager-rs/target/release/build/taskmanager-rs -path '*/out/cxxqtgen/src/lib.cxxqt.cpp' -type f | head -1)
  if [ -z "$GEN_SRC" ]; then
    echo "ОШИБКА: сгенерированный C++ не найден (rust-сборка cxx-qt не отработала?)" >&2
    exit 1
  fi
  TM_OUT="${GEN_SRC%/cxxqtgen/src/lib.cxxqt.cpp}"
  mkdir -p rust-shim/out/moc rust-shim/out/cxxqtgen/src rust-shim/out/cxxqtbuild/include
  find rust/taskmanager-rs/target/release/build -path '*/out/cxxqtbuild/include' -type d | while read -r d; do
    cp -rL "$d/." rust-shim/out/cxxqtbuild/include/
  done
  cp "$TM_OUT/cxxqtgen/src/lib.cxxqt.cpp" "$TM_OUT/cxxqtgen/src/lib.cxx.cpp" rust-shim/out/cxxqtgen/src/
  cp "$TM_OUT/moc/moc_lib.cxxqt.h.cpp" rust-shim/out/moc/
  cp rust/taskmanager-rs/target/release/libtaskmanager_rs.a rust-shim/out/

  # 2b) cxx-qt-lib: стейджинг его сгенерированного C++ (мосты QList/QVector/
  #     QDateTime/...) и заголовков из out/ зависимого крейта. Без этого
  #     линковка libtaskmanager падает с "undefined reference to
  #     cxxbridge1$...$QList_*$cxx_contains" и аналогичными ошибками.
  CXXQT_LIB_OUT_COUNT=0
  while IFS= read -r OUT; do
    [ -d "$OUT/cxxqtgen/src" ] || continue
    mkdir -p rust-shim/out/cxxqtlib-gen/src rust-shim/out/cxxqtlib-gen/include
    cp -rL "$OUT/cxxqtgen/src/." rust-shim/out/cxxqtlib-gen/src/
    [ -d "$OUT/cxxqtbuild/include" ] && cp -rL "$OUT/cxxqtbuild/include/." rust-shim/out/cxxqtlib-gen/include/
    [ -d "$OUT/include" ] && cp -rL "$OUT/include/." rust-shim/out/cxxqtlib-gen/include/
    CXXQT_LIB_OUT_COUNT=$((CXXQT_LIB_OUT_COUNT+1))
  done < <(find rust/taskmanager-rs/target/release/build/cxx-qt-lib -type d -path '*/out')
  if [ "$CXXQT_LIB_OUT_COUNT" -eq 0 ]; then
    echo "ОШИБКА: не найден out cxx-qt-lib (сгенерированный C++ не создан?)" >&2
    exit 1
  fi

  # 2c) cxx-qt-lib: поставляемые C++-исходники крейта (qvariant.cpp, init.cpp,
  #     qt_types.cpp и т.п.). Они определяют часть функций мостов
  #     (например rust::cxxqtlib1::qvariant::qvariantCanConvert*).
  CXXQT_LIB_SRC=$(find "$HOME/.cargo/registry/src" -maxdepth 2 -type d \
    -name 'cxx-qt-lib-0.10.0' | head -1)
  if [ -z "$CXXQT_LIB_SRC" ]; then
    echo "ОШИБКА: не найден исходник крейта cxx-qt-lib в cargo registry" >&2
    exit 1
  fi
  CXXQT_LIB_SHIPPED_DEST="$(pwd)/rust-shim/out/cxxqtlib-gen/shipped"
  mkdir -p "$CXXQT_LIB_SHIPPED_DEST"
  ( cd "$CXXQT_LIB_SRC" \
    && find src -maxdepth 3 -name '*.cpp' \
        \( -path 'src/core/*' -o -path 'src/qt_types.cpp' \) \
        -exec cp --parents {} "$CXXQT_LIB_SHIPPED_DEST/" \; )

  # 2d) рантаймы cxx и cxx-qt: cxx.cc (реализация C++-обвязки cxx) и
  #     cxx-qt/src/{init,connection}.cpp. Без них линковка падает на
  #     rust::cxxbridge1::Str/Vec/slice* и cxxbridge1$std$vector$...
  CXX_RUNTIME_DIR=$(find "$HOME/.cargo/registry/src" -maxdepth 2 -type d \
    -name 'cxx-1.0.206' | head -1)
  if [ -z "$CXX_RUNTIME_DIR" ]; then
    echo "ОШИБКА: не найден крейт cxx в cargo registry" >&2
    exit 1
  fi
  CXX_RUNTIME_DEST="$(pwd)/rust-shim/out/cxxruntime"
  mkdir -p "$CXX_RUNTIME_DEST"
  ( cd "$CXX_RUNTIME_DIR" \
    && cp --parents src/cxx.cc "$CXX_RUNTIME_DEST/" \
    && cp -rL include "$CXX_RUNTIME_DEST/include" )
  CXXQT_RUNTIME_DIR=$(find "$HOME/.cargo/registry/src" -maxdepth 2 -type d \
    -name 'cxx-qt-0.10.0' | head -1)
  if [ -z "$CXXQT_RUNTIME_DIR" ]; then
    echo "ОШИБКА: не найден крейт cxx-qt в cargo registry" >&2
    exit 1
  fi
  cp -L "$CXXQT_RUNTIME_DIR/src/init.cpp" "$CXXQT_RUNTIME_DIR/src/connection.cpp" \
    "$CXX_RUNTIME_DEST/"

  # 3) обычная сборка cmake
  cmake -B build -S . \
    -DKDE_INSTALL_LIBEXECDIR=lib \
    -DGLIBC_LOCALE_GEN=OFF \
    -DBUILD_TESTING=OFF
  cmake --build build
}

package() {
  depends+=(plasma-integration) # Declare runtime dependency here to avoid dependency cycles at build time
  DESTDIR="$pkgdir" cmake --install build
}
