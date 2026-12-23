# OneShell Homebrew Tap

Homebrew tap for [OneShell (`osh`)](https://oneshell.sh), a drop-in multicall shell for Zsh, Bash, POSIX `sh`, and `dash`.

## Install

```sh
brew tap oneshell-sh/tap && brew trust oneshell-sh/tap && brew install osh
```

Homebrew 6.0+ requires trusting third-party taps first (omit `brew trust` on Homebrew < 6.0). To trust only this formula instead of the whole tap:

```sh
brew trust --formula oneshell-sh/tap/osh && brew install oneshell-sh/tap/osh
```

For agent-assisted setup, see the [Agent Setup Runbook](https://oneshell.sh/setup.md).

## Platforms

| Platform | Install mode |
| --- | --- |
| Linux x86-64 | Prebuilt v0.1.1 binary (`glibc 2.35+`) |
| Linux ARM64 | Prebuilt v0.1.1 binary (`glibc 2.35+`) |
| macOS Apple Silicon | Prebuilt v0.1.1 binary |
| macOS Intel | Built from source (Cargo) |

## Usage

This formula installs `osh` into `$(brew --prefix)/bin/osh` and dialect symlinks (`zsh`, `bash`, `rbash`, `sh`, `dash`) into `$(brew --prefix)/opt/osh/libexec/osh`.

```sh
# Try interactively first
osh zsh

# Route shell names through osh on PATH
export PATH="$(brew --prefix)/opt/osh/libexec/osh:$PATH"
```

<details><summary>Install latest main (--HEAD)</summary>

Requires Rust/Cargo to build from source (trust the tap first on Homebrew 6.0+):

```sh
brew tap oneshell-sh/tap && brew trust oneshell-sh/tap && brew install --HEAD oneshell-sh/tap/osh
```

</details>

<details><summary>Use as default login shell (chsh)</summary>

Register a dialect shim, never bare `osh`:

```sh
SHIM="$(brew --prefix)/opt/osh/libexec/osh/zsh"
"$SHIM" -lic exit \
  && { grep -qxF "$SHIM" /etc/shells || printf '%s\n' "$SHIM" | sudo tee -a /etc/shells >/dev/null; } \
  && chsh -s "$SHIM"

# Verify in a new login session:
"$SHELL" --version
# Zsh shim:  zsh 5.9.3 (osh 0.1.1)
# Bash shim: GNU bash, version 5.3.0(1)-osh
osh --version
```

</details>

## Uninstall

Revert `chsh` to your recorded shell (or a system shell) **before** running `brew uninstall osh` so your account never points to a removed shell binary:

```sh
# chsh -s <recorded-shell> && brew uninstall osh
chsh -s "$(PATH=/usr/bin:/bin command -v zsh || PATH=/usr/bin:/bin command -v bash || echo /bin/sh)" \
  && brew uninstall osh
```
