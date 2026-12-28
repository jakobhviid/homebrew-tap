# Rendered by release.sh in the glean repo from ci/glean-cli.rb.tmpl: edit that, not this file.
# Released by hand from a local build; not offered to anyone. The formula is glean-cli (a
# cask in Homebrew is called glean); the command it installs is `glean`.
# tap: unlisted
class GleanCli < Formula
  desc "Personal media library helper"
  homepage "https://github.com/jakobhviid/homebrew-tap"
  version "0.39.4"
  license "MIT"

  livecheck do
    skip "Released by hand from a local build"
  end

  # Prebuilt Linux bottle so `brew install` pours it (no C compiler on an atomic distro). On
  # macOS brew installs the prebuilt binary from its url (nothing is compiled).
  bottle do
    root_url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.39.4"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "40684e640a145554670f951dd93f6fa9bffb4ffc7ddbc40baa12401bc3672a94"
  end

  on_macos do
    on_arm do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.39.4/glean-aarch64-apple-darwin.tar.gz"
      sha256 "c76d22f2f725f3e09f7770f5641396c545e29b5023dbd6f86aa5b879f65efdd9"
    end
    on_intel do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.39.4/glean-x86_64-apple-darwin.tar.gz"
      sha256 "7f2dda4be051e002748c89df70f2187d6aee84859c5e1273991233bcbaea1d60"
    end
  end

  # Linux: x86_64 only (a static musl build).
  on_linux do
    url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.39.4/glean-x86_64-unknown-linux-musl.tar.gz"
    sha256 "b7aae8a12bb91fd93ce11360d3d4e98cf3f6224f38604bc7bd83a2109a6b7ba9"
    depends_on arch: :x86_64
  end

  def install
    bin.install "glean"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/glean --version")
  end
end
