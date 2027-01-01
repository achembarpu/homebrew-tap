cask "podium" do
  arch arm: "aarch64", intel: "x64"

  version "0.5.0"
  sha256 arm:   "2b272907bf2684bf626eedd9f1590c72df8d33e42a1d74767049d5dbb9f8017b",
         intel: "0601d620b03594535cc7a804ffba512698463959f565ffeb88ee63ea8cc8df19"

  url "https://github.com/madeinorbit/podium/releases/download/v#{version}/Podium_#{version}_#{arch}.dmg"
  name "Podium"
  desc "Multi-agent orchestrator for coding agents"
  homepage "https://github.com/madeinorbit/podium"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on :macos

  app "Podium.app"

  uninstall quit:   "app.podium.desktop",
            signal: ["TERM", "app.podium.desktop"]

  zap trash: [
    "~/.podium",
    "~/Library/Application Support/app.podium.desktop",
    "~/Library/Caches/app.podium.desktop",
    "~/Library/HTTPStorages/app.podium.desktop",
    "~/Library/HTTPStorages/app.podium.desktop.binarycookies",
    "~/Library/Logs/app.podium.desktop",
    "~/Library/Preferences/app.podium.desktop.plist",
    "~/Library/Saved Application State/app.podium.desktop.savedState",
    "~/Library/WebKit/app.podium.desktop",
  ]

  caveats <<~EOS
    Podium runs agent CLIs through persistent terminal sessions. Install and
    authenticate the agent CLIs you want to use separately.
  EOS
end
