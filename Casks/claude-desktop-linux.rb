cask "claude-desktop-linux" do
  arch arm: "arm64", intel: "amd64"

  version "19.56994.1"
  sha256 arm64_linux:  "1d48503d285e4327775e5caf5b402f8f0fa7137ecf260ba12174ad8628b86427",
         x86_64_linux: "6e21df9869669ed53585bf2c6d16e8b8d8f07a5eb26d259f2bd3b2490fe887b0"

  # Why Anthropic's apt pool: since 2026-06-30 Anthropic publishes Claude
  # Desktop for Linux itself, as a .deb in a signed apt repository, and this is
  # that file byte for byte. The pool keeps earlier versions, so a pinned
  # version stays downloadable after the next release. The hashes come from the
  # repository's own Packages index (scripts/bump-claude.py).
  url "https://downloads.claude.ai/claude-desktop/apt/stable/pool/main/c/claude-desktop/claude-desktop_#{version}_#{arch}.deb"
  name "Claude Desktop"
  desc "Anthropic's Claude desktop client"
  homepage "https://code.claude.com/docs/en/desktop-linux"

  # Why the Packages index: it is the feed apt itself reads, so "latest" here
  # is what an `apt upgrade` on Debian would install. It lists every version
  # still in the pool, and livecheck takes the highest. The amd64 index stands
  # in for both: the bump checks that arm64 carries the same version.
  livecheck do
    url "https://downloads.claude.ai/claude-desktop/apt/stable/dists/stable/main/binary-amd64/Packages"
    regex(/^Version:\s*(\d+(?:\.\d+)+)$/i)
  end

  # Why libarchive: a .deb is an `ar` archive with a compressed tarball inside,
  # and Homebrew has no unpack strategy for it. Neither `ar` nor `bsdtar` is in
  # Fedora Atomic's base image, and `dpkg-deb` is Debian's, so the tool comes
  # from Homebrew. bsdtar reads the `ar` wrapper and whatever compression the
  # inner tarball uses.
  depends_on formula: "libarchive"
  # Why: the payload is a glibc Linux build. Anthropic builds it for amd64 and
  # arm64, which are Homebrew's two Linux architectures.
  depends_on linux: :any

  # Why no launcher of our own: upstream's /usr/bin entry is a relative symlink
  # straight to the Electron binary, and the app itself decides between Wayland
  # and X11 (Electron 45 picks native Wayland whenever WAYLAND_DISPLAY is set).
  # Nothing in the app names /usr/lib/claude-desktop, so the tree runs from the
  # Caskroom unchanged.
  binary "usr/bin/claude-desktop"
  # Why upstream's reverse-DNS filename: on Wayland the shell ties a window to
  # its launcher by matching the window's app_id (com.anthropic.Claude, from the
  # app's desktopName) against the .desktop filename. Renaming the entry would
  # leave the running app under a generic icon.
  artifact "usr/share/applications/com.anthropic.Claude.desktop",
           target: "#{Dir.home}/.local/share/applications/com.anthropic.Claude.desktop"
  # Why one 512px icon instead of upstream's hicolor PNGs: those inset the
  # artwork in a transparent border (212px of content on a 256px canvas), so the
  # launcher draws noticeably smaller than its neighbours. resources/icon.png is
  # the same art at 512px with no border.
  artifact "claude-desktop-512.png",
           target: "#{Dir.home}/.local/share/icons/hicolor/512x512/apps/claude-desktop.png"
  # Why: the entry declares application/vnd.anthropic.mcpb and
  # application/vnd.anthropic.skill, and those types exist only once this file
  # is in a MIME database. The .deb's postinst copies it into /usr/share/mime as
  # root; the user database is the cask's equivalent.
  artifact "com.anthropic.Claude.xml",
           target: "#{Dir.home}/.local/share/mime/packages/com.anthropic.Claude.xml"

  # Not carried over from the .deb's postinst, which runs as root:
  # - the AppArmor profile and apt repository entry, which are Debian's;
  # - the GNOME Shell search provider, because GNOME Shell reads providers only
  #   from the system data directories, so a per-user copy is never loaded;
  # - /usr/bin/ccd, which postinst links only when the build ships
  #   resources/bin/ccd, and this one does not.

  preflight_steps do
    # Why two bsdtar passes and not a pipe: a failure on the left of a pipe is
    # invisible to /bin/sh without pipefail, which dash does not offer
    # everywhere, and the second pass would then fail on empty input with a
    # misleading message. Extracting data.tar.* to disk first fails on the step
    # that actually broke. The glob keeps the inner tarball's compression
    # (xz today) upstream's to change. A `run` step raises on a non-zero exit,
    # so a failed extraction aborts the install instead of leaving a
    # half-filled tree for the artifacts.
    run "/bin/sh",
        args:  ["-c", <<~EXTRACT],
          set -e
          {{HOMEBREW_PREFIX}}/opt/libarchive/bin/bsdtar -xf ./*.deb 'data.tar.*'
          {{HOMEBREW_PREFIX}}/opt/libarchive/bin/bsdtar -xf ./data.tar.*
        EXTRACT
        chdir: "{{staged_path}}"

    # Why: the extracted tree is the install; keeping the 200 MB .deb and its
    # inner tarball as well would triple the Caskroom footprint.
    remove ["*.deb", "data.tar.*"]

    # Why: upstream's entry runs a bare `claude-desktop`, three times (the main
    # Exec and the New Chat, New Code and New Window actions). GNOME's session
    # PATH does not include the Homebrew prefix, so a bare name launches
    # nothing. inreplace is global, so this one step points all of them at the
    # bin symlink, which is stable across version bumps, and keeps their
    # arguments. It raises when the text is absent, so an upstream change to
    # the entry fails the install instead of shipping a dead launcher.
    inreplace "usr/share/applications/com.anthropic.Claude.desktop",
              "Exec=claude-desktop ",
              "Exec={{HOMEBREW_PREFIX}}/bin/claude-desktop "

    # Why a copy rather than an artifact pointed straight at these files:
    # `artifact` MOVES its source out of the payload. The app loads
    # resources/icon.png at runtime as its window icon, and linux-mime/ is
    # upstream's own copy of the type definitions, so both stay where they are
    # and the copies are what get moved.
    copy "usr/lib/claude-desktop/resources/icon.png",
         "claude-desktop-512.png"
    copy "usr/lib/claude-desktop/resources/linux-mime/com.anthropic.Claude.xml",
         "com.anthropic.Claude.xml"

    # Why: the .deb ships chrome-sandbox setuid root, which only means anything
    # on a root-owned file. A cask unpacks as you (bsdtar already drops the bit
    # for a non-root extraction), and Chromium then uses the unprivileged
    # user-namespace sandbox. Setting 0755 explicitly makes the file say what it
    # is whatever the extractor does.
    set_permissions "usr/lib/claude-desktop/chrome-sandbox", "0755",
                    recursive: false
  end

  # Why: without a database refresh the launcher, its claude:// handler and the
  # .mcpb/.skill types only appear after the next login.
  # `must_succeed: false` keeps each step a no-op where its tool is missing.
  #
  # The paths are spelled out with `{{user}}` rather than `~`, and that is
  # load-bearing. These steps run inside Homebrew's cask sandbox, which has its
  # own empty $HOME, so `~` expands to a directory that does not exist. There
  # is no `{{home}}` token, and interpolating #{Dir.home} is rejected by the
  # style cop inside a steps block. Hardcoding /home is safe because the cask
  # is Linux-only.
  #
  # `writable_paths` is load-bearing for the same reason: the sandbox grants a
  # step write access to the Caskroom, the appdir and the linked prefix
  # directories only. `writable_base: :home` resolves against the real home the
  # runner is handed, not the sandbox's empty $HOME, and the sandbox creates a
  # writable directory that does not exist yet.
  postflight_steps do
    run "update-desktop-database",
        args:           ["."],
        chdir:          "/home/{{user}}/.local/share/applications",
        writable_paths: [".local/share/applications"],
        writable_base:  :home,
        must_succeed:   false
    run "gtk-update-icon-cache",
        args:           ["-f", "-t", "."],
        chdir:          "/home/{{user}}/.local/share/icons/hicolor",
        writable_paths: [".local/share/icons/hicolor"],
        writable_base:  :home,
        must_succeed:   false
    run "update-mime-database",
        args:           ["."],
        chdir:          "/home/{{user}}/.local/share/mime",
        writable_paths: [".local/share/mime"],
        writable_base:  :home,
        must_succeed:   false

    # Why: "Open at login" writes ~/.config/autostart/claude-desktop.desktop
    # with Exec set to process.execPath, which is the Electron binary's real
    # path: this version's Caskroom directory. The next upgrade deletes that
    # directory, and the login item then silently starts nothing. A system
    # package never meets this because its path is /usr/lib. The app reads the
    # file only to see whether it exists, so pointing Exec at the bin symlink is
    # safe, and doing it on every install also repairs an entry written by an
    # earlier version or by the community package this cask used to install.
    # No file means the setting is off, and the step leaves nothing behind.
    run "/bin/sh",
        args:           ["-c", <<~HEAL],
          f=/home/{{user}}/.config/autostart/claude-desktop.desktop
          [ -f "$f" ] || exit 0
          sed -i 's|^Exec=.*$|Exec="{{HOMEBREW_PREFIX}}/bin/claude-desktop" --startup|' "$f"
        HEAL
        writable_paths: [".config/autostart"],
        writable_base:  :home,
        must_succeed:   false
  end

  uninstall_postflight_steps do
    run "update-desktop-database",
        args:           ["."],
        chdir:          "/home/{{user}}/.local/share/applications",
        writable_paths: [".local/share/applications"],
        writable_base:  :home,
        must_succeed:   false
    run "gtk-update-icon-cache",
        args:           ["-f", "-t", "."],
        chdir:          "/home/{{user}}/.local/share/icons/hicolor",
        writable_paths: [".local/share/icons/hicolor"],
        writable_base:  :home,
        must_succeed:   false
    run "update-mime-database",
        args:           ["."],
        chdir:          "/home/{{user}}/.local/share/mime",
        writable_paths: [".local/share/mime"],
        writable_base:  :home,
        must_succeed:   false
  end

  # Why these: ~/.config/Claude is the Electron userData. The autostart entry
  # is the app's own (named after the executable). The two native-messaging
  # manifests are what the app writes so that the Claude in Chrome extension
  # can reach it, under that exact name.
  #
  # Deliberately absent: ~/.claude, ~/.claude.json and ~/.cache/claude-cli-nodejs
  # belong to Claude Code, a different product, and so does
  # com.anthropic.claude_code_browser_extension.json.
  zap trash: [
    "~/.config/autostart/claude-desktop.desktop",
    "~/.config/chromium/NativeMessagingHosts/com.anthropic.claude_browser_extension.json",
    "~/.config/Claude",
    "~/.config/google-chrome/NativeMessagingHosts/com.anthropic.claude_browser_extension.json",
  ]

  caveats <<~EOS
    This is Anthropic's official Linux build, unpacked from their apt
    repository. Anthropic supports it on Debian and Ubuntu; elsewhere it runs
    but is not officially tested.

    The app does not update itself on Linux, and its "update available" notice
    points at apt. Here brew is the update path:
      brew upgrade --cask claude-desktop-linux

    Claude Desktop is Electron, so it links against a desktop runtime (GTK 3,
    NSS, ALSA) that Homebrew cannot supply. A desktop install already has it.
    Cowork's VM additionally needs KVM, QEMU and OVMF firmware from the system.

    The bundled chrome-sandbox is 0755 here: a cask unpacks as you, and a setuid
    bit counts only on a root-owned file. Chromium uses the unprivileged
    user-namespace sandbox instead, which Fedora and Bazzite enable by default.
  EOS
end
