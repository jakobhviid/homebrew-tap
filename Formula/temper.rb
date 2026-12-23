class Temper < Formula
  desc "Converge a machine to a declared spec kept in a folder of human-readable files"
  homepage "https://github.com/jakobhviid/temper"
  version "8.0.0"
  license "MIT"

  # Prebuilt bottles so `brew install` pours (no C compiler / Xcode gate):
  # macOS on both arches, plus x86_64 Linux. Anything without a matching bottle
  # — e.g. a macOS older than the build runner, or arm64 Linux — falls back to
  # the url+install path below.
  bottle do
    root_url "https://github.com/jakobhviid/temper/releases/download/v8.0.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "681d1e60dda1f3d99428219ddf341d0602359ebe20a3a7650d7c5b0185aa6772"
    sha256 cellar: :any_skip_relocation, tahoe: "d02b476e8a3b7e29c5d66d405e7dc4c18ae3c5e4f685c5b7d9d2cb11f752f76b"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "b989a51b5e86bbe32060d292a54514152025b6b085c5f6495a476216cbfaa81f"
  end

  on_macos do
    on_intel do
      url "https://github.com/jakobhviid/temper/releases/download/v8.0.0/temper-x86_64-apple-darwin.tar.gz"
      sha256 "6af2414d146a7b58dfd8461e28cdb3f952e27ecc99130a35c4f638e651437820"
    end
    on_arm do
      url "https://github.com/jakobhviid/temper/releases/download/v8.0.0/temper-aarch64-apple-darwin.tar.gz"
      sha256 "6ecf10b67e2dea1b9bcb666c47c0e35ffe295ba48c536d9abe404eb3862c06fa"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/jakobhviid/temper/releases/download/v8.0.0/temper-x86_64-unknown-linux-musl.tar.gz"
      sha256 "81f9ad053870f358cc618fe3e4f44cf8e939aec49bb476c457232b164df6875b"
    end
    on_arm do
      url "https://github.com/jakobhviid/temper/releases/download/v8.0.0/temper-aarch64-unknown-linux-musl.tar.gz"
      sha256 "0efb159a3e2e56c16a1f111af97f8ca25b25dd2ec0b71b2fa2c266f8d4822456"
    end
  end

  def install
    bin.install "temper"
    generate_completions_from_executable(bin/"temper", "completions")
    (man1/"temper.1").write Utils.safe_popen_read(bin/"temper", "--man")
  end

  test do
    assert_match "temper", shell_output("#{bin}/temper --help")
  end
end
