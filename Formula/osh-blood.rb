class OshBlood < Formula
  desc "Drop-in multicall shell for Zsh, Bash, POSIX sh, and dash (Blood edition)"
  homepage "https://oneshell.sh/blood"
  license any_of: ["MIT", "Apache-2.0"]
  version "0.1.0-alpha.8"

  conflicts_with "osh", because: "both install an `osh` binary"
  conflicts_with "oils-for-unix", because: "both install an `osh` binary"
  conflicts_with "etsh", because: "both install an `osh` binary"
  conflicts_with "omake", because: "both install an `osh` binary"

  on_linux do
    on_intel do
      url "https://github.com/oneshell-sh/osh-blood/releases/download/v0.1.0-alpha.8/osh-v0.1.0-alpha.8-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "99e1cd952d3c54a74a73315847fe4148cde143181e32c42836c0e9c98f59bdba"
    end

    on_arm do
      url "https://github.com/oneshell-sh/osh-blood/releases/download/v0.1.0-alpha.8/osh-v0.1.0-alpha.8-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "ea8f31106f3f7f8e9908ee0e1c4ee17af3d67932a412ce2cac79ba113329a007"
    end
  end

  on_macos do
    on_arm do
      url "https://github.com/oneshell-sh/osh-blood/releases/download/v0.1.0-alpha.8/osh-v0.1.0-alpha.8-aarch64-apple-darwin.tar.gz"
      sha256 "af90a670409600512c1533243da12adb71b36be088c7e49a972fe02f6f97f1df"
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
