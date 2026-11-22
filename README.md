# homebrew-tap

Personal Homebrew tap for apps and CLI tools that have no official Homebrew package
(or whose official package you would rather not trust). Every cask and formula here is a thin, pinned wrapper over a
specific upstream artifact (normally a GitHub release): exact `version` + `sha256`, no `:no_check`, no
auto-updating URLs. The cask/formula file is the contract.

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
| `agent-orchestrator` | Desktop workspace for orchestrating coding agents (Apple Silicon & Intel, macOS 11+) | Developer ID signed and notarized; Homebrew preserves the release ZIP metadata and the upstream signature. Application, daemon, session, and telemetry data live under `~/.ao` and are removed by `zap`. |
| `clearly` | Native Markdown editor with live preview (universal, macOS 15+) | Developer ID signed and notarized; uses the Sparkle appcast for `livecheck` and supports automatic updates. Scratchpads and preferences are removed by `zap`. |
| `happier` | Cross-device client for coding agents (Apple Silicon & Intel, macOS 13+) | Adapted from upstream's draft cask. Developer ID signed and notarized, with signed in-app updates. First launch can set up the CLI and daemon. `zap` stops local services and removes shared `~/.happier` state, models, app-owned CLI links, and credentials derived from managed Claude homes. |
| `intent` | Desktop workspace for coordinating AI coding agents (Apple Silicon & Intel, macOS 13+) | Developer ID signed and notarized; auto-updates from GitHub Releases. `zap` removes local settings, credentials, and workspace, note, task, and agent data stored by `intentd`; cross-device iCloud records remain. |
| `junie` | JetBrains Junie AI coding agent CLI (Apple Silicon & Intel) | Developer ID signed and notarized; no `postflight` needed. Installs `junie.app` and links the CLI onto PATH. Updates via `brew upgrade`, not the binary's built-in self-updater. `zap` removes Junie state and local `junie-cli` credentials. |
| `kero` | Keyboard-first terminal workspace with projects, sessions, and git (macOS 15.6+) | Developer ID signed and notarized; uses Sparkle for in-app updates. Kero application data is removed by `zap`. |
| `mowglii-mdv` | Native Markdown viewer with Quick Look and a command-line tool (universal, macOS 13+) | Developer ID signed and notarized; uses Mowglii's pinned S3 release artifact and Sparkle appcast for `livecheck` and in-app updates. The optional command-line tool is installed from the app menu; `zap` removes its app-owned link. |
| `tqbf-mdv` | Native Markdown viewer with history, bookmarks, and a TOC sidebar (Apple Silicon, macOS 13+) | Developer ID signed and notarized. `zap` removes history, bookmarks, caches, and the app-owned CLI link. |
| `localvoxtral` | Realtime, fully local dictation menu-bar app (Apple Silicon, macOS 15+) | Releases are ad-hoc signed, not notarized; the cask clears quarantine and re-signs in `postflight`. `zap` removes app data, catalog model caches, the login agent, local credentials, and app-owned agent/shell integrations while preserving unrelated settings. |
| `mac-dictate-anywhere` | On-device voice dictation for any macOS app (universal, macOS 14+) | Developer ID signed and notarized; uses its Sparkle appcast for `livecheck` and in-app updates. Requires Microphone and Accessibility permissions. `zap` removes recovery recordings, app-owned API keys, and downloaded speech models. FluidAudio cleanup covers the eleven supported model directories and preserves unrelated SDK data. |
| `opencamrahub` | Native virtual webcam with framing and colour correction (Apple Silicon, macOS 14+) | Developer ID signed and notarized. Requires Camera access and camera extension approval. `zap` removes saved scenes, app settings, and the shared control socket. |
| `optcgsim` | Unofficial practice tool for the One Piece Card Game (universal Mac build) | Ad-hoc signed, not notarized; the cask clears quarantine and re-signs in `postflight`. The in-app auto-patcher handles offline minor versions only; online-launchable versions require a cask update. |
| `podium` | Multi-agent orchestrator for coding agents (Apple Silicon & Intel, macOS 11+) | Developer ID signed and notarized; uses its signed in-app updater. Requires agent CLIs to be installed and authenticated separately. Podium application data, including `~/.podium` daemon state, is removed by `zap`. |
| `superset` | Agentic IDE for orchestrating coding agents (Apple Silicon & Intel, macOS 12+) | Developer ID signed and notarized; uses its in-app updater and architecture-specific GitHub release archives. Superset application data, including `~/.superset` and its Electron profile, is removed by `zap`. |
| `tuicommander` | AI-native IDE for orchestrating coding agents (Apple Silicon, macOS 10.13+) | Developer ID signed and notarized; checks for updates on startup. The current macOS release is Apple Silicon only. Application data is removed by `zap`. |
| `waku` | Native app for local coding agents (Apple Silicon, macOS 13+) | Developer ID signed and notarized; uses Sparkle for in-app updates. Projects, sessions, and transcripts are stored locally and removed by `zap`. |
| `writer-computer` | Native Markdown writing environment (Apple Silicon, macOS 10.15+) | Developer ID signed and notarized; uses its in-app updater and the pinned GitHub DMG. App data is removed by `zap`. |
| `zeron` | Desktop app for controlling coding agents locally (Apple Silicon, macOS 12+) | Developer ID signed and notarized; includes an in-app updater and optional multi-device workspace sync. Local data under `~/.zeron` is removed by `zap`. |

## Formulas

| Formula | What | Notes |
| --- | --- | --- |
| `atomic` | Verifiable coding agent runtime | Uses Atomic's pinned self-contained macOS release archive. Authentication, settings, sessions, and other user data live under ~/.atomic. Upstream does not provide a built-in sandbox or command-level shell permission gate. |
| `junie-local` | `junie-local-setup` command for the optional local model of the `junie` cask (JetBrains MLX engine + Qwen weights) | Vendored verbatim at a pinned upstream revision — no curl pipes. Upstream hard-gates: Apple M5+, >=40 GB RAM, macOS 26+. Downloads land in ~/.local/share/junie-local, outside brew. |
| `prime-agent` | Self-improving coding and research agent | Node.js formula using the pinned GitHub release package. Requires Node.js 22; npm dependencies are installed into the formula keg. User data under ~/.prime/agent is not removed on uninstall. |
| `deepseek-harness` | Plugin-based AI agent harness (`dsh`) | Node.js formula using the pinned npm release package. Uses Homebrew's Node.js and pnpm dependencies; npm dependencies are installed into the formula keg. Profiles, credentials, sessions, and user-installed plugins live under ~/.dsh. Upstream does not guarantee sandbox isolation. |
| `qwen-code` | Open-source AI coding agent for the terminal (Apple Silicon & Intel, macOS) | Uses Qwen Code's pinned standalone macOS release and bundled Node.js runtime. `scripts/update-arch-formula.sh` updates both architecture assets. User configuration is not removed on uninstall. |
| `maki` | Efficient AI coding agent with Lua plugins (Apple Silicon & Intel, macOS) | Uses Maki's pinned native macOS release. `scripts/update-arch-formula.sh` updates both architecture assets. User configuration and sessions are not removed on uninstall. |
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

This rewrites `version`, `sha256`, and `url` in place for casks, keeping your `desc`,
`zap`, and `caveats`. For formulae, use the dedicated architecture updater
for `qwen-code` and `maki`; ordinary versioned release formulas can use
`brew bump`. The architecture updater checks Git tags in numeric version order,
verifies stable releases with both macOS assets, and only upgrades the current pin.
Run its offline fixtures with `python3 scripts/test-update-arch-formula.py`.
Then run `brew style`, `brew audit`, commit, and push — clients
run `brew update && brew upgrade`.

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

The workflow requires the `HOMEBREW_GITHUB_API_TOKEN` repository secret. Use a
repository-scoped GitHub token because Homebrew's PR helper cannot use the
default Actions `GITHUB_TOKEN`.

- `autobump` — runs `brew bump --no-fork --open-pr <package>` for each
  supported livecheck-enabled cask and formula handled by the generic path,
  including `deepseek-harness`, `prime-agent`, `qm`, and `zeron`. Each automated
  package gets its own PR.
  The job de-duplicates against open PRs and runs `brew audit` and `brew style`
  inline.

- `bump-optcgsim` — inspects the current Mac archive and opens a PR when its
  verified version is newer than the pinned cask.

- `bump-junie-local` — runs `scripts/update-junie-local.sh` (see above) and
  opens a PR when the pinned SHA differs.

- `bump-arch-formulae` — runs `scripts/update-arch-formula.sh` for `qwen-code`
  and `maki`, downloading and hashing both macOS architecture assets before it
  opens one PR per formula.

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
