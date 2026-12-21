# Rendered by release.sh in the glean repo from ci/glean.rb.tmpl: edit that, not this file.
# Released by hand from a local build; not offered to anyone.
# tap: unlisted
class Glean < Formula
  desc "Personal media library helper"
  homepage "https://github.com/jakobhviid/homebrew-tap"
  # Linux x86_64 only. Homebrew needs a stable url on every platform to parse the formula;
  # `depends_on :linux` is what keeps other platforms from installing it.
  url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-0.15.1/glean-x86_64-unknown-linux-musl.tar.gz"
  version "0.15.1"
  sha256 "0f9909b324ea7415d3f08523cae99c1882597b33bbddfbfef856611d7e724362"
  license "MIT"

  livecheck do
    skip "Released by hand from a local build"
  end

  # Prebuilt bottle so `brew install` pours it (no C compiler on an atomic distro).
  bottle do
    root_url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-0.15.1"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "270ddd6b9c26207fffc99b480fe491da7b21c16ad566adf2d9a0aa542f9297d8"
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
