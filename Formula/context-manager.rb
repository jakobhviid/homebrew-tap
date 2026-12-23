class ContextManager < Formula
  desc "Share agent skills, personas and context space templates through git registries"
  homepage "https://github.com/jakobhviid/context-manager"
  version "1.1.1"
  license "MIT"

  # Prebuilt bottles so `brew install` pours (no C compiler / Xcode gate):
  # macOS on both arches, plus x86_64 Linux. Anything without a matching bottle
  # (a macOS older than the build runner, or arm64 Linux) falls back to
  # the url+install path below.
  bottle do
    root_url "https://github.com/jakobhviid/context-manager/releases/download/v1.1.1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "4604c574ec066fbd66ac43d7e60780ab959d845d6b701d2605db4e59a6d668ac"
    sha256 cellar: :any_skip_relocation, tahoe: "dae1e4a51703710ce80b50d72304471f5e3121824750ce544b70c4eb164d1625"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "f9134a4676b2ea69537c9acaa987215fb94c7bc04335bb920651eb88c19c5010"
  end

  on_macos do
    on_intel do
      url "https://github.com/jakobhviid/context-manager/releases/download/v1.1.1/ctmgr-x86_64-apple-darwin.tar.gz"
      sha256 "35db3455014d92d718c7d0c844bf8341ba9a9f92d1aae3cb49b6102d165d6d3a"
    end
    on_arm do
      url "https://github.com/jakobhviid/context-manager/releases/download/v1.1.1/ctmgr-aarch64-apple-darwin.tar.gz"
      sha256 "8c7f17389e0397ec7ac8c5deb90ed03a9ecc5ee2f81c0e2c9ba504b312362903"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/jakobhviid/context-manager/releases/download/v1.1.1/ctmgr-x86_64-unknown-linux-musl.tar.gz"
      sha256 "d70332b7162d27b38048e9fc99acbfdccbc5dccd8e651afd27e25c16108b4347"
    end
    on_arm do
      url "https://github.com/jakobhviid/context-manager/releases/download/v1.1.1/ctmgr-aarch64-unknown-linux-musl.tar.gz"
      sha256 "11f16e9a6f925c79cb37c08b2bdde6b25a7fdfd1672cc6fd5f891cf35b7bb42d"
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
