cask "kumi-app" do
  version "0.1.0,7"
  sha256 "6f1fc14352db67d2dabb141e286a866637b8a164d97a8a1864a78ecdb37f08df"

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
