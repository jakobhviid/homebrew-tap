class ContextManager < Formula
  desc "Share agent skills, personas and context space templates through git registries"
  homepage "https://github.com/jakobhviid/context-manager"
  version "2.1.0"
  license "MIT"

  # Prebuilt bottles so `brew install` pours (no C compiler / Xcode gate):
  # macOS on both arches, plus x86_64 Linux. Anything without a matching bottle
  # (a macOS older than the build runner, or arm64 Linux) falls back to
  # the url+install path below.
  bottle do
    root_url "https://github.com/jakobhviid/context-manager/releases/download/v2.1.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "522906251f182bf73137b7aecf46bbc19bc729806cdb37342334fa7e3f5f8cf7"
    sha256 cellar: :any_skip_relocation, tahoe: "44dcc93400fcf3185c5be8b2f9cf4795e856d76497ee4297eeea530d36124337"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "7740c863a0b42331d8712142a2d02b8765fa8b6d630a66246190e33a57f25a6b"
  end

  on_macos do
    on_intel do
      url "https://github.com/jakobhviid/context-manager/releases/download/v2.1.0/ctmgr-x86_64-apple-darwin.tar.gz"
      sha256 "d1c51e68f60233aff91436dd975974ff75c871edeb3d92d9072c628c11633b09"
    end
    on_arm do
      url "https://github.com/jakobhviid/context-manager/releases/download/v2.1.0/ctmgr-aarch64-apple-darwin.tar.gz"
      sha256 "a26be01e95cc6184144e24d20213e00a5efedb9dfab3c984d620a058b481c6e7"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/jakobhviid/context-manager/releases/download/v2.1.0/ctmgr-x86_64-unknown-linux-musl.tar.gz"
      sha256 "60eb9ce953704a6a6461025c470208771c33d30f550952a93f865d3c3d9a5dcf"
    end
    on_arm do
      url "https://github.com/jakobhviid/context-manager/releases/download/v2.1.0/ctmgr-aarch64-unknown-linux-musl.tar.gz"
      sha256 "fd859f75561abe28c8f0c96e0f0157bb706db59d1381235de1cf2f1d2a0b0ff6"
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
