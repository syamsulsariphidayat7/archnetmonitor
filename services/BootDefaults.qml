pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.modules.common

/**
 * Fork-specific startup defaults: mouse pointer size and boot volume.
 *
 * The values are applied live and persisted by scripts/hyprland/boot-defaults.sh
 * into ~/.config/hypr/custom/{env,execs}.lua, so Hyprland itself applies them on
 * the next boot without needing Quickshell. Hyprland 0.57 has no cursor-size
 * config option, hence `hyprctl setcursor` instead of a keyword.
 */
Singleton {
    id: root

    readonly property string scriptPath: Quickshell.shellPath("scripts/hyprland/boot-defaults.sh")

    function setPointerSize(size) {
        const px = Math.round(Number(size));
        if (isNaN(px) || px < 1)
            return;
        Config.options.pointer.size = px;
        run("pointer-size", px);
    }

    function setBootVolume(volume) {
        const percent = Math.round(Number(volume));
        if (isNaN(percent) || percent < 0 || percent > 100)
            return;
        Config.options.audio.bootVolume = percent;
        run("volume", percent);
    }

    function run(target, value) {
        Quickshell.execDetached(["bash", root.scriptPath, target, String(value)]);
    }
}
