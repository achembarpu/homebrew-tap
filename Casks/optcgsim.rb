cask "optcgsim" do
  version "1.46b"
  sha256 "5ea44bbc55713d2f44bdbd8980219f868fdb06136ea0e302119d3fbf8c2e39bf"

  url "https://www.dropbox.com/scl/fi/te0z476tf5wamm827fnm8/1_#{version.tr(".", "_")}_Mac.zip?rlkey=laxvcq3xzof78lzijeprxh12y&st=95sfxiex&dl=1",
      only_path: "#{version}_Mac"
  name "OPTCG Sim"
  desc "Unofficial practice tool for the One Piece Card Game"
  homepage "https://optcgsim.com/"

  depends_on :macos

  app "OPTCGSim.app"

  # The sim is ad-hoc signed, not notarized. The site's own fix (the bundled
  # applescript) clears quarantine and restores execute bits on the MacOS
  # binaries; postflight steps do both of those plus an ad-hoc re-sign to keep
  # Gatekeeper's first-exec scan happy, matching scripts/add-cask.sh --re-sign.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-cr", "{{appdir}}/OPTCGSim.app"]
    # The Windows-built zip stores no exec bits, so restore them on the
    # binaries the bundled applescript chmods.
    set_permissions [
      "{{appdir}}/OPTCGSim.app/Contents/MacOS/*",
      "{{appdir}}/OPTCGSim.app/Contents/Resources/Data/StreamingAssets/OPBounty/mac/OPBounty.app/Contents/MacOS/*",
    ], "+x", recursive: false
    run "/usr/bin/codesign",
        args: ["--force", "--deep", "--sign", "-", "{{appdir}}/OPTCGSim.app"]
  end

  uninstall quit:   [
              "com.Batsu.OPTCGSim",
              "com.smallindiedev.opbounty",
            ],
            signal: [
              ["TERM", "com.Batsu.OPTCGSim"],
              ["TERM", "com.smallindiedev.opbounty"],
            ]

  zap trash: [
    "~/Library/Application Support/Batsu/OPTCGSim",
    "~/Library/Application Support/com.Batsu.OPTCGSim",
    "~/Library/Application Support/Godot/app_userdata/OPBounty",
    "~/Library/Caches/Batsu/OPTCGSim",
    "~/Library/Caches/com.Batsu.OPTCGSim",
    "~/Library/Caches/com.smallindiedev.opbounty",
    "~/Library/HTTPStorages/com.Batsu.OPTCGSim",
    "~/Library/HTTPStorages/com.Batsu.OPTCGSim.binarycookies",
    "~/Library/HTTPStorages/com.smallindiedev.opbounty",
    "~/Library/HTTPStorages/com.smallindiedev.opbounty.binarycookies",
    "~/Library/Logs/Batsu/OPTCGSim",
    "~/Library/Logs/com.Batsu.OPTCGSim",
    "~/Library/Logs/com.smallindiedev.opbounty",
    "~/Library/Preferences/com.Batsu.OPTCGSim.plist",
    "~/Library/Preferences/com.smallindiedev.opbounty.plist",
    "~/Library/Saved Application State/com.Batsu.OPTCGSim.savedState",
    "~/Library/Saved Application State/com.smallindiedev.opbounty.savedState",
    "~/Library/Unity/com.Batsu.OPTCGSim",
    "~/Library/WebKit/com.Batsu.OPTCGSim",
    "~/Library/WebKit/com.smallindiedev.opbounty",
  ]

  caveats <<~EOS
    The cask pins the site's current Mac build (#{version}), served from the site's
    Dropbox link, which is still named 1_30d_Mac.zip. Since v1.40a the app
    self-patches offline minor versions in-app, but online-launchable versions
    require a cask update and cannot be upgraded by the auto-patcher.

    The bundled applescript clears quarantine and restores execute bits on the
    app's MacOS binaries; postflight does both of those plus an ad-hoc
    re-sign. On macOS 26 (Tahoe) the non-notarized build may still draw a
    one-time Gatekeeper approval despite the re-sign; that is a
    developer-side limitation, not something the cask can fix.
  EOS
end
