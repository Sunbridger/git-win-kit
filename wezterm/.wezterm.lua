-- WezTerm configuration for Windows PowerShell + git-win-kit.
local wezterm = require 'wezterm'

return {
  default_prog = { 'powershell.exe', '-NoLogo' },

  -- Theme and font
  color_scheme = 'Catppuccin Mocha',
  font = wezterm.font('JetBrains Mono'),
  font_size = 11,

  -- Window appearance: integrated tab/title bar with window controls and '+'
  window_background_opacity = 0.94,
  window_decorations = 'INTEGRATED_BUTTONS|RESIZE',
  integrated_title_button_style = 'Windows',
  integrated_title_buttons = { 'Hide', 'Maximize', 'Close' },

  -- Always-visible top tab bar (tabs + new-tab button) and scrollback
  enable_tab_bar = true,
  use_fancy_tab_bar = true,
  show_new_tab_button_in_tab_bar = true,
  show_tabs_in_tab_bar = true,
  show_close_tab_button_in_tabs = true,
  hide_tab_bar_if_only_one_tab = false,
  tab_bar_at_bottom = false,
  scrollback_lines = 10000,

  -- Cursor
  default_cursor_style = 'BlinkingBar',
}
