# Rendered by release.sh in the glean repo from ci/glean-cli.rb.tmpl: edit that, not this file.
# Released by hand from a local build; not offered to anyone. The formula is glean-cli (a
# cask in Homebrew is called glean); the command it installs is `glean`.
# tap: unlisted
class GleanCli < Formula
  desc "Personal media library helper"
  homepage "https://github.com/jakobhviid/homebrew-tap"
  version "0.39.2"
  license "MIT"

  livecheck do
    skip "Released by hand from a local build"
  end

  # Prebuilt Linux bottle so `brew install` pours it (no C compiler on an atomic distro). On
  # macOS brew installs the prebuilt binary from its url (nothing is compiled).
  bottle do
    root_url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.39.2"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "c78c61e1690079cd7d9eee394aa42698c04abdb76fa719981a84cb652e5bb821"
  end

  on_macos do
    on_arm do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.39.2/glean-aarch64-apple-darwin.tar.gz"
      sha256 "853d6260d3180b69a16eeb8f0ed007fcbacb7346d07bb82b75bb1207fad5bae4"
    end
    on_intel do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.39.2/glean-x86_64-apple-darwin.tar.gz"
      sha256 "dd38f101b01e578bf16bab3b48ef3157729bf1974d25b0645d6952ef7549bee9"
    end
  end

  # Linux: x86_64 only (a static musl build).
  on_linux do
    url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.39.2/glean-x86_64-unknown-linux-musl.tar.gz"
    sha256 "b6f03c170ed79ba43a3019fe092494f55b3811b9b164dfc054329683ab047bb4"
    depends_on arch: :x86_64
  end

  def install
    bin.install "glean"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/glean --version")
  end
end
