# Neovim Configuration (0.12+) — Documentation

**File documented:** `init.lua` — migrated from CoC.nvim to **100% native LSP** (`vim.lsp`).  
**Repository:** `git clone <repo> $env:LOCALAPPDATA\nvim` (Windows) / `~/.config/nvim` (Linux/macOS)  
**Remote:** `https://github.com/CesarB794/nvim-configuration.git`

---

## Why this document exists

This config used to be a copy-paste collage from GitHub READMEs around CoC.nvim — hard to maintain and hard to understand after not touching it for a while.  
This file is written so that **future-me** can open it, read it once, and understand:

1. What plugins are installed and what each one does.
2. Which language servers are active and how to install them.
3. What options are set and why.
4. What custom commands and keymaps exist.
5. How this replaces the old CoC.nvim setup.

Everything is in English (commands, plugin names, options, and messages are English anyway) so there is no split version to get out of sync.

---

## Quick overview

Personal Neovim 0.12+ config for Windows (PowerShell) that replaces CoC.nvim with Neovim's native LSP.

- **Plugin manager:** `vim-plug` (auto-installs on a new machine via `curl` or PowerShell `iwr`).
- **Highlighting:** `tree-sitter` for real syntax trees + `tree-sitter-textobjects` for `if/af/ic/ac`.
- **Language servers:** `clangd`, `gopls`, `pyright`, `ts_ls`, `jsonls`, `html`, `cssls`, `vimls`, `powershell_es`. They start only when you open a buffer of their language.
- **No resident Node.js.** Snippets come from `friendly-snippets` via `vim.snippet.expand` (no UltiSnips, no Python external dependency).

---

## Environment & requirements

| Item | Detail |
|------|--------|
| Neovim | `0.12+` (uses `vim.lsp.enable`, `vim.lsp.config`, `vim.snippet.expand`) |
| OS | Windows (PowerShell as internal shell) |
| Plugin manager | `vim-plug` |
| Internal shell | `powershell.exe` (`RemoteSigned`, UTF-8 redirection) |
| Python provider | First existing among `...\Python310\python.exe` and `python` on PATH |
| Compilers | `tree-sitter-cli` + a C compiler (LLVM) to compile parsers locally |
| Per-machine overrides | `local.lua` (not versioned, optional — see `.gitignore`) |

---

## Installed plugins (vim-plug)

Managed inside `plug#begin(...) / plug#end()`.  
Plugins live in `stdpath('data')/plugged`.

| Plugin | Purpose | Load | Notes |
|--------|---------|------|-------|
| `jaredgorski/spacecamp` | Dark colorscheme (also in `colors/spacecamp.vim`) | Startup | `colorscheme spacecamp`; gutter contrast reapplied after every theme |
| `jiangmiao/auto-pairs` | Auto-pairs `()[]{}"\`'` | Startup | `g:AutoPairs` customized (includes ``` ``` ``` and `` ` ``) |
| `vim-airline/vim-airline` | Statusline | Startup | |
| `scrooloose/nerdtree` | File explorer | On demand (`NERDTreeToggle`) | `:NERDTreeToggle`; netrw is the main explorer (`<space>w`) |
| `tpope/vim-fireplace` | Clojure REPL | Startup | |
| `junegunn/vim-easy-align` | Text alignment | Startup | `ga` in normal and visual mode |
| `fatih/vim-go` | Go tooling | Startup | Complements `gopls` |
| `neovim/nvim-lspconfig` | Catalog of LSP server definitions | Startup | `vim.lsp.enable(servers)` + `vim.lsp.config(...)` |
| `rafamadriz/friendly-snippets` | JSON snippets per filetype | Startup | Used by the `:Snip` command |
| `nvim-treesitter/nvim-treesitter` | Real syntax-tree highlighting | Startup + `:TSUpdate` | Parsers installed on new machines |
| `nvim-treesitter/nvim-treesitter-textobjects` | Structural textobjects `if/af/ic/ac` | Startup | Replaces CoC textobjects with precise selection |

### Removed from the CoC → native migration

`coc.nvim`, `gocode`, `YCM-Generator`, `vim-lsp-cxx-highlight`, `ultisnips`, `python-syntax`.  
Their functionality is now covered by native LSP, `vim.snippet.expand`, tree-sitter, and `fatih/vim-go`.

---

## Tree-sitter parsers (installed on startup)

`c`, `cpp`, `go`, `python`, `typescript`, `javascript`, `json`, `html`, `css`, `vim`, `vimdoc`, `lua`, `markdown`, `markdown_inline`, `clojure`, `powershell`.

Requires `tree-sitter-cli` and a C compiler on `PATH`. If a parser is missing for a filetype, regex highlighting is used as fallback.

---

## Native LSP servers

Activated with `vim.lsp.enable(servers)`. They connect automatically when you open a buffer of their filetype.

| Server | Language | Suggested installation |
|--------|----------|------------------------|
| `clangd` | C/C++ | `winget install LLVM.LLVM` (add `LLVM\bin` to PATH) or Visual Studio |
| `gopls` | Go | `go install golang.org/x/tools/gopls@latest` |
| `pyright` | Python | `pip install pyright` |
| `ts_ls` | TypeScript/JavaScript | `npm i -g typescript typescript-language-server` |
| `jsonls` | JSON | `npm i -g vscode-langservers-extracted` |
| `html` | HTML | `npm i -g vscode-langservers-extracted` |
| `cssls` | CSS | `npm i -g vscode-langservers-extracted` |
| `vimls` | Vimscript | `npm i -g vim-language-server` |
| `powershell_es` | PowerShell | Extract `PowerShellEditorServices.zip` into `stdpath('data')/lsp` |
| `clojure_lsp` | Clojure | Commented out; install from https://clojure-lsp.io and uncomment |

### Per-server config (`vim.lsp.config`)

- **`clangd`**: `filetypes = {'c','cpp','objc','objcpp','cuda'}` — avoids `:checkhealth` warnings.
- **`gopls`**: `filetypes = {'go','gomod','gowork'}`.
- **`powershell_es`**: `bundle_path = stdpath('data')/lsp`, `shell = 'powershell.exe'`, `filetypes = {'powershell','ps1'}`.

Verify with `:checkhealth vim.lsp`.

---

## Neovim options (`vim.opt`)

| Option | Value | Effect |
|--------|-------|--------|
| `number` | `true` | Line numbers |
| `numberwidth` | `2` | Compact line-number column (default is 4) |
| `hidden` | `true` | Keep modified buffers without saving |
| `backup` / `writebackup` | `false` | No backup files |
| `updatetime` | `300` | ms for events like `CursorHold` |
| `signcolumn` | `number` | Sign column merged into the number column |
| `shortmess` | `+= 'c'` | Don't clutter the popup with messages |
| `cmdheight` | `1` | Command-line height |
| `completeopt` | `menuone,noselect,popup` | Required for native LSP completion |
| `foldmethod` | `expr` | Expression-based folding |
| `foldexpr` | `v:lua.vim.lsp.foldexpr()` | Folding via LSP (replaces CoC `:Fold`) |
| `foldenable` | `false` | Don't fold everything on open |

Appearance: `syntax enable` + `colorscheme spacecamp`.

### Gutter contrast (`style_gutter`)

Reapplied after every `:colorscheme` through the `ColorScheme` autocommand (group `gutter-contrast`), so no theme can overwrite it:

- `LineNr`: `#B0B0B0` on `#262626`
- `CursorLineNr`: `#FFFFFF` bold on `#3E3D32`
- `SignColumn`: `#B0B0B0` on `#262626`
- `LineNrAbove` / `LineNrBelow`: linked to `LineNr`

---

## User commands (`:command`)

| Command | Action | Replaces |
|---------|--------|----------|
| `:Format` | `vim.lsp.buf.format({async = true})` — format current buffer | `CocAction('format')` |
| `:OR` | Code action `source.organizeImports` applied (`apply = true`) | `editor.action.organizeImport` |
| `:Snip [name]` | Expand a `friendly-snippets` snippet for the current filetype. Without a name, opens `inputlist` to choose | UltiSnips / native snippets |
| `:NERDTreeToggle` | (plugin) Show/hide the NERDTree explorer | `coc-explorer` |

---

## Keymaps

### Normal mode — LSP (created on `LspAttach`, buffer-local)

| Key | Action | Description |
|-----|--------|-------------|
| `gd` | `vim.lsp.buf.definition` | Go to definition |
| `gy` | `vim.lsp.buf.type_definition` | Go to type definition |
| `gi` | `vim.lsp.buf.implementation` | Go to implementation |
| `gr` | `vim.lsp.buf.references` | References |
| `K` | `vim.lsp.buf.hover` | Documentation |
| `[g` | `vim.diagnostic.jump({count = -1, float = true})` | Previous diagnostic |
| `]g` | `vim.diagnostic.jump({count = 1, float = true})` | Next diagnostic |
| `<leader>rn` | `vim.lsp.buf.rename` | Rename symbol |
| `<leader>f` | `vim.lsp.buf.format({async = true})` | Format |
| `<leader>a` | `vim.lsp.buf.code_action` | Code action |
| `<space>a` | `vim.diagnostic.setloclist` | Diagnostic list |
| `<space>o` | `vim.lsp.buf.document_symbol` | Document outline |
| `<space>s` | `vim.lsp.buf.workspace_symbol` | Workspace symbols |

### Normal mode — utilities and terminal

| Key | Action | Description |
|-----|--------|-------------|
| `<space>t` | `terminal_toggle()` | Toggle terminal (bottom split, ~30% height) |
| `<space>tt` | `terminal_destroy()` | Close all terminal buffers |
| `<space>pp` | `python_run_file()` | Save and run the current Python file in a terminal |
| `<space>w` | `explorer_toggle()` | Toggle netrw explorer (left split, 38 columns). `<CR>` on a file opens it in a new vertical split next to the current file (50/50), keeping netrw open; the 3rd file opens in a horizontal split below the two upper ones; `<CR>` on a directory navigates inside netrw |
| — | netrw full-screen | If netrw was opened occupying all of Neovim, it shrinks to 20% and the remaining 80% is shared proportionally among the open file windows |
| `ga` | `<Plug>(EasyAlign)` | Align text (also in visual mode) |

### Insert mode

| Key | Action |
|-----|--------|
| `<Tab>` | `pumvisible() ? "<C-n>" : "<Tab>"` |
| `<S-Tab>` | `pumvisible() ? "<C-p>" : "<C-h>"` |
| `<CR>` | `pumvisible() ? "<C-y>" : "<C-g>u<CR>"` |
| `<C-Space>` | `vim.lsp.completion.get` (force completion) |

### Visual / Operator — tree-sitter textobjects

| Key | Object |
|-----|--------|
| `if` / `af` | function inner / outer |
| `ic` / `ac` | class inner / outer |

---

## Main autocommands

| Group | Event | Action |
|-------|-------|--------|
| `treesitter-highlight` | `FileType` | `vim.treesitter.start(buf)` and `vim.bo.syntax = ''` (avoid double highlight) |
| `gutter-contrast` | `ColorScheme` | `style_gutter()` (reapply gutter contrast) |
| `lsp-attach` | `LspAttach` | Native completion with autotrigger, LSP keymaps, document highlight |
| `lsp-doc-highlight` | `CursorHold` / `CursorHoldI` | `vim.lsp.buf.document_highlight`; cleared on `CursorMoved` / `CursorMovedI` / `LspDetach` |
| `terminal-autoclose` | `TermClose` | If the process exited with `status == 0`, close the window and delete the buffer; if it failed, keep it open to inspect the error |

---

## Migration: CoC.nvim → native LSP (before / after)

| Feature | With CoC.nvim | With native LSP (this config) |
|---------|---------------|-------------------------------|
| Completion | `coc#refresh()` (`<c-space>`), popup menu | `vim.lsp.completion.enable(autotrigger = true)` + `<C-Space>` |
| Go to definition | `<Plug>(coc-definition)` etc. | `vim.lsp.buf.{definition,type_definition,implementation,references}` |
| Documentation | `CocAction('doHover')` (`K`) | `vim.lsp.buf.hover` (`K`) |
| Diagnostics | `[g`/`]g` coc-diagnostic | `vim.diagnostic.jump({float=true})` |
| Rename | `<Plug>(coc-rename)` | `vim.lsp.buf.rename` (`<leader>rn`) |
| Format | `CocAction('format')` (`:Format`, `<leader>f`) | `vim.lsp.buf.format({async=true})` (`:Format`, `<leader>f`) |
| Organize imports | `CocAction('runCommand', 'editor.action.organizeImport')` (`:OR`) | code_action `source.organizeImports` (`:OR`) |
| Code action | `<Plug>(coc-codeaction)` (`<leader>a`) | `vim.lsp.buf.code_action` (`<leader>a`) |
| Lists | `CocList diagnostics/outline/symbols` | `vim.diagnostic.setloclist`, `document_symbol`, `workspace_symbol` |
| Textobjects | `<Plug>(coc-funcobj-i)` etc. | `nvim-treesitter-textobjects` (`if/af/ic/ac`) |
| Folding | `:Fold` (CocAction fold) | `foldmethod=expr` + `vim.lsp.foldexpr()` |
| Terminal | `coc-terminal` (`<space>t/tt/pp`) | Native Neovim terminal |
| Explorer | `coc-explorer` (`<space>w`) | Native netrw (`<space>w`) + NERDTree available |
| Snippets | UltiSnips | `friendly-snippets` + `vim.snippet.expand` (`:Snip`) |
| Symbol highlight | `CursorHold` + `CocActionAsync('highlight')` | `document_highlight` in `LspAttach` |

---

## Health checks

- `:checkhealth` — general Neovim health
- `:checkhealth vim.lsp` — LSP servers and providers
- `:PlugStatus` / `:PlugInstall` — vim-plug status and installation
- `:TSInstallInfo` — installed tree-sitter parsers
- `:scriptnames` — loaded scripts (useful to debug `local.lua`)

---

## Repository structure

```
init.lua            # All configuration: plugins, LSP, keymaps, options
DOCUMENTACION.md    # This file
README.md           # Quick install, servers per language, main shortcuts
colors/             # Local colorscheme (spacecamp.vim)
local.lua           # Per-machine overrides (NOT versioned, optional)
initVim/            # Old directory with embedded .git (Neobundle) — ignored
init.back           # Backup of original init.vim (Neobundle + CoC) — ignored
.gitignore          # ignores init.back, *.bak, initVim/, local.lua, desktop.ini, Thumbs.db
```

---

## Install on a new machine

**Windows (PowerShell):**
```powershell
git clone https://github.com/CesarB794/nvim-configuration.git "$env:LOCALAPPDATA\nvim"
nvim   # first start: installs vim-plug and plugins automatically
```

**Linux / macOS:**
```bash
git clone https://github.com/CesarB794/nvim-configuration.git ~/.config/nvim
nvim
```

To compile tree-sitter parsers on a new Windows machine:
```powershell
winget install LLVM.LLVM tree-sitter.tree-sitter-cli
```

---

_Generated from `init.lua` (Neovim 0.12+). Keep this file in sync with future changes to the configuration._
