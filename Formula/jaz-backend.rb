class JazBackend < Formula
  desc "Always-on backend for Jaz agents, loops, memory, and tools"
  homepage "https://jaz.chat/"
  if Hardware::CPU.arm?
    url "https://github.com/gluonfield/jaz/releases/download/v0.0.350/jaz-backend-darwin-arm64.tar.gz"
    sha256 "5501df6f85511a91c2d66135ef8508052b423e389e593c96146fac9b8d1d5b8b"
  else
    url "https://github.com/gluonfield/jaz/releases/download/v0.0.350/jaz-backend-darwin-amd64.tar.gz"
    sha256 "7e891594dceebf550fd1d0cec753ebd5dadc02eeca29c4ff485360c0570fdb1c"
  end
  license "Apache-2.0"

  livecheck do
    url "https://github.com/gluonfield/jaz/releases/latest"
    strategy :github_latest
  end

  depends_on :macos

  def install
    bin.install "jaz"
  end

  service do
    run opt_bin/"jaz"
    keep_alive true
    run_at_load true
    working_dir var
    log_path var/"log/jaz.log"
    error_log_path var/"log/jaz.log"
  end

  def caveats
    <<~EOS
      The Jaz backend is API-only. Its sessions, memory, agent profiles,
      plugins, and credentials live under ~/.jaz, shared with the Jaz desktop
      app. Formula uninstallation does not remove that data. Remove it
      manually if desired:

        rm -rf ~/.jaz

      Run the backend as your user with `brew services start jaz-backend`. It
      listens on 127.0.0.1:5299 and starts at login. The desktop app adopts an
      already-running local backend; otherwise it starts its own bundled copy
      on the same port.

      The backend runs agents with access to your user account's files and
      shell. Keep the listener on loopback, and see the upstream remote-backend
      documentation before exposing it to other machines:

        https://github.com/gluonfield/jaz/blob/main/docs/remote-backend.md

      Updates are managed by `brew upgrade jaz-backend`.
    EOS
  end

  test do
    assert_equal "jaz #{version}", shell_output("#{bin}/jaz --version").chomp
    assert_match "usage: jaz", shell_output("#{bin}/jaz --help")
  end
end
