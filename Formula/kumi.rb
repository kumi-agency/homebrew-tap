class Kumi < Formula
  desc "Headless host and CLI to control computer AI coding agents from your phone"
  homepage "https://kumi.agency"
  on_macos do
    on_arm do
      url "https://github.com/kumi-agency/homebrew-tap/releases/download/v2026.12.0/kumi-2026.12.0-macos-arm64.tar.gz"
      sha256 "c7653e4434825691de49f09b8a55239dd61893651f8ead8a2fdd6a4d6cd774f3"
    end
    on_intel do
      odie "Only Apple silicon Macs are supported"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/kumi-agency/homebrew-tap/releases/download/v2026.12.0/kumi-2026.12.0-linux-x86_64.tar.gz"
      sha256 "3ec9e058d89084051eef3ba41c854bbf95557c8ed91858f57c5b82ad35d0945a"
    end
    on_arm do
      url "https://github.com/kumi-agency/homebrew-tap/releases/download/v2026.12.0/kumi-2026.12.0-linux-aarch64.tar.gz"
      sha256 "72effa20f40cd015774f03fbb59636219a62e18476f4127f35ee6341cd0d3e5a"
    end
  end

  def install
    bin.install "kumi"
  end

  def caveats
    <<~EOS
      Run kumi service install, then kumi agent set and kumi pair.
      Before uninstalling, run kumi service uninstall.
      On a headless Mac, the service requires a desktop login (automatic login is supported).
    EOS
  end

  test do
    system bin/"kumi", "--version"
  end
end
