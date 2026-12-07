-- ============================================================================
-- init.lua — Config Neovim (0.12+) — migrada de CoC.nvim a LSP 100% nativo
-- Este directorio es un repo git: en una máquina nueva,
--   git clone <repo> "$env:LOCALAPPDATA\nvim"
-- (Linux/macOS: git clone <repo> ~/.config/nvim)
-- ============================================================================

-- ---------------------------------------------------------------------------
-- Overrides por máquina (opcional, NO versionado: ver .gitignore)
-- Ej.: vim.g.python3_host_prog = 'D:/Python/python.exe'
-- ---------------------------------------------------------------------------
local local_cfg = vim.fn.stdpath('config') .. '/local.lua'
if vim.fn.filereadable(local_cfg) == 1 then
  dofile(local_cfg)
end

-- Python provider: primera opción que exista en esta máquina
if vim.g.python3_host_prog == nil then
  local py_candidates = {
    'C:\\Users\\Cesar\\AppData\\Local\\Programs\\Python\\Python310\\python.exe', -- Windows actual
    'python', -- lo que haya en PATH
  }
  for _, py in ipairs(py_candidates) do
    if vim.fn.executable(py) == 1 then
      vim.g.python3_host_prog = py
      break
    end
  end
end

-- ---------------------------------------------------------------------------
-- PowerShell como shell interno de Nvim (:!, :make, :terminal, <space>t)
-- ---------------------------------------------------------------------------
if vim.fn.has('win32') == 1 then
  vim.opt.shell = 'powershell.exe'
  vim.opt.shellcmdflag = '-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command'
  vim.opt.shellquote = ''
  vim.opt.shellxquote = ''
  vim.opt.shellredir = '2>&1 | Out-File -Encoding UTF8 %s'
  vim.opt.shellpipe = '2>&1 | Out-File -Encoding UTF8 %s; exit $LastExitCode'
end

-- ---------------------------------------------------------------------------
-- Bootstrap de vim-plug (auto-instalación en máquinas nuevas)
-- ---------------------------------------------------------------------------
local plug_path = vim.fn.stdpath('data') .. '/site/autoload/plug.vim'
if vim.fn.filereadable(plug_path) == 0 then
  local ok = pcall(function()
    vim.fn.system({ 'curl', '-fLo', plug_path, '--create-dirs',
      'https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim' })
  end)
  if not ok or vim.v.shell_error ~= 0 then
    -- Fallback para Windows sin curl.exe
    vim.fn.system({
      'powershell', '-NoProfile', '-Command',
      ('iwr -UseBasicParsing -Uri "https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim" -OutFile "%s"'):format(plug_path),
    })
  end
end

-- ---------------------------------------------------------------------------
-- Plugins (vim-plug, mismo gestor que ya tenías)

-- ---------------------------------------------------------------------------
-- Plugins (vim-plug, mismo gestor que ya tenías)
-- Eliminados: coc.nvim, gocode, YCM-Generator, vim-lsp-cxx-highlight,
--             ultisnips, python-syntax (todo reemplazado por lo nativo)
-- ---------------------------------------------------------------------------
local plug = vim.fn['plug#']
vim.call('plug#begin', vim.fn.stdpath('data') .. '/plugged')
plug('jaredgorski/spacecamp')            -- colorscheme (también existe en colors/)
plug('jiangmiao/auto-pairs')
plug('vim-airline/vim-airline')
plug('scrooloose/nerdtree', { on = 'NERDTreeToggle' })
plug('tpope/vim-fireplace')              -- Clojure
plug('junegunn/vim-easy-align')
plug('fatih/vim-go')                     -- tooling Go (complementa gopls)
plug('neovim/nvim-lspconfig')            -- catálogo de definiciones de servers
plug('rafamadriz/friendly-snippets')     -- snippets para :Snip (ver abajo)
plug('nvim-treesitter/nvim-treesitter', { branch = 'main', ['do'] = ':TSUpdate' })
plug('nvim-treesitter/nvim-treesitter-textobjects', { branch = 'main' })
vim.call('plug#end')

-- Primera ejecución en una máquina nueva: instalar lo que falte y recargar
local missing_plugins = {}
for _, spec in pairs(vim.g.plugs or {}) do
  if vim.fn.isdirectory(spec.dir) == 0 then
    missing_plugins[#missing_plugins + 1] = vim.fn.fnamemodify(spec.dir, ':t')
  end
end
if #missing_plugins > 0 then
  vim.notify('Instalando plugins faltantes: ' .. table.concat(missing_plugins, ', '))
  vim.cmd('PlugInstall --sync')
  vim.cmd('source $MYVIMRC')
end

-- ---------------------------------------------------------------------------
-- tree-sitter: resaltado por árbol de sintaxis real (requiere tree-sitter-cli
-- y un compilador de C en PATH; los parsers se compilan localmente).
-- ---------------------------------------------------------------------------
local ok_ts, ts = pcall(require, 'nvim-treesitter')
if ok_ts then
  -- Parsers de los lenguajes de uso diario (no-op si ya están instalados)
  ts.install({
    'c', 'cpp', 'go', 'python', 'typescript', 'javascript', 'json', 'html',
    'css', 'vim', 'vimdoc', 'lua', 'markdown', 'markdown_inline', 'clojure',
    'powershell',
  })

  -- Activar el resaltado nativo de Nvim; si no hay parser para el filetype,
  -- queda el resaltado por regex como fallback.
  vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('treesitter-highlight', { clear = true }),
    callback = function(args)
      if pcall(vim.treesitter.start, args.buf) then
        vim.bo[args.buf].syntax = '' -- evitar doble resaltado (treesitter + regex)
      end
    end,
  })
end

-- Text objects por símbolo con tree-sitter (restaura if/af/ic/ac de CoC,
-- con selección estructural precisa).
local ok_to, ts_select = pcall(require, 'nvim-treesitter-textobjects.select')
if ok_to then
  local to_opts = { silent = true }
  vim.keymap.set({ 'x', 'o' }, 'if', function() ts_select.select_textobject('@function.inner', 'textobjects') end, to_opts)
  vim.keymap.set({ 'x', 'o' }, 'af', function() ts_select.select_textobject('@function.outer', 'textobjects') end, to_opts)
  vim.keymap.set({ 'x', 'o' }, 'ic', function() ts_select.select_textobject('@class.inner', 'textobjects') end, to_opts)
  vim.keymap.set({ 'x', 'o' }, 'ac', function() ts_select.select_textobject('@class.outer', 'textobjects') end, to_opts)
end

-- ---------------------------------------------------------------------------
-- Opciones básicas (equivalente a tu init.vim)
-- ---------------------------------------------------------------------------
vim.opt.number = true
vim.opt.numberwidth = 2                 -- columna de números compacta (default 4)
vim.opt.hidden = true
vim.opt.backup = false
vim.opt.writebackup = false
vim.opt.updatetime = 300
vim.opt.signcolumn = 'number'           -- signcolumn integrada en la columna de números
vim.opt.shortmess:append('c')           -- no saturar la pum con mensajes
vim.opt.cmdheight = 1
vim.opt.completeopt = 'menuone,noselect,popup'  -- necesario para el completado nativo LSP

-- Folding vía LSP cuando el server lo soporta (sustituye :Fold de CoC)
vim.opt.foldmethod = 'expr'
vim.opt.foldexpr = 'v:lua.vim.lsp.foldexpr()'
vim.opt.foldenable = false              -- no plegar todo al abrir (mismo efecto que antes)

vim.cmd('syntax enable')
vim.cmd('colorscheme spacecamp')

-- ---------------------------------------------------------------------------
-- Columna de números: más contraste gutter/fondo vs dígitos.
-- spacecamp usa #6B6B6B sobre #262626; aquí los dígitos suben a #B0B0B0
-- (y la línea del cursor a blanco en negrita). Se reaplica tras cada
-- :colorscheme para que ningún tema lo pise.
-- ---------------------------------------------------------------------------
local function style_gutter()
  vim.api.nvim_set_hl(0, 'LineNr', { fg = '#B0B0B0', bg = '#262626' })
  vim.api.nvim_set_hl(0, 'LineNrAbove', { link = 'LineNr' })
  vim.api.nvim_set_hl(0, 'LineNrBelow', { link = 'LineNr' })
  vim.api.nvim_set_hl(0, 'CursorLineNr', { fg = '#FFFFFF', bg = '#3E3D32', bold = true })
  vim.api.nvim_set_hl(0, 'SignColumn', { fg = '#B0B0B0', bg = '#262626' })
end
style_gutter()
vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('gutter-contrast', { clear = true }),
  callback = style_gutter,
})

-- Config de auto-pairs que tenías
vim.g.AutoPairs = { ['('] = ')', ['['] = ']', ['{'] = '}', ["'"] = "'", ['"'] = '"', ['```'] = '```', ['`'] = '`' }

-- easy-align
vim.keymap.set('x', 'ga', '<Plug>(EasyAlign)')
vim.keymap.set('n', 'ga', '<Plug>(EasyAlign)')

-- ---------------------------------------------------------------------------
-- LSP nativo: habilitar servers (se conectan solo al abrir un buffer del ft)
-- Si un server no está instalado, Nvim simplemente lo ignora sin errores.
-- ---------------------------------------------------------------------------
local servers = {
  'clangd',      -- C/C++   → winget install LLVM.LLVM  (o ya viene con Visual Studio)
  'gopls',       -- Go      → go install golang.org/x/tools/gopls@latest
  'pyright',     -- Python  → pip install pyright
  'ts_ls',       -- TS/JS   → npm i -g typescript typescript-language-server
  'jsonls',      -- JSON    → npm i -g vscode-langservers-extracted
  'html',        -- HTML    → npm i -g vscode-langservers-extracted
  'cssls',       -- CSS     → npm i -g vscode-langservers-extracted
  'vimls',       -- Vimscript → npm i -g vim-language-server
  'powershell_es', -- PowerShell (bundle en nvim-data/lsp; ver README)
  -- 'clojure_lsp', -- Clojure → instalar de https://clojure-lsp.io y descomentar
}
vim.lsp.enable(servers)

-- PowerShell LSP (PowerShellEditorServices de Microsoft)
-- Instalación: descargar el zip de
--   https://github.com/PowerShell/PowerShellEditorServices/releases
-- y extraerlo en stdpath('data')/lsp → queda /lsp/PowerShellEditorServices/...
-- (bundle_path apunta al PADRE del módulo: lspconfig añade
--  'PowerShellEditorServices/Start-EditorServices.ps1' a la ruta)
local pses_path = vim.fn.stdpath('data') .. '/lsp'
if vim.fn.isdirectory(pses_path .. '/PowerShellEditorServices') == 1 then
  vim.lsp.config('powershell_es', {
    bundle_path = pses_path,
    shell = 'powershell.exe', -- lspconfig usa 'pwsh' por defecto (no instalado aquí)
    -- lspconfig declara solo {'ps1'}, pero el filetype real de Nvim es 'powershell'
    filetypes = { 'powershell', 'ps1' },
  })
end

-- Ajustes para eliminar warnings de :checkhealth vim.lsp
-- (lspconfig declara filetypes que Nvim no tiene definidos y nunca ocurren)
vim.lsp.config('clangd', {
  filetypes = { 'c', 'cpp', 'objc', 'objcpp', 'cuda' },
})
vim.lsp.config('gopls', {
  filetypes = { 'go', 'gomod', 'gowork' },
})

-- ---------------------------------------------------------------------------
-- Comportamiento al adjuntar un LSP: completado nativo + atajos estilo CoC
-- ---------------------------------------------------------------------------
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
  callback = function(args)
    local buf = args.buf
    local client = assert(vim.lsp.get_client_by_id(args.data.client_id))

    -- Completado nativo con auto-trigger (sustituye a CoC)
    if client:supports_method('textDocument/completion', buf) then
      vim.lsp.completion.enable(true, client.id, buf, { autotrigger = true })
    end

    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = buf, silent = true, desc = 'LSP: ' .. desc })
    end

    -- GoTo (mismos atajos que CoC)
    map('n', 'gd', vim.lsp.buf.definition, 'ir a definición')
    map('n', 'gy', vim.lsp.buf.type_definition, 'ir a definición de tipo')
    map('n', 'gi', vim.lsp.buf.implementation, 'ir a implementación')
    map('n', 'gr', vim.lsp.buf.references, 'referencias')

    -- Documentación (K)
    map('n', 'K', vim.lsp.buf.hover, 'documentación')

    -- Diagnósticos (antes [g / ]g)
    map('n', '[g', function() vim.diagnostic.jump({ count = -1, float = true }) end, 'diagnóstico anterior')
    map('n', ']g', function() vim.diagnostic.jump({ count = 1, float = true }) end, 'diagnóstico siguiente')

    -- Renombrar / formatear / code actions
    map('n', '<leader>rn', vim.lsp.buf.rename, 'renombrar símbolo')
    map({ 'n', 'x' }, '<leader>f', function() vim.lsp.buf.format({ async = true }) end, 'formatear')
    map({ 'n', 'x' }, '<leader>a', vim.lsp.buf.code_action, 'code action')

    -- Listas (antes <space>a/o/s de CocList)
    map('n', '<space>a', vim.diagnostic.setloclist, 'lista de diagnósticos')
    map('n', '<space>o', vim.lsp.buf.document_symbol, 'outline del documento')
    map('n', '<space>s', vim.lsp.buf.workspace_symbol, 'símbolos del workspace')

    -- Trigger manual de completado (antes <c-space> coc#refresh)
    map('i', '<C-Space>', vim.lsp.completion.get, 'forzar completado')

    -- Resaltar el símbolo bajo el cursor (antes CursorHold + CocAction highlight)
    if client:supports_method('textDocument/documentHighlight', buf) then
      local hl_group = vim.api.nvim_create_augroup('lsp-doc-highlight', { clear = false })
      vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
        group = hl_group,
        buffer = buf,
        callback = vim.lsp.buf.document_highlight,
      })
      vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
        group = hl_group,
        buffer = buf,
        callback = vim.lsp.buf.clear_references,
      })
      vim.api.nvim_create_autocmd('LspDetach', {
        group = hl_group,
        buffer = buf,
        callback = function() vim.lsp.buf.clear_references() end,
      })
    end
  end,
})

-- Diagnósticos con el mismo estilo que CoC
vim.diagnostic.config({
  virtual_text = true,
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
})

-- ---------------------------------------------------------------------------
-- Comandos que tenías con CoC
-- ---------------------------------------------------------------------------
-- :Format — formatear el buffer (antes CocActionAsync('format'))
vim.api.nvim_create_user_command('Format', function()
  vim.lsp.buf.format({ async = true })
end, { desc = 'Formatear buffer' })

-- :OR — organizar imports (antes editor.action.organizeImport)
vim.api.nvim_create_user_command('OR', function()
  vim.lsp.buf.code_action({
    context = { only = { 'source.organizeImports' } },
    apply = true,
  })
end, { desc = 'Organizar imports' })

-- :Fold de CoC ya no hace falta: foldmethod=expr usa vim.lsp.foldexpr()

-- ---------------------------------------------------------------------------
-- Terminal nativa (antes coc-terminal: <space>t / <space>tt / <space>pp)
-- La terminal abre en un split INFERIOR que ejecuta powershell.exe
-- (ver vim.opt.shell arriba).
-- ---------------------------------------------------------------------------
local function terminal_toggle()
  if vim.bo.buftype == 'terminal' then
    vim.cmd('quit')                    -- oculta la terminal (toggle)
  else
    local h = math.max(8, math.floor(vim.o.lines * 0.3))
    vim.cmd('botright ' .. h .. 'split | terminal')  -- franja inferior, ancho completo
  end
end

local function terminal_destroy()
  for _, b in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
    if vim.bo[b.bufnr].buftype == 'terminal' then
      vim.api.nvim_buf_delete(b.bufnr, { force = true })
    end
  end
end

local function python_run_file()
  vim.cmd('write')
  vim.cmd(('belowright split | terminal powershell -NoLogo -NoProfile -Command "python \'%s\'"'):format(vim.fn.expand('%:p')))
end

vim.keymap.set('n', '<space>t', terminal_toggle, { desc = 'Terminal toggle (split abajo)' })
vim.keymap.set('n', '<space>tt', terminal_destroy, { desc = 'Destruir terminales' })
vim.keymap.set('n', '<space>pp', python_run_file, { desc = 'Ejecutar archivo Python' })

-- Al escribir "exit" dentro de la terminal: si el proceso terminó limpio,
-- cerrar automáticamente la ventana y limpiar el buffer (sin la pantalla
-- "[Process exited 0]"). Si terminó con error, la ventana se queda abierta
-- para poder inspeccionar el motivo.
vim.api.nvim_create_autocmd('TermClose', {
  group = vim.api.nvim_create_augroup('terminal-autoclose', { clear = true }),
  callback = function(args)
    if vim.v.event.status == 0 then
      vim.schedule(function()
        -- cerrar la ventana que muestra este buffer (si hay otras ventanas)
        local win = vim.fn.bufwinid(args.buf)
        if win ~= -1 and #vim.api.nvim_tabpage_list_wins(0) > 1 then
          vim.api.nvim_win_close(win, false)
        end
        -- y eliminar el buffer terminal del listado
        pcall(vim.api.nvim_buf_delete, args.buf, { force = true })
      end)
    end
  end,
})

-- ---------------------------------------------------------------------------
-- Explorador de archivos (antes coc-explorer <space>w → netrw nativo)
-- Abre/cierra un split IZQUIERDO con netrw (toggle); el código queda siempre
-- a la derecha.
--
-- Enter sobre un archivo: netrw NO se cierra y NO reemplaza el archivo actual.
-- En su lugar se divide la ventana del editor en dos mitades verticales y el
-- archivo elegido se abre en la nueva ventana (queda mitad y mitad):
--
--   ┌──────────┬───────────────┬───────────────┐
--   │          │  archivo actual│  archivo nuevo│
--   │  netrw   ├───────────────┴───────────────┤
--   │          │         tercer archivo        │
--   └──────────┴───────────────────────────────┘
--
-- Si netrw se abrió ocupando todo Neovim (sin editor previo), el panel se
-- reduce al 20% del ancho y el 80% restante se reparte entre los archivos
-- (proporcionalmente a cuántos haya abiertos).
-- Las carpetas se navegan normalmente dentro del panel de netrw.
-- NERDTree sigue disponible con :NERDTreeToggle.
-- ---------------------------------------------------------------------------
-- browse_split=0 → netrw respeta g:netrw_chgwin, que fijamos en el mapeo de
-- <CR> de abajo (con 4 abría en la ventana anterior, sobrescribiendo el buffer).
vim.g.netrw_browse_split = 0

-- true cuando netrw se abrió ocupando toda la ventana (sin editor previo):
-- en ese caso el panel se reduce al 20% y el resto se reparte entre archivos.
local netrw_full_mode = false
local netrw_width_saved = 38

local function netrw_is_open(win)
  return vim.bo[vim.api.nvim_win_get_buf(win)].filetype == 'netrw'
end

-- Buffer temporal de Neovim al arrancar sin archivo: no cuenta como editor.
local function is_scratch(buf)
  return vim.api.nvim_buf_get_name(buf) == ''
    and not vim.bo[buf].modified
    and vim.api.nvim_buf_line_count(buf) == 1
    and (vim.fn.getbufline(buf, 1)[1] or '') == ''
end

local function other_windows(netrw_win)
  local files, scratch = {}, {}
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if win ~= netrw_win and not netrw_is_open(win) then
      local buf = vim.api.nvim_win_get_buf(win)
      if vim.bo[buf].buftype == '' and not is_scratch(buf) then
        files[#files + 1] = win
      elseif is_scratch(buf) then
        scratch[#scratch + 1] = win
      end
    end
  end
  return files, scratch
end

-- Ventana del editor donde estamos trabajando: la ventana alternativa ('#')
-- si no es netrw; si no, la última con un buffer de archivo normal.
local function editor_win(netrw_win, files)
  local alt = vim.fn.winnr('#')
  if alt and alt > 0 then
    local id = vim.fn.win_getid(alt)
    local buf = vim.api.nvim_win_get_buf(id)
    if id ~= netrw_win and not netrw_is_open(id) and not is_scratch(buf) then return id end
  end
  return files[#files]
end

local function netrw_open_in_split()
  local netrw_win = vim.api.nvim_get_current_win()
  local entry = vim.fn.getline('.')
  local files, scratch = other_windows(netrw_win)
  if #files == 0 and #scratch == 0 then netrw_full_mode = true end
  netrw_width_saved = vim.api.nvim_win_get_width(netrw_win)

  -- Directorios, '../' y el banner: navegación normal, sin crear splits.
  if entry == '' or entry:match('^"') or entry:match('/$') or entry == '..' then
    vim.g.netrw_chgwin = -1

  elseif #files >= 2 then
    -- Tercer archivo en adelante: reconstruimos el árbol de ventanas para
    -- dejar hasta 2 archivos arriba y el nuevo abajo, con netrw a la izquierda
    -- ocupando toda la altura (un :split normal desde el 2º archivo sólo
    -- dividiría ese archivo, no toda la fila).
    local by_row, row_nums = {}, {}
    for _, win in ipairs(files) do
      local row = vim.api.nvim_win_get_position(win)[1]
      if not by_row[row] then by_row[row] = {}; row_nums[#row_nums + 1] = row end
      by_row[row][#by_row[row] + 1] = vim.api.nvim_win_get_buf(win)
    end
    table.sort(row_nums)

    local top_bufs, bottom_bufs = {}, {}
    if row_nums[1] then
      local first = by_row[row_nums[1]]
      for i = math.max(1, #first - 1), #first do top_bufs[#top_bufs + 1] = first[i] end
    end
    if row_nums[2] then
      local last = by_row[row_nums[#row_nums]]
      bottom_bufs[1] = last[#last]
    end

    for _, win in ipairs(files) do vim.api.nvim_win_close(win, true) end

    vim.api.nvim_set_current_win(netrw_win)
    vim.cmd('rightbelow vsplit')               -- columna derecha, toda la altura
    local top_win = vim.api.nvim_get_current_win()
    vim.cmd('rightbelow split')                -- fila de arriba / fila de abajo
    local bottom_win = vim.api.nvim_get_current_win()

    vim.api.nvim_set_current_win(top_win)
    if top_bufs[1] then vim.api.nvim_win_set_buf(top_win, top_bufs[1]) end
    if top_bufs[2] then
      vim.cmd('rightbelow vsplit')
      vim.api.nvim_win_set_buf(vim.api.nvim_get_current_win(), top_bufs[2])
    end

    vim.api.nvim_set_current_win(bottom_win)
    if bottom_bufs[1] then
      vim.api.nvim_win_set_buf(bottom_win, bottom_bufs[1])
      vim.cmd('rightbelow vsplit')
    end
    vim.g.netrw_chgwin = vim.api.nvim_win_get_number(vim.api.nvim_get_current_win())
    vim.api.nvim_set_current_win(netrw_win)

  else
    local target = editor_win(netrw_win, files)
    if target then
      -- Primer/segundo archivo: dividir la ventana del editor en dos columnas.
      vim.api.nvim_set_current_win(target)
      vim.cmd('rightbelow vsplit')
      vim.g.netrw_chgwin = vim.api.nvim_win_get_number(vim.api.nvim_get_current_win())
    elseif scratch[1] then
      -- Ventana vacía del arranque: reutilizarla en vez de crear otro split.
      vim.g.netrw_chgwin = vim.api.nvim_win_get_number(scratch[1])
    else
      -- netrw ocupaba todo: dividir el propio panel para no perderlo.
      vim.cmd('rightbelow vsplit')
      vim.g.netrw_chgwin = vim.api.nvim_win_get_number(vim.api.nvim_get_current_win())
    end
    -- Volver a netrw: <Plug> lee el archivo bajo el cursor de esta ventana.
    vim.api.nvim_set_current_win(netrw_win)
  end
end

-- El mapeo de <CR> ejecuta primero esta función y, a continuación, la acción
-- normal de netrw sobre el archivo bajo el cursor (sin feedkeys anidados).
_G.NetrwPrepareSplit = netrw_open_in_split

-- netrw llama a este hook justo después de editar el archivo: ajustamos el
-- ancho del panel y repartimos el resto entre las ventanas de archivo, por filas.
vim.g.Netrw_funcref = function()
  local wins = vim.api.nvim_tabpage_list_wins(0)
  local netrw_win, files = nil, {}
  for _, win in ipairs(wins) do
    if netrw_is_open(win) then
      netrw_win = win
    else
      files[#files + 1] = win
    end
  end
  if #files == 0 or not netrw_win then return end

  vim.api.nvim_win_set_width(netrw_win, netrw_full_mode
    and math.max(1, math.floor(vim.o.columns * 0.2))  -- 20% / 80%
    or netrw_width_saved)                              -- ancho elegido (38 por defecto)
  local netrw_width = vim.api.nvim_win_get_width(netrw_win)
  local right_width = math.max(1, vim.o.columns - netrw_width - 1)

  local by_row, row_nums = {}, {}
  for _, win in ipairs(files) do
    local row = vim.api.nvim_win_get_position(win)[1]
    if not by_row[row] then by_row[row] = {}; row_nums[#row_nums + 1] = row end
    by_row[row][#by_row[row] + 1] = win
  end
  for _, row in ipairs(row_nums) do
    local group = by_row[row]
    local each = math.max(1, math.floor((right_width - (#group - 1)) / #group))
    for _, win in ipairs(group) do vim.api.nvim_win_set_width(win, each) end
  end
end

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'netrw',
  callback = function()
    -- El RHS contiene <Plug>NetrwLocalBrowseCheck, así que el hasmapto() de
    -- netrw no sobrescribe este <CR>. Con remap se encadena la acción nativa.
    vim.keymap.set('n', '<CR>', ':lua NetrwPrepareSplit()<CR><Plug>NetrwLocalBrowseCheck', {
      buffer = true, silent = true, remap = true,
      desc = 'netrw: abrir archivo junto al editor',
    })
  end,
})

local function explorer_toggle()
  netrw_full_mode = false
  -- Si ya hay un netrw abierto en algún split de esta pestaña, ciérralo
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if netrw_is_open(win) then
      vim.api.nvim_win_close(win, false)
      return
    end
  end
  -- Split vertical a la izquierda, altura completa, con el explorador
  vim.cmd('topleft vsplit')
  vim.api.nvim_win_set_width(0, 38)
  vim.cmd('Explore')
  -- Que 'equalalways' (activo por defecto) no cambie el ancho del panel al
  -- abrir archivos en splits: los dos archivos se reparten el resto al 50%.
  vim.wo.winfixwidth = true
end

vim.keymap.set('n', '<space>w', explorer_toggle, { desc = 'Explorador toggle (split izquierdo)' })

-- ---------------------------------------------------------------------------
-- Snippets nativos con friendly-snippets (sustituye a UltiSnips)
-- Uso: <Tab> acepta items del pum; :Snip lista/expande snippets del filetype.
-- Los snippets que llegan dentro de las sugerencias del LSP se expanden
-- automáticamente al aceptarlas (nativo, sin UltiSnips ni Python externo).
-- ---------------------------------------------------------------------------
local snippet_cache = {}

local function snippets_for(ft)
  if snippet_cache[ft] ~= nil then return snippet_cache[ft] end
  local result = {}
  local file = vim.fn.stdpath('data') .. '/plugged/friendly-snippets/snippets/' .. ft .. '.json'
  if vim.fn.filereadable(file) == 1 then
    local ok, data = pcall(vim.json.decode, table.concat(vim.fn.readfile(file), '\n'))
    if ok then
      for _, entry in pairs(data) do
        local list = entry
        -- friendly-snippets a veces agrupa snippets en sub-tablas
        if type(entry) == 'table' and entry.body == nil and entry.prefix == nil then
          list = {}
          for _, item in pairs(entry) do
            if type(item) == 'table' then list[#list + 1] = item end
          end
        end
        if type(list) == 'table' then
          for _, s in ipairs(list) do
            if type(s) == 'table' and s.prefix ~= nil then result[s.prefix] = s.body end
          end
        end
      end
    end
  end
  snippet_cache[ft] = result
  return result
end

vim.api.nvim_create_user_command('Snip', function(o)
  local ft = vim.bo.filetype
  if ft == '' then return vim.notify('Sin filetype: no hay snippets', vim.log.levels.WARN) end
  local snips = snippets_for(ft)
  local name = o.args
  if name == '' then
    local names = vim.tbl_keys(snips)
    if #names == 0 then return vim.notify('Sin snippets para "' .. ft .. '"', vim.log.levels.WARN) end
    table.sort(names)
    local idx = vim.fn.inputlist(vim.tbl_map(function(n) return n end, names))
    if idx < 1 or idx > #names then return end
    name = names[idx]
  end
  local body = snips[name]
  if not body then return vim.notify('Snippet "' .. name .. '" no encontrado', vim.log.levels.WARN) end
  if type(body) == 'table' then body = table.concat(body, '\n') end
  vim.snippet.expand(body)
end, {
  nargs = '?',
  desc = 'Expandir snippet de friendly-snippets',
  complete = function() return vim.tbl_keys(snippets_for(vim.bo.filetype)) end,
})

-- Navegación en la pum nativa: Tab/S-Tab, y CR acepta.
-- NOTA: se usan expresiones en string (no funciones Lua) para que auto-pairs
-- pueda inspeccionar el mapeo de <CR> con maparg().
vim.keymap.set('i', '<Tab>', 'pumvisible() ? "<C-n>" : "<Tab>"', { expr = true })
vim.keymap.set('i', '<S-Tab>', 'pumvisible() ? "<C-p>" : "<C-h>"', { expr = true })
-- CR: si la pum está visible, acepta el item seleccionado (equivale a coc#_select_confirm)
vim.keymap.set('i', '<CR>', 'pumvisible() ? "<C-y>" : "<C-g>u<CR>"', { expr = true })
