cask "jaz" do
  arch_suffix = on_arch_conditional arm: "-arm64"

  version "0.0.350"
  sha256 arm:   "e1288a5dc06fa72e990fdd4d7897f61d4b4309237801cf9a4e47cb3efe6213df",
         intel: "bbcb705994d6ec632d186e23356eab1427209eba28f9c1881b0a2e493ecbefa6"

  url "https://github.com/gluonfield/jaz/releases/download/v#{version}/Jaz-#{version}#{arch_suffix}-mac.zip"
  name "Jaz"
  desc "Personal AI workspace for coding agents on your own machines"
  homepage "https://jaz.chat/"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on macos: :ventura

  app "Jaz.app"

  uninstall quit:   "dev.wins.jaz",
            signal: ["TERM", "dev.wins.jaz"]

  zap script: {
        executable: "/usr/bin/ruby",
        args:       ["-e", <<~'RUBY'],
          require "digest"
          require "open3"

          def run!(*args)
            output, status = Open3.capture2e(*args)
            return output if status.success?

            warn output
            exit(status.exitstatus || 1)
          end

          def delete_keychain_item(service, account = nil)
            loop do
              args = ["/usr/bin/security", "delete-generic-password", "-s", service]
              args += ["-a", account] if account
              output, status = Open3.capture2e(*args)
              break if status.exitstatus == 44
              next if status.success?

              warn output
              exit(status.exitstatus || 1)
            end
          end

          home = Dir.home
          app_launchers = File.join(home, "Applications/Jaz Apps") + "/"
          processes = []
          run!("/bin/ps", "-x", "-o", "pid=,comm=").each_line do |line|
            pid, executable = line.strip.split(/\s+/, 2)
            next unless pid && pid.to_i > 1 && pid.to_i != Process.pid && executable
            next unless executable.include?("/Jaz.app/Contents/") || executable.start_with?(app_launchers)

            processes << pid.to_i
          end
          processes.each do |pid|
            begin
              Process.kill("TERM", pid)
            rescue Errno::ESRCH
              nil
            end
          end
          50.times do
            processes.select! do |pid|
              begin
                Process.kill(0, pid)
                true
              rescue Errno::ESRCH
                false
              end
            end
            break if processes.empty?

            sleep 0.1
          end
          unless processes.empty?
            abort "Jaz processes did not stop (#{processes.join(", ")}); refusing to remove app data"
          end

          # Electron/Chromium safeStorage key in the login Keychain.
          delete_keychain_item("Jaz Safe Storage")
          # The current master key lives in the Data Protection Keychain. The
          # security CLI cannot see that Keychain, so this only clears a legacy
          # login-Keychain item; the entitlement-protected item is noted in the
          # cask caveats.
          delete_keychain_item("dev.wins.jaz.master-key", "default")

          # Jaz-managed Claude profile credential, scoped to ~/.jaz/acp/claude.
          claude_config = File.join(home, ".jaz/acp/claude")
          delete_keychain_item("Claude Code-credentials-#{Digest::SHA256.hexdigest(claude_config)[0, 8]}")

          # Codex keyring credentials are scoped by the canonical CODEX_HOME.
          # Jaz currently pins its managed profile to file storage, but older
          # releases could leave this account behind.
          codex_home = File.join(home, ".jaz/acp/codex-home")
          canonical_codex_home = begin
            File.realpath(codex_home)
          rescue SystemCallError
            codex_home
          end
          codex_account = "cli|#{Digest::SHA256.hexdigest(canonical_codex_home)[0, 16]}"
          delete_keychain_item("Codex Auth", codex_account)
        RUBY
        sudo:       false,
      },
      trash:  [
        "~/.jaz",
        "~/Applications/Jaz Apps",
        "~/Library/Application Support/dev.wins.jaz",
        "~/Library/Application Support/Jaz",
        "~/Library/Application Support/jaz-desktop",
        "~/Library/Caches/dev.wins.jaz",
        "~/Library/Caches/dev.wins.jaz.app.*",
        "~/Library/Caches/dev.wins.jaz.helper*",
        "~/Library/Caches/Jaz",
        "~/Library/Caches/jaz-desktop-updater",
        "~/Library/HTTPStorages/dev.wins.jaz",
        "~/Library/HTTPStorages/dev.wins.jaz.app.*",
        "~/Library/HTTPStorages/dev.wins.jaz.binarycookies",
        "~/Library/HTTPStorages/dev.wins.jaz.helper*",
        "~/Library/Logs/dev.wins.jaz",
        "~/Library/Logs/Jaz",
        "~/Library/Preferences/dev.wins.jaz.app.*.plist",
        "~/Library/Preferences/dev.wins.jaz.helper*.plist",
        "~/Library/Preferences/dev.wins.jaz.plist",
        "~/Library/Saved Application State/dev.wins.jaz.app.*.savedState",
        "~/Library/Saved Application State/dev.wins.jaz.helper*.savedState",
        "~/Library/Saved Application State/dev.wins.jaz.savedState",
        "~/Library/WebKit/dev.wins.jaz",
        "~/Library/WebKit/dev.wins.jaz.app.*",
        "~/Library/WebKit/dev.wins.jaz.helper*",
      ]

  caveats <<~EOS
    Jaz runs an always-on local backend on 127.0.0.1:5299 and stores its state,
    agent sessions, and managed agent profiles under ~/.jaz.

    Computer-use features require Screen Recording and Accessibility
    permissions, voice input requires Microphone access, and nearby-device
    passkeys use Bluetooth. macOS may reset those grants after an update.

    Jaz includes a GitHub-based auto-updater. Use `brew upgrade --cask jaz`
    when you want Homebrew to manage the installed version.

    `--zap` stops the bundled backend and removes ~/.jaz, the Electron profile,
    caches, logs, saved state, the app launchers in ~/Applications/Jaz Apps,
    and app-owned Keychain entries. The master key in the Data Protection
    Keychain is protected by Jaz's application access group, so Homebrew
    cannot remove it; passkeys created with Jaz live in iCloud Keychain.
    Custom backend roots, custom agent profile directories, and project-local
    .jaz-* directories are not removed. The `jaz-backend` formula shares
    ~/.jaz and port 5299; stop its service before zapping this cask.
  EOS
end
