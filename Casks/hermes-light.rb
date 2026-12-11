# Unofficial macOS (Apple Silicon) build of the Hermes Agent desktop app.
#
# `version` and `sha256` are rewritten by .github/workflows/hermes-desktop-macos.yml
# (job: update-cask) every time a new upstream release is published here. Do not
# edit those two lines by hand — the next release overwrites them.
cask "hermes-light" do
  version "1.0.2"
  sha256 "d33231daed9f8e46f9d0b525d6ed977e9dcaa5340742e7fb8ea04d04c535f7b8"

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
