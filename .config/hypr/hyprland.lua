-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Omarchy's bootstrap keeps path setup out of this user config.
dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

-- Disable all Omarchy default bindings. Add your own in hypr/bindings.lua.
-- omarchy_default_bindings = false
--
-- Or disable only bindings for Omarchy's preinstalled apps/web apps while
-- keeping core window-manager bindings:
-- omarchy_preinstalled_bindings = false

-- Load Omarchy defaults.
require("default.hypr.omarchy")

-- Put your personal overrides in these files. They're loaded after Omarchy's
-- defaults so package updates can improve the defaults without rewriting your
-- ~/.config/hypr files.
require("hypr.monitors")
require("hypr.envs")
require("hypr.input")
require("hypr.bindings")
require("default.hypr.require_optional").module("hypr.island-bindings")
require("hypr.looknfeel")
require("hypr.autostart")

-- Toggle config flags dynamically.
require("default.hypr.toggles")

-- Add any other personal Hyprland configuration below.
-- o.window("qemu", { workspace = "5" })

-- Glassmorphism for the notification toast stack: blur whatever shows
-- through its translucent rounded cards (techmessiah.notifications).
hl.layer_rule({ match = { namespace = "^omarchy-notifications$" }, blur = true, ignore_alpha = 0.15 })

-- Frost the whole screen behind Spotlight: ignore_alpha sits below the scrim's 0.25 so the fullscreen scrim blurs too.
hl.layer_rule({ match = { namespace = "^omarchy-spotlight$" }, blur = true, ignore_alpha = 0.1 })

-- Same frosted look for the Omarchy menus (apps, system): blur the whole screen behind them.
hl.layer_rule({ match = { namespace = "^omarchy-menu$" }, blur = true, ignore_alpha = 0.1 })
