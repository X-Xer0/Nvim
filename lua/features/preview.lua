-- Image and PDF preview using kitty's graphics protocol.
-- Uses image.nvim (one plugin). PDFs are rasterized with pdftoppm so Ghostscript
-- is not needed. Text previews stay in mini.files.
--
-- Usage:
--   :Preview [file]
--   <leader>up          current file
--   <C-p> in mini.files  image/PDF under cursor
--
-- PDF shows page 1 only.

vim.pack.add({ { src = 'https://github.com/3rd/image.nvim' } })

local M = {}
local configured = false
local image_mod = nil

local image_extensions = {
  png = true, jpg = true, jpeg = true, gif = true, webp = true,
  bmp = true, tiff = true, tif = true, avif = true, heic = true,
}

local function setup()
  if configured then
    return image_mod
  end
  local ok, mod = pcall(require, 'image')
  if not ok then
    vim.notify('image.nvim is not available', vim.log.levels.ERROR)
    return nil
  end
  local ok_setup, err = pcall(mod.setup, {
    backend = 'kitty',
    processor = 'magick_cli',
    integrations = {
      markdown = { enabled = false },
      asciidoc = { enabled = false },
      neorg = { enabled = false },
      rst = { enabled = false },
      typst = { enabled = false },
      html = { enabled = false },
      css = { enabled = false },
    },
    hijack_file_patterns = {},
    max_width_window_percentage = 100,
    max_height_window_percentage = 100,
  })
  configured = true
  if not ok_setup then
    vim.notify('image.nvim setup failed: ' .. tostring(err), vim.log.levels.WARN)
    return nil
  end
  image_mod = mod
  return mod
end

local function remove(path)
  if path and path ~= '' then
    pcall(os.remove, path)
  end
end

local function pdf_to_png(path)
  if vim.fn.executable('pdftoppm') ~= 1 then
    return nil, 'pdftoppm is missing (poppler)'
  end
  local prefix = vim.fn.tempname()
  local result = vim.system({
    'pdftoppm', '-png', '-f', '1', '-singlefile', '-r', '120', path, prefix,
  }):wait(30000)
  local png = prefix .. '.png'
  if result.code ~= 0 or vim.fn.filereadable(png) ~= 1 then
    remove(png)
    return nil, result.stderr ~= '' and result.stderr or 'could not rasterize PDF'
  end
  return png, nil
end

local function image_size(path)
  local out = vim.fn.systemlist({ 'identify', '-format', '%w %h', path })
  if vim.v.shell_error ~= 0 or not out[1] then
    return nil
  end
  local w, h = out[1]:match('^(%d+) (%d+)$')
  if not w then
    return nil
  end
  return { width = tonumber(w), height = tonumber(h) }
end

local function display(path, title, cleanup)
  local mod = setup()
  if not mod then
    remove(cleanup)
    return
  end

  -- Size the floating window to the image aspect ratio when possible.
  local max_w = math.max(20, math.floor(vim.o.columns * 0.80))
  local max_h = math.max(10, math.floor(vim.o.lines * 0.75))
  local width, height = max_w, max_h
  local dims = image_size(path)
  local term = require('image.utils.term').get_size()
  if dims and term then
    local ok_ratio, w, h = pcall(require('image.utils.math').adjust_to_aspect_ratio, term, dims.width, dims.height, max_w, max_h)
    if ok_ratio and w and h then
      width, height = math.max(10, w), math.max(6, h)
    end
  end
  width = math.min(width + 2, vim.o.columns - 4)
  height = math.min(height + 2, vim.o.lines - 4)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, { '' })
  vim.bo[buf].bufhidden = 'wipe'
  vim.bo[buf].modifiable = false
  vim.bo[buf].filetype = 'image_preview'

  local win = vim.api.nvim_open_win(buf, true, {
    relative = 'editor',
    width = width,
    height = height,
    row = math.max(0, math.floor((vim.o.lines - height) / 2) - 1),
    col = math.max(0, math.floor((vim.o.columns - width) / 2)),
    style = 'minimal',
    border = 'rounded',
    title = ' ' .. title .. ' ',
    title_pos = 'center',
  })

  vim.wo[win].wrap = false
  vim.wo[win].number = false
  vim.wo[win].relativenumber = false
  vim.wo[win].signcolumn = 'no'
  vim.wo[win].foldcolumn = '0'
  vim.wo[win].cursorline = false

  local ok_img, img = pcall(mod.from_file, path, {
    window = win,
    buffer = buf,
    x = 0,
    y = 0,
    width = width - 2,
    height = height - 2,
  })
  if not ok_img then
    vim.notify('Could not load preview: ' .. tostring(img), vim.log.levels.ERROR)
    pcall(vim.api.nvim_win_close, win, true)
    remove(cleanup)
    return
  end

  local ok_render, render_err = pcall(img.render, img)
  if not ok_render then
    vim.notify('Could not render preview: ' .. tostring(render_err), vim.log.levels.ERROR)
    pcall(img.clear, img)
    pcall(vim.api.nvim_win_close, win, true)
    remove(cleanup)
    return
  end

  local function close()
    pcall(img.clear, img)
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end
    remove(cleanup)
  end

  vim.keymap.set('n', 'q', close, { buffer = buf, desc = 'Close preview' })
  vim.keymap.set('n', '<Esc>', close, { buffer = buf, desc = 'Close preview' })
  vim.api.nvim_create_autocmd('WinClosed', {
    once = true,
    pattern = tostring(win),
    callback = function()
      remove(cleanup)
    end,
  })
end

function M.preview(path)
  path = vim.fn.fnamemodify(path or vim.api.nvim_buf_get_name(0), ':p')
  if path == '' or vim.fn.filereadable(path) ~= 1 then
    vim.notify('No readable file to preview', vim.log.levels.WARN)
    return
  end
  local ext = vim.fn.fnamemodify(path, ':e'):lower()
  local title = vim.fn.fnamemodify(path, ':t')

  if ext == 'pdf' then
    local png, err = pdf_to_png(path)
    if not png then
      vim.notify('PDF preview failed: ' .. tostring(err), vim.log.levels.ERROR)
      return
    end
    display(png, title .. ' (page 1)', png)
    return
  end

  if image_extensions[ext] then
    display(path, title, nil)
    return
  end

  vim.notify('Preview supports images and PDF. Text files already preview in the explorer.', vim.log.levels.INFO)
end

vim.api.nvim_create_user_command('Preview', function(args)
  M.preview(args.args ~= '' and args.args or nil)
end, {
  nargs = '?',
  desc = 'Preview image/PDF in a floating window',
  complete = 'file',
})

vim.keymap.set('n', '<leader>up', function()
  M.preview()
end, { desc = 'Preview image/PDF' })

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'minifiles',
  callback = function(ev)
    vim.keymap.set('n', '<C-p>', function()
      local entry = require('mini.files').get_fs_entry()
      if entry and entry.fs_type == 'file' then
        M.preview(entry.path)
      else
        vim.notify('Place the cursor on a file to preview it', vim.log.levels.INFO)
      end
    end, { buffer = ev.buf, desc = 'Preview image/PDF' })
  end,
})

return M
