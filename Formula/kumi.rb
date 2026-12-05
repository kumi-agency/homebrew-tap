class Kumi < Formula
  desc "Headless host and CLI to control computer AI coding agents from your phone"
  homepage "https://kumi.agency"
  on_macos do
    on_arm do
      url "https://github.com/kumi-agency/homebrew-tap/releases/download/v2026.12.1/kumi-2026.12.1-macos-arm64.tar.gz"
      sha256 "af951bc2b304adefceeb0b5656bca52542205e7270c4b922d3d82fa5685e9656"
    end
    on_intel do
      odie "Only Apple silicon Macs are supported"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/kumi-agency/homebrew-tap/releases/download/v2026.12.1/kumi-2026.12.1-linux-x86_64.tar.gz"
      sha256 "62c25295b11a0a4848fd32d3461fc8fff53e1f351b61becd6f16c987680aab00"
    end
    on_arm do
      url "https://github.com/kumi-agency/homebrew-tap/releases/download/v2026.12.1/kumi-2026.12.1-linux-aarch64.tar.gz"
      sha256 "4f28d94fcc8784a6ff2d6bf6c3c62099634e239e79baff6051f4ce2b9ec5a438"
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
