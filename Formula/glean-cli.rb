# Rendered by release.sh in the glean repo from ci/glean-cli.rb.tmpl: edit that, not this file.
# Released by hand from a local build; not offered to anyone. The formula is glean-cli (a
# cask in Homebrew is called glean); the command it installs is `glean`.
# tap: unlisted
class GleanCli < Formula
  desc "Personal media library helper"
  homepage "https://github.com/jakobhviid/homebrew-tap"
  version "0.43.2"
  license "MIT"

  livecheck do
    skip "Released by hand from a local build"
  end

  # Prebuilt Linux bottle so `brew install` pours it (no C compiler on an atomic distro). On
  # macOS brew installs the prebuilt binary from its url (nothing is compiled).
  bottle do
    root_url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.43.2"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "f15c0b531e872d57c7c22781185242c2edf987e4812746f05170d6097b00b23b"
  end

  on_macos do
    on_arm do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.43.2/glean-aarch64-apple-darwin.tar.gz"
      sha256 "aa1c9a2019b5a4c747f7fec058b80d2a6c2010ef30de4652512b308867f0097a"
    end
    on_intel do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.43.2/glean-x86_64-apple-darwin.tar.gz"
      sha256 "73fd4958b181f5fca034e7c621f274fcb0977808cc11260c46569cd8d7a20c38"
    end
  end

  # Linux: x86_64 only (a static musl build).
  on_linux do
    url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.43.2/glean-x86_64-unknown-linux-musl.tar.gz"
    sha256 "550eeceb07644002a1b7ed811b6130f75dcc401cde486f6799cc8a902750ba65"
    depends_on arch: :x86_64
  end

  def install
    bin.install "glean"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/glean --version")
  end
end
