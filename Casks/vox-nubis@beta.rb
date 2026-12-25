cask "vox-nubis@beta" do
  # Why one cask for both systems: `brew install --cask jakobhviid/tap/vox-nubis@beta` is the one command on
  # either. Each part has a version of its own, as a release carries the Mac only when it was built for it.
  on_macos do
    version "1.2.0-beta.5"
    sha256 "4b2ea33a150569fd594496d45567eededef02ad82b50914ff3881e71d9d95e3f"

    # The notarized app, for Apple silicon alone.
    url "https://github.com/jakobhviid/vox-nubis/releases/download/v#{version}/vox-nubis-#{version}.dmg"

    # Why: the app updates itself (Sparkle, from Vox Nubis's page's signed feed), so `brew upgrade` leaves it be.
    auto_updates true
    depends_on arch: :arm64
    depends_on macos: :tahoe

    app "Vox Nubis.app"

    zap trash: [
      "~/Library/Containers/dev.hviid.VoxNubis",
      "~/Library/Group Containers/*.dev.hviid.VoxNubis",
    ]

    caveats <<~EOS
      Open Vox Nubis and sign in to your Nextcloud. It updates itself.

      Vox Nubis is an independent, unofficial project, not affiliated with,
      endorsed by, or sponsored by Nextcloud GmbH.
    EOS
  end
  on_linux do
    version "1.2.0-beta.5"

    on_arm do
      sha256 "c10b52682130a512ee217df78585d9e429420bf23bed440f1cc1c71afadad406"

      url "https://github.com/jakobhviid/vox-nubis/releases/download/v#{version}/vox-nubis-aarch64.tar.gz"
    end
    on_intel do
      sha256 "7aae52632149d02337caf1cc4513bf95681c5e3c3c721bd8dea0531860422369"

      url "https://github.com/jakobhviid/vox-nubis/releases/download/v#{version}/vox-nubis-x86_64.tar.gz"
    end

    # Why no formula dependencies: it is built in Fedora 44 (x86_64 and aarch64) and links the desktop's own
    # GTK 4 (4.18 at least), libadwaita (1.8 at least), GStreamer and glibc (2.43 at least), as Verso's cask does;
    # Homebrew's own would be a second GTK and GStreamer beside the desktop's, which the program was not built
    # against. bin/vox-nubis is a script that checks the system's glibc and libadwaita first and says why on an
    # older one, as the window binds every symbol as it loads and the loader would stop it unseen; it then runs
    # the window, libexec/vox-nubis. libvpx, whose version differs between distributions, comes with it in
    # libexec/lib/, beside the window that finds it there.
    binary "vox-nubis/bin/vox-nubis"
    artifact "vox-nubis/share/applications/dev.hviid.VoxNubis.desktop",
             target: "#{Dir.home}/.local/share/applications/dev.hviid.VoxNubis.desktop"
    # The app icon and its symbolic one. The tile-less cloud stays in share/vox-nubis/icons, where the window
    # finds it.
    artifact "vox-nubis/share/icons/hicolor/scalable/apps/dev.hviid.VoxNubis.svg",
             target: "#{Dir.home}/.local/share/icons/hicolor/scalable/apps/dev.hviid.VoxNubis.svg"
    artifact "vox-nubis/share/icons/hicolor/symbolic/apps/dev.hviid.VoxNubis-symbolic.svg",
             target: "#{Dir.home}/.local/share/icons/hicolor/symbolic/apps/dev.hviid.VoxNubis-symbolic.svg"

    # Why the prefix's path: the Caskroom's folder is one version's, and goes at the next upgrade.
    preflight_steps do
      inreplace "vox-nubis/share/applications/dev.hviid.VoxNubis.desktop",
                /^Exec=.*$/,
                "Exec={{HOMEBREW_PREFIX}}/bin/vox-nubis"
    end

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

    zap trash: [
      "~/.cache/vox-nubis",
      "~/.config/autostart/dev.hviid.VoxNubis.desktop",
      "~/.config/vox-nubis",
      "~/.local/share/vox-nubis",
    ]

    caveats <<~EOS
      Open Vox Nubis from the app grid and sign in to your Nextcloud.
      Calls use the system's GStreamer and its sound server.

      Vox Nubis needs glibc 2.43 and GNOME 49's libraries or newer
      (libadwaita 1.8 and GTK 4.18): Fedora 44 and newer, Ubuntu 26.04 LTS
      and newer, Arch and other rolling distributions. On an older system
      Vox Nubis says so when it starts; its Flatpak runs there.

      Vox Nubis is an independent, unofficial project, not affiliated with,
      endorsed by, or sponsored by Nextcloud GmbH.
    EOS
  end

  name "Vox Nubis for Nextcloud Talk (beta)"
  desc "Chat and calls for Nextcloud Talk (unofficial, beta channel)"
  homepage "https://github.com/jakobhviid/vox-nubis"

  livecheck do
    url "https://github.com/jakobhviid/vox-nubis"
    strategy :github_releases
  end

  conflicts_with cask: "vox-nubis"
end
