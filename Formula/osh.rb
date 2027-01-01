class Osh < Formula
  desc "Drop-in multicall shell for Zsh, Bash, POSIX sh, and dash"
  homepage "https://oneshell.sh"
  license any_of: ["MIT", "Apache-2.0"]
  version "0.1.9"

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
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.9/osh-v0.1.9-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "8199dc0649522970183cee258a89aecf535b85ed20680d3e8df4b23dc160ff5b"
    end

    on_arm do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.9/osh-v0.1.9-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "f27c8d7d8605da585b6b343b41bcafb569fe308f3a1b5d115f2ddca9115b7f79"
    end
  end

  on_macos do
    on_arm do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.9/osh-v0.1.9-aarch64-apple-darwin.tar.gz"
      sha256 "ae87b817a25aabfa4cbe5d8fde9f1f7f7f8f395e341594690d3fc6cc856ab493"
    end

    on_intel do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.9/osh-v0.1.9-x86_64-apple-darwin.tar.gz"
      sha256 "8cf5142ce7cfa6d4e1f082dac2bce9805e4257397f9914db153ed1ff37858f3d"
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
