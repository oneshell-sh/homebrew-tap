class Osh < Formula
  desc "Drop-in multicall shell for Zsh, Bash, POSIX sh, and dash"
  homepage "https://oneshell.sh"
  license any_of: ["MIT", "Apache-2.0"]
  version "0.1.6"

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
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.6/osh-v0.1.6-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "968ced76e53332fb63819ed345e9371aca30ac29e8151bf51ee04f838cfe1914"
    end

    on_arm do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.6/osh-v0.1.6-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "436f0a555c7baca58330841cd46122d93218e6e3545543406d6d9ca0d19e976e"
    end
  end

  on_macos do
    on_arm do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.6/osh-v0.1.6-aarch64-apple-darwin.tar.gz"
      sha256 "e85afcd8dbcee8dd966904e6d4e587012ace547b939d711cd338d2abded25007"
    end

    on_intel do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.6/osh-v0.1.6-x86_64-apple-darwin.tar.gz"
      sha256 "2bb9f6a61d03c92dfbff31aa526297128356e41eb440bb80e58292c3f1be562a"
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
