local trouble = require("trouble")

local short = { "one", "two" }
local full = { "one", "two", "three", "four", "five", "six", "seven", "eight value", "nine" }

local function check_jump(lines, on_enter, expected)
  local buf = vim.api.nvim_create_buf(true, false)
  vim.api.nvim_buf_set_name(buf, vim.fn.tempname() .. ".lua")
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  if on_enter then
    vim.api.nvim_create_autocmd("BufWinEnter", {
      buffer = buf,
      once = true,
      callback = function()
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, on_enter)
      end,
    })
  end
  local previous = vim.fn.getqflist()
  vim.fn.setqflist({}, "r", { items = { { bufnr = buf, lnum = 8, col = 7, text = "result" } } })

  local ok, err = pcall(function()
    trouble.open({ mode = "qflist", focus = false, auto_preview = false })
    assert(vim.wait(1000, function()
      return trouble.is_open("qflist")
    end))
    trouble.first({ mode = "qflist", jump = true, focus = false })
    assert(vim.wait(1000, function()
      return vim.api.nvim_get_current_buf() == buf and vim.deep_equal(vim.api.nvim_win_get_cursor(0), expected)
    end))
  end)

  trouble.close("qflist")
  vim.fn.setqflist(previous, "r")
  vim.api.nvim_buf_delete(buf, { force = true })
  assert(ok, err)
end

describe("Jumping to a result", function()
  it("uses the last line when the target buffer has shortened", function()
    check_jump(short, nil, { 2, 2 })
  end)

  it("uses the original result position when the target grows on entry", function()
    check_jump(short, full, { 8, 6 })
  end)

  it("uses the last line when the target shortens on entry", function()
    check_jump(full, short, { 2, 2 })
  end)
end)
