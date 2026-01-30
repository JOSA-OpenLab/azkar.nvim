-- azkar.nvim UI module for popup display

local M = {}

local config = require("azkar.config")

local state = {
  buf = nil,
  win = nil,
}

--- Check if popup is open
---@return boolean
function M.is_open()
  return state.win ~= nil and vim.api.nvim_win_is_valid(state.win)
end

--- Close the popup
function M.close()
  if state.win and vim.api.nvim_win_is_valid(state.win) then
    vim.api.nvim_win_close(state.win, true)
  end
  if state.buf and vim.api.nvim_buf_is_valid(state.buf) then
    vim.api.nvim_buf_delete(state.buf, { force = true })
  end
  state.win = nil
  state.buf = nil
end

--- Create centered floating window
---@param opts table|nil
---@return number buf, number win
local function create_float(opts)
  opts = opts or {}
  local cfg = config.get().ui

  local width = opts.width or cfg.width
  local height = opts.height or cfg.height

  -- Calculate center position
  local editor_width = vim.o.columns
  local editor_height = vim.o.lines

  local row = math.floor((editor_height - height) / 2)
  local col = math.floor((editor_width - width) / 2)

  -- Create buffer
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_option(buf, "bufhidden", "wipe")
  vim.api.nvim_buf_set_option(buf, "filetype", "azkar")

  -- Window options
  local win_opts = {
    relative = "editor",
    width = width,
    height = height,
    row = row,
    col = col,
    style = "minimal",
    border = cfg.border,
    title = opts.title or cfg.title,
    title_pos = "center",
  }

  local win = vim.api.nvim_open_win(buf, true, win_opts)

  -- Set window options
  vim.api.nvim_win_set_option(win, "winblend", 0)
  vim.api.nvim_win_set_option(win, "cursorline", false)

  -- Close on q or Escape
  vim.keymap.set("n", "q", function()
    M.close()
  end, { buffer = buf, silent = true })

  vim.keymap.set("n", "<Esc>", function()
    M.close()
  end, { buffer = buf, silent = true })

  return buf, win
end

--- Center text in given width
---@param text string
---@param width number
---@return string
local function center_text(text, width)
  local padding = math.floor((width - vim.fn.strdisplaywidth(text)) / 2)
  return string.rep(" ", math.max(0, padding)) .. text
end

--- Get prayer name in Arabic
---@param name string
---@return string
local function get_prayer_arabic(name)
  local arabic = {
    Fajr = "الفجر",
    Sunrise = "الشروق",
    Dhuhr = "الظهر",
    Asr = "العصر",
    Maghrib = "المغرب",
    Isha = "العشاء",
  }
  return arabic[name] or name
end

--- Get prayer emoji
---@param name string
---@return string
local function get_prayer_emoji(name)
  local emojis = {
    Fajr = "🌅",
    Sunrise = "☀️",
    Dhuhr = "🌞",
    Asr = "🌤️",
    Maghrib = "🌅",
    Isha = "🌙",
  }
  return emojis[name] or "🕐"
end

--- Find next prayer
---@param timings table
---@return string|nil
local function get_next_prayer(timings)
  local prayers = { "Fajr", "Sunrise", "Dhuhr", "Asr", "Maghrib", "Isha" }
  local current_time = os.date("%H:%M")

  for _, prayer in ipairs(prayers) do
    local prayer_time = timings[prayer]
    if prayer_time then
      -- Remove timezone info if present (e.g., "05:30 (EET)")
      prayer_time = prayer_time:match("^(%d+:%d+)") or prayer_time
      if prayer_time > current_time then
        return prayer
      end
    end
  end

  return "Fajr" -- Next day's Fajr
end

--- Format time (remove timezone)
---@param time string
---@return string
local function format_time(time)
  return time:match("^(%d+:%d+)") or time
end

--- Show loading state
function M.show_loading()
  M.close()

  local cfg = config.get().ui
  local buf, win = create_float({ title = " ⏳ Loading... " })

  state.buf = buf
  state.win = win

  local lines = {
    "",
    "",
    center_text("Loading prayer times...", cfg.width),
    "",
    center_text("Please wait...", cfg.width),
  }

  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
end

--- Show error message
---@param message string
function M.show_error(message)
  M.close()

  local cfg = config.get().ui
  local buf, win = create_float({ title = " ❌ Error " })

  state.buf = buf
  state.win = win

  local lines = {
    "",
    center_text("Failed to load prayer times", cfg.width),
    "",
    center_text(message, cfg.width),
    "",
    center_text("Press 'q' to close", cfg.width),
  }

  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)

  -- Highlight error
  local ns = vim.api.nvim_create_namespace("azkar_error")
  vim.api.nvim_buf_add_highlight(buf, ns, "ErrorMsg", 1, 0, -1)
end

--- Show prayer times
---@param data table API response data
function M.show_prayer_times(data)
  M.close()

  local cfg = config.get().ui
  local buf, win = create_float()

  state.buf = buf
  state.win = win

  local timings = data.timings
  local date = data.date
  local meta = data.meta

  local prayers = { "Fajr", "Sunrise", "Dhuhr", "Asr", "Maghrib", "Isha" }
  local next_prayer = get_next_prayer(timings)

  local lines = {}
  local highlights = {}

  -- Header with Hijri date
  table.insert(lines, "")
  local hijri = date.hijri
  local hijri_date = string.format("%s %s %s", hijri.day, hijri.month.en, hijri.year)
  table.insert(lines, center_text("📅 " .. hijri_date, cfg.width))
  table.insert(lines, center_text(hijri.month.ar .. " " .. hijri.year, cfg.width))
  table.insert(lines, "")

  -- Location info
  local location_str = meta.timezone or ""
  if meta.latitude and meta.longitude then
    location_str = string.format("📍 %s", meta.timezone or "")
  end
  table.insert(lines, center_text(location_str, cfg.width))
  table.insert(lines, "")
  table.insert(lines, center_text(string.rep("─", 30), cfg.width))
  table.insert(lines, "")

  -- Prayer times
  for _, prayer in ipairs(prayers) do
    local time = format_time(timings[prayer])
    local emoji = get_prayer_emoji(prayer)
    local arabic = get_prayer_arabic(prayer)

    local line = string.format("  %s  %-10s  %s  %s", emoji, prayer, time, arabic)
    local centered_line = center_text(line, cfg.width)

    local line_idx = #lines
    table.insert(lines, centered_line)

    -- Highlight next prayer
    if prayer == next_prayer then
      table.insert(highlights, { line = line_idx, hl = "DiagnosticInfo" })
    end
  end

  table.insert(lines, "")
  table.insert(lines, center_text(string.rep("─", 30), cfg.width))
  table.insert(lines, "")
  table.insert(lines, center_text("Next: " .. get_prayer_emoji(next_prayer) .. " " .. next_prayer, cfg.width))
  table.insert(lines, "")
  table.insert(lines, center_text("Press 'q' to close", cfg.width))

  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)

  -- Apply highlights
  local ns = vim.api.nvim_create_namespace("azkar_prayer")
  for _, hl in ipairs(highlights) do
    vim.api.nvim_buf_add_highlight(buf, ns, hl.hl, hl.line, 0, -1)
  end

  -- Header highlight
  vim.api.nvim_buf_add_highlight(buf, ns, "Title", 1, 0, -1)
  vim.api.nvim_buf_add_highlight(buf, ns, "Comment", 2, 0, -1)
end

return M
