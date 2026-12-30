class OshBlood < Formula
  desc "Drop-in multicall shell for Zsh, Bash, POSIX sh, and dash (Blood edition)"
  homepage "https://oneshell.sh/blood"
  license any_of: ["MIT", "Apache-2.0"]
  version "0.1.0-alpha.7"

  conflicts_with "osh", because: "both install an `osh` binary"
  conflicts_with "oils-for-unix", because: "both install an `osh` binary"
  conflicts_with "etsh", because: "both install an `osh` binary"
  conflicts_with "omake", because: "both install an `osh` binary"

  on_linux do
    on_intel do
      url "https://github.com/oneshell-sh/osh-blood/releases/download/v0.1.0-alpha.7/osh-v0.1.0-alpha.7-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "c9ad5f637ef2ae38c3b6beddd9068702711d4ab78e9c11061fb352b2b1bb5660"
    end

    on_arm do
      url "https://github.com/oneshell-sh/osh-blood/releases/download/v0.1.0-alpha.7/osh-v0.1.0-alpha.7-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "554bf8cf88d706d2a5407b96a669a3aa7273b363a63e35b287171da88ecb955e"
    end
  end

  on_macos do
    on_arm do
      url "https://github.com/oneshell-sh/osh-blood/releases/download/v0.1.0-alpha.7/osh-v0.1.0-alpha.7-aarch64-apple-darwin.tar.gz"
      sha256 "8bdc444e66fb775096f9b165416e3ae38cecebf8b9fd1fd76850d08d0d940645"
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
