class OpencodeProviderManager < Formula
  desc "Install & manage the opencode-provider-manager plugin for opencode"
  homepage "https://github.com/jakobhviid/opencode-provider-manager"
  version "3.3.1"
  license "MIT"

  # Prebuilt bottles so `brew install` pours (no Node/compiler gate): macOS on
  # both arches, plus x86_64 Linux. Anything without a matching bottle falls
  # back to the url+install path below.
  bottle do
    root_url "https://github.com/jakobhviid/opencode-provider-manager/releases/download/v3.3.1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "53c8b83c27e00823be1e0cb529ac6d19c87fdc35c2da304b4bef2294abcf8de0"
    sha256 cellar: :any_skip_relocation, tahoe: "63b3a42d923f4972aedf29535fd8cfd0c6a3c97e923613c0b2b9471fa797e1b9"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "9d4ee64ecaafb986b479b47509278cdb7dcd2ff41ba6d374c3cc200a5f9a1856"
  end

  # The plugin loads inside opencode, and `setup` wires it into opencode's
  # config — so opencode must be present. Homebrew installs it first.
  depends_on "opencode"

  on_macos do
    on_intel do
      url "https://github.com/jakobhviid/opencode-provider-manager/releases/download/v3.3.1/opencode-provider-manager-x86_64-apple-darwin.tar.gz"
      sha256 "575d64bc81e47003e562a53339b6c27dc7ef260dd87e9bee70f7026487cbfb2f"
    end
    on_arm do
      url "https://github.com/jakobhviid/opencode-provider-manager/releases/download/v3.3.1/opencode-provider-manager-aarch64-apple-darwin.tar.gz"
      sha256 "58af31dd778b94f26a00c4687a71b897d2e93e824be5a84065850d8702ebdbd6"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/jakobhviid/opencode-provider-manager/releases/download/v3.3.1/opencode-provider-manager-x86_64-unknown-linux-musl.tar.gz"
      sha256 "bec008cf9fe9f762592b6f22ed4ac820e844eb1c15ec80c1f8f50ff761e337db"
    end
    on_arm do
      url "https://github.com/jakobhviid/opencode-provider-manager/releases/download/v3.3.1/opencode-provider-manager-aarch64-unknown-linux-musl.tar.gz"
      sha256 "e27a5ace2207e1ed9200b3f21b45323895564b4ffe9372f6438a24e2e198324b"
    end
  end

  def install
    bin.install "opencode-provider-manager"
    # The plugin JS package (package.json + server.js/tui.js + dist + prod
    # node_modules). brew owns and upgrades it here; `setup` points opencode at
    # the stable opt/ path.
    libexec.install "plugin"
    generate_completions_from_executable(bin/"opencode-provider-manager", "completions")
    (man1/"opencode-provider-manager.1").write Utils.safe_popen_read(bin/"opencode-provider-manager", "man")
  end

  def caveats
    <<~EOS
      One-time wiring — add the plugin to opencode's config:

        opencode-provider-manager setup

      Then restart opencode. `setup` is idempotent and points opencode at this
      formula's stable path, so `brew upgrade` keeps the plugin current with no
      re-run needed (just restart opencode to pick up a new version).

      Remove it with:

        opencode-provider-manager uninstall
    EOS
  end

  test do
    assert_match "opencode-provider-manager", shell_output("#{bin}/opencode-provider-manager --help")
  end
end
