class Osh < Formula
  desc "Drop-in multicall shell for Zsh, Bash, POSIX sh, and dash"
  homepage "https://oneshell.sh"
  license any_of: ["MIT", "Apache-2.0"]
  version "0.1.3"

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
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.3/osh-v0.1.3-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "0bc8c722a21d0fab2809eea537c939787c79e67d61942c342165dc767b61c674"
    end

    on_arm do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.3/osh-v0.1.3-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "49dc566273d4934abafa2515447dc419b98694e5d65ad795ac1d54e9608414ff"
    end
  end

  on_macos do
    on_arm do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.3/osh-v0.1.3-aarch64-apple-darwin.tar.gz"
      sha256 "a17428be8c0fdc68bb26658b97c842abbac983b423c1062adc83b0dc344ba83b"
    end

    on_intel do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.3/osh-v0.1.3-x86_64-apple-darwin.tar.gz"
      sha256 "15a18eb1d1bca6504c1b8b9949b1cf97c738ff8066f2f552cd2c2623896e28fc"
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
