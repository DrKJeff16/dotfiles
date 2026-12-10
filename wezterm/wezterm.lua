local wezterm = require("wezterm")
local config = wezterm.config_builder()
local act = wezterm.action
local plug = wezterm.plugin

---@param str string
---@return string cr_string
local function carriage_return(str)
  return ("%s\r\n"):format(str)
end

---@param fg_procc_name string
---@return boolean shell
local function is_shell(fg_procc_name)
  local process = fg_procc_name:match("[^/\\]+$") or fg_procc_name --[[@as string]]
  local res = false
  for _, shell in ipairs({ "bash", "zsh", "fish", "sh", "ksh", "dash" }) do
    if process == shell then
      res = true
      break
    end
  end
  return res
end

local wezterm_config_nvim = plug.require("https://github.com/winter-again/wezterm-config.nvim") --[[@as weztermConfig]]

wezterm.on("user-var-changed", function(window, _, name, value)
  if wezterm_config_nvim then
    window:set_config_overrides(
      wezterm_config_nvim.override_user_var(window:get_config_overrides() or {}, name, value)
    )
  end
end)

wezterm.on("format-tab-title", function(tab)
  return ("%s [%s]"):format(tab.active_pane.title, (tab.active_pane.user_vars.PROG or ""))
end)

wezterm.on("open-uri", function(_, pane, uri)
  if uri:find("^file:") ~= 1 or pane:is_alt_screen_active() then
    return
  end

  ---We're processing an hyperlink and the uri format should be:
  ---`file://[HOSTNAME]/PATH[#linenr]`
  ---Also the pane is not in an alternate screen (an editor, less, etc)
  local url = wezterm.url.parse(uri)
  if not url then
    return
  end

  local editor = "nvim"
  if not is_shell(pane:get_foreground_process_name()) then
    -- No shell detected, we're probably connected with SSH, use fallback command
    local edit_cmd = ('%s "$_f"'):format(
      url.fragment and (("%s +%s"):format(editor, url.fragment)) or editor
    )
    local ls_args = "-Ap --hyperlink --group-directories-"
    local file_cmd = [[file --brief --mime-type "$_f" | cut -d/ -f1 || true]]
    local cmd = ([[_f="%s"; { test -d "$_f" && { cd "$_f"; ls %s; }; } || { test "$(%s)" == "text" && %s; }; echo]]):format(
      url.file_path,
      ls_args,
      file_cmd,
      edit_cmd
    )

    pane:send_text(carriage_return(cmd))
    return false
  end

  -- A shell has been detected. Wezterm can check the file type directly
  -- figure out what kind of file we're dealing with
  local success, stdout = wezterm.run_child_process({
    "file",
    "--brief",
    "--mime-type",
    url.file_path,
  })
  if not success then
    return false
  end

  if stdout:find("directory") then
    pane:send_text(carriage_return(wezterm.shell_join_args({ "cd", url.file_path })))
    pane:send_text(
      carriage_return(wezterm.shell_join_args({ "ls", "-A", "-p", "--group-directories-first" }))
    )
    return false
  end
  if stdout:find("text") then
    local text = not url.fragment and wezterm.shell_join_args({ editor, url.file_path })
      or carriage_return(wezterm.shell_join_args({ editor, "+" .. url.fragment, url.file_path }))

    pane:send_text(text)
    return false
  end
end)

---Create a default window but makes it maximize on startup
wezterm.on("gui-startup", function(cmd)
  local _, _, window = wezterm.mux.spawn_window(cmd or {})
  window:gui_window():maximize()
end)

---Maximize all displayed windows on startup
wezterm.on("gui-attached", function()
  for _, window in ipairs(wezterm.mux.all_windows()) do
    window:gui_window():maximize()
  end
end)

wezterm.on("window-focus-changed", function(window)
  wezterm.log_info(
    ("the focus state of %s changed to %s"):format(window:window_id(), window:is_focused())
  )
end)

wezterm.on("window-config-reloaded", function(window)
  wezterm.log_info(("the config was reloaded for window %s"):format(window:window_id()))
end)

config.window_frame = {
  font = wezterm.font({ family = "CaskaydiaCove Nerd Font Mono", weight = "Bold" }),
}
config.launch_menu = { { args = { "top" } }, { label = "Bash", args = { "bash", "-l" } } }
config.window_background_opacity = 1.0
config.webgpu_force_fallback_adapter = false
config.mouse_bindings = {
  {
    action = act.IncreaseFontSize,
    event = { Down = { button = { WheelUp = 1 }, streak = 1 } },
    mods = "CTRL",
  },
  {
    action = act.DecreaseFontSize,
    event = { Down = { button = { WheelDown = 1 }, streak = 1 } },
    mods = "CTRL",
  },
  {
    action = act.OpenLinkAtMouseCursor,
    event = { Up = { button = "Left", streak = 1 } },
    mods = "CTRL",
  },
  { -- Disable the 'Down' event of CTRL-Click to avoid weird program behaviors
    action = act.Nop,
    event = { Down = { button = "Left", streak = 1 } },
    mods = "CTRL",
  },
}

config.hide_mouse_cursor_when_typing = false
config.mouse_wheel_scrolls_tabs = false
config.font_size = 20
config.font = wezterm.font({
  family = "FiraCode Nerd Font Mono",
  harfbuzz_features = {
    "calt",
    "case",
    "clig",
    "cpsp",
    "cv15", -- `*`
    "cv16", -- `*`
    "cv17", -- `~`
    "cv18", -- `%`
    "cv19", -- `<=`
    "cv20", -- `<=`
    "cv21",
    "cv22",
    "cv23", -- `>=`
    "cv24", -- `/=`
    "cv25", -- `.-`
    "cv26", -- `:-`
    "cv27", -- `[]`
    "cv28", -- `{. .}`
    "cv29", -- `{}`
    "cv30", -- `|`
    "cv31", -- `()`
    "cv32", -- `.=`
    "liga",
    "ss02", -- `<=`, `>=`
    "ss03", -- `&`
    "ss04", -- `$`
    "ss05", -- `@`
    "ss06", -- `\\`
    "ss07", -- `=~`, `!~`
    "ss08", -- `==`, `===`, `!=`, `!==`
    "ss09", -- `>>=`, `<<=`, `||=`, `|=`
    "zero",
    -- "cv01", -- `a`
    -- "cv02", -- `g`
    -- "cv03", -- `i`
    -- "cv04",
    -- "cv05", -- `i`
    -- "cv06", -- `i`
    -- "cv11", -- numbers
    -- "cv12", -- numbers
    -- "cv13", -- numbers
    -- "cv14", -- numbers
    -- "onum",
    -- "ss01",
    -- "ss10",
    -- "ss11",
    "cv01", -- `a`
    "cv03", -- `i`
    "cv04", -- `i`
    -- 'cv07',
    -- 'cv08',
    -- 'cv09',
    -- 'cv10',
  },
  stretch = "Normal",
  style = "Normal",
  weight = "Regular",
})

config.adjust_window_size_when_changing_font_size = true
config.anti_alias_custom_block_glyphs = true
config.audible_bell = "Disabled"
config.automatically_reload_config = true
config.bold_brightens_ansi_colors = "BrightAndBold"
config.check_for_updates = true
config.color_scheme = "Tokyo Night Storm (Gogh)"
config.cursor_blink_ease_in = "EaseIn"
config.cursor_blink_ease_out = "EaseOut"
config.cursor_blink_rate = 500
config.default_cursor_style = "BlinkingBlock"
config.detect_password_input = true
config.enable_scroll_bar = false
config.exit_behavior = "Close"
config.font_colr_rasterizer = "Harfbuzz"
config.hide_tab_bar_if_only_one_tab = true
config.hyperlink_rules = wezterm.default_hyperlink_rules()
config.scrollback_lines = 72500
config.use_dead_keys = false
config.warn_about_missing_glyphs = false

-- Make username/project paths clickable. this implies paths like the following are for GitHub.
-- ("nvim-treesitter/nvim-treesitter"|wbthomason/packer.nvim|wezterm/wezterm|"wezterm/wezterm.git")
-- as long as a full url hyperlink regex exists above this it should not match a full url to
-- github or gitlab / bitbucket (i.e. https://gitlab.com/user/project.git is still a whole clickable URL)
table.insert(config.hyperlink_rules, {
  format = "https://www.github.com/$1/$3",
  regex = [[["]?([\w\d]{1}[-\w\d]+)(/){1}([-\w\d\.]+)["]?]],
})

return config
-- vim: set ts=2 sts=2 sw=2 et ai si sta:
