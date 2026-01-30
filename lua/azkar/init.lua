-- azkar.nvim - Islamic reminders for Neovim
-- https://github.com/JOSA-OpenLab/azkar.nvim

local M = {}

local config = require("azkar.config")
local ui = require("azkar.ui")
local api = require("azkar.api")

--- Setup the plugin with user configuration
---@param opts table|nil User configuration options
function M.setup(opts)
  config.setup(opts)

  -- Create user commands
  vim.api.nvim_create_user_command("Azkar", function()
    M.toggle()
  end, { desc = "Toggle Azkar prayer times popup" })

  vim.api.nvim_create_user_command("AzkarSetLocation", function()
    M.set_location()
  end, { desc = "Set location for prayer times" })

  -- Setup keymaps
  local keymaps = config.get().keymaps
  if keymaps.toggle then
    vim.keymap.set("n", keymaps.toggle, function()
      M.toggle()
    end, { desc = "Toggle prayer times", silent = true })
  end

  if keymaps.setup_location then
    vim.keymap.set("n", keymaps.setup_location, function()
      M.set_location()
    end, { desc = "Setup prayer times location", silent = true })
  end
end

--- Toggle the prayer times popup
function M.toggle()
  if ui.is_open() then
    ui.close()
  else
    M.show()
  end
end

--- Show prayer times popup
function M.show()
  local cfg = config.get()

  -- Check if location is configured
  if not cfg.location.city and not cfg.location.latitude then
    M.set_location()
    return
  end

  ui.show_loading()

  api.get_prayer_times(function(data, err)
    if err then
      ui.show_error(err)
      return
    end
    ui.show_prayer_times(data)
  end)
end

--- Close the popup
function M.close()
  ui.close()
end

--- Set location interactively
function M.set_location()
  local location = require("azkar.location")
  location.prompt(function(loc)
    if loc then
      config.update_location(loc)
      vim.notify("📍 Location set to: " .. (loc.city or loc.latitude .. ", " .. loc.longitude), vim.log.levels.INFO)
      -- Show prayer times after setting location
      M.show()
    end
  end)
end

--- Get current configuration
---@return table
function M.get_config()
  return config.get()
end

return M
