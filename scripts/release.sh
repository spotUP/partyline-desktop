#!/usr/bin/env bash
# Copies the Windows installer and the Linux AppImage + deb from the latest green
# "Desktop build" run on main to ~/Desktop (RELEASE_OUT overrides).
# Start a build with: gh workflow run "Desktop build" -R spotUP/partyline-desktop --ref main
set -euo pipefail

REPO=spotUP/partyline-desktop
OUT=${RELEASE_OUT:-$HOME/Desktop}
STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT
cd "$(dirname "$0")/.."

read -r RUN SHA < <(gh run list -R "$REPO" -w "Desktop build" -L 30 --json databaseId,headSha,headBranch,conclusion \
  -q '[.[] | select(.headBranch == "main" and .conclusion == "success")][0] // empty | "\(.databaseId) \(.headSha)"')
[ -n "${RUN:-}" ] || { echo "no successful Desktop build run on main" >&2; exit 1; }
echo "CI run $RUN, commit $SHA"
git diff --quiet "$SHA" HEAD -- . ':!scripts' ':!README.md' || {
  echo "CI build $SHA lacks changes in HEAD $(git rev-parse --short HEAD): push and wait for a green run" >&2
  exit 1
}

VERSION=$(node -p 'require("./src-tauri/tauri.conf.json").version')
gh run download "$RUN" -R "$REPO" -n partyline-Windows -D "$STAGE/win"
gh run download "$RUN" -R "$REPO" -n partyline-Linux -D "$STAGE/linux"
gh run download "$RUN" -R "$REPO" -n partyline-Android -D "$STAGE/android"
copy() { f=$(find "$1" -name "$2" | head -n1); [ -n "$f" ] || { echo "no $2 in run $RUN" >&2; exit 1; }; cp "$f" "$OUT/$3"; echo "wrote $OUT/$3"; }
copy "$STAGE/win" '*-setup.exe' "Partyline-$VERSION-windows-x64-setup.exe"
copy "$STAGE/linux" '*.AppImage' "Partyline-$VERSION-linux-x86_64.AppImage"
copy "$STAGE/linux" '*.deb' "Partyline-$VERSION-linux-x86_64.deb"
copy "$STAGE/linux" '*.rpm' "Partyline-$VERSION-linux-x86_64.rpm"
copy "$STAGE/linux" '*.tar.gz' "Partyline-$VERSION-linux-x86_64.tar.gz"
copy "$STAGE/android" '*.apk' "Partyline-$VERSION-android.apk"
