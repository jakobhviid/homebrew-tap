cask "nextcloud-office-linux" do
  arch arm: "aarch64", intel: "x86_64"

  # Why two numbers: Nextcloud versions a release (9.3.8) and its build (0)
  # separately, and both name the download directory and the file, so a patch
  # build ships as 9.3.9/1 against the same release. This is the shape the
  # official macOS `nextcloud-office` cask uses, so the two stay comparable.
  version "9.3.10,0"
  sha256 arm64_linux:  "fd5f051b6f0800737476f11ee7be58f8bf2afccf0848207bafe84fd13227e764",
         x86_64_linux: "dbebde50308fc99435d9dba1ffdb62c928b97dade035ce5ebab50e3b0a0f279b"

  # Why download.nextcloud.com and not the GitHub release: its path has the
  # same shape for every build (<release>/<build>/), while the release tag drops
  # the build when it is 0 (v9.3.8, but v9.3.9-1). The bytes are the same in
  # both places, which is what lets scripts/bump-cask.py take the hashes from
  # the GitHub release.
  url "https://download.nextcloud.com/office/desktopeditors/#{version.csv.first}/#{version.csv.second}/" \
      "nextcloud-office-nextcloudoffice-#{version.csv.first}-#{version.csv.second}.#{arch}.rpm"
  name "Nextcloud Office"
  desc "Desktop editors for documents, spreadsheets and presentations"
  homepage "https://nextcloud.com/office/"

  # Why the GitHub release rather than the download server's latest/ listing:
  # it is the feed scripts/bump-cask.py moves this cask from, so the freshness
  # check and the bump agree on what "latest" means. /releases/latest skips the
  # rc rounds, which are published there as prereleases.
  livecheck do
    url "https://github.com/nextcloud-releases/Office-DesktopEditors"
    regex(/^v?(\d+(?:\.\d+)+)(?:-(\d+))?$/i)
    strategy :github_latest do |json, regex|
      match = json["tag_name"]&.match(regex)
      next if match.blank?

      # The tag leaves the build out when it is 0: v9.3.8 is 9.3.8,0.
      build = match[2] || "0"
      "#{match[1]},#{build}"
    end
  end

  # Why imagemagick: the icon below is cropped from the artwork itself, as
  # orca-linux does, rather than by a margin pinned here.
  depends_on formula: "imagemagick"
  # Why: the official `nextcloud-office` cask is macOS-only. This payload is a
  # glibc Linux RPM, so refuse to install anywhere else rather than staging a
  # payload that cannot run. Nextcloud builds it for both architectures.
  depends_on linux: :any

  # Why upstream's long name: the RPM's /usr/bin entry, the desktop entry and
  # its Icon= key all use it. As in claude-desktop-linux, that entry is a
  # launcher script rather than the binary: it points LD_LIBRARY_PATH at the
  # bundled Qt and converter libraries and LD_PRELOADs libcef.so before
  # exec'ing DesktopEditors, so it is what has to run. The preflight points it
  # at the Caskroom.
  binary "usr/bin/nextcloud-office-nextcloudoffice"
  artifact "usr/share/applications/nextcloud-office-nextcloudoffice.desktop",
           target: "#{Dir.home}/.local/share/applications/nextcloud-office-nextcloudoffice.desktop"
  # Why one cropped 256px icon instead of upstream's seven hicolor PNGs: every
  # size is a macOS-style export, 206px of artwork on a 256px canvas (80.5%,
  # Apple's icon grid exactly), so the launcher draws a fifth smaller than the
  # neighbours that fill their tile. The payload has no borderless copy to
  # switch to, so this is orca-linux's case, and the preflight crops the same way.
  artifact "nextcloud-office-nextcloudoffice-256.png",
           target: "#{Dir.home}/.local/share/icons/hicolor/256x256/apps/nextcloud-office-nextcloudoffice.png"

  preflight_steps do
    # Why rpm2cpio | cpio: the same extraction as the other RPM casks, for the
    # reasons proton-pass-linux gives (no bsdtar on Bazzite, rpm2archive's
    # interface differs between rpm versions). The .tar.xz upstream also ships
    # holds the same tree but keeps the debug sections the RPM build strips:
    # 484 MB to download and 2.3 GB unpacked, against 344 MB and 1.6 GB.
    run "/bin/sh",
        args:  ["-c", "rpm2cpio ./*.rpm | cpio -idmu --quiet"],
        chdir: "{{staged_path}}"

    # Why: the extracted tree is the install; keeping the RPM as well would
    # add a third of a gigabyte to the Caskroom for no benefit.
    remove "*.rpm"

    # Why: the RPM ships an empty etc/nextcloud-office-nextcloudoffice at mode
    # 0777 that no binary in the payload names, and a cask unpacks it as-is,
    # which would leave a world-writable directory in the Caskroom for nothing.
    # usr/lib/.build-id is rpmbuild's debuginfo index, symlinks back into the
    # tree that only a debuginfo package would follow.
    remove ["etc", "usr/lib/.build-id"], recursive: true

    # Why: the launcher names its install directory by absolute path twice, in
    # APP_PATH (which feeds LD_LIBRARY_PATH, LD_PRELOAD and the exec) and in the
    # template source for --new-document-templates, so nothing resolves from the
    # Caskroom until this rewrite. `{{staged_path}}` is the versioned directory
    # the payload was just unpacked into, re-derived on every install. inreplace
    # raises when the text is absent, so an upstream move out of /opt fails the
    # install instead of shipping a launcher that execs nothing.
    inreplace "usr/bin/nextcloud-office-nextcloudoffice",
              "/opt/nextcloud-office/nextcloudoffice",
              "{{staged_path}}/opt/nextcloud-office/nextcloudoffice"

    # Why: the entry's Exec lines, the main one and each of the four new
    # document/spreadsheet/presentation/PDF actions, name /usr/bin, which only
    # the system package provides. inreplace is global, so this one step moves
    # all five to the bin symlink, which is stable across version bumps, and
    # keeps their arguments (%U, --new:word, ...) as upstream wrote them.
    inreplace "usr/share/applications/nextcloud-office-nextcloudoffice.desktop",
              "Exec=/usr/bin/nextcloud-office-nextcloudoffice",
              "Exec={{HOMEBREW_PREFIX}}/bin/nextcloud-office-nextcloudoffice"

    # Why: the window does not call itself what the entry says. The build keeps
    # Euro-Office's application name, so its WM_CLASS is ("DesktopEditors",
    # "Euro-Office"), while the entry declares StartupWMClass=Nextcloud Office.
    # The shell then cannot tie the windows to this launcher and shows them
    # under a generic icon. The entry is the side a cask can change. Replacing
    # only the wrong value, without `audit_result: false`, means an upstream fix
    # to the entry fails the install loudly instead of being rewritten back, and
    # the RPM suite checks the window's class against this line, which catches
    # a fix to the window.
    inreplace "usr/share/applications/nextcloud-office-nextcloudoffice.desktop",
              "StartupWMClass=Nextcloud Office",
              "StartupWMClass=Euro-Office"

    # Why trimmed: next to the office formats, upstream claims text/plain,
    # text/markdown, text/csv, application/pdf, EPUB, DjVu, XPS, Visio, iWork,
    # WPS and HWP, and an entry under ~/.local/share/applications can end up
    # opening .txt or .pdf files on a desktop where nothing set a default. This
    # keeps the two families the suite is for, Microsoft Office and
    # OpenDocument, plus x-scheme-handler/oo-office, the app's own URL protocol
    # (APP_PROTOCOL in Euro-Office's source), which is how a link in a browser
    # hands a document to it, a feature rather than a file type. Everything
    # else still opens through Open With. inreplace raises if the key is gone, which would mean the entry
    # changed shape enough to look at again.
    inreplace "usr/share/applications/nextcloud-office-nextcloudoffice.desktop",
              /^MimeType=.*$/,
              "MimeType=" \
              "application/msword;application/msword-template;" \
              "application/vnd.ms-word.document.macroEnabled.12;" \
              "application/vnd.ms-word.template.macroEnabled.12;" \
              "application/vnd.ms-excel;application/vnd.ms-excel.sheet.macroEnabled.12;" \
              "application/vnd.ms-excel.sheet.binary.macroEnabled.12;" \
              "application/vnd.ms-excel.template.macroEnabled.12;" \
              "application/vnd.ms-powerpoint;application/vnd.ms-powerpoint.presentation.macroEnabled.12;" \
              "application/vnd.ms-powerpoint.slideshow.macroEnabled.12;" \
              "application/vnd.ms-powerpoint.template.macroEnabled.12;" \
              "application/vnd.openxmlformats-officedocument.wordprocessingml.document;" \
              "application/vnd.openxmlformats-officedocument.wordprocessingml.template;" \
              "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet;" \
              "application/vnd.openxmlformats-officedocument.spreadsheetml.template;" \
              "application/vnd.openxmlformats-officedocument.presentationml.presentation;" \
              "application/vnd.openxmlformats-officedocument.presentationml.slideshow;" \
              "application/vnd.openxmlformats-officedocument.presentationml.template;" \
              "application/vnd.oasis.opendocument.text;application/vnd.oasis.opendocument.text-flat-xml;" \
              "application/vnd.oasis.opendocument.text-template;" \
              "application/vnd.oasis.opendocument.spreadsheet;" \
              "application/vnd.oasis.opendocument.spreadsheet-flat-xml;" \
              "application/vnd.oasis.opendocument.spreadsheet-template;" \
              "application/vnd.oasis.opendocument.presentation;" \
              "application/vnd.oasis.opendocument.presentation-flat-xml;" \
              "application/vnd.oasis.opendocument.presentation-template;" \
              "application/vnd.oasis.opendocument.graphics;" \
              "x-scheme-handler/oo-office;"

    # Why trim and then resize back up: `-trim` removes the transparent margin
    # around the rounded square, which carries no drop shadow, so the artwork
    # ends up filling the canvas. The source is the 256px icon because it is the
    # largest upstream ships. `+repage` drops the offset `-trim` records, or the
    # resize would put the margin straight back.
    run "{{HOMEBREW_PREFIX}}/bin/magick",
        args:  ["usr/share/icons/hicolor/256x256/apps/nextcloud-office-nextcloudoffice.png",
                "-trim", "+repage", "-resize", "256x256", "nextcloud-office-nextcloudoffice-256.png"],
        chdir: "{{staged_path}}"
  end

  # Why: without a database refresh the launcher and its file associations only
  # appear after the next login. `must_succeed: false` keeps the step a no-op
  # where the tool is not shipped.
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

  # Why these paths: the build keeps Euro-Office's application name for its
  # state too, so it writes ~/.config/euro-office/DesktopEditors.conf and
  # ~/.local/share/euro-office/desktopeditors (recents, templates, plugins,
  # autosave recovery), observed in a run against a throwaway $HOME. Those are
  # the exact files a native Euro-Office install uses, so zapping one resets the
  # other and no cask can tell them apart. The euro-office folders themselves
  # go only once they are empty, in case anything else keeps files there.
  zap trash: [
        "~/.config/euro-office/DesktopEditors.conf",
        "~/.local/share/euro-office/desktopeditors",
      ],
      rmdir: [
        "~/.config/euro-office",
        "~/.local/share/euro-office",
      ]

  caveats <<~EOS
    Homebrew owns this install's version. Nextcloud Office has no updater of
    its own on Linux, so brew is the only update path:
      brew upgrade --cask nextcloud-office-linux

    Nextcloud Office bundles its own Qt and Chromium, but links against the
    desktop's GTK 3, X11/XCB, OpenGL, fontconfig and audio libraries, which
    Homebrew cannot supply. A desktop install has most of them. Qt's X11 plugin
    also needs xcb-util-cursor, -image, -keysyms, -renderutil and -wm, which a
    desktop with no other Qt 6 apps may lack. Without them the app stops at
    launch with "Could not load the Qt platform plugin "xcb"".

    Windows and settings say Euro-Office: this is Euro-Office's editor under
    Nextcloud's branding. Its settings live in ~/.config/euro-office and
    ~/.local/share/euro-office.

    It opens Microsoft Office and OpenDocument files by default. Upstream also
    registers it for plain text, Markdown, CSV and PDF; use Open With for those.
  EOS
end
