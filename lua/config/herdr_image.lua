local M = {}

function M.setup()
  if not vim.env.HC_TERMINAL_ID then
    return
  end

  local terminal = Snacks.image.terminal
  local size = terminal.size
  local env = terminal.env

  terminal.size = function()
    local dimensions = size()
    if dimensions.width > 0 and dimensions.height > 0 then
      return dimensions
    end

    -- Herdr can report PTY rows and columns without pixel dimensions.
    -- Use the same default cell size as Snacks' own fallback.
    return vim.tbl_extend("force", dimensions, {
      width = dimensions.columns * 9,
      height = dimensions.rows * 18,
      cell_width = 9,
      cell_height = 18,
      scale = 9 / 8,
    })
  end

  terminal.env = function()
    -- Herdr accepts Kitty image bytes; it doesn't read local file paths.
    return vim.tbl_extend("force", env(), { remote = true })
  end
end

return M
