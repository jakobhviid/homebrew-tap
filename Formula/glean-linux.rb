# Rendered by release.sh in the glean repo from ci/glean-linux.rb.tmpl: edit that, not this file.
# Released by hand from a local build; not offered to anyone. The formula is glean-linux (a
# cask in Homebrew is called glean); the command it installs is `glean`.
# tap: unlisted
class GleanLinux < Formula
  desc "Personal media library helper"
  homepage "https://github.com/jakobhviid/homebrew-tap"
  # Linux x86_64 only. Homebrew needs a stable url on every platform to parse the formula;
  # `depends_on :linux` is what keeps other platforms from installing it.
  url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-linux-0.16.1/glean-x86_64-unknown-linux-musl.tar.gz"
  version "0.16.1"
  sha256 "117c43b962d752d677531434dc3bcaed7f9969f76f9de5e928cd31fff0d0e517"
  license "MIT"

  livecheck do
    skip "Released by hand from a local build"
  end

  # Prebuilt bottle so `brew install` pours it (no C compiler on an atomic distro).
  bottle do
    root_url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-linux-0.16.1"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "af1c64f143cfec6791efc64db4260c3f716fdcdd5a03e530c263d4f15eccc704"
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
