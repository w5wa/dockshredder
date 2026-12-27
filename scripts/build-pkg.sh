#!/bin/bash
set -euo pipefail

if [[ $# -lt 1 || ! "$1" =~ ^[0-9]+([.][0-9]+){1,2}$ ]]; then
    echo "Usage: $0 <version> [output-directory]" >&2
    exit 2
fi

version="$1"
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
output_dir="${2:-$repo_root/build}"
derived_data="${TMPDIR:-/tmp}/DockShredder-$version-derived"

xcodebuild \
    -project "$repo_root/DockShredder.xcodeproj" \
    -target DockShredder \
    -configuration Release \
    -destination 'generic/platform=macOS' \
    -derivedDataPath "$derived_data" \
    ARCHS=arm64 \
    ONLY_ACTIVE_ARCH=NO \
    CODE_SIGNING_ALLOWED=NO \
    build

app_path="$derived_data/Build/Products/Release/DockShredder.app"
if [[ ! -d "$app_path" ]]; then
    echo "Build did not produce $app_path" >&2
    exit 1
fi

mkdir -p "$output_dir"
pkgbuild \
    --root "$app_path" \
    --install-location /Applications \
    --identifier com.janalis.DockShredder \
    --version "$version" \
    "$output_dir/DockShredder-$version-arm64.pkg"
