cask "opencamrahub" do
  version "0.4.6"
  sha256 "94dbbe255e641d6ef02388cf2a1166a71d2c1a673383743a5ce8ecaee0385dc7"

  url "https://github.com/trsdn/OpenCamraHub/releases/download/v#{version}/OpenLens-v#{version}-macOS-arm64.zip"
  name "OpenCamraHub"
  desc "Virtual webcam with custom framing and colour correction"
  homepage "https://github.com/trsdn/OpenCamraHub"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "OpenLens.app"

  uninstall quit:   "com.trsdn.openlens",
            signal: ["TERM", "com.trsdn.openlens"]

  zap trash: [
    "~/Library/Caches/com.trsdn.openlens",
    "~/Library/Containers/com.trsdn.openlens",
    "~/Library/Containers/com.trsdn.openlens.camera",
    "~/Library/Group Containers/G69Z5BNY97.com.trsdn.openlens",
    "~/Library/HTTPStorages/com.trsdn.openlens",
    "~/Library/HTTPStorages/com.trsdn.openlens.binarycookies",
    "~/Library/Logs/com.trsdn.openlens",
    "~/Library/Preferences/com.trsdn.openlens.plist",
    "~/Library/Saved Application State/com.trsdn.openlens.savedState",
    "~/Library/WebKit/com.trsdn.openlens",
  ]

  caveats <<~EOS
    OpenCamraHub installs as OpenLens.app and must be in /Applications to
    activate its camera extension. On first launch, allow Camera access and
    approve the extension in System Settings. On macOS 14, open Privacy &
    Security. On macOS 15 or later, open General → Login Items & Extensions →
    Camera Extensions.

    Choose OpenCamraHub in your video app's camera picker. To deactivate the
    extension before uninstalling, use Camera → Remove Camera Extension in
    OpenCamraHub.
  EOS
end
