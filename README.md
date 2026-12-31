# jakobhviid/homebrew-tap

A personal [Homebrew](https://brew.sh) tap — prebuilt CLI tools and desktop apps for
macOS and Linux.

```sh
brew trust --tap jakobhviid/tap   # Homebrew 6 won't load a third-party tap until it's trusted
brew tap jakobhviid/tap
brew install jakobhviid/tap/<tool>
```

Where a prebuilt bottle exists, `brew install` pours a binary directly — no C
toolchain or Xcode required, which matters on minimal servers and immutable
distros. Platforms without a matching bottle fall back to a direct download.

The catalog mixes formulae and casks. A cask ships a prebuilt desktop app —
launcher entry and icon included — and installs with the same command; run
`brew info jakobhviid/tap/<tool>` to see which kind an entry is.

## Tools

<!-- BEGIN TOOLS (auto-generated from Formula/*.rb and Casks/*.rb — do not edit by hand) -->
| Tool | What it does | Platforms |
| --- | --- | --- |
| [amdl](https://github.com/jakobhviid/amdl) | Maintain a uniform Opus music library: complete tags, cover art, and lyrics | macOS, Linux (x86_64, arm64) |
| [cera](https://github.com/jakobhviid/cera) | Proton Mail, Calendar and Contacts (unofficial) | Linux (x86_64) |
| [cera@beta](https://github.com/jakobhviid/cera) | Proton Mail, Calendar and Contacts (unofficial, beta channel) | macOS (arm64) · Linux (x86_64) |
| [claude-desktop-linux](https://code.claude.com/docs/en/desktop-linux) | Anthropic's Claude desktop client | Linux (x86_64, arm64) |
| [context-manager](https://github.com/jakobhviid/context-manager) | Share agent skills, personas and context space templates through git registries | macOS, Linux (x86_64, arm64) |
| [crw](https://github.com/us/crw) | Turn URLs into clean markdown or JSON — scrape, crawl, search, MCP server | macOS, Linux (x86_64, arm64) |
| [dotsync](https://github.com/jakobhviid/dotsync) | Sync user-level config between machines through a cloud folder, using symlinks | macOS, Linux (x86_64, arm64) |
| [grove](https://github.com/jakobhviid/grove) | Portable git shortcuts plus a multi-repo overview & sync, for any shell | macOS, Linux (x86_64, arm64) |
| [immich-mount](https://jakob.hviid.phd/immich-mount/) | Your Immich photos and videos as a drive in your file manager (unofficial) | macOS (x86_64, arm64) · Linux (x86_64) |
| [immich-mount-headless](https://github.com/jakobhviid/immich-mount) | Immich photos and videos as a drive, without the desktop app (unofficial) | Linux (x86_64, arm64) |
| [llama-matrix](https://github.com/jakobhviid/llama-matrix) | Measure llama-swap model memory footprints and generate a co-residency matrix so as many models run concurrently as physically fit - without exceeding VRAM | macOS, Linux (x86_64, arm64) |
| [mistral-vibe-app-linux](https://mistral.ai/products/vibe/) | AI chat and coding agent | Linux (x86_64) |
| [nextcloud-office-linux](https://nextcloud.com/office/) | Desktop editors for documents, spreadsheets and presentations | Linux (x86_64, arm64) |
| [opencode-provider-manager](https://github.com/jakobhviid/opencode-provider-manager) | Install & manage the opencode-provider-manager plugin for opencode | macOS, Linux (x86_64, arm64) |
| [orca-linux](https://onorca.dev/) | IDE for orchestrating AI coding agents across terminals and worktrees | Linux (x86_64, arm64) |
| [paseo-linux](https://paseo.sh/) | Self-hosted control plane for running coding agents from any device | Linux (x86_64) |
| [proton-authenticator-linux](https://proton.me/authenticator) | Two-factor authentication code generator | Linux (x86_64) |
| [proton-drive-cli](https://proton.me/drive) | Access Proton Drive end-to-end encrypted cloud storage from the terminal | macOS, Linux (x86_64, arm64) |
| [proton-mail-bridge-linux](https://proton.me/mail/bridge) | Use Proton Mail with any IMAP/SMTP email client | Linux (x86_64) |
| [proton-mail-linux](https://proton.me/mail) | Encrypted email client | Linux (x86_64) |
| [proton-meet-linux](https://proton.me/meet) | End-to-end encrypted video conferencing | Linux (x86_64) |
| [proton-pass-linux](https://proton.me/pass) | Password manager | Linux (x86_64) |
| [pwtune](https://github.com/jakobhviid/pwtune) | Measure any speaker with any mic and build a PipeWire EQ profile | Linux (x86_64, arm64) |
| [temper](https://github.com/jakobhviid/temper) | Converge a machine to a declared spec kept in a folder of human-readable files | macOS, Linux (x86_64, arm64) |
| [verso](https://jakob.hviid.phd/verso/) | Gallery, drive and tray for an Immich photo library (unofficial) | macOS (x86_64, arm64) · Linux (x86_64) |
| [verso@beta](https://jakob.hviid.phd/verso/) | Gallery, drive and tray for an Immich photo library (unofficial, beta channel) | macOS (x86_64, arm64) · Linux (x86_64) |
| [vox-nubis](https://github.com/jakobhviid/vox-nubis) | Chat and calls for Nextcloud Talk (unofficial) | macOS (arm64) · Linux (x86_64) |
| [vox-nubis@beta](https://github.com/jakobhviid/vox-nubis) | Chat and calls for Nextcloud Talk (unofficial, beta channel) | macOS (arm64) · Linux (x86_64) |
<!-- END TOOLS -->

Each tool's own repository (linked above) is the place for its usage docs. Some
formulae print setup notes on install and need runtime pieces the table doesn't
capture — e.g. `pwtune` needs PipeWire, `grove` has an optional shell-alias
setup step, and `proton-drive-cli` can use `pass` as a keyring on headless
Linux. Run `brew info jakobhviid/tap/<tool>` to see a tool's caveats and deps.

## Managing tools

```sh
brew search jakobhviid/tap/       # list everything in this tap
brew info jakobhviid/tap/<tool>   # description, version, homepage, deps, caveats
brew upgrade <tool>               # update to the latest release
brew uninstall <tool>             # remove a tool
brew untap jakobhviid/tap         # remove the tap entirely
```

## How this tap is maintained

- **Nothing reaches `main` untested.** Every change made unattended goes
  through the same three steps: propose it on a scratch branch, install and
  test it on every platform it claims, and land each package that passed —
  which is why version bumps land as commits like `temper 1.26.0`. One broken
  package holds back only itself, and gets one GitHub issue (label
  `ci-failure`) that closes itself once it passes again. No open issues means
  everything is current.
- **A red run is news.** Network trouble is retried with growing pauses
  (apt mirrors, downloads, upstream feeds and the GitHub API) before it can
  fail anything, and a release whose files are still uploading is left for
  the next run instead of failing. A real failure turns its run red once. The
  next runs leave the issue open but do not retest the identical candidate,
  so they stay green. It is retested, and red again if still broken, when
  upstream releases again, when the package or the workflows change, a week
  later as a reminder, or when the workflow is run by hand.
- **Formulae are generated, not hand-written.** Each tool's own release CI
  renders its formula and pushes it to `auto/formula-<name>` here, and the gate
  workflow lands it once it installs and passes `brew test`. Bottles are built
  in CI, attached to that tool's GitHub release, and pinned by `sha256` in the
  formula. The two formulae whose upstream isn't ours, `crw` and
  `proton-drive-cli`, are bumped daily here instead by
  `scripts/bump-formula.py`, which repackages upstream's x86_64 Linux binary as
  a bottle and publishes it in this repo's releases.
- **Casks are bumped daily** from upstream's releases, through the same steps.
  A daily freshness check (`brew livecheck`) also flags any package left behind
  upstream, in case whatever should have moved it has quietly stopped.
- **The tool list above is generated too.** `scripts/gen-readme.py` reads every
  `Formula/*.rb` and `Casks/*.rb` and rewrites the table between the
  `BEGIN TOOLS` / `END TOOLS` markers. Landing a package runs it, and CI fails
  any other change to `Formula/` or `Casks/` that leaves the table behind, so
  the catalog can't drift — nothing here is a hand-kept list.
  To refresh it locally: `python3 scripts/gen-readme.py` (or `--check` in CI).
- **ArtCraft's Crafting Apps live in homebrew/cask.** This tap used to carry
  them as `*craft-linux` casks, from when the official casks dropped a bare
  AppImage on Linux. Homebrew now adds the AppImage's launcher entry and icon
  itself, and ArtCraft Launcher has an official cask too, so use the plain
  names: `brew install --cask photocraft`, `brew install --cask
  artcraft-launcher`. `tap_migrations.json` points each old `-linux` name at
  its official cask, so an existing install moves over on the next
  `brew update`, and a Brewfile that still names it installs the official one.
- **NaviBeat lives in its developer's tap.** `navibeat-linux` started here and
  is now the official cask in
  [nenadjokic/homebrew-tap](https://github.com/nenadjokic/homebrew-tap), which
  NaviBeat's own release script bumps the same day a release lands:
  `brew install --cask nenadjokic/tap/navibeat-linux`. Homebrew will not move
  an install into a tap you have not trusted, so `tap_migrations.json` points
  the old name there and `brew update` says, once, what to run. Until then an
  install from this tap stays on the version it has:

  ```sh
  brew tap nenadjokic/tap
  brew trust nenadjokic/tap/navibeat-linux
  brew reinstall navibeat-linux
  ```

  After that, a Brewfile that still names `jakobhviid/tap/navibeat-linux`
  installs the official one.
