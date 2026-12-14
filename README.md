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

GitHub Actions builds them (`.github/workflows/build.yml`): Linux AppImage + deb on
Ubuntu 22.04, Windows NSIS installer, macOS app. Every push to `main` starts a run;
`gh workflow run "Desktop build" -R spotUP/partyline-desktop --ref main` starts one by hand.
`scripts/release.sh` copies the Windows installer, AppImage and deb of the latest green
run to `~/Desktop`. Actions is free only while this repo stays public.

## Source

This repo mirrors `clients/tauri` of the private board repo. Make changes there,
then copy the files here and push.

## Mobile (later phase)

The crate uses the Tauri 2 mobile layout (`src/lib.rs` with `mobile_entry_point`), so
`npx tauri ios init` / `npx tauri android init` can be added later without restructuring.
