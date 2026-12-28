# Rendered by release.sh in the glean repo from ci/glean-cli.rb.tmpl: edit that, not this file.
# Released by hand from a local build; not offered to anyone. The formula is glean-cli (a
# cask in Homebrew is called glean); the command it installs is `glean`.
# tap: unlisted
class GleanCli < Formula
  desc "Personal media library helper"
  homepage "https://github.com/jakobhviid/homebrew-tap"
  version "0.41.0"
  license "MIT"

  livecheck do
    skip "Released by hand from a local build"
  end

  # Prebuilt Linux bottle so `brew install` pours it (no C compiler on an atomic distro). On
  # macOS brew installs the prebuilt binary from its url (nothing is compiled).
  bottle do
    root_url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.41.0"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "58367e79c8fed4d1ebd9d903e787da47045a721e4cc48bb4d19796845b4ab51f"
  end

  on_macos do
    on_arm do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.41.0/glean-aarch64-apple-darwin.tar.gz"
      sha256 "96e9bf71dfc7e518ce755761249c3d3e1a9600b1e6fa3b55b7259dc12b3b208d"
    end
    on_intel do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.41.0/glean-x86_64-apple-darwin.tar.gz"
      sha256 "c9832187e1357b7b1ca12f85655fbf53f5ff5a6afa3803ae24cdbd604c42bc3c"
    end
  end

  # Linux: x86_64 only (a static musl build).
  on_linux do
    url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.41.0/glean-x86_64-unknown-linux-musl.tar.gz"
    sha256 "143d4e92b8b845dac18652b198990a3f721678bdc54d7349b79ea93309ece431"
    depends_on arch: :x86_64
  end

  def install
    bin.install "glean"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/glean --version")
  end
end
