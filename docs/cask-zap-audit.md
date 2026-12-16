# Cask cleanup audit

This audit records the inspected version and cleanup scope for each cask. Every cask quits its
verified bundle identifier with a TERM fallback. Ordinary uninstall preserves
user data; `--zap` opts into removing the documented local state. Each cask
includes its macOS caches, HTTP storage and cookies, logs, preferences, saved
state, and WebKit storage. Paths that do not exist are harmless.

Cleanup stops app-owned services and helpers before removing their data.
Keychain cleanup repeats until the app-owned service has no matching local
items; only item-not-found is a successful no-op. CLI cleanup normalizes link
targets before checking app ownership, preserving foreign links and commands.
Shared models are scoped to the verified model directories and
repository locks, rather than the entire SDK or Hugging Face cache.

| Cask and version | Additional cleanup and boundaries | Evidence |
| --- | --- | --- |
| `clearly` 3.3.0 | `Application Support/Clearly`, separate `Application Support/Scratchpads`, and app-owned legacy `~/.local/bin/clearly` link | [Diagnostic log](https://github.com/Shpigford/clearly/blob/v3.3.0/Packages/ClearlyCore/Sources/ClearlyCore/Diagnostics/DiagnosticLog.swift), [scratchpads](https://github.com/Shpigford/clearly/blob/v3.3.0/Clearly/ScratchpadStore.swift), and [CLI history](https://github.com/Shpigford/clearly/blob/v3.3.0/CHANGELOG.md) |
| `happier` 0.2.17 | Desktop profile, browser state and voice caches; shared `~/.happier` CLI/runtime channels, accounts, sessions, managed workspaces, relays, logs and memory models; stop user services and managed daemons; remove owned CLI shims and the marked default Desktop PATH entry; delete current-account Claude credentials only for identified managed Claude homes | Adapted from [upstream's draft cask](https://github.com/happier-dev/happier/blob/ui-desktop-v0.2.17/packaging/homebrew/Casks/happier.rb). Pinned [identity](https://github.com/happier-dev/happier/blob/ui-desktop-v0.2.17/apps/ui/src-tauri/tauri.conf.json), [CLI state](https://github.com/happier-dev/happier/blob/ui-desktop-v0.2.17/apps/cli/src/configuration.ts), [runtime layout](https://github.com/happier-dev/happier/blob/ui-desktop-v0.2.17/packages/cli-common/src/firstPartyRuntime/installLayout.ts), [service labels](https://github.com/happier-dev/happier/blob/ui-desktop-v0.2.17/apps/cli/src/daemon/service/plan.ts), [relays](https://github.com/happier-dev/happier/blob/ui-desktop-v0.2.17/packages/cli-common/src/firstPartyRuntime/relayRuntime.ts), [models](https://github.com/happier-dev/happier/blob/ui-desktop-v0.2.17/apps/cli/src/daemon/memory/memoryIndexPaths.ts), [shell entries](https://github.com/happier-dev/happier/blob/ui-desktop-v0.2.17/packages/cli-common/src/firstPartyRuntime/ensureHappierCliPathExposure.ts), and [path-derived Keychain services](https://github.com/happier-dev/happier/blob/ui-desktop-v0.2.17/apps/cli/src/backends/claude/connectedServices/nativeAuth/claudeCodeMacOsKeychain.ts). Both DMGs pass strict verification and Gatekeeper's Notarized Developer ID assessment; no re-signing. Global Claude logins and unrelated homes/accounts are preserved. |
| `intent` 2.201.1 | `Application Support/intent-cloudlands`, `intentd`, legacy `Intent` profile, updater cache and ByHost preferences; stop local helpers and delete local `intent Safe Storage` keys. Preserve synchronizable iCloud backend and guest-session records | Pinned [release archive](https://github.com/intent-hq/cloudlands-releases/releases/tag/v2.201.1): `app.asar/package.json`, `dist/main/index.js`, `dist/features/backend/main/intentd-data-dir.js`, Keychain sync modules, and `app-update.yml`. The packaged Electron name is lowercase `intent`. ByHost updater preference ownership also confirmed by the read-only machine audit. |
| `mac-dictate-anywhere` 2.12.14,56 | `Application Support/Dictate Anywhere`, recovery recordings and S1-mini; the eleven supported FluidAudio model directories, preserving unrelated models, language variants and SDK datasets; three API-key Keychain services | Pinned [source](https://github.com/hoomanaskari/mac-dictate-anywhere/tree/v2.12.14/Dictate%20Anywhere): `DictationRecovery.swift`, `S1MiniModelManager.swift`, `TranscriptionEngine.swift`, and `Settings.swift`. FluidAudio 0.17.5's [repository directory rules](https://github.com/FluidInference/FluidAudio/blob/0b1f46289fe27d95b5e66ad8be46e64f5ee02ae7/Sources/FluidAudio/ModelNames.swift) determine the exact cache names; the cask and fixtures enumerate all eleven. |
| `mowglii-mdv` 1.2.0,144 | `com.mowglii.MDV` storage and the app-owned `~/.local/bin/mdv` link | Pinned [DMG](https://mowglii.s3.us-east-1.amazonaws.com/mdv/MDV-144-1.2.0.dmg): `MDV.app/Contents/Info.plist` and executable strings identifying `Contents/bin/mdv` |
| `optcgsim` 1.46b | Current `Application Support/com.Batsu.OPTCGSim` and legacy `Batsu/OPTCGSim`; bundled OPBounty's Godot profile, saved credentials, decks, history, images, logs and downloaded updates; quit both apps and clean their macOS storage | Both `Info.plist` files in the [pinned Mac archive](../Casks/optcgsim.rb) confirm `com.Batsu.OPTCGSim` and `com.smallindiedev.opbounty`. The bundled `OPBounty.pck` includes login and updater scripts and references `user://package_manager/packs` inside the covered Godot profile. The 1.44a inspection identified the existing deck, history, credential, image and updater paths. |
| `podium` 0.3.1 | `~/.podium` daemon settings, sessions and logs, plus `app.podium.desktop` browser/native storage. Preserve separately installed agent/provider CLIs and logins | Pinned [bootstrap](https://github.com/madeinorbit/podium/blob/v0.3.1/apps/desktop/src-tauri/src/bootstrap.rs), [logging](https://github.com/madeinorbit/podium/blob/v0.3.1/apps/desktop/src-tauri/src/logging.rs), and [bundle identity](https://github.com/madeinorbit/podium/blob/v0.3.1/apps/desktop/src-tauri/tauri.conf.json). The bootstrap also supports a custom `PODIUM_STATE_DIR`, which is not removed automatically. |
| `tqbf-mdv` 1.5.1 | `Application Support/mdv` history, bookmarks and help cache; app-owned `/usr/local/bin/mdv` link | Pinned [database](https://github.com/tqbf/mdv/blob/v1.5.1/mdv/Database.swift) and [CLI installer](https://github.com/tqbf/mdv/blob/v1.5.1/mdv/CLIInstaller.swift). Metadata-preserving extraction of the pinned ZIP passes strict signature verification and Gatekeeper's Notarized Developer ID assessment; no re-signing. |
| `zeron` 0.2.138 | `~/.zeron`, including engine login/session state and profiles, plus `sh.zeron.app` storage. Preserve external provider CLI credentials; the iOS Keychain service belongs to the separate mobile client | Pinned [engine state](https://github.com/zeronsh/zeron/blob/v0.2.138/crates/engine/src/lib.rs), [provider accounts](https://github.com/zeronsh/zeron/blob/v0.2.138/crates/engine/src/agent_accounts.rs), and [identity](https://github.com/zeronsh/zeron/blob/v0.2.138/dist/macos/Info.plist). |

This audit covers default local storage and known legacy paths. Custom data or
model locations, user-selected documents and projects, developer test/build
profiles, external agent installations, system relays, and remote/iCloud data
need explicit ownership and cleanup rules. Shared model downloads used by an
app are included even when another app can reuse them. macOS filesystem and
Keychain permissions still apply; permission errors must not be treated as
successful cleanup.

Run `brew ruby scripts/test-cask-zap.rb` for temporary filesystem fixtures for
all casks. The suite checks data removal, unrelated data preservation,
ordinary-uninstall behavior, helper ownership, credential scope, and error
propagation. Processes, launch services and Keychain access are faked; the
suite never uninstalls an app or reads real credentials.
