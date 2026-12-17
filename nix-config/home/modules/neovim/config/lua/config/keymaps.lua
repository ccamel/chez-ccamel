-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
vim.keymap.set("t", "<Esc>", [[<C-\><C-n>]], { desc = "Exit terminal mode" })
vim.keymap.set("t", "jk", [[<C-\><C-n>]], { desc = "Exit terminal mode" })

-- Use :HerdrPreview or <leader>uH to open the saved file in Herdr Reader.
vim.api.nvim_create_user_command("HerdrPreview", function()
  local file = vim.api.nvim_buf_get_name(0)
  if vim.bo.buftype ~= "" then
    vim.notify("Herdr Reader requires a file buffer", vim.log.levels.ERROR)
    return
  end
  if file == "" or vim.bo.modified or vim.fn.filereadable(file) == 0 then
    vim.notify("Save the current file before opening it in Herdr Reader", vim.log.levels.WARN)
    return
  end
  local app = vim.fn.executable("herdr-app") == 1 and "herdr-app"
    or (vim.fn.has("wsl") == 1 and vim.fn.executable("herdr-app.exe") == 1 and "herdr-app.exe")
  if not app then
    vim.notify("herdr-app is not available on PATH", vim.log.levels.ERROR)
    return
  end

  local args =
    vim.json.encode({ direction = "right", mod = "reader", props = { file = vim.fn.fnamemodify(file, ":p") } })
  local ok, err = pcall(
    vim.system,
    { app, "do", "pane.split", args },
    { text = true },
    vim.schedule_wrap(function(result)
      if result.code ~= 0 then
        local detail = vim.trim(result.stderr or "")
        if detail == "" then
          detail = vim.trim(result.stdout or "")
        end
        vim.notify(
          ("herdr-app failed (exit %d)%s"):format(result.code, detail ~= "" and ": " .. detail or ""),
          vim.log.levels.ERROR
        )
      end
    end)
  )
  if not ok then
    vim.notify("Could not start herdr-app: " .. tostring(err), vim.log.levels.ERROR)
  end
end, { desc = "Open the saved file in Herdr Reader" })
vim.keymap.set("n", "<leader>uH", "<cmd>HerdrPreview<cr>", { desc = "Open file in Herdr Reader" })
