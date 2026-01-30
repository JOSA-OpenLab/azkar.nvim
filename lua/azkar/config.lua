-- azkar.nvim configuration module

local M = {}

---@class AzkarLocation
---@field city string|nil City name
---@field country string|nil Country name
---@field latitude number|nil Latitude coordinate
---@field longitude number|nil Longitude coordinate

---@class AzkarUI
---@field width number Popup width
---@field height number Popup height
---@field border string Border style
---@field title string Popup title

---@class AzkarKeymaps
---@field toggle string|nil Keymap to toggle popup
---@field setup_location string|nil Keymap to setup location

---@class AzkarConfig
---@field location AzkarLocation
---@field method number Calculation method
---@field ui AzkarUI
---@field keymaps AzkarKeymaps

---@type AzkarConfig
local defaults = {
  location = {
    city = nil,
    country = nil,
    latitude = nil,
    longitude = nil,
  },
  method = 4, -- Umm Al-Qura University, Makkah
  ui = {
    width = 50,
    height = 16,
    border = "rounded",
    title = " 🕌 Prayer Times ",
  },
  keymaps = {
    toggle = "<leader>pt",
    setup_location = "<leader>pl",
  },
}

---@type AzkarConfig
local current_config = vim.deepcopy(defaults)

--- Setup configuration with user options
---@param opts table|nil
function M.setup(opts)
  current_config = vim.tbl_deep_extend("force", vim.deepcopy(defaults), opts or {})
end

--- Get current configuration
---@return AzkarConfig
function M.get()
  return current_config
end

--- Update location in configuration
---@param location AzkarLocation
function M.update_location(location)
  current_config.location = vim.tbl_deep_extend("force", current_config.location, location)
end

--- Get default configuration
---@return AzkarConfig
function M.defaults()
  return vim.deepcopy(defaults)
end

return M
