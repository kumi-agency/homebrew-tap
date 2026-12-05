cask "kumi-app" do
  version "2026.12.1,10"
  sha256 "aedd6814d145eb2836903773918a4a2c8ec3a96ab94feca3c82f2a0c83ed5d3c"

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
