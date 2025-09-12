-- lua/lsp_auto_hover.lua
-- Global diagnostic auto-hover for built-in LSP.
-- Shows diagnostics under cursor on CursorHold/CursorHoldI for any LSP-attached buffer.

local M = {}

local function open_diag_float(bufnr)
  local pos = vim.api.nvim_win_get_cursor(0)
  local key = string.format('%d:%d:%d', bufnr, pos[1], pos[2])

  if vim.b._lsp_auto_diag_last_pos == key then
    return
  end
  vim.b._lsp_auto_diag_last_pos = key

  -- Let open_float decide whether to show based on scope='cursor'.
  pcall(vim.diagnostic.open_float, nil, {
    focus = false,
    scope = 'cursor',
    border = 'rounded',
    source = 'if_many',
  })
end

function M.setup(opts)
  if vim.g._lsp_auto_hover_setup_done then return end
  opts = opts or {}

  -- Configure diagnostic float style globally (non-invasive).
  local ok, diagnostic = pcall(require, 'vim.diagnostic')
  if ok then
    vim.diagnostic.config(vim.tbl_deep_extend('force', {
      float = { border = 'rounded', source = 'if_many' },
      severity_sort = true,
    }, opts.diagnostic_config or {}))
  end

  -- Set faster CursorHold if user didn't override.
  local updatetime = opts.updatetime or vim.g.lsp_auto_hover_updatetime or 250
  if type(vim.o.updatetime) ~= 'number' or vim.o.updatetime > updatetime then
    vim.o.updatetime = updatetime
  end

  local aug = vim.api.nvim_create_augroup('LspAutoDiagHover', {})

  -- Register per-buffer CursorHold handlers when LSP attaches
  vim.api.nvim_create_autocmd('LspAttach', {
    group = aug,
    callback = function(args)
      local bufnr = args.buf
      -- Buffer-local autocmds
      vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
        group = aug,
        buffer = bufnr,
        callback = function()
          open_diag_float(bufnr)
        end,
      })
    end,
  })

  vim.g._lsp_auto_hover_setup_done = true
end

return M

