# Rendered by release.sh in the glean repo from ci/glean-cli.rb.tmpl: edit that, not this file.
# Released by hand from a local build; not offered to anyone. The formula is glean-cli (a
# cask in Homebrew is called glean); the command it installs is `glean`.
# tap: unlisted
class GleanCli < Formula
  desc "Personal media library helper"
  homepage "https://github.com/jakobhviid/homebrew-tap"
  version "0.35.1"
  license "MIT"

  livecheck do
    skip "Released by hand from a local build"
  end

  # Prebuilt Linux bottle so `brew install` pours it (no C compiler on an atomic distro). On
  # macOS brew installs the prebuilt binary from its url (nothing is compiled).
  bottle do
    root_url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.35.1"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "ac00eca4569b386becd5a9f2b75a2d5ff79e50daf5d1a37c4bf6e7e28d380d6c"
  end

  on_macos do
    on_arm do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.35.1/glean-aarch64-apple-darwin.tar.gz"
      sha256 "b6c6ad427cece4664893f99395e42b4995252459389d49190c2f2f9caf6622bc"
    end
    on_intel do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.35.1/glean-x86_64-apple-darwin.tar.gz"
      sha256 "55a84131fc95b54052e60fde1729f72101f0ad0e6a4898465c831d1050135ac7"
    end
  end

  # Linux: x86_64 only (a static musl build).
  on_linux do
    url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.35.1/glean-x86_64-unknown-linux-musl.tar.gz"
    sha256 "91b42a61d798d634598c5dd8e88141e3002168b6bf86867a25bf6aaa4a61b515"
    depends_on arch: :x86_64
  end

  def install
    bin.install "glean"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/glean --version")
  end
end
