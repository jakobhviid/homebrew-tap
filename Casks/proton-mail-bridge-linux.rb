cask "proton-mail-bridge-linux" do
  version "3.27.3"
  sha256 "145fb0ebdf1a90698b0f2e96b5b727f781b51a6f4495480eb0423b21b1ee6b92"

  # Why GitHub and not proton.me: Bridge is the one Proton desktop app released
  # on GitHub, with the same RPM proton.me links to, so scripts/bump-cask.py can
  # take the hash from the digest GitHub reports instead of downloading 86 MB.
  url "https://github.com/ProtonMail/proton-bridge/releases/download/v#{version}/protonmail-bridge-#{version}-1.x86_64.rpm"
  name "Proton Mail Bridge"
  desc "Use Proton Mail with any IMAP/SMTP email client"
  homepage "https://proton.me/mail/bridge"

  livecheck do
    url :url
    strategy :github_latest
  end

  # Why: the payload is a glibc x86_64 RPM. Proton ships no arm64 Linux build,
  # so refuse to install rather than staging a payload that cannot run.
  depends_on arch: :x86_64
  depends_on linux: :any

  # Why not usr/bin/protonmail-bridge: unlike the Electron apps' relative links,
  # that entry is an ABSOLUTE symlink to /usr/lib/protonmail/bridge/proton-bridge,
  # which dangles outside a system install. Link the launcher itself under
  # upstream's command name instead. It finds bridge and bridge-gui beside its
  # own resolved path, so running it through the bin symlink works.
  binary "usr/lib/protonmail/bridge/proton-bridge", target: "protonmail-bridge"
  artifact "usr/share/applications/protonmail-bridge.desktop",
           target: "#{Dir.home}/.local/share/applications/protonmail-bridge.desktop"
  # Why the hidden second entry too: it is named after the Qt window's Wayland
  # app_id, which is how GNOME ties the running window to an icon and a name.
  # Upstream marks it NoDisplay, so it adds no second launcher.
  artifact "usr/share/applications/ch.proton.bridge-gui.desktop",
           target: "#{Dir.home}/.local/share/applications/ch.proton.bridge-gui.desktop"
  artifact "usr/share/icons/hicolor/scalable/apps/protonmail-bridge.svg",
           target: "#{Dir.home}/.local/share/icons/hicolor/scalable/apps/protonmail-bridge.svg"

  preflight_steps do
    # Why rpm2cpio | cpio: see proton-pass-linux. No bsdtar on Bazzite, and
    # rpm2archive's output changed between rpm versions.
    run "/bin/sh",
        args:  ["-c", "rpm2cpio ./*.rpm | cpio -idmu --quiet"],
        chdir: "{{staged_path}}"

    # Why: the extracted tree is the install. The dangling absolute symlink is
    # dropped with the RPM, so nothing in the Caskroom points at /usr.
    remove ["*.rpm", "usr/bin/protonmail-bridge"]

    # Why: upstream ships `Exec=protonmail-bridge`, a bare command resolved
    # through PATH, and GNOME's PATH does not include the Homebrew prefix. Point
    # both entries at the bin symlink, which is stable across version bumps.
    inreplace "usr/share/applications/protonmail-bridge.desktop",
              /^Exec=.*$/,
              "Exec={{HOMEBREW_PREFIX}}/bin/protonmail-bridge"
    inreplace "usr/share/applications/ch.proton.bridge-gui.desktop",
              /^Exec=.*$/,
              "Exec={{HOMEBREW_PREFIX}}/bin/protonmail-bridge"
  end

  # Why: see proton-pass-linux for why the paths are spelled out with
  # `{{user}}` and why `writable_paths` is load-bearing in Homebrew's sandbox.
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

    # Why: Bridge turns "Open on startup" on by itself at first launch, writing
    # this login item with Exec set to the launcher's resolved path, which is
    # this version's Caskroom directory (observed in 3.27.3). The next upgrade
    # deletes that directory, and the login item then silently starts nothing.
    # Bridge reads the file only to see whether it exists, so pointing the
    # command at the bin symlink is safe. Only the command is replaced, so the
    # arguments Bridge wrote (--no-window) stay. No file means the setting is
    # off, and the step leaves nothing behind.
    run "/bin/sh",
        args:           ["-c", <<~HEAL],
          f="/home/{{user}}/.config/autostart/Proton Mail Bridge.desktop"
          [ -f "$f" ] || exit 0
          sed -i 's|^Exec="[^"]*"|Exec="{{HOMEBREW_PREFIX}}/bin/protonmail-bridge"|' "$f"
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
  end

  # Why the bridge-v3 subdirectories and not ~/.config/protonmail itself: the
  # parent is shared, by name, with other Proton software, so only Bridge's own
  # directory goes, and the parent is removed only once it is empty. The login
  # item is Bridge's own, named after its product name.
  zap trash: [
        "~/.cache/protonmail/bridge-v3",
        "~/.config/autostart/Proton Mail Bridge.desktop",
        "~/.config/protonmail/bridge-v3",
        "~/.local/share/protonmail/bridge-v3",
      ],
      rmdir: [
        "~/.cache/protonmail",
        "~/.config/protonmail",
        "~/.local/share/protonmail",
      ]

  caveats <<~EOS
    Bridge keeps its credentials in the system keychain: the Secret Service
    (GNOME Keyring, KWallet) on a desktop, or `pass` without one. Run it
    without a window with:
      protonmail-bridge --cli

    Homebrew installs and upgrades Bridge. Bridge can also download newer
    versions into ~/.local/share/protonmail and runs whichever is newest.

    Bridge bundles its own Qt, but links against system libraries (fontconfig,
    EGL, libsecret, xcb-util-cursor) that Homebrew cannot supply. A desktop
    install already has them.
  EOS
end
