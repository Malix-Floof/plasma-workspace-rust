#!/bin/bash
set -euo pipefail

# This script runs INSIDE the CI container as the builder user
cd "$GITHUB_WORKSPACE"

export CARGO_BUILD_JOBS=$(nproc)
export RUSTFLAGS="-C codegen-units=$(nproc)"

# Prepare: extract Rust crate and apply patch
tar --zstd -xf taskmanager-rs.tar.zst -C plasma-workspace-6.8.4
rm -rf plasma-workspace-6.8.4/rust/taskmanager-rs
mkdir -p plasma-workspace-6.8.4/rust
mv plasma-workspace-6.8.4/taskmanager-rs plasma-workspace-6.8.4/rust/taskmanager-rs
patch -d plasma-workspace-6.8.4 -p1 < rust-integration.patch

# Build Rust staticlib
cd plasma-workspace-6.8.4
echo 'Building Rust staticlib...'
( cd rust/taskmanager-rs && cargo build --release --verbose )
echo 'Rust build completed successfully'

# Stage generated C++ sources - find the taskmanager-rs generated .cxxqt.cpp file
TM_CPP=$(find rust/taskmanager-rs/target/release/build/taskmanager-rs -name '*.cxxqt.cpp' -type f 2>/dev/null | head -1)
if [ -z "$TM_CPP" ]; then
  echo 'ERROR: Generated C++ files not found in taskmanager-rs build dir' >&2
  find rust/taskmanager-rs/target -name '*.cxxqt.cpp' -type f 2>/dev/null | head -5
  exit 1
fi
# TM_CPP is at .../out/cxxqtgen/src/foo.cxxqt.cpp, so TM_OUT = .../out
TM_OUT=$(dirname "$(dirname "$(dirname "$TM_CPP")")")
echo "Found TM_OUT: $TM_OUT"

mkdir -p rust-shim/out/{cxxqtgen/src,cxxqtbuild/include,moc,cxxqtlib-gen/{src,include,shipped/src/core},cxxruntime/{src,include}}
rsync -a --include='*/' --include='*.h' --include='*.hpp' --include='*.cpp' --include='*.cxx' --exclude='*' \
  "$TM_OUT/cxxqtgen/src/" rust-shim/out/cxxqtgen/src/
rsync -a "$TM_OUT/cxxqtbuild/include/" rust-shim/out/cxxqtbuild/include/
rsync -a "$TM_OUT/moc/" rust-shim/out/moc/
find rust/taskmanager-rs/target/release/build/cxx-qt-lib -type d -path '*/out' -exec \
  rsync -a {}/cxxqtgen/src/ rust-shim/out/cxxqtlib-gen/src/ \; -exec \
  rsync -a {}/cxxqtbuild/include/ rust-shim/out/cxxqtlib-gen/include/ \; 2>/dev/null || true

CXXQT_LIB_SRC=$(find /home/builder/.cargo/registry/src -maxdepth 2 -type d -name 'cxx-qt-lib-0.10.0' 2>/dev/null | head -1)
if [ -z "$CXXQT_LIB_SRC" ]; then
  echo 'ERROR: cxx-qt-lib source not found' >&2
  exit 1
fi
rsync -a --include='*/' --include='*.cpp' --exclude='*' \
  "$CXXQT_LIB_SRC/src/core/" rust-shim/out/cxxqtlib-gen/shipped/src/core/
rsync -a "$CXXQT_LIB_SRC/src/qt_types.cpp" rust-shim/out/cxxqtlib-gen/shipped/src/ 2>/dev/null || true

CXX_DIR=$(find /home/builder/.cargo/registry/src -maxdepth 2 -type d -name 'cxx-1.0.206' 2>/dev/null | head -1)
rsync -a "$CXX_DIR/src/cxx.cc" rust-shim/out/cxxruntime/src/
rsync -a "$CXX_DIR/include/" rust-shim/out/cxxruntime/include/

CXXQT_DIR=$(find /home/builder/.cargo/registry/src -maxdepth 2 -type d -name 'cxx-qt-0.10.0' 2>/dev/null | head -1)
rsync -a "$CXXQT_DIR/src/init.cpp" "$CXXQT_DIR/src/connection.cpp" rust-shim/out/cxxruntime/

cp rust/taskmanager-rs/target/release/libtaskmanager_rs.a rust-shim/out/

# CMake build
cmake -B build -S . -G Ninja \
  -DKDE_INSTALL_LIBEXECDIR=lib \
  -DGLIBC_LOCALE_GEN=OFF \
  -DBUILD_TESTING=OFF
cmake --build build -- -j$(nproc)

# Create a simple marker file to indicate successful build
# and copy key binaries to workspace for verification
mkdir -p "$GITHUB_WORKSPACE/build-output"
cp build/lib/libtaskmanager.so* "$GITHUB_WORKSPACE/build-output/" 2>/dev/null || true
cp build/bin/* "$GITHUB_WORKSPACE/build-output/" 2>/dev/null || true

# Also create a simple package marker
echo "BUILD_SUCCESS" > "$GITHUB_WORKSPACE/build-output/BUILD_SUCCESS.txt"

echo 'Build completed successfully'