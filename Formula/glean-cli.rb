# Rendered by release.sh in the glean repo from ci/glean-cli.rb.tmpl: edit that, not this file.
# Released by hand from a local build; not offered to anyone. The formula is glean-cli (a
# cask in Homebrew is called glean); the command it installs is `glean`.
# tap: unlisted
class GleanCli < Formula
  desc "Personal media library helper"
  homepage "https://github.com/jakobhviid/homebrew-tap"
  version "0.34.1"
  license "MIT"

  livecheck do
    skip "Released by hand from a local build"
  end

  # Prebuilt Linux bottle so `brew install` pours it (no C compiler on an atomic distro). On
  # macOS brew installs the prebuilt binary from its url (nothing is compiled).
  bottle do
    root_url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.34.1"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "ce7d15b2fba045f91ae3f59bbbbcb5585567fdcf7daf747fc3b369dc4813cd8b"
  end

  on_macos do
    on_arm do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.34.1/glean-aarch64-apple-darwin.tar.gz"
      sha256 "a3ee8ce0d0489967b5eefbbc0bd0d191466dafcc9781828ac2718e4211056832"
    end
    on_intel do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.34.1/glean-x86_64-apple-darwin.tar.gz"
      sha256 "e83df1aab667ac485a6b02916b58f05ee1a084b4947b700728e4acafa4477fd8"
    end
  end

  # Linux: x86_64 only (a static musl build).
  on_linux do
    url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.34.1/glean-x86_64-unknown-linux-musl.tar.gz"
    sha256 "a2636db64b51fa253655d967658131108316112d6ae82a9140acc2acbf0e00fb"
    depends_on arch: :x86_64
  end

  def install
    bin.install "glean"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/glean --version")
  end
end
