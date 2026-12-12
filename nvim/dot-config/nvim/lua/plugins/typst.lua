return {
  "chomosuke/typst-preview.nvim",
  ft = "typst",
  version = "1.*",
  opts = {
    -- debug = true,
    dependencies_bin = {
      tinymist = "tinymist",
    },
  }, -- lazy.nvim will implicitly calls `setup {}`
  config = function()
    vim.api.nvim_create_user_command("OpenPdf", function()
      local filepath = vim.api.nvim_buf_get_name(0)

      if filepath:match "%.typ$" then
        local pdf_path = filepath:gsub("%.typ$", ".pdf")

        vim.system { "open", pdf_path }
      end
    end, {})
  end,
  cmd = { "OpenPdf" },
}
