# Rendered by release.sh in the glean repo from ci/glean-cli.rb.tmpl: edit that, not this file.
# Released by hand from a local build; not offered to anyone. The formula is glean-cli (a
# cask in Homebrew is called glean); the command it installs is `glean`.
# tap: unlisted
class GleanCli < Formula
  desc "Personal media library helper"
  homepage "https://github.com/jakobhviid/homebrew-tap"
  version "0.42.0"
  license "MIT"

  livecheck do
    skip "Released by hand from a local build"
  end

  # Prebuilt Linux bottle so `brew install` pours it (no C compiler on an atomic distro). On
  # macOS brew installs the prebuilt binary from its url (nothing is compiled).
  bottle do
    root_url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.42.0"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "75b2b0ea4a0e06774a9da08bfd5cd746e83ca93431b8fbfdfdf41681b8382e1e"
  end

  on_macos do
    on_arm do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.42.0/glean-aarch64-apple-darwin.tar.gz"
      sha256 "134aca4240584a89c58175cec43a22e3c06007f2759783f84366eb179ae15b12"
    end
    on_intel do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.42.0/glean-x86_64-apple-darwin.tar.gz"
      sha256 "abad1abfa8afe0691f32005fe3bacd58c19c5c2cec955c9a8cd8a13190f60585"
    end
  end

  # Linux: x86_64 only (a static musl build).
  on_linux do
    url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.42.0/glean-x86_64-unknown-linux-musl.tar.gz"
    sha256 "26d15f3832b25ff139e5803eed287c762847a618de249cae07d04d1b409abbdd"
    depends_on arch: :x86_64
  end

  def install
    bin.install "glean"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/glean --version")
  end
end
