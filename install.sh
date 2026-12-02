#!/usr/bin/env bash
# Install quickshell config + system dotfiles
set -euo pipefail

src="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
config_home="${XDG_CONFIG_HOME:-$HOME/.config}"

echo "=== archnetmonitor installer ==="
echo

# 1. Install quickshell config (existing behavior)
qs_target="$config_home/quickshell/ii"
mkdir -p "$config_home/quickshell"

if [ -e "$qs_target" ] || [ -L "$qs_target" ]; then
    if [ "$(readlink -f "$qs_target" 2>/dev/null)" = "$src" ]; then
        echo "✓ Quickshell already installed: $qs_target -> $src"
    else
        backup="$qs_target.bak.$(date +%s)"
        echo "→ Backing up existing $qs_target -> $backup"
        mv "$qs_target" "$backup"
        ln -sfn "$src" "$qs_target"
        echo "✓ Quickshell installed: $qs_target -> $src"
    fi
else
    ln -sfn "$src" "$qs_target"
    echo "✓ Quickshell installed: $qs_target -> $src"
fi

echo

# 2. Deploy system dotfiles
if [ -d "$src/dotfiles" ]; then
    echo "=== Deploying system dotfiles ==="
    
    # Fastfetch
    if [ -d "$src/dotfiles/fastfetch" ]; then
        rsync -a "$src/dotfiles/fastfetch/" "$config_home/fastfetch/"
        echo "✓ fastfetch → $config_home/fastfetch/"
    fi
    
    # Fish
    if [ -d "$src/dotfiles/fish" ]; then
        rsync -a "$src/dotfiles/fish/" "$config_home/fish/"
        echo "✓ fish → $config_home/fish/"
    fi
    
    # Kitty
    if [ -d "$src/dotfiles/kitty" ]; then
        rsync -a "$src/dotfiles/kitty/" "$config_home/kitty/"
        echo "✓ kitty → $config_home/kitty/"
    fi
    
    # Hypr custom (skip env.lua & execs.lua, managed by quickshell M6)
    if [ -d "$src/dotfiles/hypr/custom" ]; then
        mkdir -p "$config_home/hypr/custom"
        rsync -a \
            --exclude='env.lua' \
            --exclude='execs.lua' \
            "$src/dotfiles/hypr/custom/" "$config_home/hypr/custom/"
        echo "✓ hypr/custom → $config_home/hypr/custom/ (env.lua & execs.lua skipped)"
    fi
    
    # OpenCode
    if [ -d "$src/dotfiles/opencode" ]; then
        rsync -a "$src/dotfiles/opencode/" "$config_home/opencode/"
        echo "✓ opencode → $config_home/opencode/"
    fi
    
    echo
    echo "✓ All dotfiles deployed"
else
    echo "→ No dotfiles/ directory found, skipping"
fi

echo
echo "=== Installation complete ==="
echo "Reload/launch Quickshell to apply: qs -p $qs_target/shell.qml"
