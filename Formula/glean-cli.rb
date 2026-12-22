# Rendered by release.sh in the glean repo from ci/glean-cli.rb.tmpl: edit that, not this file.
# Released by hand from a local build; not offered to anyone. The formula is glean-cli (a
# cask in Homebrew is called glean); the command it installs is `glean`.
# tap: unlisted
class GleanCli < Formula
  desc "Personal media library helper"
  homepage "https://github.com/jakobhviid/homebrew-tap"
  version "0.37.0"
  license "MIT"

  livecheck do
    skip "Released by hand from a local build"
  end

  # Prebuilt Linux bottle so `brew install` pours it (no C compiler on an atomic distro). On
  # macOS brew installs the prebuilt binary from its url (nothing is compiled).
  bottle do
    root_url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.37.0"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "e623e9f5e31efcb11391b6ef66fa2045d037ecf5256d1e24d4695bdb8c3125a2"
  end

  on_macos do
    on_arm do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.37.0/glean-aarch64-apple-darwin.tar.gz"
      sha256 "52d568212ef20eefcdf5c88e9df3b6ca5b551f1b910d51a2119d645eafe8300e"
    end
    on_intel do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.37.0/glean-x86_64-apple-darwin.tar.gz"
      sha256 "d050aa54f7083e71a72f1d7e5935e0fd76c99731176cdef206f83fac7a12c379"
    end
  end

  # Linux: x86_64 only (a static musl build).
  on_linux do
    url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.37.0/glean-x86_64-unknown-linux-musl.tar.gz"
    sha256 "d38ca0aad11fe31717004d820f18d13eb4451a978dcfd61bc1f0bfafabfe528d"
    depends_on arch: :x86_64
  end

  def install
    bin.install "glean"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/glean --version")
  end
end
