class LlamaMatrix < Formula
  desc "Measure llama-swap model memory footprints and generate a co-residency matrix so as many models run concurrently as physically fit - without exceeding VRAM"
  homepage "https://github.com/jakobhviid/llama-matrix"
  version "2.2.0"
  license "MIT"

  # Prebuilt bottles so `brew install` pours (no C compiler / Xcode gate):
  # macOS on both arches, plus x86_64 Linux. Anything without a matching bottle
  # - e.g. a macOS older than the build runner, or arm64 Linux - falls back to
  # the url+install path below.
  bottle do
    root_url "https://github.com/jakobhviid/llama-matrix/releases/download/v2.2.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "9f92aa472abd3f6c7bed6bd567cbe6cbedf778e06edc5df8e4a6abb5ba125d5e"
    sha256 cellar: :any_skip_relocation, tahoe: "b3187a2d63c090c474bde1bc45265ea3d79d92f91805b14bf54387faccca33dd"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "b0c4a12919f7b7dc39351edb1729db781e7ba2f469adffbc32960c1960745fde"
  end

  on_macos do
    on_intel do
      url "https://github.com/jakobhviid/llama-matrix/releases/download/v2.2.0/llama-matrix-x86_64-apple-darwin.tar.gz"
      sha256 "60987152d465138dcef8113e9ff43cdf1107a0f7edcb1df7ef41d7fba85b22a5"
    end
    on_arm do
      url "https://github.com/jakobhviid/llama-matrix/releases/download/v2.2.0/llama-matrix-aarch64-apple-darwin.tar.gz"
      sha256 "fca35c1339146aecc9826bfac69acd03d5e510b67f4a51ecc377ab929e3a4081"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/jakobhviid/llama-matrix/releases/download/v2.2.0/llama-matrix-x86_64-unknown-linux-musl.tar.gz"
      sha256 "0a31b43c910b666871a807b56446d0ae706e175311a96b7a6d2c354236718811"
    end
    on_arm do
      url "https://github.com/jakobhviid/llama-matrix/releases/download/v2.2.0/llama-matrix-aarch64-unknown-linux-musl.tar.gz"
      sha256 "c3f651537d89d5fc3c2c149c622594a9ac1921e72c1ad398610442a240f839ad"
    end
  end

  def install
    bin.install "llama-matrix"
    generate_completions_from_executable(bin/"llama-matrix", "completions")
    (man1/"llama-matrix.1").write Utils.safe_popen_read(bin/"llama-matrix", "--man")
  end

  test do
    assert_match "llama-matrix", shell_output("#{bin}/llama-matrix --help")
  end
end
