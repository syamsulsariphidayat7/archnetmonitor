# Differences from end-4/dots-hyprland

This document lists all changes made in this fork compared to the upstream
[end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) repository.

## 1. NetSpeed Widget (M1-M2, M4)

**What it does:**
- Live network speed indicator (↓/↑) always visible in the bar's Resources widget
- Compact chip next to RAM/swap/CPU chips (not hover-only)
- Network detail column in Resources hover popup

**Implementation:**
- `services/NetSpeed.qml` — singleton polling `/proc/net/dev`
- `modules/ii/bar/NetSpeedResource.qml` — bar chip component
- `modules/ii/bar/ResourcesPopup.qml` — popup Network column
- Auto-detect default route interface via `ip route`
- Hardened interface detection (M4): handles VPN/tunnel routes, 30s refresh

**Configuration** (`Config.options.bar.netSpeed`):
- `enable` (bool) — toggle widget
- `updateInterval` (ms) — polling rate (default 1000)
- `bits` (bool) — show bits/s instead of bytes/s (default true)
- `compact` (bool) — short labels like `1.2M` (default true)
- `downloadColor` / `uploadColor` (hex) — arrow colors (#42a5f5 / #7D9C65)
- `monitor` (string) — network monitor to launch on click (default "btop")

**Settings UI:** Settings → Custom → Net speed

---

## 2. Idle Inhibitor on Boot (M3)

**What it does:**
- System stays awake after fresh boot / new Hyprland instance
- No need to toggle quick setting manually each time

**Implementation:**
- `services/Idle.qml` — seed inhibitor state from config default on new instance
- `Config.options.idle.inhibitByDefault` (bool, default false)

**Settings UI:** Settings → Custom → Idle → "Keep awake on boot"

---

## 3. Startup Defaults (M6)

**What it does:**
- **Pointer size** — cursor size applied at startup
- **Boot volume** — default audio sink volume set at boot

**Why needed:**
- Hyprland 0.57 has no `cursor:size` config option (uses `hyprctl setcursor`)
- Volume needs ramping (5% steps) to avoid earbang protection revert

**Implementation:**
- `services/BootDefaults.qml` — apply live + persist to Hyprland config
- `scripts/hyprland/boot-defaults.sh` — write managed blocks to:
  - `~/.config/hypr/custom/env.lua` (cursorSize)
  - `~/.config/hypr/custom/execs.lua` (volume ramp on hyprland.start)
- `Config.options.pointer.size` (px, default 18)
- `Config.options.audio.bootVolume` (%, default 80)

**Settings UI:** Settings → Custom → Startup defaults

---

## 4. Custom Settings Page (M5)

**What it does:**
- Single page for all fork-specific settings
- Groups Net speed, Idle, Transparency, Startup defaults in one place

**Why created:**
- Avoid scattering fork features across upstream Settings pages
- Clear separation: upstream settings stay in original pages

**Implementation:**
- `modules/settings/CustomConfig.qml` — registered in `settings.qml`
- Sections: Net speed, Startup defaults, Idle, Transparency
- Transparency presets: Subtle (15/25%), Light (35/40%), Medium (60/50%), Heavy (80/60%)

**Settings UI:** Settings → Custom (new page, icon: `rocket_launch`)

---

## 5. System Dotfiles Integration (2026-12-02)

**What it does:**
- `install.sh` now deploys personal config files to `~/.config/`
- Repo becomes single source of truth (no external backup dependency)

**Files deployed:**

### **fastfetch/**
- `config.jsonc` — custom icons, colors, arch3 logo, tree-style layout

### **fish/**
- `config.fish` — starship prompt, alias `q`/`clear`/`pamcan`/`celar`/`claer`, fastfetch greeting, typer animation, `ls` → `eza --icons=auto`, `ssh` → `kitten ssh`, kitty sequences cache
- `conf.d/local-bin-path.fish` — add `~/.local/bin` to PATH
- `functions/dhor.fish` — update/run `/srv/http/me-cli-sunset`
- `functions/end4.fish` — updater `~/dots-hyprland` with counter
- `functions/orphan-clean.fish` — remove pacman orphans
- `functions/web.fish` — shortcut `cd /srv/http`
- `typer` — typing animation function used by `fish_greeting`
- `fish_greeting` — custom greeting showing `whoami`, `hostname`, and date

### **kitty/**
- `kitty.conf` — JetBrains Mono Nerd Font 10pt, beam cursor, padding 21.75, Ctrl+F search keybind, fish shell
- `scroll_mark.py`, `search.py` — kitty kittens

### **hypr/custom/**
- `general.lua` — monitor setup (DP-1 1280x800@59.81, HDMI-A-1 1920x1080@74.97)
- `keybinds.lua` — Ctrl+Super+Alt+/ = edit keybinds file, Super+Space = Brave browser, Super+T = Telegram (upstream terminal binding disabled at line 346)
- `rules.lua` — window opacity rules (default active 0.9 / inactive 0.8, kitty 0.8 / 0.7)
- `variables.lua` — (empty placeholder)
- `scripts/` — subdirectory (contents not yet documented)

### **opencode/**
- `opencode.json` — OpenCode config (model: omniroute/MyCombo, permissions, providers)
- `AGENTS.global.md` — global agent instructions (stack research, session recovery, design tokens)

### **opencode/**
- `opencode.json` — OpenCode config (model: omniroute/MyCombo, permissions, providers)
- `AGENTS.global.md` — global agent instructions (stack research, session recovery, design tokens)

**NOT deployed** (managed by M6 boot-defaults):
- `env.lua` — cursor theme/size (written by BootDefaults.qml)
- `execs.lua` — boot hooks with managed blocks (volume ramp)

**Implementation:**
- `dotfiles/` directory structure in repo
- Enhanced `install.sh` with rsync deployment
- `.gitignore` excludes `env.lua` and `execs.lua`

---

## What Remains Unchanged from Upstream

- Bar/sidebar layout (except NetSpeed chip in Resources)
- Panel families (ii/waffle) switching
- Theme system, wallpaper engine, color extraction
- Audio, battery, notifications, bluetooth, brightness controls
- Overview, lock screen, app launcher
- Settings pages structure (except Custom page addition)
- All upstream features and services

---

## Migration from Upstream

If migrating from upstream end-4/dots-hyprland:

1. Backup your current `~/.config/quickshell/ii` (install.sh does this automatically)
2. Clone this repo and run `./install.sh`
3. Your old config is backed up to `ii.bak.<timestamp>`
4. Personal dotfiles are deployed from `dotfiles/` to `~/.config/`
5. Existing Settings → Custom options (Net speed, Idle, Startup defaults) need to be configured once

**Note:** Monitor setup (`general.lua`) and keybinds (`keybinds.lua`) in `dotfiles/`
are personal hardware/preference configs — edit them before running install.sh if needed.
