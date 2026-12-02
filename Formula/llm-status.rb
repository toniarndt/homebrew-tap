class LlmStatus < Formula
  desc "Menu bar helper showing local LLM and coding agent activity"
  homepage "https://github.com/toniarndt/llm-status"
  url "https://github.com/toniarndt/llm-status/archive/refs/tags/v0.4.1.tar.gz"
  sha256 "8ddc93d052c17303bb80208bafb36e04b4b05ea303158d777cdda949a4b9b7c9"
  license "MIT"

  depends_on "go" => :build
  depends_on arch: :arm64
  depends_on :macos

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=v#{version}"), "./cmd/llm-status"
  end

  service do
    run opt_bin/"llm-status"
    # Restart after a crash, but stay quit after Quit (exit 0).
    keep_alive successful_exit: false
    log_path var/"log/llm-status.log"
    error_log_path var/"log/llm-status.log"
  end

  test do
    # The app only runs in the menu bar; Apple Silicon needs the binary signed.
    system "codesign", "--verify", bin/"llm-status"
  end
end
