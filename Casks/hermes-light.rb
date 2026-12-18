# Unofficial macOS (Apple Silicon) build of the Hermes Agent desktop app.
#
# `version` and `sha256` are rewritten by .github/workflows/hermes-desktop-macos.yml
# (job: update-cask) every time a new upstream release is published here. Do not
# edit those two lines by hand — the next release overwrites them.
cask "hermes-light" do
  version "1.0.7"
  sha256 "20946efc345812290655faf7e0457a7b71bf333b85d5b0061c774443956296a4"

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
