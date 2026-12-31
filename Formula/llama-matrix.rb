class LlamaMatrix < Formula
  desc "Measure llama-swap model memory footprints and generate a co-residency matrix so as many models run concurrently as physically fit - without exceeding VRAM"
  homepage "https://github.com/jakobhviid/llama-matrix"
  version "2.2.2"
  license "MIT"

  # Prebuilt bottles so `brew install` pours (no C compiler / Xcode gate):
  # macOS on both arches, plus x86_64 Linux. Anything without a matching bottle
  # - e.g. a macOS older than the build runner, or arm64 Linux - falls back to
  # the url+install path below.
  bottle do
    root_url "https://github.com/jakobhviid/llama-matrix/releases/download/v2.2.2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "094d5d070e4e0392079b8315f4d171de2894c5f1c14fc3b98573469fc479b424"
    sha256 cellar: :any_skip_relocation, tahoe: "f50c19b1e617b7721f4ea740876db9a383b50f4e537e8350ab20dbf664bba34b"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "48bec8e25fa648b677c265d3362aeb72ec06f0f1675510f2179c16b144792e9d"
  end

  on_macos do
    on_intel do
      url "https://github.com/jakobhviid/llama-matrix/releases/download/v2.2.2/llama-matrix-x86_64-apple-darwin.tar.gz"
      sha256 "5fd226b21a49f3cbfdc001687ada077169611ebb31418788a644d851fc9ac769"
    end
    on_arm do
      url "https://github.com/jakobhviid/llama-matrix/releases/download/v2.2.2/llama-matrix-aarch64-apple-darwin.tar.gz"
      sha256 "0ee6f16cede58a7668c42bf941fa4265cecb8b62de93c21856e75d5688f0ba98"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/jakobhviid/llama-matrix/releases/download/v2.2.2/llama-matrix-x86_64-unknown-linux-musl.tar.gz"
      sha256 "7f4ee50c1632285117269fa934d313578160ffdcb3bc323683ce70e8823ec318"
    end
    on_arm do
      url "https://github.com/jakobhviid/llama-matrix/releases/download/v2.2.2/llama-matrix-aarch64-unknown-linux-musl.tar.gz"
      sha256 "fdcdbccbd41b89bf29b55c2c514abd6963bde4a41d8da14fca8803eb78c4f8d0"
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
