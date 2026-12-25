# Rendered by release.sh in the glean repo from ci/glean-cli.rb.tmpl: edit that, not this file.
# Released by hand from a local build; not offered to anyone. The formula is glean-cli (a
# cask in Homebrew is called glean); the command it installs is `glean`.
# tap: unlisted
class GleanCli < Formula
  desc "Personal media library helper"
  homepage "https://github.com/jakobhviid/homebrew-tap"
  version "0.38.0"
  license "MIT"

  livecheck do
    skip "Released by hand from a local build"
  end

  # Prebuilt Linux bottle so `brew install` pours it (no C compiler on an atomic distro). On
  # macOS brew installs the prebuilt binary from its url (nothing is compiled).
  bottle do
    root_url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.38.0"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "fdd790489c1387b9ade5b439198122e268a9216b097ea88b385aa1b0219f2852"
  end

  on_macos do
    on_arm do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.38.0/glean-aarch64-apple-darwin.tar.gz"
      sha256 "15ee12d580a9815be92208a346f5d033c1e8b9b1dba4c357e9260d8507a0b37d"
    end
    on_intel do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.38.0/glean-x86_64-apple-darwin.tar.gz"
      sha256 "fe97cc767be372e7127ba18475bcbab3e09e020720b4d8dc06499f79bb80ac15"
    end
  end

  # Linux: x86_64 only (a static musl build).
  on_linux do
    url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.38.0/glean-x86_64-unknown-linux-musl.tar.gz"
    sha256 "0a37d53841dc99f0dbc2eaac2791654851775142502cd28b761343f25b396c34"
    depends_on arch: :x86_64
  end

  def install
    bin.install "glean"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/glean --version")
  end
end
