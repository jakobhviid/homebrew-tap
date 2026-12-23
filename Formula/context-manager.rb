class ContextManager < Formula
  desc "Share agent skills, personas and context space templates through git registries"
  homepage "https://github.com/jakobhviid/context-manager"
  version "2.0.0"
  license "MIT"

  # Prebuilt bottles so `brew install` pours (no C compiler / Xcode gate):
  # macOS on both arches, plus x86_64 Linux. Anything without a matching bottle
  # (a macOS older than the build runner, or arm64 Linux) falls back to
  # the url+install path below.
  bottle do
    root_url "https://github.com/jakobhviid/context-manager/releases/download/v2.0.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "5bc26a93d49aef1b7ec531e51824d964d7278a5005095b3c776439155c3d9140"
    sha256 cellar: :any_skip_relocation, tahoe: "924a68ab30a1aea9d0833843a679b7b77031a10796be3db338a40503c0dce6fd"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "08b4b3100381c98dee5d29ab247841d11c92908f8b19bbd239ab0619d66c0881"
  end

  on_macos do
    on_intel do
      url "https://github.com/jakobhviid/context-manager/releases/download/v2.0.0/ctmgr-x86_64-apple-darwin.tar.gz"
      sha256 "7370ce6289127dbbb9e90b3a9303b5e216bc4597390624ee26e93b2e25ba31e6"
    end
    on_arm do
      url "https://github.com/jakobhviid/context-manager/releases/download/v2.0.0/ctmgr-aarch64-apple-darwin.tar.gz"
      sha256 "5f61b3296ac343a43412a141f4573aac7d0a3972f65f5bee47a10f40de9ec700"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/jakobhviid/context-manager/releases/download/v2.0.0/ctmgr-x86_64-unknown-linux-musl.tar.gz"
      sha256 "19b304a357f2b5d60e892403599a12c6e7470533853218b0f0c3b3bfc4bcf33d"
    end
    on_arm do
      url "https://github.com/jakobhviid/context-manager/releases/download/v2.0.0/ctmgr-aarch64-unknown-linux-musl.tar.gz"
      sha256 "5ce6b87e1d721d5b4ce37c650cc787757f4b5a4751c34506f6bb8a4ec574b4f3"
    end
  end

  def install
    bin.install "ctmgr"
    bin.install_symlink "ctmgr" => "context-manager"
    generate_completions_from_executable(bin/"ctmgr", "completions", base_name: "ctmgr")
    (man1/"ctmgr.1").write Utils.safe_popen_read(bin/"ctmgr", "--man")
  end

  test do
    assert_match "ctmgr", shell_output("#{bin}/ctmgr --help")
  end
end
