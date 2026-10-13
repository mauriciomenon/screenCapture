#!/bin/bash
set -euo pipefail

project_dir=$(cd "$(dirname "$0")/.." && pwd)
cd "$project_dir"
configuration=${1:-release}
architectures=("${@:2}")
if [[ ${#architectures[@]} -eq 0 ]]; then
    architectures=("$(uname -m)")
fi

binaries=()
for architecture in "${architectures[@]}"; do
    build_options=(--scratch-path ".build/package-$architecture" --triple "$architecture-apple-macosx14.0" -c "$configuration")
    swift build "${build_options[@]}"
    binary_dir=$(swift build "${build_options[@]}" --show-bin-path)
    binaries+=("$binary_dir/ScreenCapture")
done

mkdir -p "$project_dir/build"
package_dir=$(mktemp -d "$project_dir/build/.package.XXXXXX")
trap 'rm -rf "$package_dir"' EXIT
app_dir="$package_dir/ScreenCapture.app"
mkdir -p "$app_dir/Contents/MacOS" "$app_dir/Contents/Resources"
cp Resources/Info.plist "$app_dir/Contents/Info.plist"
cp Resources/AppIcon.icns Resources/Credits.rtf "$app_dir/Contents/Resources/"
cp -R "$binary_dir/ScreenCapture_ScreenCapture.bundle" "$app_dir/Contents/Resources/"
if [[ ${#binaries[@]} -eq 1 ]]; then
    cp "${binaries[0]}" "$app_dir/Contents/MacOS/ScreenCapture"
else
    lipo -create "${binaries[@]}" -output "$app_dir/Contents/MacOS/ScreenCapture"
fi
chmod +x "$app_dir/Contents/MacOS/ScreenCapture"
codesign --force --sign "${SIGNING_IDENTITY:--}" "$app_dir"
codesign --verify --strict "$app_dir"
plutil -lint "$app_dir/Contents/Info.plist"
output_dir="$project_dir/build/ScreenCapture.app"
rm -rf "$output_dir"
mv "$app_dir" "$output_dir"
printf '%s\n' "$output_dir"
