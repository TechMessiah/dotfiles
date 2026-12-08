-- Keep only your personal keybinding overrides here. Add new bindings or
-- unbind defaults before replacing them.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable all preinstalled app/webapp bindings, set:
--   omarchy_preinstalled_bindings = false

-- Add a new binding.
-- o.bind("SUPER + SHIFT + R", "SSH", "alacritty -e ssh your-server")

-- Change an existing binding by unbinding it first, then binding the key again.
-- This example changes SUPER+SPACE from the launcher to the Omarchy root menu.
-- hl.unbind("SUPER + SPACE")
-- o.bind("SUPER + SPACE", "Omarchy menu", "omarchy-menu toggle root")

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Logitech MX Keys examples:
-- o.bind("SUPER + SHIFT + S", nil, "omarchy-capture-screenshot")
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, "omarchy-shell shell toggle omarchy.emojis")

-- Personal bindings carried over from the pre-quattro bindings.conf. The other
-- ~24 bindings in that file are now identical Omarchy defaults.

-- Activity on the key it used to live on. Omarchy's default moved btop to
-- SUPER + CTRL + T, which stays bound as well.
o.bind("SUPER + SHIFT + T", "Activity", { tui = "btop" })

o.bind("SUPER + Y", "Birdseye window overview", "omarchy-shell shell toggle erasmus.birdseye")

-- The stock toggle tells omarchy.bar to re-read the flag. Island hides from
-- the same flag but answers on its own target.
o.rebind("SUPER + SHIFT + SPACE", "Toggle island",
  "omarchy-toggle bar-off toggle && omarchy-shell -q guilhermerisu.island syncHidden")

-- Typora on SUPER + SHIFT + W. Not installed right now (quattro's default binds
-- that key to Omawrite, which also isn't installed). Uncomment both lines after
-- installing typora.
-- hl.unbind("SUPER + SHIFT + W")
-- o.bind("SUPER + SHIFT + W", "Typora", { launch = "typora --enable-wayland-ime" })

-- { omarchy = "files" } always opens Folio. Nautilus is the file manager.
o.rebind("SUPER + SHIFT + F", "File manager", { launch = "nautilus --new-window", focus = "org.gnome.Nautilus" })
o.rebind("SUPER + ALT + SHIFT + F", "File manager (cwd)",
  [=[bash -c 'd=$(omarchy-cmd-terminal-cwd); if [[ -n $d ]]; then exec uwsm-app -- nautilus --new-window "$d"; else exec uwsm-app -- nautilus --new-window; fi']=])
hl.bind("SUPER + A", hl.dsp.exec_cmd("qs -n -c quickapps"), { description = "Quick apps" })
