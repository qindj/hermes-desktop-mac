# Hermes Desktop — unofficial macOS (Apple Silicon) builds

Automated macOS `arm64` builds of the [Hermes Agent](https://github.com/NousResearch/hermes-agent)
desktop app, compiled from **upstream release tags** by GitHub Actions.

Not affiliated with, endorsed by, or supported by Nous Research. If upstream ships an official
macOS build, use that instead.

## What you get

Every release here carries two assets built from the matching upstream tag:

| Asset | Use |
|---|---|
| `Hermes-desktop-mac-arm64-<version>.dmg` | open, drag `Hermes.app` into `/Applications` |
| `Hermes-desktop-mac-arm64-<version>.zip` | unzip and run in place (portable, updater artifact) |

- **Variant:** `light` — the remote-only client. It ships no bundled Python agent; point it at a
  backend with **Settings → Gateways → Remote gateway** (or `HERMES_DESKTOP_REMOTE_URL`).
- **App bundle name:** `Hermes Light <commit7>.app`. That is upstream's commit-build identity —
  the bundle carries the short upstream commit and deliberately has no self-update feed, so
  install the next version by downloading the next release. **Help → About** shows the plain
  release version (e.g. `0.23.6`).
- **Platform:** Apple Silicon (`arm64`) only — upstream dropped Intel macOS builds.
  Requires macOS 13 Ventura or newer.
- **Signature:** unsigned, not notarized (this repo holds no Apple Developer credentials).

## Install

1. Download the `.dmg` from the [Releases](../../releases) page and open it.
2. Drag the app bundle (`Hermes Light <commit7>.app`) to `Applications`.
3. Clear the quarantine flag once, because the build is not notarized:

   ```sh
   xattr -dr com.apple.quarantine "/Applications/Hermes Light <commit7>.app"
   ```

   (or right-click the app → **Open** on first launch and confirm).

4. Check **Help → About**: it must show the release version. If it shows anything else, you are
   running an older download.

## How it builds

The workflow is [`.github/workflows/hermes-desktop-macos.yml`](.github/workflows/hermes-desktop-macos.yml).

```
check-release  →  build-mac  →  GitHub Release
(Ubuntu)          (macos-15, arm64)
```

1. **check-release** asks the upstream API for the newest non-draft, non-prerelease release, resolves
   the tag to its exact commit, and skips the build when this repo already published that
   tag **at that commit** with a `.dmg` asset. A moved or retagged upstream tag rebuilds.
2. **build-mac** checks out that tag on a GitHub-hosted Apple Silicon runner, selects Xcode 26 when
   present (for the macOS 26 layered icon), and runs the documented local build:

   ```sh
   ./scripts/build-bundle.sh --variant light
   ```

   That is the same command from upstream's own docs (`apps/desktop/BUILDING.md`) and the
   maintainer's answer in the upstream issue thread — no signing, no notarization, artifacts land
   in `apps/desktop/release/`.
3. The step then verifies the packaged version against the upstream tag, ad-hoc signs the `.app`
   **only if** electron-builder left it unsigned (arm64 binaries will not launch otherwise), and
   publishes the DMG + ZIP as a release tagged exactly like upstream (e.g. `v0.23.6`), with the
   upstream commit recorded in the body.

Triggers: daily schedule (checks, builds only on a new version) and manual dispatch with an
optional `force` or an explicit upstream `tag`.

## Why keep the build simple

The upstream release pipeline (`desktop-bundled-release.yml`) signs, notarizes, stages an
electron-updater feed and publishes to R2. None of that is reproducible without Apple and
Cloudflare credentials, so this repo deliberately does the **one** thing that works without them:
the local bundle build, ad-hoc signed. No update feed is baked in, so the app's self-updater stays
inert — install new versions by downloading the next release.

## Build it yourself

```sh
git clone https://github.com/NousResearch/hermes-agent.git
cd hermes-agent
git checkout v0.23.6               # any release tag
xcode-select --install             # Xcode command line tools
./scripts/build-bundle.sh --variant light
# → apps/desktop/release/*.dmg and *.zip
```
