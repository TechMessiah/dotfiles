-- Island keybindings, written by Island's setup. Change them in Island's
-- Settings → Keybinds; removing one gives the key back to Omarchy.
local function island(keys, description, command)
  hl.unbind(keys)
  o.bind(keys, description, "omarchy-shell guilhermerisu.island " .. command)
end
local function plugin(keys, description, id)
  hl.unbind(keys)
  o.bind(keys, description, "omarchy-shell shell toggle " .. id .. " '{}'")
end

-- format: 2
-- addons: agents,displays,plugins,stats
-- volume: off
island("SUPER + SPACE", "Omarchy Menu", "show menu")
island("SUPER + ALT + SPACE", "App Launcher", "apps")
island("SUPER + K", "Keybindings", "show keybinds")
island("SUPER + E", "Emoji", "show emoji")
island("SUPER + CTRL + SPACE", "Wallpapers", "wallpapers")
island("SUPER + ESCAPE", "Power Menu", "power")
island("SUPER + ALT + P", "Plugins", "show plugins")
plugin("SUPER + GRAVE", "Birdseye", "erasmus.birdseye")

-- While Settings records a shortcut, the island switches to this submap so
-- the keys reach it instead of running their bindings. Its one bind leaves it.
hl.define_submap("island-record", function()
  hl.bind("SUPER + SHIFT + CTRL + ALT + ESCAPE", hl.dsp.submap("reset"))
end)
