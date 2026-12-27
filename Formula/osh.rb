class Osh < Formula
  desc "Drop-in multicall shell for Zsh, Bash, POSIX sh, and dash"
  homepage "https://oneshell.sh"
  license any_of: ["MIT", "Apache-2.0"]
  version "0.1.4"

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
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.4/osh-v0.1.4-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "7e837892c8faeb7a2bd70237bec25c5f95cfc04224aadc1415b77c8afe570351"
    end

    on_arm do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.4/osh-v0.1.4-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "571a61107c6430ad10c4d9ecd8701ed58ff7cb2a16d97b475341aea148a9c06b"
    end
  end

  on_macos do
    on_arm do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.4/osh-v0.1.4-aarch64-apple-darwin.tar.gz"
      sha256 "2e4b474b02398a1693fe894de434fb3248fd8c34c43fa5462dae211ddf449f30"
    end

    on_intel do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.4/osh-v0.1.4-x86_64-apple-darwin.tar.gz"
      sha256 "832b6c8e0dad14539e9a39f6c426c0243a90babc3e80e0b30cbabb6397addfc0"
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
