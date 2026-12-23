-- VS Code-style include/exclude for live grep (`<leader>sg`, `<leader>sG`, `<leader>/`):
--
--  1. type your search pattern (e.g. `myFunc`)
--  2. press <C-g> (or <C-space>)  -> prompt becomes  "myFunc" --iglob
--  3. type globs directly in the prompt, one per <C-g> press:
--       *.go          include: only Go files
--       !*_test.go    exclude: ignore Go test files
--     e.g. <C-g> *.go <C-g> !*_test.go  =>  "myFunc" --iglob *.go --iglob !*_test.go
--  4. results/preview now show only Go files containing the pattern, ignoring *_test.go
--
-- Works for any glob: !*_spec.ts, *.yaml, !**/mocks/**, ...
local function glob_action()
  return function(prompt_bufnr)
    local action_state = require("telescope.actions.state")
    local picker = action_state.get_current_picker(prompt_bufnr)
    local prompt = vim.trim(picker:_get_prompt())
    -- don't stack another --iglob while one is still being typed
    if prompt:find("%-%-iglob%s*$") then
      return
    end
    -- quote the search pattern so rg receives it as a single argument
    if prompt ~= "" and prompt:sub(1, 1) ~= '"' then
      prompt = '"' .. prompt:gsub('"', '\\"') .. '"'
    end
    picker:set_prompt(prompt .. " --iglob ")
  end
end

return {
  "nvim-telescope/telescope.nvim",
  dependencies = {
    -- live_grep with prompt-controlled rg arguments (--iglob etc.)
    { "nvim-telescope/telescope-live-grep-args.nvim", version = "^1.0.0" },
  },
  -- replace the grep keymaps with the live_grep_args picker
  -- (drop-in replacement: it reuses `vimgrep_arguments` and `file_ignore_patterns` below)
  keys = {
    {
      "<leader>/",
      function()
        require("telescope").extensions.live_grep_args.live_grep_args({ cwd = LazyVim.root() })
      end,
      desc = "Grep (Root Dir)",
    },
    {
      "<leader>sg",
      function()
        require("telescope").extensions.live_grep_args.live_grep_args({ cwd = LazyVim.root() })
      end,
      desc = "Grep (Root Dir)",
    },
    {
      "<leader>sG",
      function()
        require("telescope").extensions.live_grep_args.live_grep_args({})
      end,
      desc = "Grep (cwd)",
    },
  },
  opts = {
    defaults = {
      file_ignore_patterns = {
        "AGENTS%.md",
        "CLAUDE%.md",
        "DE%.md",
        "Cargo%.lock",
      },
      vimgrep_arguments = {
        "rg",
        "--color=never",
        "--no-heading",
        "--with-filename",
        "--line-number",
        "--column",
        "--smart-case",
        "--glob",
        "!**/AGENTS.md",
        "--glob",
        "!**/CLAUDE.md",
        "--glob",
        "!**/Cargo.lock",
      },
    },
    extensions = {
      live_grep_args = {
        auto_quoting = true,
        mappings = {
          i = {
            ["<C-g>"] = glob_action(),
            ["<C-space>"] = glob_action(),
          },
        },
      },
    },
  },
}
