# Configuración de Neovim (0.12+) — Documentación de plugins, comandos y ajustes

> **Archivo documentado:** `init.lua` (migrada de CoC.nvim a **LSP 100% nativo** `vim.lsp`)  
> **Repositorio:** `git clone <repo> $env:LOCALAPPDATA\nvim` (Windows) / `~/.config/nvim` (Linux/macOS)  
> **Remoto:** `https://github.com/CesarB794/nvim-configuration.git`

---

## Nota sobre el idioma de esta documentación (Language note)

**Recomendación:** cuerpo técnico en **inglés**, con un **resumen introductorio en español**.

Razones:
- Los comandos, nombres de plugins, opciones (`vim.opt`), keymaps y mensajes de Neovim están en inglés.
- La comunidad Neovim, los issues y la búsqueda de soluciones usan principalmente inglés.
- Un solo idioma en el cuerpo evita que dos versiones se descuadren con el tiempo.
- El resumen en español permite una comprensión rápida sin perder el estándar técnico.

**English summary below** — Resumen en español debajo.

---

## 1. Resumen rápido / Quick overview

**Español.** Configuración personal de Neovim 0.12+ para Windows (PowerShell) que sustituye CoC.nvim por el LSP nativo de Neovim. Usa `vim-plug` como gestor de plugins, `tree-sitter` para resaltado real y textobjects, y servidores de lenguaje (`clangd`, `gopls`, `pyright`, `ts_ls`, `jsonls`, `html`, `cssls`, `vimls`, `powershell_es`) que arrancan solo al abrir un buffer del lenguaje correspondiente. No depende de Node.js residente.

**English.** Personal Neovim 0.12+ config for Windows (PowerShell) replacing CoC.nvim with Neovim's native LSP. Uses `vim-plug` as plugin manager, `tree-sitter` for real highlighting and textobjects, and language servers (`clangd`, `gopls`, `pyright`, `ts_ls`, `jsonls`, `html`, `cssls`, `vimls`, `powershell_es`) that start only when opening a buffer of their language. No resident Node.js dependency.

---

## 2. Entorno y requisitos (Environment & requirements)

| Ítem | Detalle |
|------|---------|
| Neovim | `0.12+` (usa `vim.lsp.enable`, `vim.lsp.config`, `vim.snippet.expand`) |
| Sistema | Windows (PowerShell como shell interno) |
| Gestor de plugins | `vim-plug` (auto-instalación en máquina nueva vía `curl` o PowerShell `iwr`) |
| Shell interno | `powershell.exe` con `RemoteSigned`, redirección UTF-8 |
| Python provider | Primera ejecutable entre `...\Python310\python.exe` y `python` en PATH |
| Compiladores | `tree-sitter-cli` + compilador C (LLVM) para compilar parsers localmente |
| Overrides por máquina | `local.lua` (no versionado, opcional, ver `.gitignore`) |

---

## 3. Plugins instalados (Installed plugins)

Gestionados con `vim-plug` en `plug#begin(...)/plug#end()`. Directorio de datos: `stdpath('data')/plugged`.

| Plugin | Propósito / Purpose | Carga | Notas |
|--------|---------------------|-------|-------|
| `jaredgorski/spacecamp` | Colorescheme oscuro (también en `colors/spacecamp.vim`) | Al inicio | `colorscheme spacecamp`; contraste del gutter redefinido tras cada tema |
| `jiangmiao/auto-pairs` | Pares automáticos `()[]{}"\`'` | Al inicio | `g:AutoPairs` personalizado (incluye ```` ``` ```` y `` ` ``) |
| `vim-airline/vim-airline` | Barra de estado (statusline) | Al inicio | |
| `scrooloose/nerdtree` | Explorador de archivos | Bajo demanda (`on = 'NERDTreeToggle'`) | `:NERDTreeToggle`; netrw es el explorador principal (`<space>w`) |
| `tpope/vim-fireplace` | REPL para Clojure | Al inicio | |
| `junegunn/vim-easy-align` | Alineación de texto | Al inicio | `ga` en normal y visual |
| `fatih/vim-go` | Tooling de Go | Al inicio | Complementa a `gopls` |
| `neovim/nvim-lspconfig` | Catálogo de definiciones de servidores LSP | Al inicio | `vim.lsp.enable(servers)` + `vim.lsp.config(...)` |
| `rafamadriz/friendly-snippets` | Snippets JSON por filetype | Al inicio | Usados por el comando `:Snip` |
| `nvim-treesitter/nvim-treesitter` | Resaltado por árbol de sintaxis real | Al inicio + `:TSUpdate` | Parsers instalados en máquina nueva |
| `nvim-treesitter/nvim-treesitter-textobjects` | Objetos de texto estructurales `if/af/ic/ac` | Al inicio | Restaura el comportamiento de CoC con selección precisa |

### Plugins eliminados (removidos de la migración CoC → nativo)

`coc.nvim`, `gocode`, `YCM-Generator`, `vim-lsp-cxx-highlight`, `ultisnips`, `python-syntax`. Su funcionalidad queda cubierta por LSP nativo, `vim.snippet.expand`, tree-sitter y `fatih/vim-go`.

---

## 4. Parsers de tree-sitter (Instalados al arrancar)

`c`, `cpp`, `go`, `python`, `typescript`, `javascript`, `json`, `html`, `css`, `vim`, `vimdoc`, `lua`, `markdown`, `markdown_inline`, `clojure`, `powershell`.

Requiere `tree-sitter-cli` y un compilador de C en `PATH`. Si falta el parser de un filetype, se usa el resaltado por regex como fallback.

---

## 5. Language Servers nativos (Native LSP servers)

Activados con `vim.lsp.enable(servers)`; se conectan solos al abrir un buffer del filetype correspondiente.

| Servidor | Lenguaje | Instalación sugerida |
|----------|----------|----------------------|
| `clangd` | C/C++ | `winget install LLVM.LLVM` (PATH: `LLVM\bin`) o Visual Studio |
| `gopls` | Go | `go install golang.org/x/tools/gopls@latest` |
| `pyright` | Python | `pip install pyright` |
| `ts_ls` | TypeScript/JavaScript | `npm i -g typescript typescript-language-server` |
| `jsonls` | JSON | `npm i -g vscode-langservers-extracted` |
| `html` | HTML | `npm i -g vscode-langservers-extracted` |
| `cssls` | CSS | `npm i -g vscode-langservers-extracted` |
| `vimls` | Vimscript | `npm i -g vim-language-server` |
| `powershell_es` | PowerShell | `PowerShellEditorServices.zip` extraído en `stdpath('data')/lsp` |
| `clojure_lsp` | Clojure | Comentado; instalar de https://clojure-lsp.io y descomentar |

### Ajustes por servidor (`vim.lsp.config`)

- `clangd`: `filetypes = {'c','cpp','objc','objcpp','cuda'}` (evita warnings de `:checkhealth`)
- `gopls`: `filetypes = {'go','gomod','gowork'}`
- `powershell_es`: `bundle_path = stdpath('data')/lsp`, `shell = 'powershell.exe'`, `filetypes = {'powershell','ps1'}`

Verificación: `:checkhealth vim.lsp`

---

## 6. Opciones de Nvim (`vim.opt`)

| Opción | Valor | Efecto |
|--------|-------|--------|
| `number` | `true` | Números de línea |
| `numberwidth` | `2` | Columna de números compacta (default 4) |
| `hidden` | `true` | Buffers ocultos sin guardar |
| `backup` / `writebackup` | `false` | No crear archivos de backup |
| `updatetime` | `300` | ms para eventos como `CursorHold` |
| `signcolumn` | `number` | Columna de signos integrada en la de números |
| `shortmess` | `+= 'c'` | No saturar la pum con mensajes |
| `cmdheight` | `1` | Altura de la línea de comandos |
| `completeopt` | `menuone,noselect,popup` | Necesario para completado nativo LSP |
| `foldmethod` | `expr` | Plegado por expresión |
| `foldexpr` | `v:lua.vim.lsp.foldexpr()` | Plegado vía LSP (sustituye `:Fold` de CoC) |
| `foldenable` | `false` | No plegar todo al abrir |

Apariencia: `syntax enable` + `colorscheme spacecamp`.

### Contraste del gutter (función `style_gutter`)

Se reaplica tras cada `:colorscheme` mediante el autocmd `ColorScheme` (grupo `gutter-contrast`):

- `LineNr`: `#B0B0B0` sobre `#262626`
- `CursorLineNr`: `#FFFFFF` negrita sobre `#3E3D32`
- `SignColumn`: `#B0B0B0` sobre `#262626`
- `LineNrAbove` / `LineNrBelow`: enlazan a `LineNr`

---

## 7. Comandos de usuario (`:command`)

| Comando | Acción | Reemplaza |
|---------|--------|-----------|
| `:Format` | `vim.lsp.buf.format({async = true})` — formatea el buffer actual | `CocAction('format')` |
| `:OR` | Code action `source.organizeImports` aplicado (`apply = true`) | `editor.action.organizeImport` |
| `:Snip [nombre]` | Expande un snippet de `friendly-snippets` del filetype. Sin nombre abre `inputlist` para elegir | UltiSnips / `:Snip` nativo |
| `:NERDTreeToggle` | (plugin) Muestra/oculta el explorador NERDTree | `coc-explorer` |

---

## 8. Mapeos de teclas (Keymaps)

### Modo normal — LSP (se crean en `LspAttach`, buffer-local)

| Tecla | Acción | Descripción |
|-------|--------|-------------|
| `gd` | `vim.lsp.buf.definition` | Ir a definición |
| `gy` | `vim.lsp.buf.type_definition` | Ir a definición de tipo |
| `gi` | `vim.lsp.buf.implementation` | Ir a implementación |
| `gr` | `vim.lsp.buf.references` | Referencias |
| `K` | `vim.lsp.buf.hover` | Documentación |
| `[g` | `vim.diagnostic.jump(-1, float = true)` | Diagnóstico anterior |
| `]g` | `vim.diagnostic.jump(1, float = true)` | Diagnóstico siguiente |
| `<leader>rn` | `vim.lsp.buf.rename` | Renombrar símbolo |
| `<leader>f` | `vim.lsp.buf.format({async = true})` | Formatear |
| `<leader>a` | `vim.lsp.buf.code_action` | Code action |
| `<space>a` | `vim.diagnostic.setloclist` | Lista de diagnósticos |
| `<space>o` | `vim.lsp.buf.document_symbol` | Outline del documento |
| `<space>s` | `vim.lsp.buf.workspace_symbol` | Símbolos del workspace |

### Modo normal — Utilidades y terminal

| Tecla | Acción | Descripción |
|-------|--------|-------------|
| `<space>t` | `terminal_toggle()` | Toggle terminal (split inferior, ~30% de alto) |
| `<space>tt` | `terminal_destroy()` | Cierra todos los buffers terminal |
| `<space>pp` | `python_run_file()` | Guarda y ejecuta el archivo Python en terminal |
| `<space>w` | `explorer_toggle()` | Toggle explorador netrw (split izquierdo, 38 cols) |
| `ga` | `<Plug>(EasyAlign)` | Alineación (también en visual) |

### Modo insertar

| Tecla | Acción |
|-------|--------|
| `<Tab>` | `pumvisible() ? "<C-n>" : "<Tab>"` |
| `<S-Tab>` | `pumvisible() ? "<C-p>" : "<C-h>"` |
| `<CR>` | `pumvisible() ? "<C-y>" : "<C-g>u<CR>"` |
| `<C-Space>` | `vim.lsp.completion.get` (forzar completado) |

### Visual / Operador — textobjects tree-sitter

| Tecla | Objeto |
|-------|--------|
| `if` / `af` | function inner / outer |
| `ic` / `ac` | class inner / outer |

---

## 9. Autocommands principales

| Grupo | Evento | Acción |
|-------|--------|--------|
| `treesitter-highlight` | `FileType` | `vim.treesitter.start(buf)` y `vim.bo.syntax = ''` (evita doble resaltado) |
| `gutter-contrast` | `ColorScheme` | `style_gutter()` (reaplica contraste del gutter) |
| `lsp-attach` | `LspAttach` | Completado nativo autotrigger, keymaps LSP, document highlight |
| `lsp-doc-highlight` | `CursorHold`/`CursorHoldI` | `vim.lsp.buf.document_highlight`; `CursorMoved`/`CursorMovedI` + `LspDetach` limpian referencias |
| `terminal-autoclose` | `TermClose` | Si el proceso terminó con `status == 0`, cierra la ventana y elimina el buffer terminal; si falló, queda abierto para inspección |

---

## 10. Migración CoC.nvim → LSP nativo (antes / después)

| Función | Con CoC.nvim | Con LSP nativo (esta config) |
|---------|--------------|------------------------------|
| Completado | `coc#refresh()` (`<c-space>`), pum | `vim.lsp.completion.enable(autotrigger = true)` + `<C-Space>` |
| GoTo | `<Plug>(coc-definition)` etc. | `vim.lsp.buf.{definition,type_definition,implementation,references}` |
| Documentación | `CocAction('doHover')` (`K`) | `vim.lsp.buf.hover` (`K`) |
| Diagnósticos | `[g`/`]g` coc-diagnostic | `vim.diagnostic.jump({float=true})` |
| Renombrar | `<Plug>(coc-rename)` | `vim.lsp.buf.rename` (`<leader>rn`) |
| Formatear | `CocAction('format')` (`:Format`, `<leader>f`) | `vim.lsp.buf.format({async=true})` (`:Format`, `<leader>f`) |
| Organizar imports | `CocAction('runCommand', 'editor.action.organizeImport')` (`:OR`) | code_action `source.organizeImports` (`:OR`) |
| Code action | `<Plug>(coc-codeaction)` (`<leader>a`) | `vim.lsp.buf.code_action` (`<leader>a`) |
| Listas | `CocList diagnostics/outline/symbols` | `vim.diagnostic.setloclist`, `document_symbol`, `workspace_symbol` |
| Textobjects | `<Plug>(coc-funcobj-i)` etc. | `nvim-treesitter-textobjects` (`if/af/ic/ac`) |
| Plegado | `:Fold` (CocAction fold) | `foldmethod=expr` + `vim.lsp.foldexpr()` |
| Terminal | `coc-terminal` (`<space>t/tt/pp`) | Terminal nativa de Neovim |
| Explorador | `coc-explorer` (`<space>w`) | netrw nativo (`<space>w`) + NERDTree disponible |
| Snippets | UltiSnips | `friendly-snippets` + `vim.snippet.expand` (`:Snip`) |
| Resaltar símbolo | `CursorHold` + `CocActionAsync('highlight')` | `document_highlight` en `LspAttach` |

---

## 11. Salud y verificación

- `:checkhealth` — salud general de Neovim
- `:checkhealth vim.lsp` — verifica servidores LSP y proveedores
- `:PlugStatus` / `:PlugInstall` — estado e instalación de plugins vim-plug
- `:TSInstallInfo` — información de parsers tree-sitter instalados
- `:scriptnames` — lista scripts cargados (útil para depurar `local.lua`)

---

## 12. Estructura del repositorio

```
init.lua            # Toda la configuración (plugins, LSP, keymaps, opciones)
DOCUMENTACION.md    # Este archivo
README.md           # Instalación rápida, servidores por lenguaje, atajos principales
colors/             # colorscheme local (spacecamp.vim)
local.lua           # Overrides por máquina (NO versionado, opcional)
.initVim/           # Directorio antiguo con .git embebido (Neobundle) — ignorado
init.back           # Respaldo del init.vim original (Neobundle + CoC) — ignorado
.gitignore          # ignora init.back, *.bak, initVim/, local.lua, desktop.ini, Thumbs.db
```

---

## 13. Instalación en máquina nueva

**Windows (PowerShell):**
```powershell
git clone https://github.com/CesarB794/nvim-configuration.git "$env:LOCALAPPDATA\nvim"
nvim   # primer arranque: instala vim-plug y los plugins automáticamente
```

**Linux / macOS:**
```bash
git clone https://github.com/CesarB794/nvim-configuration.git ~/.config/nvim
nvim
```

Para compilar parsers tree-sitter en máquina nueva (Windows):
```powershell
winget install LLVM.LLVM tree-sitter.tree-sitter-cli
```

---

_Generado a partir del análisis de `init.lua` (Neovim 0.12+). Mantener sincronizado con futuros cambios en el archivo de configuración._
