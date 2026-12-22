# OneShell Homebrew Tap

Official Homebrew tap for [OneShell (`osh`)](https://oneshell.sh), a fast drop-in multicall shell for Zsh, Bash, POSIX `sh`, and `dash`.

## Install

```sh
brew tap oneshell-sh/tap
brew install osh
```

To build the latest `main` branch instead of the `v0.1.0` release:

```sh
brew install --HEAD oneshell-sh/tap/osh
```

## Platform notes

- **Linux x86-64:** installs the prebuilt `v0.1.0` release archive.
- **macOS (Apple Silicon & Intel) and Linux ARM64:** builds from source with Cargo (`rust` build dependency).

## Multicall shims and login shell

This formula installs `osh` into `$(brew --prefix)/bin/osh` and dialect symlinks (`zsh`, `bash`, `rbash`, `sh`, `dash`) into `$(brew --prefix)/opt/osh/libexec/osh`.

```sh
# Try interactively first
osh zsh

# Route shell names through osh on PATH
export PATH="$(brew --prefix)/opt/osh/libexec/osh:$PATH"

# Set as default login shell (register a dialect shim, never bare osh)
echo "$(brew --prefix)/opt/osh/libexec/osh/zsh" | sudo tee -a /etc/shells
chsh -s "$(brew --prefix)/opt/osh/libexec/osh/zsh"
```

Uninstall with `brew uninstall osh` (and revert `chsh` first if set as your login shell).
