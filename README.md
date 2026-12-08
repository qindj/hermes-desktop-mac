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
- **App bundle:** `Hermes Light.app`, bundle id `com.nousresearch.hermes-light` — the stable
  release identity, so a new release **replaces** the installed app and **keeps your settings**
  (gateway, tokens, window state). **Help → About** shows the plain release version (`0.23.6`).
- **Platform:** Apple Silicon (`arm64`) only — upstream dropped Intel macOS builds.
  Requires macOS 13 Ventura or newer.
- **Signature:** unsigned, not notarized (this repo holds no Apple Developer credentials).

## Install

### Homebrew (recommended)

```sh
brew tap qindj/hermes-desktop-mac https://github.com/qindj/hermes-desktop-mac
brew install --cask qindj/hermes-desktop-mac/hermes-light
```

New releases: `brew update && brew upgrade --cask qindj/hermes-desktop-mac/hermes-light`. The cask in this repo is bumped by
the release run itself (`.github/workflows/hermes-desktop-macos.yml`, job `update-cask`: it rewrites
`version` + the DMG's `sha256` and commits them), so `brew update` is all that stands between a
published release and your machine.

Two things about the commands above:

- The **two-argument** `brew tap` form is required because Homebrew only infers `homebrew-<name>`
  repositories for the one-argument form, and this cask lives in the build repo rather than a
  dedicated tap.
- The **fully qualified** cask name (`qindj/hermes-desktop-mac/hermes-light`) is what grants trust
  for this one cask, so keep it on `install` and `upgrade`. Using the short name
  (`brew upgrade --cask hermes-light`, `brew info hermes-light`) needs a one-time
  `brew trust --cask qindj/hermes-desktop-mac/hermes-light` first — Homebrew refuses to load a cask
  from an untrusted tap otherwise.

### DMG

1. Download the `.dmg` from the [Releases](../../releases) page and open it.
2. Drag `Hermes Light.app` to `Applications` (the next release replaces it in place).
3. Clear the quarantine flag once per download, because the build is not notarized:

   ```sh
   xattr -dr com.apple.quarantine "/Applications/Hermes Light.app"
   ```

   (or right-click the app → **Open** on first launch and confirm).

4. Check **Help → About**: it must show the release version. If it shows anything else, you are
   running an older download.

## How it builds

The workflow is [`.github/workflows/hermes-desktop-macos.yml`](.github/workflows/hermes-desktop-macos.yml).

```
check-release  →  build-mac  →  GitHub Release  →  update-cask
(Ubuntu)          (macos-15, arm64)                (commits version + sha256)
```

1. **check-release** asks the upstream API for the newest non-draft, non-prerelease release, resolves
   the tag to its exact commit, and skips the build when this repo already published that
   tag **at that commit** with a `.dmg` asset. A moved or retagged upstream tag rebuilds.
2. **build-mac** checks out that tag on a GitHub-hosted Apple Silicon runner, selects Xcode 26 when
   present (for the macOS 26 layered icon), and runs upstream's release driver for the light
   variant:

   ```sh
   # upstream's pipeline creates this "claim" ref server-side; we mint an
   # equivalent local annotated tag so the tag build is admitted
   git tag -a "rc.900-$TAG" -m "local release claim" HEAD
   RELEASE_CLAIM_TAG="rc.900-$TAG" RELEASE_CLAIM_OBJECT=$(git rev-parse "refs/tags/rc.900-$TAG") \
     python3 scripts/bundles/desktop.py --tag "$TAG" --variant light --clean
   ```

   This is the same driver and variant as `scripts/build-bundle.sh --variant light` (upstream's
   documented local build, and the answer in the upstream issue thread), with one difference: a
   **tag** build instead of a **commit** build. Commit builds brand themselves with the short SHA
   (`Hermes Light a6d60ed`) and therefore get a fresh, empty Electron settings directory on every
   release; the tag build keeps the stable `Hermes Light` identity, so upgrades replace the app and
   keep your settings. The build is unsigned and not notarized either way.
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
the local bundle build, ad-hoc signed.

Two consequences follow from dropping the signing credentials:

- The app is ad-hoc signed only, so Gatekeeper needs the one-time `xattr` step above.
- No update feed is published here, so **Check for Updates** in the app menu cannot install
  anything. Install new versions by downloading the next release; because the bundle name and id
  are stable, the new copy replaces the old one and your settings stay.

## Build it yourself

```sh
git clone https://github.com/NousResearch/hermes-agent.git
cd hermes-agent
git checkout v0.23.6               # any release tag
xcode-select --install             # Xcode command line tools
./scripts/build-bundle.sh --variant light
# → apps/desktop/release/*.dmg and *.zip
```
