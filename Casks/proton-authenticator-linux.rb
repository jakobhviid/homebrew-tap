cask "proton-authenticator-linux" do
  version "1.1.7"
  sha256 "decf751a52dee35822b8ee63de1c6c9bc2919ead64bf0b81ffb3b7c93428d482"

  # Why the release suffix is literal: as with Pass, the filename carries an RPM
  # release number ("-1") that can move independently of the version, so it is
  # not derivable from `version`. scripts/bump-proton.py rebuilds this URL from
  # the feed and fails loudly if the shape it produces stops matching.
  url "https://proton.me/download/authenticator/linux/ProtonAuthenticator-#{version}-1.x86_64.rpm"
  name "Proton Authenticator"
  desc "Two-factor authentication code generator"
  homepage "https://proton.me/authenticator"

  # Why: the only official Linux channel is a direct .rpm from proton.me,
  # resolved through this feed. Stable, not EarlyAccess, for the reason the
  # other Proton casks give.
  livecheck do
    url "https://proton.me/download/authenticator/linux/version.json"
    strategy :json do |json|
      json["Releases"]&.select { |r| r["CategoryName"] == "Stable" }&.map { |r| r["Version"] }
    end
  end

  # Why: the payload is a glibc x86_64 RPM. Proton ships no arm64 Linux build,
  # so refuse to install rather than staging a payload that cannot run.
  depends_on arch: :x86_64
  depends_on linux: :any

  # Why: unlike the Electron apps, this is Tauri: one self-contained binary with
  # its web assets compiled in, so /usr/bin holds the real executable and there
  # is no ../lib tree to keep beside it.
  binary "usr/bin/proton-authenticator"
  # Why renamed: upstream names the entry "Proton Authenticator.desktop", with a
  # space. Installed under the binary's name, so it matches Icon= and the
  # window's StartupWMClass, as the rest of the suite does.
  artifact "usr/share/applications/Proton Authenticator.desktop",
           target: "#{Dir.home}/.local/share/applications/proton-authenticator.desktop"
  artifact "usr/share/icons/hicolor/32x32/apps/proton-authenticator.png",
           target: "#{Dir.home}/.local/share/icons/hicolor/32x32/apps/proton-authenticator.png"
  artifact "usr/share/icons/hicolor/128x128/apps/proton-authenticator.png",
           target: "#{Dir.home}/.local/share/icons/hicolor/128x128/apps/proton-authenticator.png"
  # Why not upstream's 256x256@2: that directory is the HiDPI slot for a 512px
  # image shown at 256, but the file in it is 256px. Installed where its real
  # size says, so the theme does not upscale it on a scaled display.
  artifact "usr/share/icons/hicolor/256x256@2/apps/proton-authenticator.png",
           target: "#{Dir.home}/.local/share/icons/hicolor/256x256/apps/proton-authenticator.png"

  preflight_steps do
    # Why rpm2cpio | cpio: see proton-pass-linux. No bsdtar on Bazzite, and
    # rpm2archive's output changed between rpm versions.
    run "/bin/sh",
        args:  ["-c", "rpm2cpio ./*.rpm | cpio -idmu --quiet"],
        chdir: "{{staged_path}}"

    remove "*.rpm"

    # Why: upstream ships `Exec=proton-authenticator`, a bare command resolved
    # through PATH, and GNOME's PATH does not include the Homebrew prefix. Point
    # it at the bin symlink, which is stable across version bumps. Upstream
    # passes no field code, so none is added.
    inreplace "usr/share/applications/Proton Authenticator.desktop",
              /^Exec=.*$/,
              "Exec={{HOMEBREW_PREFIX}}/bin/proton-authenticator"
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

  # Why these: Tauri keeps its state under the app identifier,
  # me.proton.authenticator. ~/.local/share holds the encrypted code database
  # and the WebKit data (observed), ~/.cache the cookie jar (observed), and
  # ~/.config the window-state plugin's saved geometry, written on a clean exit.
  zap trash: [
    "~/.cache/me.proton.authenticator",
    "~/.config/me.proton.authenticator",
    "~/.local/share/me.proton.authenticator",
  ]

  caveats <<~EOS
    Homebrew owns this install's version. Upgrade with:
      brew upgrade --cask proton-authenticator-linux

    The app's own updater cannot apply an update to this install, just as it
    cannot to Proton's RPM installed with dnf.

    Proton Authenticator is a Tauri app, so it links against the system's
    WebKitGTK 4.1 and GTK 3, which Homebrew cannot supply. Fedora and Bazzite
    desktops already have them.
  EOS
end
