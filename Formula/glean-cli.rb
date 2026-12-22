# Rendered by release.sh in the glean repo from ci/glean-cli.rb.tmpl: edit that, not this file.
# Released by hand from a local build; not offered to anyone. The formula is glean-cli (a
# cask in Homebrew is called glean); the command it installs is `glean`.
# tap: unlisted
class GleanCli < Formula
  desc "Personal media library helper"
  homepage "https://github.com/jakobhviid/homebrew-tap"
  version "0.34.0"
  license "MIT"

  livecheck do
    skip "Released by hand from a local build"
  end

  # Prebuilt Linux bottle so `brew install` pours it (no C compiler on an atomic distro). On
  # macOS brew installs the prebuilt binary from its url (nothing is compiled).
  bottle do
    root_url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.34.0"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "dc1fbc84137d6eda81c1a38bd6ac0ed78cf6cc56fdc1f22b8310a646ec842b7c"
  end

  on_macos do
    on_arm do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.34.0/glean-aarch64-apple-darwin.tar.gz"
      sha256 "1e1e5eb694a1e22495c11d0ea7519cf351386680ce2e92b4e2489c7095d4b770"
    end
    on_intel do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.34.0/glean-x86_64-apple-darwin.tar.gz"
      sha256 "9a9e8fd0ae125e963ac7cf656470747ac7c88b8b3f7f7d09cab4ba8733b5ff13"
    end
  end

  # Linux: x86_64 only (a static musl build).
  on_linux do
    url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.34.0/glean-x86_64-unknown-linux-musl.tar.gz"
    sha256 "a8e842e0837a946623cdbafe0c1e5dc23a0a69949fb299871aa4c5dee01078ef"
    depends_on arch: :x86_64
  end

  def install
    bin.install "glean"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/glean --version")
  end
end
