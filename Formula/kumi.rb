class Kumi < Formula
  desc "Headless host and CLI to control computer AI coding agents from your phone"
  homepage "https://kumi.agency"
  version "0.1.0"
  on_macos do
    on_arm do
      url "https://github.com/kumi-agency/homebrew-tap/releases/download/v0.1.0/kumi-0.1.0-macos-arm64.tar.gz"
      sha256 "b54bd3d55bb24bfba519dfde5722a3407a73b63b07a0e8bb0bb9005cf1e6713a"
    end
    on_intel do
      odie "Only Apple silicon Macs are supported"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/kumi-agency/homebrew-tap/releases/download/v0.1.0/kumi-0.1.0-linux-x86_64.tar.gz"
      sha256 "1cc70c0564a930d3f402656170dc1ca0af19e9e83a62826dac9ed56f8e832f17"
    end
    on_arm do
      url "https://github.com/kumi-agency/homebrew-tap/releases/download/v0.1.0/kumi-0.1.0-linux-aarch64.tar.gz"
      sha256 "6c38eed330266926595a5a4771714310a9944698a9611ae0afef2b61309609bf"
    end
  end

  def install
    bin.install "kumi"
  end

  def caveats
    <<~EOS
      Run kumi service install, then kumi login, kumi agent set, and kumi pair.
      Before uninstalling, run kumi service uninstall.
      On a headless Mac, the service requires a desktop login (automatic login is supported).
    EOS
  end

  test do
    system bin/"kumi", "--version"
  end
end
