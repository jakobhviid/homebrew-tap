class ContextManager < Formula
  desc "Share agent skills, personas and context space templates through git registries"
  homepage "https://github.com/jakobhviid/context-manager"
  version "2.1.1"
  license "MIT"

  # Prebuilt bottles so `brew install` pours (no C compiler / Xcode gate):
  # macOS on both arches, plus x86_64 Linux. Anything without a matching bottle
  # (a macOS older than the build runner, or arm64 Linux) falls back to
  # the url+install path below.
  bottle do
    root_url "https://github.com/jakobhviid/context-manager/releases/download/v2.1.1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "7994752d816194c7a051a3a8fd2ffb18a511399cf9b6e1cc0efd0a950e0cc786"
    sha256 cellar: :any_skip_relocation, tahoe: "6c04c909bb011f8bee073ac8cd51a9fd6ba9965655958174a2c8e8e567302e75"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "0fc806f62abbc2a78be84449430007705831d0031dd1b31e57faea305aa003ab"
  end

  on_macos do
    on_intel do
      url "https://github.com/jakobhviid/context-manager/releases/download/v2.1.1/ctmgr-x86_64-apple-darwin.tar.gz"
      sha256 "efa61745714edaa1c35936ea34f728a20501ff301be6378baa6a9c9b05fc71bf"
    end
    on_arm do
      url "https://github.com/jakobhviid/context-manager/releases/download/v2.1.1/ctmgr-aarch64-apple-darwin.tar.gz"
      sha256 "c7290299d14970e87feeaec3fa44a8e4901b204893fdcfba5c15f40ec6c53f34"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/jakobhviid/context-manager/releases/download/v2.1.1/ctmgr-x86_64-unknown-linux-musl.tar.gz"
      sha256 "0872141400a9e0164143d96e32ab22efc06be4946495c17a98aeca4d41702bb4"
    end
    on_arm do
      url "https://github.com/jakobhviid/context-manager/releases/download/v2.1.1/ctmgr-aarch64-unknown-linux-musl.tar.gz"
      sha256 "ce1a42a1239e4bfef753b9dc068d7abc2764522dbd7fcbf137529d18bb6f2d33"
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
