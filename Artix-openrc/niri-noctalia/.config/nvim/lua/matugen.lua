 local M = {}

function M.setup()
  require('base16-colorscheme').setup({
    base00 = '#0f1419',
    base01 = '#1c2026',
    base02 = '#262a31',
    base03 = '#8a919e',
    base04 = '#bfc7d5',
    base05 = '#dfe2eb',
    base06 = '#dfe2eb',
    base07 = '#dfe2eb',
    base08 = '#ffb4ab',
    base09 = '#ebb2ff',
    base0A = '#a9c9f4',
    base0B = '#a0c9ff',
    base0C = '#ebb2ff',
    base0D = '#a0c9ff',
    base0E = '#a9c9f4',
    base0F = '#d2e4ff',
  })

  local hi = function(group, opts)
    vim.api.nvim_set_hl(0, group, opts)
  end

  hi('TelescopeNormal',         { fg = '#dfe2eb',          bg = '#0f1419' })
  hi('TelescopeBorder',         { fg = '#8a919e',             bg = '#0f1419' })
  hi('TelescopePromptNormal',   { fg = '#dfe2eb',          bg = '#0f1419' })
  hi('TelescopePromptBorder',   { fg = '#8a919e',             bg = '#0f1419' })
  hi('TelescopePromptPrefix',   { fg = '#a0c9ff',             bg = '#0f1419' })
  hi('TelescopePromptCounter',  { fg = '#bfc7d5',  bg = '#0f1419' })
  hi('TelescopePromptTitle',    { fg = '#0f1419',             bg = '#a0c9ff' })
  hi('TelescopePreviewTitle',   { fg = '#0f1419',             bg = '#a9c9f4' })
  hi('TelescopeResultsTitle',   { fg = '#0f1419',             bg = '#ebb2ff' })
  hi('TelescopeSelection',      { fg = '#dfe2eb',          bg = '#262a31' })
  hi('TelescopeSelectionCaret', { fg = '#a0c9ff',             bg = '#262a31' })
  hi('TelescopeMatching',       { fg = '#a0c9ff',             bold = true })
end

-- Register a signal handler for SIGUSR1 (matugen updates).
-- The handler re-requires this module, which re-runs the code below, so the
-- previous handle is stopped first; otherwise handlers double on every signal.
if _G.__matugen_signal then
  _G.__matugen_signal:stop()
  _G.__matugen_signal:close()
end

local signal = vim.uv.new_signal()
_G.__matugen_signal = signal
signal:start(
  'sigusr1',
  vim.schedule_wrap(function()
    package.loaded['matugen'] = nil
    require('matugen').setup()
  end)
)

return M
