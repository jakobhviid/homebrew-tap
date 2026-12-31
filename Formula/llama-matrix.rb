class LlamaMatrix < Formula
  desc "Measure llama-swap model memory footprints and generate a co-residency matrix so as many models run concurrently as physically fit - without exceeding VRAM"
  homepage "https://github.com/jakobhviid/llama-matrix"
  version "2.1.1"
  license "MIT"

  # Prebuilt bottles so `brew install` pours (no C compiler / Xcode gate):
  # macOS on both arches, plus x86_64 Linux. Anything without a matching bottle
  # - e.g. a macOS older than the build runner, or arm64 Linux - falls back to
  # the url+install path below.
  bottle do
    root_url "https://github.com/jakobhviid/llama-matrix/releases/download/v2.1.1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "a66fd4b39c7b2dbf6b3b14d54ac3184547cf58872109c91001c8a6837f75e4ed"
    sha256 cellar: :any_skip_relocation, tahoe: "08b8644fd8b73a5ad9414fc9e9711cc012254782d8b8a8823d1fbaee67ece1bb"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "24a2d53656dd54272683cc367875ff623ff86515c5d7ad956fe4a5735d53ba00"
  end

  on_macos do
    on_intel do
      url "https://github.com/jakobhviid/llama-matrix/releases/download/v2.1.1/llama-matrix-x86_64-apple-darwin.tar.gz"
      sha256 "dfe0f1cd01c43483aaf5ff49b8a20784e60ec3223807a3bef67874ca94afad01"
    end
    on_arm do
      url "https://github.com/jakobhviid/llama-matrix/releases/download/v2.1.1/llama-matrix-aarch64-apple-darwin.tar.gz"
      sha256 "f6dec33fc7ba08601ce62dbf0aa9cffd10174a462cb8a4878bb281b20cee3202"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/jakobhviid/llama-matrix/releases/download/v2.1.1/llama-matrix-x86_64-unknown-linux-musl.tar.gz"
      sha256 "fa71ec95649fb46683f4282a2380dead4c69f77517eff19a41891cdb9e5cda3a"
    end
    on_arm do
      url "https://github.com/jakobhviid/llama-matrix/releases/download/v2.1.1/llama-matrix-aarch64-unknown-linux-musl.tar.gz"
      sha256 "0c7c95cf109c370fd2b8d32c72e93bc78c6f72e60e5fcd6366833cf954f506eb"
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
