# typed: strict
# frozen_string_literal: true

# Pinned setup command for Junie CLI's optional local model.
# Wraps JetBrains' official local/install.sh verbatim at a pinned revision,
# exposed as `junie-local-setup`. See the caveats for upstream hardware gates.
class JunieLocal < Formula
  desc "Setup command for Junie's optional local model"
  homepage "https://github.com/jetbrains-junie/junie"
  url "https://raw.githubusercontent.com/jetbrains-junie/junie/f2d85d5ab628d3a357cab16bbe10de6a62308e00/local/install.sh"
  version "2026.12.15"
  sha256 "9cdb1dae5ea7e10e55c345aa8cbfed3160d456e5af4f772b4cce92dee250af60"

  livecheck do
    skip "The script is intentionally pinned to an upstream commit"
  end

  depends_on arch: :arm64
  depends_on macos: :tahoe

  def install
    bin.install "install.sh" => "junie-local-setup"
  end

  def caveats
    <<~EOS
      The script is vendored verbatim from JetBrains' junie repo at a pinned
      revision; bumps here are deliberate re-pins, never live fetches.

      The installer requires Apple M4 or newer, at least 40 GB RAM
      (60 GB recommended), and macOS 26 or later. On first run it downloads several GB
      of engine and Qwen weights into ~/.local/share/junie-local and writes
      model config under ~/.junie — both outside brew management by design.
      Remove those directories manually if you later uninstall this formula.
    EOS
  end

  test do
    assert_path_exists bin/"junie-local-setup"
    system "#{bin}/junie-local-setup", "--help"
  end
end
