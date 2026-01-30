-- azkar.nvim location module for setting user location

local M = {}

--- Prompt user for location input
---@param callback function Callback function(location)
function M.prompt(callback)
  vim.ui.select({ "By City Name", "By Coordinates" }, {
    prompt = "🌍 How would you like to set your location?",
  }, function(choice)
    if not choice then
      callback(nil)
      return
    end

    if choice == "By City Name" then
      M.prompt_city(callback)
    else
      M.prompt_coordinates(callback)
    end
  end)
end

--- Prompt for city name
---@param callback function
function M.prompt_city(callback)
  vim.ui.input({
    prompt = "🏙️ Enter your city name: ",
  }, function(city)
    if not city or city == "" then
      vim.notify("City name is required", vim.log.levels.WARN)
      callback(nil)
      return
    end

    vim.ui.input({
      prompt = "🌍 Enter your country name: ",
    }, function(country)
      if not country or country == "" then
        vim.notify("Country name is required", vim.log.levels.WARN)
        callback(nil)
        return
      end

      callback({
        city = city,
        country = country,
        latitude = nil,
        longitude = nil,
      })
    end)
  end)
end

--- Prompt for coordinates
---@param callback function
function M.prompt_coordinates(callback)
  vim.ui.input({
    prompt = "📍 Enter latitude (e.g., 31.9454): ",
  }, function(lat)
    if not lat or lat == "" then
      vim.notify("Latitude is required", vim.log.levels.WARN)
      callback(nil)
      return
    end

    local latitude = tonumber(lat)
    if not latitude then
      vim.notify("Invalid latitude format", vim.log.levels.ERROR)
      callback(nil)
      return
    end

    vim.ui.input({
      prompt = "📍 Enter longitude (e.g., 35.9284): ",
    }, function(lon)
      if not lon or lon == "" then
        vim.notify("Longitude is required", vim.log.levels.WARN)
        callback(nil)
        return
      end

      local longitude = tonumber(lon)
      if not longitude then
        vim.notify("Invalid longitude format", vim.log.levels.ERROR)
        callback(nil)
        return
      end

      callback({
        city = nil,
        country = nil,
        latitude = latitude,
        longitude = longitude,
      })
    end)
  end)
end

--- Common locations for quick selection
---@return table
function M.get_common_locations()
  return {
    { city = "Makkah", country = "Saudi Arabia", lat = 21.4225, lon = 39.8262 },
    { city = "Madinah", country = "Saudi Arabia", lat = 24.5247, lon = 39.5692 },
    { city = "Jerusalem", country = "Palestine", lat = 31.7683, lon = 35.2137 },
    { city = "Amman", country = "Jordan", lat = 31.9454, lon = 35.9284 },
    { city = "Cairo", country = "Egypt", lat = 30.0444, lon = 31.2357 },
    { city = "Dubai", country = "UAE", lat = 25.2048, lon = 55.2708 },
    { city = "Istanbul", country = "Turkey", lat = 41.0082, lon = 28.9784 },
    { city = "Kuala Lumpur", country = "Malaysia", lat = 3.1390, lon = 101.6869 },
    { city = "Jakarta", country = "Indonesia", lat = -6.2088, lon = 106.8456 },
    { city = "London", country = "UK", lat = 51.5074, lon = -0.1278 },
    { city = "New York", country = "USA", lat = 40.7128, lon = -74.0060 },
    { city = "Toronto", country = "Canada", lat = 43.6532, lon = -79.3832 },
  }
end

--- Prompt with common locations
---@param callback function
function M.prompt_common(callback)
  local locations = M.get_common_locations()
  local choices = {}

  for _, loc in ipairs(locations) do
    table.insert(choices, loc.city .. ", " .. loc.country)
  end

  table.insert(choices, "🔧 Custom Location...")

  vim.ui.select(choices, {
    prompt = "🌍 Select your location:",
  }, function(choice, idx)
    if not choice then
      callback(nil)
      return
    end

    if choice == "🔧 Custom Location..." then
      M.prompt(callback)
      return
    end

    local loc = locations[idx]
    callback({
      city = loc.city,
      country = loc.country,
      latitude = loc.lat,
      longitude = loc.lon,
    })
  end)
end

return M
