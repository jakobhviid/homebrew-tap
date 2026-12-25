cask "vox-nubis@beta" do
  # Why one cask for both systems: `brew install --cask jakobhviid/tap/vox-nubis@beta` is the one command on
  # either. Each part has a version of its own, as a release carries the Mac only when it was built for it.
  on_macos do
    version "2.0.0,202612252007"
    sha256 "9c5b6e8bad55a86de987616d3f29cc126be8394a97b4438370be2cb5c062130c"

    # The notarized app, for Apple silicon alone.
    url "https://github.com/jakobhviid/vox-nubis/releases/download/v#{version.csv.first}-build.#{version.csv.second}/vox-nubis-#{version.csv.first}-#{version.csv.second}.dmg"

    # Why: the app updates itself (Sparkle, from Vox Nubis's page's signed feed), so `brew upgrade` leaves it be.
    auto_updates true
    depends_on arch: :arm64
    depends_on macos: :tahoe

    app "Vox Nubis.app"

    # Why: an upgrade (`--greedy`, as the app updates itself) quits a running Vox Nubis and opens it again, so the
    # old version does not run on for days.
    uninstall quit: "dev.hviid.VoxNubis"

    zap trash: [
      "~/Library/Containers/dev.hviid.VoxNubis",
      "~/Library/Group Containers/*.dev.hviid.VoxNubis",
    ]

    caveats <<~EOS
      Open Vox Nubis and sign in to your Nextcloud. It updates itself, and
      restarts as the new version once an update is ready (after a call).

      Vox Nubis is an independent, unofficial project, not affiliated with,
      endorsed by, or sponsored by Nextcloud GmbH.
    EOS
  end
  on_linux do
    version "2.0.0,202612252007"

    sha256 "9329d5f066a20bf8fb25f9791ee7ffbd832bf7cdad2408d674371bf676ac2c24"

    url "https://github.com/jakobhviid/vox-nubis/releases/download/v#{version.csv.first}-build.#{version.csv.second}/vox-nubis-#{version.csv.first}-#{version.csv.second}-x86_64.tar.gz"
    depends_on arch: :x86_64

    # Why no formula dependencies: it is built in Fedora 44 (x86_64) and links the desktop's own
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

      # Why: Homebrew swaps the files while a running Vox Nubis goes on as the old version, for days where the
      # computer is seldom restarted. The new version asks it to restart, after its call where one is going, with its
      # window or in the background as it ran; one not running is not started. The bus is reached from the sandbox
      # (`network_access`), and the running app, not this step, starts the new version.
      run "/bin/sh",
          args:           ["-c", "{{HOMEBREW_PREFIX}}/bin/vox-nubis --restart-for-update"],
          network_access: true,
          print_stdout:   true,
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
      After an upgrade, a running Vox Nubis restarts as the new version,
      after its call where one is going.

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
