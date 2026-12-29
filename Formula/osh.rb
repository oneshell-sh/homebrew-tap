class Osh < Formula
  desc "Drop-in multicall shell for Zsh, Bash, POSIX sh, and dash"
  homepage "https://oneshell.sh"
  license any_of: ["MIT", "Apache-2.0"]
  version "0.1.5"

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
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.5/osh-v0.1.5-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "adaaf6ba37699530fdf67a5d1bcba00a43018d1623ce454a7292cf47e26e1a0d"
    end

    on_arm do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.5/osh-v0.1.5-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "c87fc97617760738516d48fb0197ef9917c247963e07de7dfd81045da8e8809c"
    end
  end

  on_macos do
    on_arm do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.5/osh-v0.1.5-aarch64-apple-darwin.tar.gz"
      sha256 "e8a3c71a3894e72db6a8b2e9c01549c57495fcb6b6b95fc5003c72eba6269b2a"
    end

    on_intel do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.5/osh-v0.1.5-x86_64-apple-darwin.tar.gz"
      sha256 "4680a06577e3167f981243df737874a811de710e69e81dc4311e46db8f71ce1f"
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
