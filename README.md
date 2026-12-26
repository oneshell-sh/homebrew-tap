# OneShell Homebrew Tap

Homebrew tap for [OneShell (`osh`)](https://oneshell.sh), a drop-in multicall shell for Zsh, Bash, POSIX `sh`, and `dash`.

[Website](https://oneshell.sh) · [Docs](https://oneshell.sh/docs) · [Benchmarks](https://oneshell.sh/benchmarks) · [Blog](https://oneshell.sh/blog) · [Agent Setup](https://oneshell.sh/setup.md) · [SKILL.md](https://oneshell.sh/SKILL.md)

## Install

```sh
brew tap oneshell-sh/tap && brew trust oneshell-sh/tap && brew install osh
```

Homebrew 6.0+ requires trusting third-party taps first (omit `brew trust` on Homebrew < 6.0). To trust only this formula instead of the whole tap:

```sh
brew trust --formula oneshell-sh/tap/osh && brew install oneshell-sh/tap/osh
```

For agent-assisted setup, see the [Agent Setup Runbook](https://oneshell.sh/setup.md) and the cross-agent [SKILL.md](https://oneshell.sh/SKILL.md).

## Platforms

| Platform | Install mode |
| --- | --- |
| Linux x86-64 | Prebuilt v0.1.3 binary (`glibc 2.28+`) |
| Linux ARM64 | Prebuilt v0.1.3 binary (`glibc 2.28+`) |
| macOS Apple Silicon | Prebuilt v0.1.3 binary |
| macOS Intel | Prebuilt v0.1.3 binary |

## Blood Edition (pre-release)

Experimental alpha rewrite of Rust `osh` built in Blood (`v0.1.0-alpha.2`; Linux x86-64/ARM64 and macOS Apple Silicon; not recommended as a default login shell yet). Conflicts with `osh` because both install an `osh` binary, with shims in `$(brew --prefix)/opt/osh-blood/libexec/osh`:

```sh
brew tap oneshell-sh/tap && brew trust oneshell-sh/tap && brew install osh-blood
```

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

<details><summary>Use as default login shell (osh login-shell)</summary>

Use the built-in helper to smoke-test and register a dialect shim (never bare `osh`):

```sh
osh login-shell set zsh    # or: osh login-shell set bash
osh login-shell status

# Verify in a new login session:
"$SHELL" --version
# Zsh shim:  zsh 5.9.3 (osh 0.1.3)
# Bash shim: GNU bash, version 5.3.0(1)-osh
osh --version
```

</details>

## Uninstall

Revert your login shell **before** running `brew uninstall osh` so your account never points to a removed shell binary:

```sh
osh login-shell revert && brew uninstall osh
```
