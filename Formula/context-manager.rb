class ContextManager < Formula
  desc "Share agent skills, personas and context space templates through git registries"
  homepage "https://github.com/jakobhviid/context-manager"
  version "1.1.2"
  license "MIT"

  # Prebuilt bottles so `brew install` pours (no C compiler / Xcode gate):
  # macOS on both arches, plus x86_64 Linux. Anything without a matching bottle
  # (a macOS older than the build runner, or arm64 Linux) falls back to
  # the url+install path below.
  bottle do
    root_url "https://github.com/jakobhviid/context-manager/releases/download/v1.1.2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "98397d27c9199147407bc863ceba81d5ba6d95e576abbeb45bd39aecb7c14be6"
    sha256 cellar: :any_skip_relocation, tahoe: "ccbebdcdb672479775840da3dc96e57ffc55bc079ee293290b7ab923bc089fbe"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "21638758deb2bda8e312801eee4d62b47178a6f7e5aaab853d1d84c61d019250"
  end

  on_macos do
    on_intel do
      url "https://github.com/jakobhviid/context-manager/releases/download/v1.1.2/ctmgr-x86_64-apple-darwin.tar.gz"
      sha256 "8c0f2437532c1e4e72906f3f946a55a3ceff5b22e21f7aa3eb1077be3448bc8a"
    end
    on_arm do
      url "https://github.com/jakobhviid/context-manager/releases/download/v1.1.2/ctmgr-aarch64-apple-darwin.tar.gz"
      sha256 "e6ed97317ebcb0f45885c7ad15df71f0bad0994aec6e22c03f4ce4d6228f74b2"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/jakobhviid/context-manager/releases/download/v1.1.2/ctmgr-x86_64-unknown-linux-musl.tar.gz"
      sha256 "a6ba19939d7dab604fcbd6a8812208b622654e3ac0cfeb4f57bd923cf093eb09"
    end
    on_arm do
      url "https://github.com/jakobhviid/context-manager/releases/download/v1.1.2/ctmgr-aarch64-unknown-linux-musl.tar.gz"
      sha256 "e6fc5371f6329c85d8b4149f1822f3d9a405f0688638cd35d4bdf053f433097e"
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
