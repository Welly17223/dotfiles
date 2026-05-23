return {
  {
    "mfussenegger/nvim-lint",
    -- ft = { "yaml", "yaml.ansible" },
    event = "VeryLazy",
    config = function()
      local lint = require "lint"
      lint.linters_by_ft = {
        -- yaml = { "ansible_lint" },
        ansible = { "ansible_lint" },
        c = { "cppcheck", "clangtidy" },
        cpp = { "cppcheck", "clangtidy" },
      }

      vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost", "TextChanged", "InsertLeave" }, {
        callback = function()
          -- try_lint without arguments runs the linters defined in `linters_by_ft`
          -- for the current filetype
          lint.try_lint()

          -- You can call `try_lint` with a linter name or a list of names to always
          -- run specific linters, independent of the `linters_by_ft` configuration
          -- lint.try_lint("cspell")
        end,
      })
    end,
  },
  {
    "rshkarin/mason-nvim-lint",
    dependencies = { "williamboman/mason.nvim", "mfussenegger/nvim-lint" },
    config = function()
      require("mason-nvim-lint").setup {
        ensure_installed = { "ansible-lint" },
      }
    end,
  },
}
