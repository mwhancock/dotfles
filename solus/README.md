# Solus (TUI anime client) — Omarchy theming

Solus is installed by its own `install.sh` into `~/.local/bin/solus`; it is not
managed by Nix. This directory holds what makes it follow the Omarchy theme.

| File | What it is |
|---|---|
| `.config/omarchy/hooks/theme-set.d/solus` | Omarchy theme hook. Merges `~/.config/hyprchroma/palette.toml` over the active `colors.toml` into `~/.config/solus/theme.toml`. Linked by `home.file` in `/etc/nixos/hosts/nixos/home.nix`. |
| `omarchy-theme.patch` | Patch against upstream Solus `dbfa273` (v2.0.0). Adds `src/ui/tone.rs`, routes every hardcoded `Color::Rgb` through it. |

Solus reads `~/.config/solus/theme.toml` **at startup** (flat `key = "#rrggbb"`,
Omarchy `colors.toml` keys). No file → built-in Gruvbox Dark. `SOLUS_THEME_FILE=/path`
overrides the location; `SOLUS_THEME_FILE=none` disables it.

## Rebuild after an upstream update

```sh
git clone https://github.com/abdullah-binmadhi/Solus ~/src/Solus   # or git pull
cd ~/src/Solus && git apply ~/dotfiles/solus/omarchy-theme.patch
cargo build --release
install -m 755 target/release/solus ~/.local/bin/solus
```

`[update] auto_install = false` is set in `~/.config/solus/config.toml`: with it
on, Solus replaces its own binary with the upstream release on launch, which
discards the patch. The pristine upstream build is kept at
`~/.local/bin/solus.upstream-2.0.0`.
