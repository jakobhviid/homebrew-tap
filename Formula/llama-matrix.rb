class LlamaMatrix < Formula
  desc "Measure llama-swap model memory footprints and generate a co-residency matrix so as many models run concurrently as physically fit - without exceeding VRAM"
  homepage "https://github.com/jakobhviid/llama-matrix"
  version "2.2.1"
  license "MIT"

  # Prebuilt bottles so `brew install` pours (no C compiler / Xcode gate):
  # macOS on both arches, plus x86_64 Linux. Anything without a matching bottle
  # - e.g. a macOS older than the build runner, or arm64 Linux - falls back to
  # the url+install path below.
  bottle do
    root_url "https://github.com/jakobhviid/llama-matrix/releases/download/v2.2.1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "812202fddae2de8232d5866ce2ece3db6cd647a45c86b16ee9b0795577602c52"
    sha256 cellar: :any_skip_relocation, tahoe: "89ab983be7333ddbed47a35760b15de8b041cb0d7b0716d855fd948600493064"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "ab5ee1f9bb44c3d76f27184dbed06fc91ee98b5b5fe12d46f5e4820b262c032f"
  end

  on_macos do
    on_intel do
      url "https://github.com/jakobhviid/llama-matrix/releases/download/v2.2.1/llama-matrix-x86_64-apple-darwin.tar.gz"
      sha256 "0eea40cd18a4ed18afed5c8e2a8eaa795f00d21d2fed0acd0cc8071a114aa287"
    end
    on_arm do
      url "https://github.com/jakobhviid/llama-matrix/releases/download/v2.2.1/llama-matrix-aarch64-apple-darwin.tar.gz"
      sha256 "51505a697783acb6ae14d1e2e70932101445e946a23eb6628904b1570fa762f6"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/jakobhviid/llama-matrix/releases/download/v2.2.1/llama-matrix-x86_64-unknown-linux-musl.tar.gz"
      sha256 "6d61ad17eb75ca8839122775cf0df509deab12d7054c9a7805c90a3a7573d844"
    end
    on_arm do
      url "https://github.com/jakobhviid/llama-matrix/releases/download/v2.2.1/llama-matrix-aarch64-unknown-linux-musl.tar.gz"
      sha256 "76ce407de91753f4a26337332138b2ab9a56630c237e668a46de061a73f56fdf"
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
