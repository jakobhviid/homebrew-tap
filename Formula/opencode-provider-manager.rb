class OpencodeProviderManager < Formula
  desc "Install & manage the opencode-provider-manager plugin for opencode"
  homepage "https://github.com/jakobhviid/opencode-provider-manager"
  version "3.3.0"
  license "MIT"

  # Prebuilt bottles so `brew install` pours (no Node/compiler gate): macOS on
  # both arches, plus x86_64 Linux. Anything without a matching bottle falls
  # back to the url+install path below.
  bottle do
    root_url "https://github.com/jakobhviid/opencode-provider-manager/releases/download/v3.3.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "3c26c0152348ea9bb48585eb9b0dc63f6012c831d256009ee2a07d468c848106"
    sha256 cellar: :any_skip_relocation, tahoe: "8ef77d0a3901f90f9e7ddc23f90a69c404555d25a74f0ce73395f035bd7b76ff"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "1a89e8f872e6d49642ba778174a7f83d892b1fb7b74440250c91ec75a6184421"
  end

  # The plugin loads inside opencode, and `setup` wires it into opencode's
  # config — so opencode must be present. Homebrew installs it first.
  depends_on "opencode"

  on_macos do
    on_intel do
      url "https://github.com/jakobhviid/opencode-provider-manager/releases/download/v3.3.0/opencode-provider-manager-x86_64-apple-darwin.tar.gz"
      sha256 "e6b6e3dd7faabe926e0a8026822a3c4f105ef6bc800ead50d3f5e039f0b014cb"
    end
    on_arm do
      url "https://github.com/jakobhviid/opencode-provider-manager/releases/download/v3.3.0/opencode-provider-manager-aarch64-apple-darwin.tar.gz"
      sha256 "74538e9193c6c6de101e92dc921118140614b012a552b92c72331067ed00ad51"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/jakobhviid/opencode-provider-manager/releases/download/v3.3.0/opencode-provider-manager-x86_64-unknown-linux-musl.tar.gz"
      sha256 "c06dac14223ae4a3ebb5337ca0eb9c5ebc802e345f803a441044be0257897728"
    end
    on_arm do
      url "https://github.com/jakobhviid/opencode-provider-manager/releases/download/v3.3.0/opencode-provider-manager-aarch64-unknown-linux-musl.tar.gz"
      sha256 "9b512aa04a09c2d9951c4094d46c6017cf2fe73a1b6b5fbd410a5fdf528a31ce"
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
