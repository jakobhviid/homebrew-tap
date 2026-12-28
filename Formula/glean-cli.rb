# Rendered by release.sh in the glean repo from ci/glean-cli.rb.tmpl: edit that, not this file.
# Released by hand from a local build; not offered to anyone. The formula is glean-cli (a
# cask in Homebrew is called glean); the command it installs is `glean`.
# tap: unlisted
class GleanCli < Formula
  desc "Personal media library helper"
  homepage "https://github.com/jakobhviid/homebrew-tap"
  version "0.40.0"
  license "MIT"

  livecheck do
    skip "Released by hand from a local build"
  end

  # Prebuilt Linux bottle so `brew install` pours it (no C compiler on an atomic distro). On
  # macOS brew installs the prebuilt binary from its url (nothing is compiled).
  bottle do
    root_url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.40.0"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "8596324b989504a4c13b33c392ad79a54660c3f2b7b246988a98bf03f7ada612"
  end

  on_macos do
    on_arm do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.40.0/glean-aarch64-apple-darwin.tar.gz"
      sha256 "680fc86efeda5d64e1b27d0810c896de201b69c282d6a8d8aceb6bd167bf1684"
    end
    on_intel do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.40.0/glean-x86_64-apple-darwin.tar.gz"
      sha256 "0923633d992d971ec9fe592236ca5d3f573ea314c96492a6d6a1c7e3f955e08d"
    end
  end

  # Linux: x86_64 only (a static musl build).
  on_linux do
    url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.40.0/glean-x86_64-unknown-linux-musl.tar.gz"
    sha256 "d235d748aa7870e1565e6d0b25173fc33746758a8d58a745b860fceb5ea6402c"
    depends_on arch: :x86_64
  end

  def install
    bin.install "glean"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/glean --version")
  end
end
