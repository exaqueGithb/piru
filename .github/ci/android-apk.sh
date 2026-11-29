#!/usr/bin/env bash
# Builds Piru's Android APK from source on a GitHub macOS runner, the way
# android/tools/setup.sh + build-app.sh + package-apk.sh do on a developer's Mac:
# the swift.org toolchain and Android SDK for it, NDK r30, SQLite, Skip's two-phase
# build, then Gradle. Debug build, signed with the debug key (the release key lives
# only in the maintainer's keychain).
set -euxo pipefail

export PIRU_ANDROID="${PIRU_ANDROID:-/Users/runner/piru-android}"
# The runner image ships its own ANDROID_NDK_HOME (r27), and env.sh only defaults these;
# pin the build's r30 here so neither shadows it.
export ANDROID_NDK_HOME="$PIRU_ANDROID/android-ndk-r30"
export SWIFT_VERSION_TAG="swift-6.4.0-RELEASE"
export SQLITE_AMALGAMATION="sqlite-amalgamation-3530400"
export HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_CLEANUP=1
REPO="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$REPO"

df -h /
sysctl -n hw.ncpu hw.memsize || true
ls -d /Applications/Xcode*.app || true

# --- Xcode: the iOS SDK the transpile phase compiles against -------------------
XC=$(ls -d /Applications/Xcode*.app | sort -V | tail -1)
sudo xcode-select -s "$XC"
xcodebuild -version
xcrun --sdk iphoneos --show-sdk-version || true

# --- Host tools ----------------------------------------------------------------
brew install skiptools/skip/skip || brew install skip || true
# The build pins skip 1.9.13 (android/app/Package.swift and the vendored clones), and the cask
# ships the newest release, so put 1.9.13's own binary ahead of it.
if [ ! -d "$HOME/skip-1.9.13" ]; then
  curl -fL -o /tmp/skip.zip https://github.com/skiptools/skip/releases/download/1.9.13/skip-macos.zip
  unzip -q /tmp/skip.zip -d "$HOME/skip-1.9.13"
fi
brew install librsvg || true
python3 -m pip install --break-system-packages --user pillow || pip3 install --user pillow
curl -fL --retry 3 -o /tmp/gradle.zip https://services.gradle.org/distributions/gradle-9.4.1-bin.zip
unzip -q /tmp/gradle.zip -d "$HOME"
export PATH="$HOME/skip-1.9.13/skip.artifactbundle/bin:$HOME/gradle-9.4.1/bin:$HOME/bin:$PATH"
skip version || true
rsvg-convert --version || true
python3 -c 'import PIL; print("Pillow", PIL.__version__)' || true

# setup-android-sdk.sh uses realpath, which macOS does not always ship.
mkdir -p "$HOME/bin"
if ! command -v realpath > /dev/null; then
  cat > "$HOME/bin/realpath" <<'SHIM'
#!/bin/bash
for a in "$@"; do
  [ "$a" = "--" ] && continue
  python3 -c 'import os,sys; print(os.path.realpath(sys.argv[1]))' "$a"
done
SHIM
  chmod +x "$HOME/bin/realpath"
fi

# --- Pinned downloads ----------------------------------------------------------
mkdir -p "$PIRU_ANDROID/downloads" "$PIRU_ANDROID/toolchains"
cd "$PIRU_ANDROID/downloads"
SWIFT_LOWER=$(echo "$SWIFT_VERSION_TAG" | tr '[:upper:]' '[:lower:]')
fetch() { [ -f "$2" ] || curl -fL --retry 3 --retry-delay 5 -o "$2" "$1"; }
fetch "https://download.swift.org/$SWIFT_LOWER/xcode/$SWIFT_VERSION_TAG/$SWIFT_VERSION_TAG-osx.pkg" swift.pkg
fetch "https://download.swift.org/$SWIFT_LOWER/android-sdk/$SWIFT_VERSION_TAG/${SWIFT_VERSION_TAG}_android.artifactbundle.tar.gz" android.artifactbundle.tar.gz
fetch https://dl.google.com/android/repository/android-ndk-r30-Darwin.zip ndk.zip
fetch "https://sqlite.org/2026/$SQLITE_AMALGAMATION.zip" sqlite.zip
ls -la

# --- The swift.org toolchain and the Swift SDK for Android ---------------------
. "$REPO/android/tools/env.sh"
cd "$PIRU_ANDROID/downloads"
if [ ! -d "$PIRU_SWIFT_TOOLCHAIN" ]; then
  pkgutil --expand-full swift.pkg expanded
  mv expanded/*-package.pkg/Payload "$PIRU_SWIFT_TOOLCHAIN"
  rm -rf expanded
fi
export PATH="$PIRU_SWIFT_TOOLCHAIN/usr/bin:$PATH"
# The installer puts the toolchain here; skip looks it up by version in this directory.
mkdir -p "$HOME/Library/Developer/Toolchains"
ln -sfn "$PIRU_SWIFT_TOOLCHAIN" "$HOME/Library/Developer/Toolchains/$(basename "$PIRU_SWIFT_TOOLCHAIN")"
ls "$HOME/Library/Developer/Toolchains"
swift --version
# SwiftPM's default location is where the skip CLI looks for the Android SDK.
if ! swift sdk list | grep -q android; then
  swift sdk install android.artifactbundle.tar.gz
fi
SWIFT_ANDROID_SDK="$HOME/Library/org.swift.swiftpm/swift-sdks/${SWIFT_VERSION_TAG}_android.artifactbundle"
ls "$SWIFT_ANDROID_SDK/swift-android" > /dev/null

# --- NDK r30, SQLite, and the NDK sysroot links --------------------------------
if [ ! -d "$ANDROID_NDK_HOME" ]; then
  unzip -qo ndk.zip -d ndk-expanded
  mkdir -p "$(dirname "$ANDROID_NDK_HOME")"
  mv ndk-expanded/android-ndk-r30 "$ANDROID_NDK_HOME"
  rm -rf ndk-expanded
fi
grep '^Pkg.Revision' "$ANDROID_NDK_HOME/source.properties"
[ -d "$PIRU_ANDROID/$SQLITE_AMALGAMATION" ] || unzip -qo sqlite.zip
sh "$SWIFT_ANDROID_SDK/swift-android/scripts/setup-android-sdk.sh"
cd "$REPO"
zsh android/tools/build-sqlite.sh
df -h /

# --- Android SDK ------------------------------------------------------------------
# The runner image already carries the SDK: platform-tools, build-tools 36.0.0/36.1.0 and
# platforms;android-36. Only check it, and let sdkmanager fill a gap if one shows up.
cd "$REPO"
. android/tools/env.sh
ls "$ANDROID_HOME/platforms" "$ANDROID_HOME/build-tools" "$ANDROID_HOME/platform-tools" | head -40
echo "ANDROID_HOME=$ANDROID_HOME"
for need in "$ANDROID_HOME/platforms/android-36" "$ANDROID_HOME/build-tools/36.0.0"; do
  if [ ! -d "$need" ]; then
    echo "missing $need; asking sdkmanager"
    if [ -x "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" ]; then
      "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" --sdk_root="$ANDROID_HOME" \
        "platforms;android-36" "build-tools;36.0.0" < /dev/null || true
    elif command -v sdkmanager > /dev/null; then
      sdkmanager --sdk_root="$ANDROID_HOME" "platforms;android-36" "build-tools;36.0.0" < /dev/null || true
    fi
  fi
done
df -h /

# --- The bundled substance database (not tracked in git) -----------------------
cd "$REPO"
bash pipeline/fetch-db.sh

# --- Skip's two-phase build, then Gradle ---------------------------------------
# Release variant: the maintainer signs it with a key that lives only in their keychain, so
# the run leaves it unsigned. A debug build keeps every Swift symbol (~480 MB); this one is
# the size of the shipped app. Written to the debug output path because that is what the
# workflow's artifact glob names.
export PIRU_CONFIG=release
export PIRU_UNSIGNED=1
cd "$REPO"
if ! zsh android/tools/build-app.sh; then
  echo "=== build-app.sh failed: diagnostics ==="
  . android/tools/env.sh
  echo "--- stage lock:"
  python3 - "$PIRU_ANDROID_STAGE/Package.resolved" <<'PY' || true
import json, sys
d = json.load(open(sys.argv[1]))
for p in d.get('pins', []):
    if p['identity'] in ('swift-syntax', 'skip', 'skipstone', 'skip-ui', 'skip-fuse-ui'):
        print(p['identity'], p['state'].get('version'), p['state']['revision'][:12])
PY
  echo "--- checkouts:"
  ls "$PIRU_ANDROID_STAGE/.build/checkouts" 2>/dev/null || true
  ls "$PIRU_ANDROID_STAGE/.build/Android/Piru/swift/checkouts" 2>/dev/null || true
  echo "--- sdk: $(xcrun --sdk iphoneos --show-sdk-path 2>/dev/null)"
  echo "--- verbose relink:"
  echo "--- skip android build --help:"
  skip android build --help 2>&1 | head -60 || true
  cd "$PIRU_ANDROID_STAGE" && env -u SKIP_BRIDGE xcrun swift build -v \
    --triple arm64-apple-ios --sdk "$(xcrun --sdk iphoneos --show-sdk-path)" \
    --package-path . --disable-experimental-prebuilts 2>&1 | grep -E "FoundationMacros-tool|swift-syntax|SwiftSyntax|\.o .*FoundationMacros" | head -40 || true
  exit 1
fi
APK_UNSIGNED=$(zsh android/tools/package-apk.sh | tail -1)
echo "unsigned release: $APK_UNSIGNED"
ls -la "$(dirname "$APK_UNSIGNED")"
# The workflow's artifact glob is the debug path; put the artifact where it looks.
mkdir -p "$PIRU_ANDROID/stage/.build/Android/app/outputs/apk/debug"
cp "$APK_UNSIGNED" "$PIRU_ANDROID/stage/.build/Android/app/outputs/apk/debug/piru-release-unsigned.apk"
df -h /
