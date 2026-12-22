# Rendered by release.sh in the glean repo from ci/glean-cli.rb.tmpl: edit that, not this file.
# Released by hand from a local build; not offered to anyone. The formula is glean-cli (a
# cask in Homebrew is called glean); the command it installs is `glean`.
# tap: unlisted
class GleanCli < Formula
  desc "Personal media library helper"
  homepage "https://github.com/jakobhviid/homebrew-tap"
  version "0.33.0"
  license "MIT"

  livecheck do
    skip "Released by hand from a local build"
  end

  # Prebuilt Linux bottle so `brew install` pours it (no C compiler on an atomic distro). On
  # macOS brew installs the prebuilt binary from its url (nothing is compiled).
  bottle do
    root_url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.33.0"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "fa39971c85716246ad5fbacf6496f795b283461d27e31d0e8b84b4cb55b97507"
  end

  on_macos do
    on_arm do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.33.0/glean-aarch64-apple-darwin.tar.gz"
      sha256 "f26d3c29e028f45ba65833ef8bae1a097ad6bd80297af7a3317088ff6f8f8a09"
    end
    on_intel do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.33.0/glean-x86_64-apple-darwin.tar.gz"
      sha256 "44ee4b58e0a5a32be0356b616fe288499d8e5f13f91080a979b45d8c39f51ac0"
    end
  end

  # Linux: x86_64 only (a static musl build).
  on_linux do
    url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.33.0/glean-x86_64-unknown-linux-musl.tar.gz"
    sha256 "042639326a585ba8362991f1dd21557f225dbbb542adc08dfd23705505f4a547"
    depends_on arch: :x86_64
  end

  def install
    bin.install "glean"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/glean --version")
  end
end
