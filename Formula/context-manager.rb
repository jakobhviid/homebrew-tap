class ContextManager < Formula
  desc "Share agent skills, personas and context space templates through git registries"
  homepage "https://github.com/jakobhviid/context-manager"
  version "2.0.2"
  license "MIT"

  # Prebuilt bottles so `brew install` pours (no C compiler / Xcode gate):
  # macOS on both arches, plus x86_64 Linux. Anything without a matching bottle
  # (a macOS older than the build runner, or arm64 Linux) falls back to
  # the url+install path below.
  bottle do
    root_url "https://github.com/jakobhviid/context-manager/releases/download/v2.0.2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "27d4462a43791b5d06c3952776a227baea3e5610d289025989bec4d20f84c4dc"
    sha256 cellar: :any_skip_relocation, tahoe: "5076701756598a0596d456c7b2480cc3e27ab795e99c74eed0734c32f2d2bee2"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "f2bb03dfa9b324deb4d2dc9234fdcf93758eacb0feed1942e16d2fcd39251a23"
  end

  on_macos do
    on_intel do
      url "https://github.com/jakobhviid/context-manager/releases/download/v2.0.2/ctmgr-x86_64-apple-darwin.tar.gz"
      sha256 "5ebf2273321808fc917eadc06f1ffb47c56ea2d7fb382af5cdc926d63bd67cba"
    end
    on_arm do
      url "https://github.com/jakobhviid/context-manager/releases/download/v2.0.2/ctmgr-aarch64-apple-darwin.tar.gz"
      sha256 "74a3f9a3dc8f0e61d08b5d3bfd30466e264d6fd35cc70d10ebc905b83c90a565"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/jakobhviid/context-manager/releases/download/v2.0.2/ctmgr-x86_64-unknown-linux-musl.tar.gz"
      sha256 "2116bb55f1c321abbbb9d272c8cacf87153b53965fa03c04a102fd38762630dd"
    end
    on_arm do
      url "https://github.com/jakobhviid/context-manager/releases/download/v2.0.2/ctmgr-aarch64-unknown-linux-musl.tar.gz"
      sha256 "901892fe9c192615892481ce80d45958c092e9fc993f94b0024e1876a8730dda"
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
