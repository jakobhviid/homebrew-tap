# Rendered by release.sh in the glean repo from ci/glean-linux.rb.tmpl: edit that, not this file.
# Released by hand from a local build; not offered to anyone. The formula is glean-linux (a
# cask in Homebrew is called glean); the command it installs is `glean`.
# tap: unlisted
class GleanLinux < Formula
  desc "Personal media library helper"
  homepage "https://github.com/jakobhviid/homebrew-tap"
  # Linux x86_64 only. Homebrew needs a stable url on every platform to parse the formula;
  # `depends_on :linux` is what keeps other platforms from installing it.
  url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-linux-0.32.0/glean-x86_64-unknown-linux-musl.tar.gz"
  version "0.32.0"
  sha256 "e3e1eb317d5463fc3f747b929184ed8708ab7debf6bfa26fa5585df86eec7177"
  license "MIT"

  livecheck do
    skip "Released by hand from a local build"
  end

  # Prebuilt bottle so `brew install` pours it (no C compiler on an atomic distro).
  bottle do
    root_url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-linux-0.32.0"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "5be9802701fbbd8052fd220b82e4998cb4cf4198d66e74267604c321ac79f719"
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
