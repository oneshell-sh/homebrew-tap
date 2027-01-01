class OshBlood < Formula
  desc "Drop-in multicall shell for Zsh, Bash, POSIX sh, and dash (Blood edition)"
  homepage "https://oneshell.sh/blood"
  license any_of: ["MIT", "Apache-2.0"]
  version "0.1.0-alpha.11"

  conflicts_with "osh", because: "both install an `osh` binary"
  conflicts_with "oils-for-unix", because: "both install an `osh` binary"
  conflicts_with "etsh", because: "both install an `osh` binary"
  conflicts_with "omake", because: "both install an `osh` binary"

  on_linux do
    on_intel do
      url "https://github.com/oneshell-sh/osh-blood/releases/download/v0.1.0-alpha.11/osh-v0.1.0-alpha.11-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "fdada51b377058552e862ae334fe7d192f251ff3a42f133e2dc17c4723cc6e75"
    end

    on_arm do
      url "https://github.com/oneshell-sh/osh-blood/releases/download/v0.1.0-alpha.11/osh-v0.1.0-alpha.11-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "cff7537fdfd9441a7d485970e5ae7f7d2461b1030b4ecb9e09dfc0bdab40e440"
    end
  end

  on_macos do
    on_arm do
      url "https://github.com/oneshell-sh/osh-blood/releases/download/v0.1.0-alpha.11/osh-v0.1.0-alpha.11-aarch64-apple-darwin.tar.gz"
      sha256 "82403086a0f581debc62db1d99000fa06af193945a9f59b5fd63579867b7a3db"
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
