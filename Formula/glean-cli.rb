# Rendered by release.sh in the glean repo from ci/glean-cli.rb.tmpl: edit that, not this file.
# Released by hand from a local build; not offered to anyone. The formula is glean-cli (a
# cask in Homebrew is called glean); the command it installs is `glean`.
# tap: unlisted
class GleanCli < Formula
  desc "Personal media library helper"
  homepage "https://github.com/jakobhviid/homebrew-tap"
  version "0.40.1"
  license "MIT"

  livecheck do
    skip "Released by hand from a local build"
  end

  # Prebuilt Linux bottle so `brew install` pours it (no C compiler on an atomic distro). On
  # macOS brew installs the prebuilt binary from its url (nothing is compiled).
  bottle do
    root_url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.40.1"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "b053db36b339b70d547985854d4cfbfebbc065a9cf1023290931b04191835d0a"
  end

  on_macos do
    on_arm do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.40.1/glean-aarch64-apple-darwin.tar.gz"
      sha256 "b00bc880acfbc7579f82908c21fa21c2ea4741513abff305ebb24dfea6cf0370"
    end
    on_intel do
      url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.40.1/glean-x86_64-apple-darwin.tar.gz"
      sha256 "ca5946c7377bbe7967aa296fdc3518b8a8a2706ceb4b137a1d63c98db39b2808"
    end
  end

  # Linux: x86_64 only (a static musl build).
  on_linux do
    url "https://github.com/jakobhviid/homebrew-tap/releases/download/glean-cli-0.40.1/glean-x86_64-unknown-linux-musl.tar.gz"
    sha256 "6a5f8ef114be2f6315884e50b42e2b52514e66fd59fe69584c4e82f8dbbd6e97"
    depends_on arch: :x86_64
  end

  def install
    bin.install "glean"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/glean --version")
  end
end
