cask "vox-nubis" do
  # Why a part for Linux alone: Vox Nubis is released for Linux first. The Mac's disk image comes as an on_macos part
  # with a version of its own, as Verso's cask has, since a release carries the Mac only when it was built for it.
  on_linux do
    version "0.1.0"
    # Placeholder until the first stable release is published: its release sets the version and the sha256 here.
    sha256 "0000000000000000000000000000000000000000000000000000000000000000"

    url "https://github.com/jakobhviid/vox-nubis/releases/download/v#{version}/vox-nubis-x86_64.tar.gz"

    # Why x86_64 and no formula dependencies: it is built in a Fedora 44 toolbox and links the desktop's own
    # GTK 4 (4.18 at least), libadwaita (1.8 at least), GStreamer and glibc (2.43 at least), as Verso's cask does;
    # Homebrew's own would be a second GTK and GStreamer beside the desktop's, which the program was not built
    # against. bin/vox-nubis is a script that checks the system's glibc and libadwaita first and says why on an
    # older one, as the window binds every symbol as it loads and the loader would stop it unseen; it then runs
    # the window, libexec/vox-nubis. libvpx, whose version differs between distributions, comes with it in
    # libexec/lib/, beside the window that finds it there.
    depends_on arch: :x86_64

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

  name "Vox Nubis for Nextcloud Talk"
  desc "Chat and calls for Nextcloud Talk (unofficial)"
  homepage "https://github.com/jakobhviid/vox-nubis"

  livecheck do
    url "https://github.com/jakobhviid/vox-nubis"
    strategy :github_latest
  end

  # Why disabled: no stable release exists yet, so `brew install` says where the betas are rather than fetch nothing.
  # The first stable release's bump takes this away.
  disable! date: "2026-12-18", because: "has no stable release yet: the beta channel is jakobhviid/tap/vox-nubis@beta"

  conflicts_with cask: "vox-nubis@beta"
end
