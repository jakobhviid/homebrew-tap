class LlamaMatrix < Formula
  desc "Measure llama-swap model memory footprints and generate a co-residency matrix so as many models run concurrently as physically fit - without exceeding VRAM"
  homepage "https://github.com/jakobhviid/llama-matrix"
  version "1.26.0"
  license "MIT"

  # Prebuilt bottles so `brew install` pours (no C compiler / Xcode gate):
  # macOS on both arches, plus x86_64 Linux. Anything without a matching bottle
  # - e.g. a macOS older than the build runner, or arm64 Linux - falls back to
  # the url+install path below.
  bottle do
    root_url "https://github.com/jakobhviid/llama-matrix/releases/download/v1.26.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "92b34432a0123d903221d194f6c2285e98f1b92b8e61c926bed3d135ef90cfda"
    sha256 cellar: :any_skip_relocation, tahoe: "f2139750d71e618a557e998907fd4207dd2b3fc164066abb45c4b4814292f45d"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "29c6ef65160c604bb3f63be79ac49add489f9a33d7bbb373df6630ab560f5d5b"
  end

  on_macos do
    on_intel do
      url "https://github.com/jakobhviid/llama-matrix/releases/download/v1.26.0/llama-matrix-x86_64-apple-darwin.tar.gz"
      sha256 "7dbccc31a6a020ae3a8593868104c517331c28bc4de736b4bfc939da45829beb"
    end
    on_arm do
      url "https://github.com/jakobhviid/llama-matrix/releases/download/v1.26.0/llama-matrix-aarch64-apple-darwin.tar.gz"
      sha256 "fe6d60d2eacf0841603be5dcfe8377fecda5a5eb4c90d3404b4d553238f62bc8"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/jakobhviid/llama-matrix/releases/download/v1.26.0/llama-matrix-x86_64-unknown-linux-musl.tar.gz"
      sha256 "a179a1b33ff7f4fd5973d0ee3489994a2e6504567a21067c135b5ae1512854c1"
    end
    on_arm do
      url "https://github.com/jakobhviid/llama-matrix/releases/download/v1.26.0/llama-matrix-aarch64-unknown-linux-musl.tar.gz"
      sha256 "c9363d77215971801c4557a6fb478ee955729edc840d19ddb457d52861b01e7a"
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
