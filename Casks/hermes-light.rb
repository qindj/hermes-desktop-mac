# Unofficial macOS (Apple Silicon) build of the Hermes Agent desktop app.
#
# `version` and `sha256` are rewritten by .github/workflows/hermes-desktop-macos.yml
# (job: update-cask) every time a new upstream release is published here. Do not
# edit those two lines by hand — the next release overwrites them.
cask "hermes-light" do
  version "0.23.6"
  sha256 "4274337f2a3a353a6ead42127ee01e4c1b234152a2bbe04b56244ffa6db76623"

  url "https://github.com/qindj/hermes-desktop-mac/releases/download/v#{version}/Hermes-desktop-mac-arm64-#{version}.dmg",
      verified: "github.com/qindj/hermes-desktop-mac/"
  name "Hermes Light"
  desc "Remote client for the Hermes Agent desktop app (unofficial build)"
  homepage "https://github.com/qindj/hermes-desktop-mac"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: ">= :ventura"

  app "Hermes Light.app"

  caveats <<~EOS
    This is an unofficial build: ad-hoc signed, not notarized, not supported by
    Nous Research. It is the remote-only client — connect it to a backend with
    Settings → Gateways → Remote gateway.

    If macOS refuses to open the app, clear the quarantine flag once:

      xattr -dr com.apple.quarantine "/Applications/Hermes Light.app"
  EOS
end
