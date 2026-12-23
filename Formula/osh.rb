class Osh < Formula
  desc "Drop-in multicall shell for Zsh, Bash, POSIX sh, and dash"
  homepage "https://oneshell.sh"
  license any_of: ["MIT", "Apache-2.0"]
  version "0.1.1"

  conflicts_with "oils-for-unix", because: "both install an `osh` binary"
  conflicts_with "etsh", because: "both install an `osh` binary"
  conflicts_with "omake", because: "both install an `osh` binary"

  head do
    url "https://github.com/oneshell-sh/osh.git", branch: "main"
    depends_on "rust" => :build
  end

  on_linux do
    on_intel do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.1/osh-v0.1.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "a5b9dfc6f22427ae07126267a6c8bfc5ea8248ab9e001a35119a6d17bed90247"
    end

    on_arm do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.1/osh-v0.1.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "d316f1b7b6d82088ec6e24a7edc595646d5b64674fff3d4786c425a90e2abe1c"
    end
  end

  on_macos do
    on_arm do
      url "https://github.com/oneshell-sh/osh/releases/download/v0.1.1/osh-v0.1.1-aarch64-apple-darwin.tar.gz"
      sha256 "84506f7026cb590be6f82af2012ebc5b6a3364198fad50225d5f38ee4043f04b"
    end

    on_intel do
      url "https://github.com/oneshell-sh/osh/archive/refs/tags/v0.1.1.tar.gz"
      sha256 "33930d2b116f287bd62054f31b07809b537d8a808d9baf77de1be31de843b522"
      depends_on "rust" => :build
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
        https://oneshell.sh/docs#replace-shell
        (If you switch via chsh, revert chsh before running `brew uninstall osh`.)
    EOS
  end

  test do
    assert_match "osh", shell_output("#{bin}/osh --version")
    assert_equal "ok", shell_output("#{bin}/osh zsh -fc 'print -r -- ok'").strip
    assert_equal "ok", shell_output("#{bin}/osh bash -c 'echo ok'").strip
    assert_equal "ok", shell_output("#{libexec}/osh/zsh -fc 'print -r -- ok'").strip
  end
end
