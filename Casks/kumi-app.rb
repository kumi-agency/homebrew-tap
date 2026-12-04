cask "kumi-app" do
  version "2026.12.0,8"
  sha256 "2acd4a84be47e30019aefd0d8897009e5504f454f5aa2b8a08acfab148bbab36"

  url "https://github.com/kumi-agency/homebrew-tap/releases/download/v#{version.csv.first}/kumi-mac-#{version.csv.first}-#{version.csv.second}.dmg"
  name "Kumi"
  desc "Desktop app with built-in host to control AI coding agents from your phone"
  homepage "https://kumi.agency/"

  livecheck do
    skip "Versions are pinned by this tap"
  end

  depends_on arch: :arm64
  depends_on macos: :sequoia

  app "Kumi.app"

  uninstall launchctl: "agency.kumi.app",
            quit:      "agency.kumi.mac"

  zap trash: [
    "~/Library/Application Support/kumi/kumi.json",
    "~/Library/Application Support/kumi/kumi.sqlite3*",
    "~/Library/Application Support/kumi/run",
    "~/Library/Logs/kumi",
  ]
end
