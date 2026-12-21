# Rendered by release.sh in the glean repo from ci/glean.rb.tmpl: edit that, not this file.
# Released by hand from a local build; not offered to anyone.
# tap: unlisted
class Glean < Formula
  desc "Personal media library helper"
  homepage "https://github.com/jakobhviid/homebrew-tap"
  # Linux x86_64 only. Homebrew needs a stable url on every platform to parse the formula;
  # `depends_on :linux` is what keeps other platforms from installing it.
  url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-0.15.0/glean-x86_64-unknown-linux-musl.tar.gz"
  version "0.15.0"
  sha256 "3fb9fa18d3978ebc9d2c424a8e5c0e4dfdddf645cc24876d674163bcff50ddcd"
  license "MIT"

  livecheck do
    skip "Released by hand from a local build"
  end

  # Prebuilt bottle so `brew install` pours it (no C compiler on an atomic distro).
  bottle do
    root_url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-0.15.0"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "927478aaef87ca18f1bf2d61d32b8194c564087e70bc51e8e1a6cd63ee233f0b"
  end

  depends_on arch: :x86_64
  depends_on :linux

  def install
    bin.install "glean"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/glean --version")
  end
end
