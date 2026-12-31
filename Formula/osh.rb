class Osh < Formula
  desc "Drop-in multicall shell for Zsh, Bash, POSIX sh, and dash"
  homepage "https://oneshell.sh"
  license any_of: ["MIT", "Apache-2.0"]
  version "0.1.8"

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
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.8/osh-v0.1.8-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "ddda03c596c6805d6dc6bfd42163744a24401f99a8898c0bfc6db3984a7807d9"
    end

    on_arm do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.8/osh-v0.1.8-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "126b193a51c844e95d87beea9e3aed590d869d70ce6e09f93922296674f6d318"
    end
  end

  on_macos do
    on_arm do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.8/osh-v0.1.8-aarch64-apple-darwin.tar.gz"
      sha256 "c4c5b12a836684d4748f3cf3688be380a9c5762c0467ee8cc5a4f9450ddb3839"
    end

    on_intel do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.8/osh-v0.1.8-x86_64-apple-darwin.tar.gz"
      sha256 "8f47717646d75d03fa93ae10e43d3650a054c334eebadca687eeecadd0c6c2d9"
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
