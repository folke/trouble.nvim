local Filter = require("trouble.filter")

describe("Current buffer filter", function()
  it("matches only the main buffer by filename or buffer ID", function()
    local buf = vim.api.nvim_get_current_buf()
    local ctx = { opts = {}, main = { buf = buf, filename = "main.lua" } }
    local filter = { buf = 0 }

    assert.is_true(Filter.is({ filename = "main.lua" }, filter, ctx))
    assert.is_true(Filter.is({ buf = buf, filename = "other.lua" }, filter, ctx))
    assert.is_false(Filter.is({ filename = "other.lua" }, filter, ctx))
  end)
end)
