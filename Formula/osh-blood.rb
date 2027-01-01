class OshBlood < Formula
  desc "Drop-in multicall shell for Zsh, Bash, POSIX sh, and dash (Blood edition)"
  homepage "https://oneshell.sh/blood"
  license any_of: ["MIT", "Apache-2.0"]
  version "0.1.0-alpha.9"

  conflicts_with "osh", because: "both install an `osh` binary"
  conflicts_with "oils-for-unix", because: "both install an `osh` binary"
  conflicts_with "etsh", because: "both install an `osh` binary"
  conflicts_with "omake", because: "both install an `osh` binary"

  on_linux do
    on_intel do
      url "https://github.com/oneshell-sh/osh-blood/releases/download/v0.1.0-alpha.9/osh-v0.1.0-alpha.9-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "e124dc2190046d9c359908e301c926770eec48ad72dad98c9b7805c52eec938a"
    end

    on_arm do
      url "https://github.com/oneshell-sh/osh-blood/releases/download/v0.1.0-alpha.9/osh-v0.1.0-alpha.9-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "dde540c008f4cc448e05c3fd391397737ad13731e4f42e21b9cf2425cd238c29"
    end
  end

  on_macos do
    on_arm do
      url "https://github.com/oneshell-sh/osh-blood/releases/download/v0.1.0-alpha.9/osh-v0.1.0-alpha.9-aarch64-apple-darwin.tar.gz"
      sha256 "46d6fe593dcca14f3a7c235e58b55f501e3d142bf3305bb7dafe005deba2a3e9"
    end
  end

  def install
    bin.install "osh"

    shims = libexec/"osh"
    shims.mkpath
    %w[zsh bash rbash sh dash].each do |applet|
      shims.install_symlink bin/"osh" => applet
    end
  end

  def caveats
    <<~EOS
      Experimental alpha: do not set osh-blood as your default login shell yet.
      For daily use or `chsh`, install the stable Rust edition (`brew install osh`).

      Multicall shims (zsh, bash, rbash, sh, dash) are installed in:
        #{opt_libexec}/osh

      Try osh without changing your current shell:
        osh zsh

      Guided setup:
        osh setup

      Route zsh/bash/sh/dash through osh on PATH (add to ~/.zshrc or ~/.bashrc):
        export PATH="#{opt_libexec}/osh:$PATH"
    EOS
  end

  test do
    assert_match "osh-blood", shell_output("#{bin}/osh --version")
    assert_equal "ok", shell_output("#{bin}/osh zsh -fc 'print -r -- ok'").strip
    assert_equal "ok", shell_output("#{bin}/osh bash -c 'echo ok'").strip
    assert_equal "ok", shell_output("#{libexec}/osh/zsh -fc 'print -r -- ok'").strip
  end
end
