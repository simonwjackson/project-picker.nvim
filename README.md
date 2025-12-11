# project-picker.nvim

A Neovim project picker with tmux session integration. Quickly switch between projects, with each project getting its own tmux session.

## Features

- Fast project discovery using `fd`
- Supports both standard git repos and bare git worktrees
- Creates/switches tmux sessions per project
- Caches project list for instant access
- Shows active sessions with visual indicators
- Sorts by: current session → active sessions (by last used) → alphabetical

## Requirements

- Neovim >= 0.10
- [snacks.nvim](https://github.com/folke/snacks.nvim) (for the picker UI)
- `fd` (for fast project discovery)
- `tmux` (for session management)
- Must be running inside tmux

## Installation

### With nixvim (flake input)

```nix
# flake.nix
{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    nixvim.url = "github:nix-community/nixvim";
    project-picker-nvim = {
      url = "github:simonwjackson/project-picker.nvim";
      flake = false;
    };
  };
}

# In your nixvim config:
{ pkgs, inputs, ... }:
{
  extraPlugins = [
    (pkgs.vimUtils.buildVimPlugin {
      pname = "project-picker.nvim";
      version = "0.1.0";
      src = inputs.project-picker-nvim;
    })
  ];

  extraPackages = [ pkgs.fd pkgs.tmux ];

  extraConfigLua = ''
    require("project-picker").setup({
      directories = { "~/code", "~/projects" },
      max_depth = 5,
      nvim_cmd = "nvim",
      cache_ttl = 300,
    })
  '';

  keymaps = [
    {
      key = "<leader>p";
      action.__raw = "function() require('project-picker').pick() end";
      options.desc = "Open project picker";
    }
  ];
}
```

### With lazy.nvim

```lua
{
  "simonwjackson/project-picker.nvim",
  dependencies = { "folke/snacks.nvim" },
  keys = {
    { "<leader>p", function() require("project-picker").pick() end, desc = "Projects" },
  },
  opts = {
    directories = { "~/code", "~/projects" },
    max_depth = 5,
    nvim_cmd = "nvim",
    cache_ttl = 300,
  },
}
```

## Configuration

```lua
require("project-picker").setup({
  -- Root directories to search for projects
  directories = { "~/projects", "~/code" },

  -- Maximum depth to search (for fd)
  max_depth = 5,

  -- Command to start nvim in new sessions (nil to disable)
  nvim_cmd = "nvim",

  -- Cache TTL in seconds (0 to disable caching)
  cache_ttl = 300,
})
```

## Usage

| Keybind | Action |
|---------|--------|
| `<leader>p` | Open project picker |
| `<C-r>` (in picker) | Force refresh project list |

### API

```lua
-- Open the picker
require("project-picker").pick()

-- Open with force refresh
require("project-picker").pick({ refresh = true })

-- Force refresh the cache
require("project-picker").refresh()

-- Clear the cache
require("project-picker").clear_cache()
```

## How It Works

1. **Discovery**: Uses `fd` to find `.git` (standard repos) and `.bare` (bare worktree repos) directories
2. **Worktrees**: For bare repos, parses `git worktree list` to get all worktrees as separate projects
3. **Display**: Shows projects as `"project-name [branch]"`
4. **Sessions**: Each project maps to a unique tmux session name
5. **Switching**: Creates new session if needed, then switches to it

## Project Types

### Standard Git Repos
```
~/code/myproject/
└── .git/
```
Displayed as: `myproject [main]`

### Bare Git Worktrees
```
~/code/myproject/
├── .bare/
├── main/
├── develop/
└── feature-foo/
```
Each worktree is a separate project:
- `myproject [main]`
- `myproject [develop]`
- `myproject [feature-foo]`

## License

MIT
