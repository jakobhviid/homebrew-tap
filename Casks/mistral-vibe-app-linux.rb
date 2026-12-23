cask "mistral-vibe-app-linux" do
  version "1.14.0"
  sha256 "d05110e8c23bebdda05a94f5ffe6a310d9dc9581f3c46bc8df5155e9302f2ab5"

  # Why this bucket: it is where Mistral's release pipeline publishes every
  # desktop build, and what the official macOS cask downloads from too. The
  # app's own update feed (chat.mistral.ai/api/desktop/updates) sits behind a
  # Cloudflare challenge that turns away anything but the app itself.
  url "https://storage.googleapis.com/mistralai-ci-desktop-app/vibe-#{version}-x86_64-linux.AppImage"
  name "Mistral Vibe"
  desc "AI chat and coding agent"
  homepage "https://mistral.ai/products/vibe/"

  # Why latest-linux.yml and not a listing of the bucket: the bucket also holds
  # every preview build (`1.13.1-preview.<timestamp>`), and the electron-builder
  # manifest is the one place that names the stable release, exactly as
  # latest-mac.yml does for the official macOS cask.
  livecheck do
    url "https://storage.googleapis.com/mistralai-ci-desktop-app/latest-linux.yml"
    strategy :electron_builder
  end

  # Why: upstream ships Linux as an x86_64 AppImage and .deb only — there is no
  # arm64 Linux build in its manifest — so refuse to install anywhere else
  # rather than staging a payload that cannot run. macOS is the official
  # `mistral-vibe-app` cask's, which is why this one carries the -linux suffix.
  depends_on arch: :x86_64
  # Why the squashfs formula: extraction reads the image's embedded filesystem
  # with unsquashfs, so the tool has to be there on any host this installs on,
  # not only on the distributions that ship squashfs-tools themselves.
  depends_on formula: "squashfs"
  depends_on linux: :any

  # Why `le-chat-desktop`: it is upstream's own Linux command name, the one the
  # .deb links into /usr/bin, and it stays clear of `vibe`, which is the CLI's
  # (homebrew/core's `mistral-vibe`). It must launch through AppRun, not the raw
  # Electron binary: AppRun points LD_LIBRARY_PATH at the bundled libXss/libXtst/
  # libnotify/libappindicator, and adds --no-sandbox only on a host without
  # unprivileged user namespaces, where Chromium could not start sandboxed.
  binary "squashfs-root/AppRun", target: "le-chat-desktop"
  # Why upstream's doubled-looking filename is kept: package.json declares
  # desktopName `ai.mistral.lechat.desktop.desktop`, and the app reads the entry
  # back by that exact name (appId + ".desktop") to find its icon when it
  # registers with the desktop portal for global shortcuts.
  artifact "squashfs-root/ai.mistral.lechat.desktop.desktop",
           target: "#{Dir.home}/.local/share/applications/ai.mistral.lechat.desktop.desktop"
  # Why the bundled 512px icon as it is: unlike Orca's and Paseo's, its artwork
  # already fills the canvas (opaque from edge to edge), so there is no border
  # to crop and no better copy to switch to. resources/app-icon.png is the same
  # image. hicolor declares 512x512 and GTK scales it per context.
  artifact "squashfs-root/usr/share/icons/hicolor/512x512/apps/le-chat-desktop.png",
           target: "#{Dir.home}/.local/share/icons/hicolor/512x512/apps/le-chat-desktop.png"

  preflight_steps do
    # Why unsquashfs and not the image's own `--appimage-extract`: a type-2
    # AppImage unpacks itself by reopening its own file, and that reopen fails
    # inside a `run` step ("fopen error: Is a directory"). Unpacking with a
    # separate tool is the same split the Proton casks use, and it needs no
    # FUSE either.
    #
    # The offset comes out of the ELF header, so nothing has to execute: a
    # type-2 AppImage is an ELF followed by a squashfs filesystem, and the
    # boundary is the end of the section-header table — e_shoff (8 bytes at
    # 0x28) plus e_shnum (2 bytes at 0x3c) times e_shentsize (2 bytes at 0x3a).
    # `od` reads those three fields and is coreutils, so it costs no dependency
    # where readelf would pull in binutils. It is computed from the staged file
    # on every install because it moves with the bundled AppImage runtime.
    #
    # `-no-exit-code` is load-bearing: the step runs as the installing user, so
    # unsquashfs cannot restore the image's root ownership and grades that a
    # non-fatal error, which is exit 2 and would abort the install. It still
    # exits 1 on a fatal error, and `-ignore-errors` is deliberately absent, so
    # a file it cannot write is fatal rather than leaving a half-filled
    # squashfs-root for the artifacts. `-f` lets it descend into the
    # destination and `-n` drops the progress bar.
    run "/bin/sh",
        args:  ["-c", <<~'EXTRACT'],
          set -e
          image=./vibe-{{version}}-x86_64-linux.AppImage
          shoff=$(od -An -tu8 -j40 -N8 --endian=little "$image" | tr -d ' ')
          shentsize=$(od -An -tu2 -j58 -N2 --endian=little "$image" | tr -d ' ')
          shnum=$(od -An -tu2 -j60 -N2 --endian=little "$image" | tr -d ' ')
          {{HOMEBREW_PREFIX}}/bin/unsquashfs -no-exit-code -n -f \
            -o "$((shoff + shnum * shentsize))" -d squashfs-root "$image"
        EXTRACT
        chdir: "{{staged_path}}"

    # Why: the extracted tree is the install; keeping the 324 MB image too would
    # double the Caskroom footprint for no benefit.
    remove "vibe-{{version}}-x86_64-linux.AppImage"

    # Why: the app ships an electron-updater manifest. It cannot actually damage
    # this install — there is no resources/package-type, so electron-updater
    # picks its AppImage updater, and that one stands down when APPIMAGE is not
    # in the environment, which AppRun assigns without exporting. The app sets
    # its feed programmatically as well, so treat this as belt rather than
    # braces: dropping the manifest keeps brew unambiguously in charge of the
    # version, and `brew upgrade` is the update path either way.
    remove "squashfs-root/resources/app-update.yml"

    # Why: `Exec=AppRun %U` only resolves inside a mounted AppImage. Point it at
    # the Homebrew bin symlink so the entry survives version bumps, and keep %U
    # so the x-scheme-handler/lechat handler (the sign-in callback) still gets
    # its URL. No `audit_result: false` here: an entry that no longer launches
    # AppRun is a payload this rewrite does not understand, and should fail the
    # install loudly.
    inreplace "squashfs-root/ai.mistral.lechat.desktop.desktop",
              /^Exec=AppRun /,
              "Exec={{HOMEBREW_PREFIX}}/bin/le-chat-desktop "
    # Why: brew owns the version here, so an AppImage-provenance stamp would go
    # stale on the first upgrade and misreport what's installed. `audit_result:
    # false` keeps a build that omits the key installable — `inreplace` raises on
    # an absent pattern.
    inreplace "squashfs-root/ai.mistral.lechat.desktop.desktop",
              /^X-AppImage-Version=.*\n/,
              "",
              audit_result: false

    # Categories=Utility; and StartupWMClass=ai.mistral.lechat.desktop are left
    # as upstream ships them: the second is what lets the shell group Vibe's
    # windows under this launcher icon.
  end

  # Why: without a database refresh the entry and its URL handler only appear
  # after the next login. `must_succeed: false` keeps the step a no-op on
  # desktops that don't ship the tool.
  #
  # The path is spelled out with `{{user}}` rather than `~`, and that is
  # load-bearing. These steps run inside Homebrew's cask sandbox, which has its
  # own empty $HOME, so `~` expands to a directory that does not exist — both
  # refreshes then silently no-op and `must_succeed: false` hides it. There is
  # no `{{home}}` token (the runner's token list is prefix/staged_path/appdir
  # and friends, plus `{{user}}`), `chdir` resolves only against the step's
  # default base, and interpolating #{Dir.home} is rejected by the style cop,
  # which allows only step DSL calls and literal arguments inside a steps
  # block. Hardcoding /home is safe here because the cask is Linux-only.
  #
  # `writable_paths` is load-bearing for the same reason: the sandbox grants a
  # step write access to the Caskroom, the appdir and the linked prefix
  # directories only, so without it update-desktop-database reports "The
  # databases in [.] could not be updated" and gtk-update-icon-cache reports
  # "Permission denied" on .icon-theme.cache — both swallowed by
  # `must_succeed: false`. `writable_base: :home` resolves against the real
  # home the runner is handed, not the sandbox's empty $HOME.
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

    # Why: "Open at login" is on by default, and on Linux the app writes its
    # autostart entry with TryExec= and Exec= set to the Electron binary it is
    # running from — inside this version's Caskroom directory, because outside
    # a mounted AppImage it has no other path for itself. An upgrade deletes
    # that directory, and a session skips an entry whose TryExec is missing, so
    # the app would silently stop starting at login until it was next opened by
    # hand. Repointing a leftover entry at the Homebrew bin symlink closes that
    # gap. The app writes its own path back on its next launch, which is fine:
    # this runs again on the next upgrade. Only a path into this cask's
    # Caskroom is rewritten, so an entry the user pointed elsewhere is left
    # alone, and an entry with nothing to rewrite is left as it is. The guard
    # skips the step when there is no entry at all, which is also what keeps
    # `chdir` from naming a directory that does not exist.
    #
    # Why sed and not the `inreplace` step: an inreplace outside the Caskroom
    # is refused by the sandbox (EACCES on its temporary file in the target
    # directory), and only `run` takes `writable_paths`. `must_succeed: false`
    # because a convenience repair must not fail an install; the test suite
    # checks that it happens.
    if_path_exists ".config/autostart/ai.mistral.lechat.desktop.desktop", base: :home do
      run "sed",
          args:           [
            "-i", "-E",
            's|/[^ ="]*/Caskroom/mistral-vibe-app-linux/[^/ ="]+/squashfs-root/le-chat-desktop|' \
            "{{HOMEBREW_PREFIX}}/bin/le-chat-desktop|g",
            "ai.mistral.lechat.desktop.desktop"
          ],
          chdir:          "/home/{{user}}/.config/autostart",
          writable_paths: [".config/autostart"],
          writable_base:  :home,
          must_succeed:   false
    end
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
  end

  # Why these: ~/.config/le-chat-desktop is the app's userData — it sets the
  # path itself, to appData plus its build's `userDataDirName`, and a bare
  # launch creates nothing else of its own. The updater cache is electron-
  # updater's, named in the manifest the preflight removes. The autostart entry
  # is the one "Open at login" writes once you sign in (appId + ".desktop"), and
  # ai.mistral.lechat.desktop is the hidden entry the app writes for the desktop
  # portal when it registers global shortcuts (appId without ".desktop").
  #
  # Not ~/.vibe: the app keeps its Vibe sessions there, and so does the `vibe`
  # CLI — the code comments it as the home the two share — so zapping the app
  # must not take the CLI's config and history with it.
  zap trash: [
    "~/.cache/le-chat-desktop-updater",
    "~/.config/autostart/ai.mistral.lechat.desktop.desktop",
    "~/.config/le-chat-desktop",
    "~/.local/share/applications/ai.mistral.lechat.desktop",
  ]

  caveats <<~EOS
    Homebrew owns this install's version. The app's own updater cannot replace
    it, because an extracted AppImage leaves it nothing to write back to.
    Upgrade with:
      brew upgrade --cask mistral-vibe-app-linux

    `le-chat-desktop` is the app. The `vibe` command-line agent is a separate
    package in Homebrew itself:
      brew install mistral-vibe

    The app is Electron, so it links against a desktop runtime (GTK 3, NSS,
    libsecret, ALSA) that Homebrew cannot supply. A desktop install already
    has it.

    "Open at login" is on by default once you have signed in. Turn it off in
    the app's settings if you do not want Vibe to start with your session.
  EOS
end
