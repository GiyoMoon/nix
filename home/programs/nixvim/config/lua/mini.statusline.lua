local statusline = require('mini.statusline')

statusline.active = function()
  local mode, mode_hl = statusline.section_mode({ trunc_width = 120 })
  local git = statusline.section_git({ trunc_width = 75 })
  local diagnostics = statusline.section_diagnostics({ trunc_width = 75 })
  local filename = statusline.section_filename()
  local fileinfo = statusline.section_fileinfo({ trunc_width = 120 })
  local search = statusline.section_searchcount({ trunc_width = 75 })
  local selection = statusline.section_selection()

  return statusline.combine_groups({
    { hl = mode_hl, strings = { mode } },
    { hl = 'MiniStatuslineDevinfo', strings = { git, diagnostics } },
    '%<', -- Mark general truncate point
    { hl = 'MiniStatuslineFilename', strings = { filename } },
    '%=', -- End left alignment
    { hl = 'MiniStatuslineFileinfo', strings = { fileinfo } },
    { hl = mode_hl, strings = { search, selection } },
  })
end

statusline.inactive = function()
  local filename = statusline.section_filename()

  return statusline.combine_groups({
    { hl = 'MiniStatuslineFilename', strings = { filename } },
  })
end

statusline.section_filename = function()
  return '%t%m'
end

statusline.section_fileinfo = function(args)
  local filetype = vim.bo.filetype
  if (filetype == '') or vim.bo.buftype ~= '' then
    return ''
  end
  local file_name, file_ext = vim.fn.expand('%:t'), vim.fn.expand('%:e')

  local devicons = require('nvim-web-devicons')
  local icon = devicons.get_icon(file_name, file_ext, { default = true })
  if icon ~= '' then
    filetype = string.format('%s %s', icon, filetype)
  end

  if statusline.is_truncated(args.trunc_width) then
    return filetype
  end
  return filetype
end

statusline.section_selection = function()
  local mode = vim.fn.mode()
  if mode ~= 'v' and mode ~= 'V' and mode ~= '\22' then
    return ''
  end

  local start_pos, end_pos = vim.fn.getpos('v'), vim.fn.getpos('.')
  local lines = math.abs(end_pos[2] - start_pos[2]) + 1

  if mode == 'V' then
    return string.format('%dL', lines)
  end

  if mode == '\22' then
    local cols = math.abs(vim.fn.virtcol('.') - vim.fn.virtcol('v')) + 1
    return string.format('%dL×%dC', lines, cols)
  end

  local region = vim.fn.getregion(start_pos, end_pos, { type = mode })
  local chars = #region - 1
  for _, line in ipairs(region) do
    chars = chars + vim.fn.strchars(line)
  end

  if lines > 1 then
    return string.format('%dC %dL', chars, lines)
  end
  return string.format('%dC', chars)
end
