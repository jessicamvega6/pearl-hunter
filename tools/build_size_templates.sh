#!/usr/bin/env bash
# Builds smaller Godot export templates for Pearl Hunter's release exports.
#
# Pearl Hunter is entirely 2D, so the templates are compiled with
#   disable_3d=yes          (no 3D renderer, 3D physics or navigation)
#   optimize=size_extra     (optimize for size instead of speed)
#   production=yes          (link-time optimization, like the official builds)
#
# Output goes to build/templates/ (git-ignored). export_presets.cfg points each
# preset's custom_template/release at a file there. Debug exports keep using
# the stock templates.
#
# Usage: tools/build_size_templates.sh [web] [android] [ios]   (default: all)
#
# Needs: Homebrew scons, Xcode, JDK 17, the Android SDK at ~/Library/Android/sdk,
# and the stock 4.7.2 templates installed in the editor (the iOS template reuses
# the stock Xcode project and swaps in the smaller engine library).
# Run it again whenever the Godot version in the editor changes.
set -euo pipefail

GODOT_TAG="4.7.2-stable"
EM_VERSION="4.0.11"   # from Godot's .github/workflows/web_builds.yml for this tag
WORK="${GODOT_BUILD_DIR:-$HOME/godot-build}"
SRC="$WORK/godot-${GODOT_TAG%-stable}"
REPO="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$REPO/build/templates"
STOCK="$HOME/Library/Application Support/Godot/export_templates/${GODOT_TAG/-/.}"
FLAGS=(target=template_release production=yes disable_3d=yes optimize=size_extra -j"$(sysctl -n hw.ncpu)")

platforms=("$@")
[ ${#platforms[@]} -eq 0 ] && platforms=(web android ios)

mkdir -p "$WORK" "$OUT"
touch "$OUT/.gdignore"   # keep the editor from scanning the templates

if [ ! -d "$SRC" ]; then
  git clone --depth 1 --branch "$GODOT_TAG" https://github.com/godotengine/godot.git "$SRC"
fi
command -v scons >/dev/null || brew install scons

build_web() {
  if [ ! -d "$WORK/emsdk" ]; then
    git clone --depth 1 https://github.com/emscripten-core/emsdk.git "$WORK/emsdk"
  fi
  "$WORK/emsdk/emsdk" install "$EM_VERSION"
  "$WORK/emsdk/emsdk" activate "$EM_VERSION"
  # shellcheck disable=SC1091
  source "$WORK/emsdk/emsdk_env.sh"
  (cd "$SRC" && scons platform=web threads=no "${FLAGS[@]}")
  cp "$SRC/bin/godot.web.template_release.wasm32.nothreads.zip" "$OUT/web_nothreads_release.zip"
}

build_android() {
  export ANDROID_HOME="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
  export JAVA_HOME="${JAVA_HOME:-/Library/Java/JavaVirtualMachines/jdk-17.jdk/Contents/Home}"
  (cd "$SRC" && python3 misc/scripts/install_swappy_android.py)
  for arch in arm64 arm32; do
    (cd "$SRC" && scons platform=android arch="$arch" "${FLAGS[@]}")
  done
  (cd "$SRC/platform/android/java" && ./gradlew generateGodotTemplates)
  cp "$SRC/bin/android_release.apk" "$OUT/android_release.apk"
}

build_ios() {
  (cd "$SRC" && scons platform=ios arch=arm64 "${FLAGS[@]}")
  local tmp
  tmp="$(mktemp -d)"
  unzip -q "$STOCK/ios.zip" -d "$tmp"
  # Swap the device release libraries; the simulator and debug ones stay stock.
  cp "$SRC/bin/libgodot.ios.template_release.arm64.a" \
     "$tmp/libgodot.ios.release.xcframework/ios-arm64/libgodot.a"
  if [ -f "$SRC/bin/libgodot_camera.ios.template_release.arm64.a" ]; then
    cp "$SRC/bin/libgodot_camera.ios.template_release.arm64.a" \
       "$tmp/libgodot_camera.ios.release.xcframework/ios-arm64/libgodot_camera.a"
  fi
  rm -f "$OUT/ios.zip"
  (cd "$tmp" && zip -qry "$OUT/ios.zip" .)
  rm -rf "$tmp"
}

for p in "${platforms[@]}"; do
  "build_$p"
done
ls -la "$OUT"
