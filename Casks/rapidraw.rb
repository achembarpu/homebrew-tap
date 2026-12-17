cask "rapidraw" do
  arch arm: "aarch64", intel: "x64"
  arch_suffix = on_arch_conditional intel: "-intel"

  version "1.7.3"
  sha256 arm:   "4506f734de045bce021c93bf4973c0beaa052b96e2deaa4da5d27fb76656dce2",
         intel: "15d80909e9e46d23c3823d2ae63d7a23a577aff39ec0eeb351e51c9d3677e473"

  url "https://github.com/CyberTimon/RapidRAW/releases/download/v#{version}/02_RapidRAW_v#{version}_macos-15#{arch_suffix}_#{arch}.app.tar.gz"
  name "RapidRAW"
  desc "Non-destructive, GPU-accelerated RAW photo editor"
  homepage "https://github.com/CyberTimon/RapidRAW"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :ventura

  app "RapidRAW.app"

  postflight_steps do
    run "/usr/bin/xattr", args: ["-cr", "{{appdir}}/RapidRAW.app"]
    run "/usr/bin/codesign",
        args: ["--force", "--deep", "--sign", "-", "{{appdir}}/RapidRAW.app"]
  end

  uninstall quit:   "io.github.CyberTimon.RapidRAW",
            signal: ["TERM", "io.github.CyberTimon.RapidRAW"]

  zap script: {
        executable: "/bin/sh",
        args:       ["-c", <<~SH],
          while :; do
            output=$(/usr/bin/security delete-generic-password -s io.github.CyberTimon.RapidRAW.immich -a api-key 2>&1)
            status=$?
            case "$status" in
              0) ;;
              44) break ;; # The item is already absent.
              *) printf '%s\\n' "$output" >&2; exit "$status" ;;
            esac
          done
        SH
        sudo:       false,
      },
      trash:  [
        "~/Library/Application Support/io.github.CyberTimon.RapidRAW",
        "~/Library/Caches/io.github.CyberTimon.RapidRAW",
        "~/Library/HTTPStorages/io.github.CyberTimon.RapidRAW",
        "~/Library/HTTPStorages/io.github.CyberTimon.RapidRAW.binarycookies",
        "~/Library/Logs/io.github.CyberTimon.RapidRAW",
        "~/Library/Preferences/io.github.CyberTimon.RapidRAW.plist",
        "~/Library/Saved Application State/io.github.CyberTimon.RapidRAW.savedState",
        "~/Library/WebKit/io.github.CyberTimon.RapidRAW",
      ]
end
