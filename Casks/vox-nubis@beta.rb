cask "vox-nubis@beta" do
  # Why one cask for both systems: `brew install --cask jakobhviid/tap/vox-nubis@beta` is the one command on
  # either. Each part has a version of its own, as a release carries the Mac only when it was built for it.
  on_macos do
    version "2.0.0-beta.2"
    sha256 "d62dc80b1083fc70be36233a8aa346eaf64bcf9f43d19df0debb0f6f6949e092"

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
    version "2.0.0-beta.2"

    on_arm do
      sha256 "ed8c6703f2392e3711b01543f663d43f10dcff958a8bb926baeb4c4704403221"

      url "https://github.com/jakobhviid/vox-nubis/releases/download/v#{version}/vox-nubis-aarch64.tar.gz"
    end
    on_intel do
      sha256 "d723bbbd0c9819ada6ebac8693e3db4d04a1fff269b275be0ed61d838c3f11f8"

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
    # KRunner's plugin and the D-Bus service that starts the search (Plasma's KRunner reads the user's folders;
    # GNOME's search provider needs a system folder, so the README says how to add it there).
    artifact "vox-nubis/share/krunner/dbusplugins/dev.hviid.VoxNubis.desktop",
             target: "#{Dir.home}/.local/share/krunner/dbusplugins/dev.hviid.VoxNubis.desktop"
    artifact "vox-nubis/share/dbus-1/services/dev.hviid.VoxNubis.service",
             target: "#{Dir.home}/.local/share/dbus-1/services/dev.hviid.VoxNubis.service"

    # Why the prefix's path: the Caskroom's folder is one version's, and goes at the next upgrade.
    preflight_steps do
      inreplace "vox-nubis/share/applications/dev.hviid.VoxNubis.desktop",
                /^Exec=.*$/,
                "Exec={{HOMEBREW_PREFIX}}/bin/vox-nubis"
      inreplace "vox-nubis/share/dbus-1/services/dev.hviid.VoxNubis.service",
                /^Exec=.*$/,
                "Exec={{HOMEBREW_PREFIX}}/bin/vox-nubis --search-provider"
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
