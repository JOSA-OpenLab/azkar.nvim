-- azkar.nvim API module for Al-Adhan prayer times

local M = {}

local config = require("azkar.config")

local BASE_URL = "https://api.aladhan.com/v1"

--- Make HTTP request using curl
---@param url string URL to fetch
---@param callback function Callback function(data, err)
local function http_get(url, callback)
  local Job = require("plenary.job")

  Job:new({
    command = "curl",
    args = { "-s", "-L", url },
    on_exit = function(j, return_val)
      vim.schedule(function()
        if return_val ~= 0 then
          callback(nil, "Failed to fetch data from API")
          return
        end

        local result = table.concat(j:result(), "\n")
        local ok, data = pcall(vim.json.decode, result)

        if not ok then
          callback(nil, "Failed to parse API response")
          return
        end

        if data.code ~= 200 then
          callback(nil, data.status or "API error")
          return
        end

        callback(data.data, nil)
      end)
    end,
  }):start()
end

--- Build URL for prayer times API
---@param cfg AzkarConfig
---@return string
local function build_url(cfg)
  local date = os.date("%d-%m-%Y")
  local method = cfg.method or 4

  if cfg.location.latitude and cfg.location.longitude then
    return string.format(
      "%s/timings/%s?latitude=%s&longitude=%s&method=%d",
      BASE_URL,
      date,
      cfg.location.latitude,
      cfg.location.longitude,
      method
    )
  elseif cfg.location.city then
    local city = vim.uri_encode(cfg.location.city)
    local country = cfg.location.country and vim.uri_encode(cfg.location.country) or ""
    return string.format(
      "%s/timingsByCity/%s?city=%s&country=%s&method=%d",
      BASE_URL,
      date,
      city,
      country,
      method
    )
  else
    return nil
  end
end

--- Get prayer times from API
---@param callback function Callback function(data, err)
function M.get_prayer_times(callback)
  local cfg = config.get()
  local url = build_url(cfg)

  if not url then
    callback(nil, "Location not configured. Please set your location first.")
    return
  end

  http_get(url, callback)
end

--- Get available calculation methods
---@return table
function M.get_methods()
  return {
    { id = 0, name = "Shia Ithna-Ansari" },
    { id = 1, name = "University of Islamic Sciences, Karachi" },
    { id = 2, name = "Islamic Society of North America" },
    { id = 3, name = "Muslim World League" },
    { id = 4, name = "Umm Al-Qura University, Makkah" },
    { id = 5, name = "Egyptian General Authority of Survey" },
    { id = 7, name = "Institute of Geophysics, University of Tehran" },
    { id = 8, name = "Gulf Region" },
    { id = 9, name = "Kuwait" },
    { id = 10, name = "Qatar" },
    { id = 11, name = "Majlis Ugama Islam Singapura, Singapore" },
    { id = 12, name = "Union Organization Islamic de France" },
    { id = 13, name = "Diyanet İşleri Başkanlığı, Turkey" },
    { id = 14, name = "Spiritual Administration of Muslims of Russia" },
  }
end

return M
