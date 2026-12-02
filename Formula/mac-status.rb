class MacStatus < Formula
  desc "Menu bar helper showing CPU, RAM, GPU, network, disk and battery"
  homepage "https://github.com/toniarndt/mac-status"
  url "https://github.com/toniarndt/mac-status/archive/refs/tags/v0.5.2.tar.gz"
  sha256 "794a290deb53aa35108e8db7d3c958f72d0b79d19b4e6553aa369102dda30cda"
  license "MIT"

  depends_on "go" => :build
  depends_on arch: :arm64
  depends_on :macos

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=v#{version}"), "./cmd/mac-status"
  end

  service do
    run opt_bin/"mac-status"
    # Restart after a crash, but stay quit after Quit (exit 0).
    keep_alive successful_exit: false
    log_path var/"log/mac-status.log"
    error_log_path var/"log/mac-status.log"
  end

  test do
    # The app only runs in the menu bar; Apple Silicon needs the binary signed.
    system "codesign", "--verify", bin/"mac-status"
  end
end
