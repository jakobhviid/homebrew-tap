# Rendered by release.sh in the glean repo from ci/glean-cli.rb.tmpl: edit that, not this file.
# Released by hand from a local build; not offered to anyone. The formula is glean-cli (a
# cask in Homebrew is called glean); the command it installs is `glean`.
# tap: unlisted
class GleanCli < Formula
  desc "Personal media library helper"
  homepage "https://github.com/jakobhviid/homebrew-tap"
  version "0.36.0"
  license "MIT"

  livecheck do
    skip "Released by hand from a local build"
  end

  # Prebuilt Linux bottle so `brew install` pours it (no C compiler on an atomic distro). On
  # macOS brew installs the prebuilt binary from its url (nothing is compiled).
  bottle do
    root_url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.36.0"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "d9b69c45aec4f84f3efe5e21cc205c21793ffd6addaf45a1bf4d12d39ce829f9"
  end

  on_macos do
    on_arm do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.36.0/glean-aarch64-apple-darwin.tar.gz"
      sha256 "9c26b58d52beb8401445e4a79a76827b8376313aa31b1c75a882677832907f1e"
    end
    on_intel do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.36.0/glean-x86_64-apple-darwin.tar.gz"
      sha256 "e825588e5dc4d32da96c9849f6465b6b77f9b580f0ff455f26e1188993a1975a"
    end
  end

  # Linux: x86_64 only (a static musl build).
  on_linux do
    url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.36.0/glean-x86_64-unknown-linux-musl.tar.gz"
    sha256 "83cd1d7521686b78e23c38b6b231bdfe0ab5007a8131ccb464a8d1951e534174"
    depends_on arch: :x86_64
  end

  def install
    bin.install "glean"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/glean --version")
  end
end
