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

describe("Filetype filter", function()
  it("handles items whose buffer has been deleted", function()
    local Item = require("trouble.item")
    local buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].filetype = "lua"
    local item = Item.new({ source = "diagnostics", buf = buf, filename = "deleted.lua", pos = { 1, 0 } })
    vim.api.nvim_buf_delete(buf, { force = true })
    local ctx = { opts = {}, main = nil }

    assert.is_true(Filter.is(item, { ft = "lua" }, ctx))
    assert.is_true(Filter.is(item, { ["not"] = { ft = { "tex", "lazy" } } }, ctx))
    assert.is_false(Filter.is({ buf = buf, filename = "deleted.lua" }, { ft = "lua" }, ctx))
  end)
end)
