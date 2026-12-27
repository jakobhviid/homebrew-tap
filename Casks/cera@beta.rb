cask "cera@beta" do
  # Why on_linux alone: there is no Mac app yet (ROADMAP.md, M3); its part comes with it, as Vox Nubis's casks have.
  on_linux do
    version "0.1.0,202612271735"
    sha256 "cf48b95e9b73be4b710df5504ab12367af52b987da3f5116dd14ea3ce343d8a4"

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
    artifact "cera/share/icons/hicolor/symbolic/apps/dev.hviid.Cera-symbolic.svg",
             target: "#{Dir.home}/.local/share/icons/hicolor/symbolic/apps/dev.hviid.Cera-symbolic.svg"

    # Why the prefix's path: the Caskroom's folder is one version's, and goes at the next upgrade. The launcher's
    # actions (`Exec=cera --calendar`) take it too, each keeping its option.
    preflight_steps do
      inreplace "cera/share/applications/dev.hviid.Cera.desktop",
                /^Exec=cera$/,
                "Exec={{HOMEBREW_PREFIX}}/bin/cera"
      inreplace "cera/share/applications/dev.hviid.Cera.desktop",
                /^Exec=cera --/,
                "Exec={{HOMEBREW_PREFIX}}/bin/cera --"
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
