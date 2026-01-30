# azkar.nvim

A Neovim plugin for Islamic reminders, starting with prayer times powered by the [Al-Adhan API](https://aladhan.com/prayer-times-api).

![Neovim](https://img.shields.io/badge/NeoVim-%2357A143.svg?&style=for-the-badge&logo=neovim&logoColor=white)
![Lua](https://img.shields.io/badge/lua-%232C2D72.svg?style=for-the-badge&logo=lua&logoColor=white)

## Features

- Display daily prayer times in a beautiful centered popup
- Location-based prayer times (by city or coordinates)
- Shows current Hijri date
- Highlights the next upcoming prayer
- Customizable UI and calculation methods

## Installation

### Using [lazy.nvim](https://github.com/folke/lazy.nvim)

```lua
{
  "JOSA-OpenLab/azkar.nvim",
  dependencies = {
    "nvim-lua/plenary.nvim",
  },
  config = function()
    require("azkar").setup({
      -- Your configuration here
    })
  end,
}
```

### Using [packer.nvim](https://github.com/wbthomason/packer.nvim)

```lua
use {
  "JOSA-OpenLab/azkar.nvim",
  requires = { "nvim-lua/plenary.nvim" },
  config = function()
    require("azkar").setup()
  end
}
```

## Configuration

```lua
require("azkar").setup({
  -- Location settings
  location = {
    city = "Amman",           -- Your city name
    country = "Jordan",       -- Your country
    -- OR use coordinates for more accuracy:
    -- latitude = 31.9454,
    -- longitude = 35.9284,
  },

  -- Calculation method (see below for options)
  method = 4, -- Umm Al-Qura University, Makkah

  -- UI settings
  ui = {
    width = 50,               -- Popup width
    height = 15,              -- Popup height
    border = "rounded",       -- Border style: "none", "single", "double", "rounded", "solid", "shadow"
    title = " Prayer Times ",
  },

  -- Keymaps
  keymaps = {
    toggle = "<leader>pt",    -- Toggle prayer times popup
    setup_location = "<leader>pl", -- Setup location
  },
})
```

### Calculation Methods

| Method | Description |
|--------|-------------|
| 0 | Shia Ithna-Ansari |
| 1 | University of Islamic Sciences, Karachi |
| 2 | Islamic Society of North America |
| 3 | Muslim World League |
| 4 | Umm Al-Qura University, Makkah |
| 5 | Egyptian General Authority of Survey |
| 7 | Institute of Geophysics, University of Tehran |
| 8 | Gulf Region |
| 9 | Kuwait |
| 10 | Qatar |
| 11 | Majlis Ugama Islam Singapura, Singapore |
| 12 | Union Organization Islamic de France |
| 13 | Diyanet İşleri Başkanlığı, Turkey |
| 14 | Spiritual Administration of Muslims of Russia |

## Usage

### Commands

- `:Azkar` - Toggle the prayer times popup
- `:AzkarSetLocation` - Set your location interactively

### Keymaps (default)

- `<leader>pt` - Toggle prayer times popup
- `<leader>pl` - Setup location

## Roadmap

- [x] Prayer times display
- [ ] Azkar (morning/evening remembrances)
- [ ] Quran verses
- [ ] Islamic calendar events
- [ ] Prayer time notifications
- [ ] Qibla direction

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

MIT License - see [LICENSE](LICENSE) for details.

## Credits

- [Al-Adhan API](https://aladhan.com/) for providing the prayer times data
- [Islamic Network](https://islamic.network/) for maintaining the API
