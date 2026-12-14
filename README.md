# Dotfiles

Modular configuration managed with **[GNU Stow](https://www.gnu.org/software/stow/)**.
Built around sway on Gentoo, themed Kanagawa Dragon throughout.

## Overview

Configurations are organized into independent modular packages targeting `$HOME`:

| Package | Target | Description |
| :--- | :--- | :--- |
| `claude` | `~/.claude` | Claude Code settings, agents, commands, workflows, hooks, and themes |
| `fish` | `~/.config/fish` | Fish shell configuration |
| `fontconfig` | `~/.config/fontconfig` | Default fonts (Cascadia Code NF) |
| `foot` | `~/.config/foot` | Foot terminal emulator & Kanagawa Dragon theme |
| `nvim` | `~/.config/nvim` | Neovim configuration |
| `sway` | `~/.config/sway` | Sway Wayland compositor config |
| `waybar` | `~/.config/waybar` | Waybar status bar config & style |
| `swaylock` | `~/.config/swaylock` | Swaylock configuration |
| `rofi` | `~/.config/rofi` | Rofi launcher configuration |
| `dunst` | `~/.config/dunst` | Dunst notification daemon |
| `librewolf` | `~/.config/librewolf/theme` | LibreWolf CSS theme, linked into the default profile by `install.sh` |
| `gtk` | `~/.config/gtk-{3,4}.0` | GTK 3 & 4 Kanagawa Dragon colours |
| `scripts` | `~/Scripts` | Utility scripts (see below) |
| `pi` | `~/.pi/agent` | Pi agent settings, agents, prompts, and extensions |

### Scripts

| Script | Purpose |
| :--- | :--- |
| `random-wallpaper.sh` | Pick a random wallpaper on sway start and reload |
| `separate-outputs.sh` | Keep sway outputs apart so the cursor can't cross screens (needs `jq`) |
| `buuf-kanagawa` | Build the `buuf-kanagawa` icon theme from Buuf (needs Pillow) |
| `isfetch` | Tiny system info for Gentoo |
| `colortest` | Show the 16 terminal colors |

## Requirements

Ensure GNU Stow is installed:
```bash
emerge --ask app-admin/stow
```

## Quick Start

### 1. Install the default packages
Run the installer to stow every package except `claude` and `fontconfig` (conflicting files will be safely moved to `~/.dotfiles_backup/`):
```bash
./install.sh
```

### 2. Install specific packages
```bash
./install.sh sway waybar foot
```
`claude` and `fontconfig` are only installed when named:
```bash
./install.sh claude fontconfig
```

### 3. Dry-run mode
Check what links would be created without making changes:
```bash
./install.sh --dry-run
```

## Manual GNU Stow Usage

You can also use Stow directly from the repository root:
```bash
# Link all packages
stow -t ~ */

# Link a single package
stow -t ~ nvim

# Unlink a package
stow -D -t ~ nvim
```

## Security & Privacy Note

This repository intentionally ignores:
- `auth.json` and session history (`~/.pi/agent/auth.json`, `~/.pi/agent/sessions/`)
- Files named like credentials or tokens, key files (`*.key`, `*.pem`, `*.pfx`, `*.p12`), and `.env`
- Git credentials (`~/.git-credentials`)
- Shell history and runtime environment variables (`fish_variables`)
