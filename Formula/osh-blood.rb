class OshBlood < Formula
  desc "Drop-in multicall shell for Zsh, Bash, POSIX sh, and dash (Blood edition)"
  homepage "https://oneshell.sh/blood"
  license any_of: ["MIT", "Apache-2.0"]
  version "0.1.0-alpha.4"

  conflicts_with "osh", because: "both install an `osh` binary"
  conflicts_with "oils-for-unix", because: "both install an `osh` binary"
  conflicts_with "etsh", because: "both install an `osh` binary"
  conflicts_with "omake", because: "both install an `osh` binary"

  on_linux do
    on_intel do
      url "https://github.com/oneshell-sh/osh-blood/releases/download/v0.1.0-alpha.4/osh-v0.1.0-alpha.4-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "4dc1f61d4e0c440b117c890d02ed529d9ef600d0ef211a1fc2cb4a08055b8874"
    end

    on_arm do
      url "https://github.com/oneshell-sh/osh-blood/releases/download/v0.1.0-alpha.4/osh-v0.1.0-alpha.4-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "525a89399c6af7f5255ec45aed3b946f18672ecbaeca8ec0f8e39f44b74123c7"
    end
  end

  on_macos do
    on_arm do
      url "https://github.com/oneshell-sh/osh-blood/releases/download/v0.1.0-alpha.4/osh-v0.1.0-alpha.4-aarch64-apple-darwin.tar.gz"
      sha256 "007a1a8e2e5ef9118a2f2519cb691be52839b743c3e5c18ab08d94a308bd3304"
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
