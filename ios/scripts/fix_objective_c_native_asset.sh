#!/bin/sh
set -eu

# Flutter native assets can keep the last built architecture when switching
# between device and x86_64 simulator builds. MLKit currently forces this app's
# simulator builds to x86_64, so verify the Objective-C bridge slice before launch.
if [ "${PLATFORM_NAME:-}" != "iphonesimulator" ]; then
  exit 0
fi

app_dir="${TARGET_BUILD_DIR:-}/${WRAPPER_NAME:-}"
framework_dir="$app_dir/Frameworks/objective_c.framework"
framework_binary="$framework_dir/objective_c"

if [ ! -f "$framework_binary" ]; then
  exit 0
fi

app_binary="$app_dir/${EXECUTABLE_NAME:-Runner}"
desired_arch=""

if [ -f "$app_binary" ]; then
  if lipo "$app_binary" -verify_arch x86_64 >/dev/null 2>&1; then
    desired_arch="x86_64"
  elif lipo "$app_binary" -verify_arch arm64 >/dev/null 2>&1; then
    desired_arch="arm64"
  fi
fi

if [ -z "$desired_arch" ]; then
  for arch in ${ARCHS:-}; do
    case "$arch" in
      x86_64|arm64)
        desired_arch="$arch"
        break
        ;;
    esac
  done
fi

if [ -z "$desired_arch" ]; then
  case "${CURRENT_ARCH:-}" in
    x86_64|arm64) desired_arch="$CURRENT_ARCH" ;;
  esac
fi

if [ -z "$desired_arch" ]; then
  echo "warning: Could not determine simulator architecture for objective_c native asset." >&2
  exit 0
fi

if lipo "$framework_binary" -verify_arch "$desired_arch" >/dev/null 2>&1; then
  exit 0
fi

cache_root="$SRCROOT/../.dart_tool/hooks_runner/shared/objective_c/build"
matching_dylib=""

if [ -d "$cache_root" ]; then
  for candidate in "$cache_root"/*/objective_c.dylib; do
    [ -f "$candidate" ] || continue
    if lipo "$candidate" -verify_arch "$desired_arch" >/dev/null 2>&1; then
      matching_dylib="$candidate"
      break
    fi
  done
fi

if [ -z "$matching_dylib" ]; then
  echo "error: objective_c native asset is missing the $desired_arch simulator slice." >&2
  echo "error: Run 'flutter clean && flutter pub get', then rebuild the simulator target." >&2
  exit 1
fi

echo "Replacing objective_c native asset with $desired_arch simulator slice."
cp "$matching_dylib" "$framework_binary"
chmod 755 "$framework_binary"

if command -v codesign >/dev/null 2>&1; then
  codesign --force --sign - "$framework_dir" >/dev/null 2>&1 || true
fi
