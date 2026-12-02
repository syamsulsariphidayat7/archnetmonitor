hl.bind("CTRL+SUPER+ALT+Slash", hl.dsp.exec_cmd("xdg-open ~/.config/hypr/custom/keybinds.lua"), {description = "Edit user keybinds"} )
hl.bind("SUPER + Space", hl.dsp.exec_cmd("brave"), { description = "App: Brave Browser" })

-- Telegram on SUPER+T (upstream terminal binding disabled in hyprland/keybinds.lua line 346)
hl.bind("SUPER + T", hl.dsp.exec_cmd("Telegram"), { description = "App: Telegram" })
