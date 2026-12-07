class Kumi < Formula
  desc "Headless host and CLI to control computer AI coding agents from your phone"
  homepage "https://kumi.agency"
  on_macos do
    on_arm do
      url "https://github.com/kumi-agency/homebrew-tap/releases/download/v2026.12.2/kumi-2026.12.2-macos-arm64.tar.gz"
      sha256 "9df31f215fee680bf9ddda3765252489c705a7d0649c4311575cb0b5a1430566"
    end
    on_intel do
      odie "Only Apple silicon Macs are supported"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/kumi-agency/homebrew-tap/releases/download/v2026.12.2/kumi-2026.12.2-linux-x86_64.tar.gz"
      sha256 "8e0be776ac5330af1f5b9ef0a62fe0f777c8eecd55c7b60686e9d4115cd510cb"
    end
    on_arm do
      url "https://github.com/kumi-agency/homebrew-tap/releases/download/v2026.12.2/kumi-2026.12.2-linux-aarch64.tar.gz"
      sha256 "313eda695f82224e87701ab726b3c96bb78b4592375619782246a669d4873143"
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
