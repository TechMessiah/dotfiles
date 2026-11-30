-- Tychone theme borders - Dark Retro Japanese Zen aesthetic
-- This file wins over the generated template because omarchy-theme-set-templates
-- only writes hyprland.lua when the theme doesn't already ship one.
--
-- Each active border is a four-stop gradient at 90deg in deep traditional Japanese colors:
-- indigo blues, dark bamboo greens, warm dark woods, muted berry, and natural stones.
-- Neighbouring stops sit close in hue and brightness so the border drifts gently,
-- and alpha ee keeps it soft and vintage. Inactive borders use a deep slate blue.

local indigo_bamboo = { colors = { "rgba(5a7896ee)", "rgba(62808eee)", "rgba(688670ee)", "rgba(709670ee)" }, angle = 90 } -- default focus: deep indigo into dark bamboo
local wood_moss = { colors = { "rgba(a48c6eee)", "rgba(9a946aee)", "rgba(8a9868ee)", "rgba(7e8c64ee)" }, angle = 90 } -- terminals: dark wood into deep moss
local cherry_washi = { colors = { "rgba(aa8496ee)", "rgba(b09290ee)", "rgba(b69c88ee)", "rgba(bcaa8eee)" }, angle = 90 } -- browsers: deep cherry into aged washi
local stone_ink = { colors = { "rgba(90909cee)", "rgba(868698ee)", "rgba(7c7c94ee)", "rgba(72728cee)" }, angle = 90 } -- editors: dark stone into sumi ink
local mist_pine = { colors = { "rgba(98b098ee)", "rgba(8aa28aee)", "rgba(7c967aee)", "rgba(708c66ee)" }, angle = 90 } -- file managers: deep mist into pine
local inactive = "rgba(2a3242aa)" -- deep slate blue, unfocused stays very quiet and natural

hl.config({
  general = {
    col = {
      active_border = indigo_bamboo,
      inactive_border = inactive,
    },
  },

  group = {
    col = {
      border_active = indigo_bamboo,
      border_inactive = inactive,
    },
  },
})

-- Per-app active border colors. The window rule only carries the ACTIVE gradient;
-- unfocused windows keep the global `inactive` above.

-- Terminals - dark wood into deep moss
o.window("^(kitty|Alacritty|com.mitchellh.ghostty|foot)$", { border_color = wood_moss })

-- Browsers - deep cherry into aged washi
o.window("^(firefox|Chromium|brave-browser|google-chrome|zen|zen-alpha)$", { border_color = cherry_washi })

-- Editors - dark stone into sumi ink
o.window("^(Code|nvim|neovide|zed|Helix)$", { border_color = stone_ink })

-- File managers - deep mist into pine
o.window("^(nautilus|org.gnome.Nautilus|dolphin)$", { border_color = mist_pine })

-- Media / games - deep indigo bamboo (same as default, low-priority visual)
o.window("^(Spotify|steam)$", { border_color = indigo_bamboo })

-- Uncomment to make every fullscreen window stone_ink regardless of app:
-- o.window({ fullscreen = true }, { border_color = stone_ink })
