class Osh < Formula
  desc "Drop-in multicall shell for Zsh, Bash, POSIX sh, and dash"
  homepage "https://oneshell.sh"
  license any_of: ["MIT", "Apache-2.0"]
  version "0.1.7"

  conflicts_with "osh-blood", because: "both install an `osh` binary"

  conflicts_with "oils-for-unix", because: "both install an `osh` binary"
  conflicts_with "etsh", because: "both install an `osh` binary"
  conflicts_with "omake", because: "both install an `osh` binary"

  head do
    url "https://github.com/oneshell-sh/osh.git", branch: "main"
    depends_on "rust" => :build
  end

  on_linux do
    on_intel do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.7/osh-v0.1.7-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "c5a85b4d3316ed6f368fdcfe060b65eb658f5c7512743dad7a8671849e6df7a1"
    end

    on_arm do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.7/osh-v0.1.7-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "180caaabeac6121c286cdc05cffbdc202b6ee027cb11a4b5dce4ebfb41ef2dfd"
    end
  end

  on_macos do
    on_arm do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.7/osh-v0.1.7-aarch64-apple-darwin.tar.gz"
      sha256 "97c759fa9232741876599f7b459caca69c0cb76e5d340419588f2b5a24a82246"
    end

    on_intel do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.7/osh-v0.1.7-x86_64-apple-darwin.tar.gz"
      sha256 "72762bc17f43c4f83a4afc34ba7efaa022ba6d470cd574ded87c9ac38d84f4b9"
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

      Guided setup:
        osh setup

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
