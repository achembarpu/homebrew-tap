cask "superset" do
  arch arm: "arm64", intel: "x64"

  version "2.0.13"
  sha256 arm:   "3ebd15f53ac99a0083d4fe29354eefdc63dbb56b64d5a9e2ff9fe12347876b9d",
         intel: "b6b056b946ad86ece8ec7bed9930ccc7163f8b0f73204c4675ed9d7d7c4e740e"

  # Paradev publishes these aliases on each pinned desktop release.
  url "https://github.com/superset-sh/superset/releases/download/desktop-v#{version}/Superset-#{arch}-mac.zip"
  name "Paradev"
  name "Superset"
  desc "Agentic IDE for orchestrating coding agents"
  homepage "https://github.com/superset-sh/superset"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true

  # The 2.0.5 release raised the app's minimum macOS version.
  if Version.new(version.to_s) >= Version.new("2.0.5")
    depends_on macos: :ventura
  else
    depends_on macos: :monterey
  end

  app "Paradev.app", target: "Superset.app"

  uninstall quit:   "com.superset.desktop",
            signal: ["TERM", "com.superset.desktop"]

  zap script: {
        executable: "/usr/bin/ruby",
        args:       ["-e", <<~'RUBY'],
          require "open3"
          home = Dir.home
          state_root = File.join(home, ".superset")
          output, status = Open3.capture2e("/bin/ps", "-x", "-o", "pid=,comm=")
          abort output unless status.success?
          output.each_line do |line|
            pid, executable = line.strip.split(/\s+/, 2)
            next unless pid && pid.to_i > 1 && pid.to_i != Process.pid && executable
            next unless executable.match?(%r{/(?:Paradev|Superset)\.app/Contents/}) ||
                        executable.start_with?(state_root + "/")

            begin
              Process.kill("TERM", pid.to_i)
            rescue Errno::ESRCH
              next
            end
            50.times do
              begin
                Process.kill(0, pid.to_i)
              rescue Errno::ESRCH
                break
              end
              sleep 0.1
            end
            begin
              Process.kill(0, pid.to_i)
              abort "App helper #{pid} did not stop; refusing to remove its data"
            rescue Errno::ESRCH
              nil
            end
          end
          ["Paradev Safe Storage", "Superset Safe Storage"].each do |service|
            loop do
              output, status = Open3.capture2e("/usr/bin/security", "delete-generic-password", "-s", service)
              break if status.exitstatus == 44
              next if status.success?

              warn output
              exit(status.exitstatus || 1)
            end
          end
        RUBY
        sudo:       false,
      },
      trash:  [
        "~/.superset",
        "~/Library/Application Support/com.superset.desktop",
        "~/Library/Application Support/Paradev",
        "~/Library/Application Support/Superset",
        "~/Library/Caches/@supersetdesktop-updater",
        "~/Library/Caches/com.superset.desktop",
        "~/Library/Caches/com.superset.desktop.ShipIt",
        "~/Library/HTTPStorages/com.superset.desktop",
        "~/Library/HTTPStorages/com.superset.desktop.binarycookies",
        "~/Library/Logs/com.superset.desktop",
        "~/Library/Logs/Paradev",
        "~/Library/Logs/Superset",
        "~/Library/Preferences/ByHost/com.superset.desktop.ShipIt.*.plist",
        "~/Library/Preferences/com.superset.desktop.plist",
        "~/Library/Saved Application State/com.superset.desktop.savedState",
        "~/Library/WebKit/com.superset.desktop",
      ]
end
