# Rendered by release.sh in the glean repo from ci/glean-cli.rb.tmpl: edit that, not this file.
# Released by hand from a local build; not offered to anyone. The formula is glean-cli (a
# cask in Homebrew is called glean); the command it installs is `glean`.
# tap: unlisted
class GleanCli < Formula
  desc "Personal media library helper"
  homepage "https://github.com/jakobhviid/homebrew-tap"
  version "0.37.1"
  license "MIT"

  livecheck do
    skip "Released by hand from a local build"
  end

  # Prebuilt Linux bottle so `brew install` pours it (no C compiler on an atomic distro). On
  # macOS brew installs the prebuilt binary from its url (nothing is compiled).
  bottle do
    root_url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.37.1"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "ec16a0dfba6401ee984eb64f346bb19b0a61a0a8e4a86ab267da1c4a44ba1de5"
  end

  on_macos do
    on_arm do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.37.1/glean-aarch64-apple-darwin.tar.gz"
      sha256 "ee2a912ae15610fefef34535f213f3abe01633ad8362b3ad65979f9b60c28b15"
    end
    on_intel do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.37.1/glean-x86_64-apple-darwin.tar.gz"
      sha256 "55c40dbb4df699b39ceda701125c5b5d5a46901336f636ea56c8b1dbbbc47ca3"
    end
  end

  # Linux: x86_64 only (a static musl build).
  on_linux do
    url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.37.1/glean-x86_64-unknown-linux-musl.tar.gz"
    sha256 "e5b6d5c8a1b847ec70a815062b3537283e0ebe0efbf6d041558bfb4e9d85bb6e"
    depends_on arch: :x86_64
  end

  def install
    bin.install "glean"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/glean --version")
  end
end
