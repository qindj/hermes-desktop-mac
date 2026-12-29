# Unofficial macOS (Apple Silicon) build of the Hermes Agent desktop app.
#
# `version` and `sha256` are rewritten by .github/workflows/hermes-desktop-macos.yml
# (job: update-cask) every time a new upstream release is published here. Do not
# edit those two lines by hand — the next release overwrites them.
cask "hermes-light" do
  version "1.1.2"
  sha256 "f50f58b93dd20b2bb2042b19fd02f654f6516567a71d4e96f38a89c522b50c07"

  url "https://github.com/qindj/hermes-desktop-mac/releases/download/v#{version}/Hermes-desktop-mac-arm64-#{version}.dmg"
  name "Hermes Light"
  desc "Remote client for the Hermes Agent desktop app (unofficial build)"
  homepage "https://github.com/qindj/hermes-desktop-mac"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: :ventura

  app "Hermes Light.app"

  caveats <<~EOS
    This is an unofficial build: ad-hoc signed, not notarized, not supported by
    Nous Research. It is the remote-only client — connect it to a backend with
    Settings → Gateways → Remote gateway.

    If macOS refuses to open the app, clear the quarantine flag once:

      xattr -dr com.apple.quarantine "/Applications/Hermes Light.app"
  EOS
end
