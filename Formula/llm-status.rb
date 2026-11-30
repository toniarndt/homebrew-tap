class LlmStatus < Formula
  desc "Menu bar helper showing local LLM and coding agent activity"
  homepage "https://github.com/toniarndt/llm-status"
  url "https://github.com/toniarndt/llm-status/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "2ee4b2143d8b9030cb1d944d73e6cf2ac048def29c821d930dd00e7d61b87c14"
  license "MIT"

  depends_on "go" => :build
  depends_on arch: :arm64
  depends_on :macos

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w -X main.version=v#{version}"), "./cmd/llm-status"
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
