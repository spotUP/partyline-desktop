# Partyline desktop client (Tauri 2)

A native window around the board's own `/chat` page. There is no copied frontend:
the app loads `http://localhost:3001/chat` in dev and `https://bbs.uprough.net/chat`
in release builds, so it is always on par with web `/chat`.

- Login is the normal `/chat` login. The session token lives in the webview's
  localStorage for that origin and survives app restarts.
- Desktop notifications: the system webviews have no web `Notification` API, so the
  `tauri-plugin-notification` plugin provides one. The capability in
  `src-tauri/capabilities/default.json` allows only the two board origins to use it.
- macOS microphone/camera prompts (voice chat) come from `src-tauri/Info.plist`.
- Builds are unsigned and local only (no signing, notarization or store accounts).

## Commands

Run from the repo root. The CLI is the npm package (`npx tauri`); `cargo tauri` is not needed.

| What | Command |
|------|---------|
| Install the CLI | `npm install` |
| Dev run against the local board | start the board (`./dev/scripts/start-servers.sh --bbs-only` from the repo root), then `npx tauri dev` |
| Build the macOS app | `~/.claude/bin/buildq --purpose "<session>: tauri desktop build" --result <scratchpad>/tauri-build.rc -- nice -n 19 npx tauri build --bundles app` |
| Output | `src-tauri/target/release/bundle/macos/Partyline.app` |
| Clean | `rm -r src-tauri/target` (about 1-2 GB) |

`npx tauri dev` loads `devUrl` (`http://localhost:3001`) and opens the `chat` page on it.
A release build loads `frontendDist` (`https://bbs.uprough.net`) the same way. Both are in
`src-tauri/tauri.conf.json`.

## Windows and Linux

GitHub Actions builds them (`.github/workflows/build.yml`): Linux deb, rpm, bare-binary
tar.gz and AppImage on Ubuntu 22.04, Windows NSIS installer, macOS app.

Linux sizes: deb, rpm and tar.gz are about 3 MB because they use the system web engine
(the tar.gz needs `webkit2gtk-4.1` installed). The AppImage is about 80 MB because it
carries its own copy of WebKitGTK; it is the fallback that runs on any distro. Every push to `main` starts a run;
`gh workflow run "Desktop build" -R spotUP/partyline-desktop --ref main` starts one by hand.
`scripts/release.sh` copies the Windows installer, Linux packages and Android APK of the latest green
run to `~/Desktop`. Actions is free only while this repo stays public.

## Source

This repo mirrors `clients/tauri` of the private board repo. Make changes there,
then copy the files here and push.

## Android

The `android` job runs `tauri android init --ci` fresh each run (no `gen/android` in the
repo), builds a universal release APK and signs it with the keystore in the
`ANDROID_KEYSTORE_B64` / `ANDROID_KEYSTORE_PASSWORD` secrets. The signed APK installs by
sideloading; `scripts/release.sh` copies it to `~/Desktop`. Keep the same keystore: a
new one makes installed copies refuse the update.

iOS is skipped for now; iPhone users open https://bbs.uprough.net/chat in Safari.
