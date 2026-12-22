# OneShell Homebrew Tap

Official Homebrew tap for [OneShell (`osh`)](https://oneshell.sh), a fast drop-in multicall shell for Zsh, Bash, POSIX `sh`, and `dash`.

## Install

```sh
brew tap oneshell-sh/tap
brew install osh
```

To build the latest `main` branch instead of the `v0.1.1` release:

```sh
brew install --HEAD oneshell-sh/tap/osh
```

For agent-assisted setup, see the [Agent Setup Runbook](https://oneshell.sh/setup.md).

## Platform notes

- **Linux x86-64, Linux ARM64, and macOS Apple Silicon:** install the prebuilt `v0.1.1` release archive.
- **macOS Intel:** builds from source with Cargo (`rust` build dependency).

## Multicall shims and login shell

This formula installs `osh` into `$(brew --prefix)/bin/osh` and dialect symlinks (`zsh`, `bash`, `rbash`, `sh`, `dash`) into `$(brew --prefix)/opt/osh/libexec/osh`.

```sh
# Try interactively first
osh zsh

# Route shell names through osh on PATH
export PATH="$(brew --prefix)/opt/osh/libexec/osh:$PATH"

# Set as default login shell (register a dialect shim, never bare osh)
SHIM="$(brew --prefix)/opt/osh/libexec/osh/zsh"
"$SHIM" -lic exit
grep -qxF "$SHIM" /etc/shells || echo "$SHIM" | sudo tee -a /etc/shells
chsh -s "$SHIM"

# Verify in a new login session (output includes "(osh ...)")
"$SHELL" --version
```

**Important:** revert `chsh` to a system shell **before** running `brew uninstall osh` so your account never points to a removed shell binary:

```sh
chsh -s "$(PATH=/usr/bin:/bin command -v zsh || PATH=/usr/bin:/bin command -v bash || echo /bin/sh)"
brew uninstall osh
```
