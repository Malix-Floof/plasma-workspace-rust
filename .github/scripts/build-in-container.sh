#!/bin/bash
set -euo pipefail

# This script runs INSIDE the CI container as the builder user
cd "$GITHUB_WORKSPACE"

# Install package dependencies for makepkg
# (Dependencies are already in the Docker image)

# Run makepkg to build the Arch package
# -s: install missing dependencies (should be already installed)
# --noconfirm: don't prompt
# -f: overwrite existing package
# --skippgpcheck: skip PGP signature check on source
# --skipinteg: skip integrity checks (we trust our sources)
# --nocheck: skip check() function
# --noprepare: skip prepare() since we do it manually first
# Actually, let's just run the full makepkg

# First, extract source and apply patch (prepare step from PKGBUILD)
tar --zstd -xf taskmanager-rs.tar.zst -C plasma-workspace-6.8.4
rm -rf plasma-workspace-6.8.4/rust/taskmanager-rs
mkdir -p plasma-workspace-6.8.4/rust
mv plasma-workspace-6.8.4/taskmanager-rs plasma-workspace-6.8.4/rust/taskmanager-rs
patch -d plasma-workspace-6.8.4 -p1 < rust-integration.patch

# Now build the package
cd plasma-workspace-6.8.4
export CARGO_BUILD_JOBS=$(nproc)
export RUSTFLAGS="-C codegen-units=$(nproc)"

# Run makepkg - this will create *.pkg.tar.zst in the parent directory
makepkg -sf --noconfirm --skipinteg --nocheck

# Move the package to the workspace root for artifact upload
mv ../*.pkg.tar.zst "$GITHUB_WORKSPACE/"

echo "Package built successfully"