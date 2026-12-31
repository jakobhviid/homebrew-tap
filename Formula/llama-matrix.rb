class LlamaMatrix < Formula
  desc "Measure llama-swap model memory footprints and generate a co-residency matrix so as many models run concurrently as physically fit - without exceeding VRAM"
  homepage "https://github.com/jakobhviid/llama-matrix"
  version "2.0.0"
  license "MIT"

  # Prebuilt bottles so `brew install` pours (no C compiler / Xcode gate):
  # macOS on both arches, plus x86_64 Linux. Anything without a matching bottle
  # - e.g. a macOS older than the build runner, or arm64 Linux - falls back to
  # the url+install path below.
  bottle do
    root_url "https://github.com/jakobhviid/llama-matrix/releases/download/v2.0.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "24dd01d626e6e25fd461fabffd00e0d63ccee6add253877d5447251786639aee"
    sha256 cellar: :any_skip_relocation, tahoe: "80bad94c225a94913aedab151bc2c06dadf9960c78eb7a52a5e0fb9fbb2934c1"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "7738b5359a5d68536ad457e2375b64417ac60c24416d5064571ab49fc08ad571"
  end

  on_macos do
    on_intel do
      url "https://github.com/jakobhviid/llama-matrix/releases/download/v2.0.0/llama-matrix-x86_64-apple-darwin.tar.gz"
      sha256 "8440855cd3e36ae2d593190cba8eff2f51076632d53f1a5ff87798d46066d5e8"
    end
    on_arm do
      url "https://github.com/jakobhviid/llama-matrix/releases/download/v2.0.0/llama-matrix-aarch64-apple-darwin.tar.gz"
      sha256 "7edea421aa5a269a2ff94568c07f2aa5757d8476d1b2edd27c780185e6d87ccf"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/jakobhviid/llama-matrix/releases/download/v2.0.0/llama-matrix-x86_64-unknown-linux-musl.tar.gz"
      sha256 "db30cadf8e4c574c83afa5b754e41ee266dba536edd45d23e75be8fbe61392c7"
    end
    on_arm do
      url "https://github.com/jakobhviid/llama-matrix/releases/download/v2.0.0/llama-matrix-aarch64-unknown-linux-musl.tar.gz"
      sha256 "9ce69a0c54da85caa08952554e905e32112c9e0b11004c835bd7355a9f6b7308"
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
