cask "podium" do
  arch arm: "aarch64", intel: "x64"

  version "0.4.0"
  sha256 arm:   "e73f16726065ef5b25b0af0de81b3abd7f1daea37217a818c4ceb6819b130c32",
         intel: "9489214a890b082df5b08456c91319e8bed4cc0791b6cb3c2e1f70d988a6f9e2"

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
