class Osh < Formula
  desc "Drop-in multicall shell for Zsh, Bash, POSIX sh, and dash"
  homepage "https://oneshell.sh"
  license any_of: ["MIT", "Apache-2.0"]
  version "0.1.2"

  conflicts_with "oils-for-unix", because: "both install an `osh` binary"
  conflicts_with "etsh", because: "both install an `osh` binary"
  conflicts_with "omake", because: "both install an `osh` binary"

  head do
    url "https://github.com/oneshell-sh/osh.git", branch: "main"
    depends_on "rust" => :build
  end

  on_linux do
    on_intel do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.2/osh-v0.1.2-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "754b3c1d83c5bc56e8bd6367b27fa007c8ef21de896ca656f1fab41b9cce7f77"
    end

    on_arm do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.2/osh-v0.1.2-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "fb93a1ae95ac00b71257e65dc4537af1a8beccd2c02841af27cbd7cd9f54a27b"
    end
  end

  on_macos do
    on_arm do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.2/osh-v0.1.2-aarch64-apple-darwin.tar.gz"
      sha256 "4d9dbf3c826463b61afdc6b713a6a5fe10d2b20054604ef0f95b995621647a9f"
    end

    on_intel do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.2/osh-v0.1.2-x86_64-apple-darwin.tar.gz"
      sha256 "1fb2a5f270c90d2cb1de86d02ae164a29996b301e36f96cb6207540626248bca"
    end
  end

  def install
    if File.exist?("Cargo.toml")
      system "cargo", "install", *std_cargo_args(path: "crates/osh")
    else
      bin.install "osh"
    end

    shims = libexec/"osh"
    shims.mkpath
    %w[zsh bash rbash sh dash].each do |applet|
      shims.install_symlink bin/"osh" => applet
    end
  end

  def caveats
    <<~EOS
      Multicall shims (zsh, bash, rbash, sh, dash) are installed in:
        #{opt_libexec}/osh

      Try osh without changing your current shell:
        osh zsh

      Route zsh/bash/sh/dash through osh on PATH (add to ~/.zshrc or ~/.bashrc):
        export PATH="#{opt_libexec}/osh:$PATH"

      Set as default login shell or roll back safely:
        osh login-shell set zsh
        osh login-shell revert
        (Always run `osh login-shell revert` before `brew uninstall osh`.)
    EOS
  end

  test do
    assert_match "osh", shell_output("#{bin}/osh --version")
    assert_equal "ok", shell_output("#{bin}/osh zsh -fc 'print -r -- ok'").strip
    assert_equal "ok", shell_output("#{bin}/osh bash -c 'echo ok'").strip
    assert_equal "ok", shell_output("#{libexec}/osh/zsh -fc 'print -r -- ok'").strip
  end
end
