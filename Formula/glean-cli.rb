# Rendered by release.sh in the glean repo from ci/glean-cli.rb.tmpl: edit that, not this file.
# Released by hand from a local build; not offered to anyone. The formula is glean-cli (a
# cask in Homebrew is called glean); the command it installs is `glean`.
# tap: unlisted
class GleanCli < Formula
  desc "Personal media library helper"
  homepage "https://github.com/jakobhviid/homebrew-tap"
  version "0.35.0"
  license "MIT"

  livecheck do
    skip "Released by hand from a local build"
  end

  # Prebuilt Linux bottle so `brew install` pours it (no C compiler on an atomic distro). On
  # macOS brew installs the prebuilt binary from its url (nothing is compiled).
  bottle do
    root_url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.35.0"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "bd20638736db21b048868826f03b1a322b0fac942c6fbe92dc8f57a14f31f03d"
  end

  on_macos do
    on_arm do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.35.0/glean-aarch64-apple-darwin.tar.gz"
      sha256 "b93ceac95793b0abcb866c9cc66f0ef443c2ef302a4a86fe26b1b8432dfcc9e0"
    end
    on_intel do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.35.0/glean-x86_64-apple-darwin.tar.gz"
      sha256 "bddae45ac49bf4b83ffa6a62d0c9e8c29af9cfac68be4e7e4c80af433a59f981"
    end
  end

  # Linux: x86_64 only (a static musl build).
  on_linux do
    url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.35.0/glean-x86_64-unknown-linux-musl.tar.gz"
    sha256 "a9406c83bf67b4beea4a41b422f4acfe573b9c898d11e1866668b3591f29e6ab"
    depends_on arch: :x86_64
  end

  def install
    bin.install "glean"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/glean --version")
  end
end
