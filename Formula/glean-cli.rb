# Rendered by release.sh in the glean repo from ci/glean-cli.rb.tmpl: edit that, not this file.
# Released by hand from a local build; not offered to anyone. The formula is glean-cli (a
# cask in Homebrew is called glean); the command it installs is `glean`.
# tap: unlisted
class GleanCli < Formula
  desc "Personal media library helper"
  homepage "https://github.com/jakobhviid/homebrew-tap"
  version "0.43.0"
  license "MIT"

  livecheck do
    skip "Released by hand from a local build"
  end

  # Prebuilt Linux bottle so `brew install` pours it (no C compiler on an atomic distro). On
  # macOS brew installs the prebuilt binary from its url (nothing is compiled).
  bottle do
    root_url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.43.0"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "4a6e3da4d5224b3a57219e840b553b690a2f23fe8b280fb53b5658516c2a2a59"
  end

  on_macos do
    on_arm do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.43.0/glean-aarch64-apple-darwin.tar.gz"
      sha256 "7e9ee0387a6fd380ac28aa1156170cc5836c6f05521c760a9520e2554f86cf23"
    end
    on_intel do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.43.0/glean-x86_64-apple-darwin.tar.gz"
      sha256 "c1e057806e41ab0a951b9101fd4a020807fa40b3af0ab435112e6fcf7bb82b2a"
    end
  end

  # Linux: x86_64 only (a static musl build).
  on_linux do
    url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.43.0/glean-x86_64-unknown-linux-musl.tar.gz"
    sha256 "8695436f49751dcf8110cd41474f763d63ffc0325dc498fe58ae09beeff2ea3f"
    depends_on arch: :x86_64
  end

  def install
    bin.install "glean"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/glean --version")
  end
end
