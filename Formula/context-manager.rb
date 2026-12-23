class ContextManager < Formula
  desc "Share agent skills, personas and context space templates through git registries"
  homepage "https://github.com/jakobhviid/context-manager"
  version "1.2.0"
  license "MIT"

  # Prebuilt bottles so `brew install` pours (no C compiler / Xcode gate):
  # macOS on both arches, plus x86_64 Linux. Anything without a matching bottle
  # (a macOS older than the build runner, or arm64 Linux) falls back to
  # the url+install path below.
  bottle do
    root_url "https://github.com/jakobhviid/context-manager/releases/download/v1.2.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "65c33a4d50ccf61788c04fe4e1c181dd3037fe2c2a9e34dc8e136babc53cec4d"
    sha256 cellar: :any_skip_relocation, tahoe: "32e7f13afd200464210075fee4257dd06487b842b4d4a5006c75312a5dba4cc5"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "78696dffb66e2257a30b225b279d29729688d28dbf20df64b40e71715238edac"
  end

  on_macos do
    on_intel do
      url "https://github.com/jakobhviid/context-manager/releases/download/v1.2.0/ctmgr-x86_64-apple-darwin.tar.gz"
      sha256 "b8cd7d35bdaf2848c56510e349c591a8a85e39c713539e689c8ea6140151f246"
    end
    on_arm do
      url "https://github.com/jakobhviid/context-manager/releases/download/v1.2.0/ctmgr-aarch64-apple-darwin.tar.gz"
      sha256 "e948bd7d7c8e2052548202a2342067bf04970f85665f5c2ff5c2080536f66006"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/jakobhviid/context-manager/releases/download/v1.2.0/ctmgr-x86_64-unknown-linux-musl.tar.gz"
      sha256 "0bb57d6a46c743991185f6395eed6321cdce12fead08a53d7562ced586ff28a1"
    end
    on_arm do
      url "https://github.com/jakobhviid/context-manager/releases/download/v1.2.0/ctmgr-aarch64-unknown-linux-musl.tar.gz"
      sha256 "a787171a1f61d42110e153433852291353365d9a784dc10f2f14e200fee3eb40"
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
