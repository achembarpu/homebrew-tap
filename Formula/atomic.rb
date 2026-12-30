class Atomic < Formula
  desc "Verifiable coding agent runtime"
  homepage "https://bastani.ai/"
  if Hardware::CPU.arm?
    url "https://github.com/bastani-inc/atomic/releases/download/0.12.12/atomic-darwin-arm64.tar.gz"
    sha256 "712fd44c01f110d10edd3f0672cdc3e2c586496ae8adacf227e8be98890ae115"
  else
    url "https://github.com/bastani-inc/atomic/releases/download/0.12.12/atomic-darwin-x64.tar.gz"
    sha256 "b00e0572588dd0dd5e2ecbcda6a661d2efd53bc6b0751126911c41a1f1a40512"
  end
  license "MIT"

  livecheck do
    url "https://github.com/bastani-inc/atomic/releases"
    strategy :github_latest
  end

  depends_on :macos

  def install
    libexec.install Dir["*"]
    bin.install_symlink libexec / "atomic"
  end

  def caveats
    <<~EOS
      Atomic stores authentication, settings, sessions, and other user data
      under ~/.atomic.

      Formula uninstallation does not remove that user data. Remove it
      manually if desired:

        rm -rf ~/.atomic

      Atomic has no built-in sandbox or command-level shell permission gate.
      Run autonomous work inside a devcontainer, VM, or remote development
      machine rather than on a host with sensitive data or credentials:

        https://github.com/bastani-inc/atomic#security

      Updates are managed by `brew upgrade atomic`.
    EOS
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/atomic --version").chomp
  end
end
