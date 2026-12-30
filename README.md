# homebrew-tap

Personal Homebrew tap for apps and CLI tools without an official Homebrew
package. Each cask and formula pins a version and SHA-256 checksum for its
upstream artifact.

## Install these packages from their official source

Use the commands below for packages previously distributed by this tap.

| Former tap package | Install command | Official source |
| --- | --- | --- |
| `agent-orchestrator` | `brew install --cask agent-orchestrator` | [Homebrew Cask](https://formulae.brew.sh/cask/agent-orchestrator) |
| `junie` | `brew install --cask junie` | [Homebrew Cask](https://formulae.brew.sh/cask/junie) |
| `kero` | `brew install --cask kero` | [Homebrew Cask](https://formulae.brew.sh/cask/kero) |
| `localvoxtral` | `brew install --cask T0mSIlver/localvoxtral/localvoxtral` | [LocalVoxtral tap](https://github.com/T0mSIlver/homebrew-localvoxtral) |
| `maki` | `brew install maki` | [Homebrew Core](https://formulae.brew.sh/formula/maki) |
| `qwen-code` | `brew install qwen-code` | [Homebrew Core](https://formulae.brew.sh/formula/qwen-code) |
| `superset` | `brew install --cask paradev` | [Homebrew Cask](https://formulae.brew.sh/cask/paradev) |
| `tuicommander` | `brew install --cask sstraus/tap/tuicommander` | [TUICommander tap](https://github.com/sstraus/homebrew-tap) |
| `waku` | `brew install --cask waku` | [Homebrew Cask](https://formulae.brew.sh/cask/waku) |
| `writer-computer` | `brew install --cask writer` | [Homebrew Cask](https://formulae.brew.sh/cask/writer) |

## Install

```bash
brew tap achembarpu/tap
brew install --cask achembarpu/tap/<cask>
brew install achembarpu/tap/<formula>
```

Once tapped, the short forms also work: `brew install --cask <cask>` and `brew install <formula>`.

## Update

```bash
brew update
brew upgrade --cask achembarpu/tap/<cask>    # or: brew upgrade --cask <cask>
brew upgrade achembarpu/tap/<formula>        # or: brew upgrade <formula>
```

## Uninstall

```bash
brew uninstall --cask --zap achembarpu/tap/<cask>  # casks, including app data
brew uninstall achembarpu/tap/<formula>             # formulae
```

`--zap` opts into removing local app state, including sessions, daemon data,
models, caches, preferences, and app-owned credentials. Shared resources used
by the app are included, such as Dictate Anywhere's FluidAudio models. Ordinary
cask uninstall keeps this data. See [the cask cleanup audit](docs/cask-zap-audit.md)
for the storage locations checked for each app.

Formulae do not support cask-style `zap` cleanup. Remove formula-specific
user data manually using the command in the formula's caveats.

## Available casks

| Cask | What | Notes |
| --- | --- | --- |
| `clearly` | Native Markdown editor with live preview (universal, macOS 15+) | Developer ID signed and notarized; uses the Sparkle appcast for `livecheck` and supports automatic updates. Scratchpads and preferences are removed by `zap`. |
| `happier` | Cross-device client for coding agents (Apple Silicon & Intel, macOS 13+) | Adapted from upstream's draft cask. Developer ID signed and notarized, with signed in-app updates. First launch can set up the CLI and daemon. `zap` stops local services and removes shared `~/.happier` state, models, app-owned CLI links, and credentials derived from managed Claude homes. |
| `intent` | Desktop workspace for coordinating AI coding agents (Apple Silicon, macOS 13+) | Developer ID signed and notarized; auto-updates from GitHub Releases. `zap` removes local settings, credentials, and workspace, note, task, and agent data stored by `intentd`; cross-device iCloud records remain. |
| `jaz` | Personal AI workspace for coding agents with an always-on local backend (Apple Silicon & Intel, macOS 13+) | Developer ID signed and notarized; uses its GitHub electron-updater feed. Shares `~/.jaz` with the `jaz-backend` formula. `zap` stops the bundled backend and removes its state, Electron profile, app launchers, and app-owned Keychain entries; the Data Protection Keychain master key and iCloud passkeys remain. |
| `mowglii-mdv` | Native Markdown viewer with Quick Look and a command-line tool (universal, macOS 13+) | Developer ID signed and notarized; uses Mowglii's pinned S3 release artifact and Sparkle appcast for `livecheck` and in-app updates. The optional command-line tool is installed from the app menu; `zap` removes its app-owned link. |
| `tqbf-mdv` | Native Markdown viewer with history, bookmarks, and a TOC sidebar (Apple Silicon, macOS 13+) | Developer ID signed and notarized. `zap` removes history, bookmarks, caches, and the app-owned CLI link. |
| `mac-dictate-anywhere` | On-device voice dictation for any macOS app (universal, macOS 14+) | Developer ID signed and notarized; uses its Sparkle appcast for `livecheck` and in-app updates. Requires Microphone and Accessibility permissions. `zap` removes recovery recordings, app-owned API keys, and downloaded speech models. FluidAudio cleanup covers the eleven supported model directories and preserves unrelated SDK data. |
| `optcgsim` | Unofficial practice tool for the One Piece Card Game (universal Mac build) | Ad-hoc signed, not notarized; the cask clears quarantine and re-signs in `postflight`. The in-app auto-patcher handles offline minor versions only; online-launchable versions require a cask update. |
| `podium` | Multi-agent orchestrator for coding agents (Apple Silicon & Intel, macOS 11+) | Developer ID signed and notarized; uses its signed in-app updater. Requires agent CLIs to be installed and authenticated separately. Podium application data, including `~/.podium` daemon state, is removed by `zap`. |
| `rapidraw` | Non-destructive GPU-accelerated RAW photo editor (Apple Silicon & Intel, macOS 14+) | Standard build. `zap` removes local settings, downloaded models, caches, and the saved Immich API key. |
| `zeron` | Desktop app for controlling coding agents locally (Apple Silicon, macOS 12+) | Developer ID signed and notarized; includes an in-app updater and optional multi-device workspace sync. Local data under `~/.zeron` is removed by `zap`. |

## Formulas

| Formula | What | Notes |
| --- | --- | --- |
| `atomic` | Verifiable coding agent runtime | Uses Atomic's pinned self-contained macOS release archive. Authentication, settings, sessions, and other user data live under ~/.atomic. Upstream does not provide a built-in sandbox or command-level shell permission gate. |
| `junie-local` | `junie-local-setup` command for Junie CLI's optional local model (JetBrains MLX engine + Qwen weights) | The pinned installer requires Apple M4 or newer, at least 40 GB RAM, and macOS 26 or later. Downloads land in `~/.local/share/junie-local`, outside Homebrew. |
| `prime-agent` | Self-improving coding and research agent | Node.js formula using the pinned GitHub release package. Requires Node.js 22; npm dependencies are installed into the formula keg. User data under ~/.prime/agent is not removed on uninstall. |
| `deepseek-harness` | Plugin-based AI agent harness (`dsh`) | Node.js formula using the pinned npm release package. Uses Homebrew's Node.js and pnpm dependencies; npm dependencies are installed into the formula keg. Profiles, credentials, sessions, and user-installed plugins live under ~/.dsh. Upstream does not guarantee sandbox isolation. |
| `jaz-backend` | Always-on Jaz backend and `jaz` CLI | Installs the pinned macOS backend build for Apple Silicon and Intel. Run it with `brew services start jaz-backend`; it listens on 127.0.0.1:5299 and stores state under ~/.jaz, shared with the `jaz` cask. Uninstall leaves user data. |
| `qm` | Deployment CLI for portable QM deployments | Node.js formula using the pinned npm package. Deployments require their target-specific tools and credentials, and deployment directories are not removed on uninstall. |
| `yknotify` | CLI that detects when a YubiKey needs touch on macOS | Built from an immutable, commit-pinned source archive because upstream has no releases or tags; emits JSON events to stdout. Optional fixed macOS notifications run in a Homebrew-managed LaunchAgent after `brew services start yknotify`. |

## Adding a cask or formula

Agents should use the repeatable `add-package` workflow in
`.agents/skills/homebrew-package-maintenance/SKILL.md`. It covers artifact
selection, signing, user-data cleanup, README synchronization, and verification.

For GitHub-release casks, the generator remains available:

```bash
./scripts/add-cask.sh <owner>/<repo> --no-write
```

Run `./scripts/add-cask.sh --help` for all options. Formulae and exceptional
artifacts require the manual workflow described by the skill.

## Bumping a cask or formula

```bash
./scripts/add-cask.sh <owner>/<repo> --existing <name>  # casks
```

This rewrites `version`, `sha256`, and `url` in place for casks, keeping `desc`,
`zap`, and `caveats`. For versioned release formulae, use `brew bump`. Run
`brew style` and `brew audit` before committing a manual bump.

### Updating `optcgsim`

`optcgsim` has no `livecheck` — the app ships via Dropbox/Google Drive, not a
GitHub release, so `add-cask.sh` can't drive it. Run
`./scripts/update-optcgsim.sh --dry-run` first, then the script without flags
(see `.agents/skills/update-optcgsim/SKILL.md` for the full workflow).
The check reads the Mac archive's ZIP directory and version-bearing binary
using bounded HTTP byte ranges, since the archive can be newer than the RSS
feed. A new build is downloaded in full to verify it and compute its SHA-256.

### Updating `junie-local`

`junie-local` is pinned to a specific commit of
`jetbrains-junie/junie:local/install.sh` (URL contains the 40-char SHA;
`version` is the commit's `YYYY.MM.DD`). No `livecheck` — the authority is the
latest commit touching that path. Run `./scripts/update-junie-local.sh
--dry-run` first, then the script without flags. It authenticates via
`GH_TOKEN`/`GITHUB_TOKEN`, fetches the latest SHA via the GitHub API, downloads
the raw file, recomputes `sha256`, and rewrites `url`/`version`/`sha256`.

## Automation

`.github/workflows/autobump.yml` runs daily at 06:17 UTC and on
`workflow_dispatch`:

The workflow uses the repository-scoped `HOMEBREW_GITHUB_API_TOKEN` secret to
read upstream release metadata, push bump branches, and manage pull requests.

- `autobump` — uses `brew livecheck` to find updates and runs Homebrew's cask
  or formula bump command in write-only mode to prepare and validate each
  commit. `scripts/autobump.sh` checks the exact bump branch through GitHub's PR
  API, publishes a PR for each update, and closes superseded PRs once the new
  one is open.

- `bump-optcgsim` — inspects the current Mac archive and opens a PR when its
  verified version is newer than the pinned cask.

- `bump-junie-local` — runs `scripts/update-junie-local.sh` (see above) and
  opens a PR when the pinned SHA differs.

There is no separate `brew style`/`brew audit` CI job. Autobump validates its
own changes; for manual bumps, verify locally with `brew style` and
`brew audit` before committing (see Verification above). `brew audit --new`
admission rules do not apply to a personal tap.

## Notes

- The tap itself is MIT licensed ([LICENSE](LICENSE)); each cask and formula additionally
  inherits its upstream app's license.
- Ad-hoc-signed / un-notarized releases are common for small apps. Two
  patterns are safe: `--re-sign` (local `xattr -cr` + ad-hoc re-sign in
  `postflight`, matching what the app's own installer would do) or a
  `preflight`/`installer` step the app ships. If an app needs signing magic
  you don't understand, don't add it here.
