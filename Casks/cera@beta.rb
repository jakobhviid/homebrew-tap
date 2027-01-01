cask "cera@beta" do
  # Why one cask for both systems: `brew install --cask jakobhviid/tap/cera@beta` is the one command on
  # either. Each part has a version of its own, as a release carries the Mac only when it was built for it.
  on_macos do
    version "2.5.0,202701011923"
    sha256 "48e88da6ad480910b37e56958c28c72692deffac1a108472285d6071d5df1323"

    # The notarized app, for Apple silicon alone.
    url "https://github.com/jakobhviid/cera/releases/download/v#{version.csv.first}-build.#{version.csv.second}/cera-#{version.csv.first}-#{version.csv.second}-arm64.dmg"

    auto_updates true
    depends_on arch: :arm64
    depends_on macos: :tahoe

    app "Cera Mail.app"

    # Why: an upgrade or an uninstall quits a running Cera first, the three apps and then the core last (a core quit
    # alone makes the apps open it again), so the old version does not run on, and the files are free to be replaced.
    uninstall quit: [
      "dev.hviid.Cera",
      "dev.hviid.Cera.Calendar",
      "dev.hviid.Cera.Contacts",
      "dev.hviid.Cera.Core",
    ]

    # Why these: the apps and the core are sandboxed, so what Cera keeps (the stores, the settings, the logs, the
    # notification permission) is in their containers, and the socket and the attachments in the App Group's; macOS
    # makes an (empty) Application Scripts folder for each at the first start. Open at Login's registration goes with
    # the bundle. A Dev build's (`dev.hviid.Cera.Dev*`) are not named: each name is exact, never `dev.hviid.Cera*`.
    # The session's Keychain item is not a file, and stays; Keychain Access removes it.
    zap trash: [
      "~/Library/Application Scripts/*.dev.hviid.Cera",
      "~/Library/Application Scripts/dev.hviid.Cera",
      "~/Library/Application Scripts/dev.hviid.Cera.Calendar",
      "~/Library/Application Scripts/dev.hviid.Cera.Contacts",
      "~/Library/Application Scripts/dev.hviid.Cera.Core",
      "~/Library/Containers/dev.hviid.Cera",
      "~/Library/Containers/dev.hviid.Cera.Calendar",
      "~/Library/Containers/dev.hviid.Cera.Contacts",
      "~/Library/Containers/dev.hviid.Cera.Core",
      "~/Library/Group Containers/*.dev.hviid.Cera",
    ]

    caveats <<~EOS
      Open Cera Mail, Cera Calendar or Cera Contacts and sign in to your Proton
      account in the browser. Your session is kept in the Mac's keychain, never
      your password.

      Cera keeps running in the background when its windows are closed, for
      notifications; Quit Cera in its menu bar item ends it. An upgrade quits a
      running Cera first.

      Cera is an independent, unofficial project, not affiliated with,
      endorsed by, or sponsored by Proton AG.
    EOS
  end
  on_linux do
    version "2.5.0,202701011923"
    sha256 "e1de038caf93fa074b7d22ae25cd45935328eada8ba45ad0666dbb60d849e020"

    url "https://github.com/jakobhviid/cera/releases/download/v#{version.csv.first}-build.#{version.csv.second}/cera-#{version.csv.first}-#{version.csv.second}-x86_64.tar.gz"

    depends_on arch: :x86_64

    # Why no formula dependencies: it is built in Fedora 44 (x86_64) and links the desktop's own GTK 4 (4.18 at
    # least), libadwaita (1.8 at least), WebKitGTK 6.0 and glibc (2.43 at least); Homebrew's own would be a second
    # GTK beside the desktop's, which the program was not built against. bin/cera is a script that checks the
    # system's glibc, libadwaita and WebKitGTK first and says why on an older one, then runs the window,
    # libexec/cera.
    binary "cera/bin/cera"
    artifact "cera/share/applications/dev.hviid.Cera.desktop",
             target: "#{Dir.home}/.local/share/applications/dev.hviid.Cera.desktop"
    artifact "cera/share/icons/hicolor/scalable/apps/dev.hviid.Cera.svg",
             target: "#{Dir.home}/.local/share/icons/hicolor/scalable/apps/dev.hviid.Cera.svg"
    # Calendar's and Contacts' own launchers (the overview finds a search for "calendar"), each with its icon.
    artifact "cera/share/applications/dev.hviid.Cera.Calendar.desktop",
             target: "#{Dir.home}/.local/share/applications/dev.hviid.Cera.Calendar.desktop"
    artifact "cera/share/applications/dev.hviid.Cera.Contacts.desktop",
             target: "#{Dir.home}/.local/share/applications/dev.hviid.Cera.Contacts.desktop"
    artifact "cera/share/icons/hicolor/scalable/apps/dev.hviid.Cera.Calendar.svg",
             target: "#{Dir.home}/.local/share/icons/hicolor/scalable/apps/dev.hviid.Cera.Calendar.svg"
    artifact "cera/share/icons/hicolor/scalable/apps/dev.hviid.Cera.Contacts.svg",
             target: "#{Dir.home}/.local/share/icons/hicolor/scalable/apps/dev.hviid.Cera.Contacts.svg"
    artifact "cera/share/icons/hicolor/symbolic/apps/dev.hviid.Cera-symbolic.svg",
             target: "#{Dir.home}/.local/share/icons/hicolor/symbolic/apps/dev.hviid.Cera-symbolic.svg"
    # Why the desktop's search needs two files (ARCHITECTURE.md, "Linux"): GNOME Shell reads search providers
    # only from the data folders of `XDG_DATA_DIRS`, never from ~/.local/share, and Homebrew's prefix is not among
    # them. So the provider goes in a data folder of Cera's own in the prefix, `share/cera`, and an environment.d
    # file adds that one folder to `XDG_DATA_DIRS` from the next login, after the system's (so nothing of the
    # system's is shadowed).
    # Not the prefix's whole `share`: every formula's desktop entries (htop's, btop's) would join the app grid, and
    # its D-Bus and GSettings files the session. Uninstalling moves both files out again. The provider's D-Bus name is
    # the running app's own: there is no service file, as a search must not start Cera.
    artifact "cera/share/gnome-shell/search-providers/dev.hviid.Cera.search-provider.ini",
             target: "#{HOMEBREW_PREFIX}/share/cera/gnome-shell/search-providers/dev.hviid.Cera.search-provider.ini"
    artifact "cera/60-cera.conf",
             target: "#{Dir.home}/.config/environment.d/60-cera.conf"

    # Why the prefix's path: the Caskroom's folder is one version's, and goes at the next upgrade. Every `Exec`
    # begins `cera --` and keeps its option: the entry's own (`cera --mail %U`, with the links and files the desktop
    # opens with Cera) and the launcher's actions (`cera --calendar`).
    preflight_steps do
      inreplace "cera/share/applications/dev.hviid.Cera.desktop",
                /^Exec=cera --/,
                "Exec={{HOMEBREW_PREFIX}}/bin/cera --"
      inreplace "cera/share/applications/dev.hviid.Cera.Calendar.desktop",
                /^Exec=cera --/,
                "Exec={{HOMEBREW_PREFIX}}/bin/cera --"
      inreplace "cera/share/applications/dev.hviid.Cera.Contacts.desktop",
                /^Exec=cera --/,
                "Exec={{HOMEBREW_PREFIX}}/bin/cera --"
      # systemd's environment.d syntax: the value so far, or the system's default where none is set, then
      # Cera's folder.
      write_file "cera/60-cera.conf",
                 "XDG_DATA_DIRS=${XDG_DATA_DIRS:-/usr/local/share:/usr/share}:{{HOMEBREW_PREFIX}}/share/cera\n"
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
      # Why: Homebrew swaps the files while a running Cera goes on as the old version, for days where the computer
      # is seldom restarted. The new version asks it to restart, once no message is going out and no event or contact
      # is being edited, with its windows as they were; one not running is not started. The bus is reached from the
      # sandbox (`network_access`), and the running app, not this step, starts the new version.
      run "/bin/sh",
          args:           ["-c", "{{HOMEBREW_PREFIX}}/bin/cera --restart-for-update"],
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
      "~/.cache/cera",
      "~/.local/share/cera",
    ]

    caveats <<~EOS
      Open Cera from the app grid and sign in to your Proton account in the
      browser. Your session is kept in the desktop's keyring (GNOME Keyring or
      KWallet), never your password.

      Cera needs glibc 2.43, GNOME 49's libraries (libadwaita 1.8, GTK 4.18)
      and WebKitGTK 6.0 or newer: Fedora 44 and newer, Ubuntu 26.04 LTS and
      newer, Arch and other rolling distributions. Install WebKitGTK 6.0 from
      your distribution if it is missing (webkitgtk6.0 on Fedora,
      libwebkitgtk-6.0-4 on Ubuntu and Debian); Cera says so when it starts.

      Cera's results in GNOME's overview search show from your next login.

      After an upgrade, a running Cera restarts as the new version, with its
      windows as they were, once no message is going out and no event or
      contact is being edited.

      Cera is an independent, unofficial project, not affiliated with,
      endorsed by, or sponsored by Proton AG.
    EOS
  end

  name "Cera for Proton (beta)"
  desc "Proton Mail, Calendar and Contacts (unofficial, beta channel)"
  homepage "https://github.com/jakobhviid/cera"

  livecheck do
    url "https://github.com/jakobhviid/cera"
    strategy :github_releases
  end
end
