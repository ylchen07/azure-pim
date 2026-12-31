# `azure-pim` — Native Azure Resource PIM CLI

A fast, standalone Azure Resource PIM (RBAC) CLI written in 100% pure [Ichor](https://ichorlang.org/) (`v0.12.0`).

Replaces `az-pim-cli` + `azure-pim.zsh` by calling the **Azure ARM PIM REST API** directly over TLS (`std.http` + `std.tls`), reusing your existing `az login` session. Zero `az-pim-cli`, zero `jq`, zero `curl`.

## Features

- **Direct Azure ARM API**: lists eligible & active RBAC PIM assignments and submits `SelfActivate` / `SelfDeactivate` requests directly to `management.azure.com`.
- **Interactive + Non-Interactive**:
  - `azure-pim` (TTY) opens `fzf -m` (multi-select with `Tab`, `Enter` to activate all selected).
  - `azure-pim list [--json]` and `azure-pim active [--json]` for scripts & LLMs.
  - `azure-pim activate <term...> [-r Role] [-d 120] [-j "reason"]` for direct activation.
  - `azure-pim deactivate <term...> [-r Role]` to deactivate an active role.
- **SQLite Cache**: caches eligible assignments in `~/.cache/azure-pim/cache.db` (default `30m` TTL) so listing & tab completion are instant (`azure-pim refresh` forces a live refresh).
- **TOML Configuration**: `~/.config/azure-pim/config.toml` (`azure-pim config` prints a starter template) with per-role duration defaults (e.g. `Owner = 120`, `Contributor = 480`).
- **Shell Completion & LLM Skill**: `azure-pim completion zsh|bash` and `azure-pim --skill`.

## Install

Download a prebuilt binary from [GitHub Releases](https://github.com/ylchen07/azure-pim/releases):

| Platform | Binary |
|---|---|
| macOS (Apple Silicon) | `azure-pim-<version>-darwin-arm64` |
| Linux (x86-64) | `azure-pim-<version>-linux-x64` |
| Linux (ARM64) | `azure-pim-<version>-linux-arm64` |

```sh
# Example for macOS Apple Silicon:
curl -fsSL https://github.com/ylchen07/azure-pim/releases/latest/download/azure-pim-0.1.1-darwin-arm64 -o ~/.local/bin/azure-pim
chmod +x ~/.local/bin/azure-pim
```

### Shell Completion

Add to `~/.zshrc` (or `~/.bashrc` with `bash`):

```sh
command -v azure-pim >/dev/null 2>&1 && source <(azure-pim completion zsh)
```

## Configuration

```sh
mkdir -p ~/.config/azure-pim && azure-pim config > ~/.config/azure-pim/config.toml
```

```toml
refresh_after = "30m"
default_duration = 480        # minutes (8h)
justification = "Operational tasks via azure-pim"

[role_durations]
Owner = 120                   # Owner policy typically caps activation at 2h
Contributor = 480
```

## Build & Test

```sh
make check
make test
make build
```

## License

[MIT](LICENSE)
