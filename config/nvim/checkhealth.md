

==============================================================================
blink.cmp:                                                                1 ⚠️

System ~
- ✅ OK curl is installed
- ✅ OK git is installed
- ✅ OK Your system is supported by pre-built binaries (x86_64-unknown-linux-gnu)
- ✅ OK blink_cmp_fuzzy lib is downloaded/built

Sources ~
- ⚠️ WARNING Some providers may show up as "disabled" but are enabled dynamically (e.g. cmdline)

Default sources ~
- lsp (blink.cmp.sources.lsp)
- path (blink.cmp.sources.path)
- snippets (blink.cmp.sources.snippets)
- buffer (blink.cmp.sources.buffer)

Cmdline sources ~
- buffer (blink.cmp.sources.buffer)
- cmdline (blink.cmp.sources.cmdline)

Disabled sources ~
- omni (blink.cmp.sources.complete_func)
- lazydev (lazydev.integrations.blink)

==============================================================================
lazy:                                                               2 ⚠️  1 ❌

lazy.nvim ~
- {lazy.nvim} version `11.17.5`
- ✅ OK {git} `version 2.56.1`
- ✅ OK no existing packages found by other package managers
- ✅ OK packer_compiled.lua not found

luarocks ~
- checking `hererocks` installation
- ✅ OK no plugins require `luarocks`, so you can ignore any warnings below
- ✅ OK {python3} `Python 3.15.2`
- ❌ ERROR {/var/home/eric/.local/share/nvim/lazy-rocks/hererocks/bin/luarocks} not installed
- ⚠️ WARNING {/var/home/eric/.local/share/nvim/lazy-rocks/hererocks/bin/lua} version `5.1` not installed
- ⚠️ WARNING Lazy won't be able to install plugins that require `luarocks`.
  Here's what you can do:
   - fix your `luarocks` installation
   - disable *hererocks* with `opts.rocks.hererocks = false`
   - disable `luarocks` support completely with `opts.rocks.enabled = false`

==============================================================================
lazyvim:                                                                    ✅

LazyVim ~
- ✅ OK Using Neovim >= 0.11.2
- ✅ OK `git` is installed
- ✅ OK `rg` is installed
- ✅ OK `fd` is installed
- ✅ OK `lazygit` is installed
- ✅ OK `fzf` is installed
- ✅ OK `curl` is installed

LazyVim nvim-treesitter ~
- ✅ OK `C compiler` is installed
- ✅ OK `curl` is installed
- ✅ OK `tar` is installed
- ✅ OK `tree-sitter (CLI)` is installed

==============================================================================
lspconfig:                                                                  ✅

- Skipped. This healthcheck is redundant with `:checkhealth vim.lsp`.

==============================================================================
mason:                                                                    8 ⚠️

mason.nvim ~
- ✅ OK mason.nvim version v2.3.1
- ✅ OK PATH: prepend
- ✅ OK Providers: 
    mason.providers.registry-api
    mason.providers.client
- ✅ OK neovim version >= 0.10.0

mason.nvim [Registries] ~
- ✅ OK Registry `github.com/mason-org/mason-registry version: 2026-12-02-lone-jaguar` is installed.
- ✅ OK Registry `SynthesizedRegistrySource` is installed.

mason.nvim [Core utils] ~
- ✅ OK unzip: `UnZip 6.00 of 20 April 2009, by Debian. Original by Info-ZIP.`
- ⚠️ WARNING wget: not available
  - ADVICE:
    - spawn: wget failed with exit code - and signal -. Could not find executable "wget" in PATH.

- ✅ OK curl: `curl 8.23.0 (x86_64-pc-linux-gnu) libcurl/8.23.0 OpenSSL/4.1.1 zlib/1.3.1.zlib-ng brotli/1.2.1 zstd/1.6.0 libidn2/2.3.8 libpsl/0.23.3 libssh2/1.11.1 nghttp2/1.71.0 ngtcp2/1.26.0 nghttp3/1.19.0 mit-krb5/1.22.2 OpenLDAP/2.7.2`
- ✅ OK gzip: `gzip 1.14`
- ✅ OK gtar: `tar (GNU tar) 1.35`
- ✅ OK bash: `GNU bash, version 5.3.20(1)-release (x86_64-pc-linux-gnu)`

mason.nvim [Languages] ~
- ⚠️ WARNING luarocks: not available
  - ADVICE:
    - spawn: luarocks failed with exit code - and signal -. Could not find executable "luarocks" in PATH.

- ⚠️ WARNING Ruby: not available
  - ADVICE:
    - spawn: ruby failed with exit code - and signal -. Could not find executable "ruby" in PATH.

- ⚠️ WARNING RubyGem: not available
  - ADVICE:
    - spawn: gem failed with exit code - and signal -. Could not find executable "gem" in PATH.

- ⚠️ WARNING Composer: not available
  - ADVICE:
    - spawn: composer failed with exit code - and signal -. Could not find executable "composer" in PATH.

- ✅ OK cargo: `cargo 1.100.1 (3acc79c0c 2026-11-05) (Homebrew)`
- ⚠️ WARNING javac: not available
  - ADVICE:
    - spawn: javac failed with exit code - and signal -. Could not find executable "javac" in PATH.

- ⚠️ WARNING java: not available
  - ADVICE:
    - spawn: java failed with exit code - and signal -. Could not find executable "java" in PATH.

- ⚠️ WARNING julia: not available
  - ADVICE:
    - spawn: julia failed with exit code - and signal -. Could not find executable "julia" in PATH.

- ✅ OK Go: `go version go1.27.4 linux/amd64`
- ✅ OK python: `Python 3.15.2`
- ✅ OK node: `v26.14.0`
- ✅ OK PHP: `PHP 8.6.0 (cli) (built: Nov 17 2026 14:21:54) (NTS)`
- ✅ OK npm: `11.21.3`
- ✅ OK pip: `pip 26.2.2 from /home/linuxbrew/.linuxbrew/Cellar/python@3.15/3.15.2/lib/python3.15/site-packages/pip (python 3.15)`
- ✅ OK python venv: `Ok`

==============================================================================
mason-lspconfig:                                                            ✅

mason-lspconfig.nvim ~
- ✅ OK Neovim v0.11
- ✅ OK mason.nvim v2

==============================================================================
noice:                                                                    2 ⚠️

noice.nvim ~
- ✅ OK *Neovim* >= 0.9.0
- ✅ OK You're using a GUI that should work ok
- ✅ OK *vim.go.lazyredraw* is not enabled
- ✅ OK `snacks.nvim` is installed
- ✅ OK {TreeSitter} `vim` parser is installed
- ⚠️ WARNING {TreeSitter} `regex` parser is not installed. Highlighting of the cmdline for `regex` might be broken
- ✅ OK {TreeSitter} `lua` parser is installed
- ⚠️ WARNING {TreeSitter} `bash` parser is not installed. Highlighting of the cmdline for `bash` might be broken
- ✅ OK {TreeSitter} `markdown` parser is installed
- ✅ OK {TreeSitter} `markdown_inline` parser is installed
- ✅ OK `vim.notify` is set to **Noice**
- ✅ OK `vim.lsp.buf.hover` is set to **Noice**
- ✅ OK `vim.lsp.buf.signature_help` is set to **Noice**
- ✅ OK `vim.lsp.util.convert_input_to_markdown_lines` is set to **Noice**
- ✅ OK `vim.lsp.util.stylize_markdown` is set to **Noice**

==============================================================================
nvim-treesitter:                                                            ✅

Requirements ~
- ✅ OK Neovim was compiled with tree-sitter runtime ABI version 15 (required >=13).
- ✅ OK tree-sitter-cli 0.27.2 (/var/home/eric/.local/share/nvim/mason/bin/tree-sitter)
- ✅ OK tar 1.35.0 (/usr/bin/tar)
- ✅ OK curl 8.23.0 (/home/linuxbrew/.linuxbrew/bin/curl)
  curl 8.23.0 (x86_64-pc-linux-gnu) libcurl/8.23.0 OpenSSL/4.1.1 zlib/1.3.1.zlib-ng brotli/1.2.1 zstd/1.6.0 libidn2/2.3.8 libpsl/0.23.3 libssh2/1.11.1 nghttp2/1.71.0 ngtcp2/1.26.0 nghttp3/1.19.0 mit-krb5/1.22.2 OpenLDAP/2.7.2
  Release-Date: 2026-10-14
  Protocols: dict file ftp ftps gopher gophers http https imap imaps ipfs ipns ldap ldaps mqtt mqtts pop3 pop3s rtsp scp sftp smtp smtps telnet tftp ws wss
  Features: alt-svc AsynchDNS brotli GSS-API HSTS HTTP2 HTTP3 HTTPS-proxy IDN IPv6 Kerberos Largefile libz PSL SPNEGO SSL threadsafe UnixSockets zstd

OS Info ~
- version: #1 SMP PREEMPT_DYNAMIC Thu Oct 15 17:29:26 UTC 2026
- release: 7.2.11-300.fc45.x86_64
- sysname: Linux
- machine: x86_64

Install directory for parsers and queries ~
- /var/home/eric/.local/share/nvim/site
- ✅ OK is writable.
- ✅ OK is in runtimepath.

Installed languages     H L F I J ~
- ecma
- html_tags
- jsx

  Legend: [H]ighlights, [L]ocals, [F]olds, [I]ndents, In[J]ections ~

==============================================================================
snacks:                                                             9 ⚠️  2 ❌

Snacks ~
- ✅ OK setup called

Snacks.bigfile ~
- ✅ OK setup {enabled}

Snacks.dashboard ~
- ✅ OK setup {enabled}
- ✅ OK setup ran
- ⚠️ WARNING dashboard did not open: `argc(-1) > 0`

Snacks.explorer ~
- ✅ OK setup {enabled}
- ✅ OK 'trash' `0.26.9.29`
- ✅ OK 'gio' `2.90.2`
- ✅ OK System trash command found

Snacks.image ~
- ⚠️ WARNING setup {disabled}
- ✅ OK 'kitty' `kitty 0.51.1 created by Kovid Goyal`
- ✅ OK 'magick' `Version: ImageMagick 7.1.2-36 Q16-HDRI x86_64 983df25e4:20261116 https://imagemagick.org`
- ✅ OK 'convert' `WARNING: The convert command is deprecated in IMv7, use "magick" instead of "convert" or "magick convert"`
- ✅ OK `ghostty` detected and supported
- ✅ OK `ghostty` supports unicode placeholders
- ✅ OK Inline images are available
- ✅ OK `ssh` detected and supported
- ✅ OK Terminal Dimensions:
  - {size}: `800` x `450` pixels
  - {scale}: `1.00`
  - {cell}: `8` x `15` pixels
- ✅ OK Available Treesitter languages:
    `markdown_inline`, `markdown`
- ⚠️ WARNING Missing Treesitter languages:
    `css`, `html`, `javascript`, `latex`, `norg`, `scss`, `svelte`, `tsx`, `typst`, `vue`
- ⚠️ WARNING Image rendering in docs with missing treesitter parsers won't work
- ✅ OK 'gs' `10.08.0`
- ✅ OK PDF files are supported
- ❌ ERROR None of the tools found: 'tectonic', 'pdflatex'
- ⚠️ WARNING `tectonic` or `pdflatex` is required to render LaTeX math expressions
- ❌ ERROR Tool not found: 'mmdc'
- ⚠️ WARNING `mmdc` is required to render Mermaid diagrams
- ✅ OK your terminal supports the kitty graphics protocol

Snacks.input ~
- ✅ OK setup {enabled}
- ✅ OK `vim.ui.input` is set to `Snacks.input`

Snacks.lazygit ~
- ✅ OK {lazygit} installed

Snacks.notifier ~
- ✅ OK setup {enabled}
- ✅ OK is ready

Snacks.picker ~
- ✅ OK setup {enabled}
- ✅ OK `vim.ui.select` is set to `Snacks.picker.select`
- ⚠️ WARNING Missing Treesitter languages:
    `regex`
- ✅ OK 'git' `git version 2.56.1`
- ✅ OK 'rg' `ripgrep 16.0.0`
- ✅ OK `Snacks.picker.grep()` is available
- ✅ OK 'fd' `fd 10.5.2`
- ✅ OK `Snacks.picker.files()` is available
- ✅ OK `Snacks.picker.explorer()` is available
- ✅ OK `SQLite3` is available

Snacks.quickfile ~
- ✅ OK setup {enabled}

Snacks.scope ~
- ✅ OK setup {enabled}

Snacks.scroll ~
- ⚠️ WARNING setup {disabled}

Snacks.statuscolumn ~
- ⚠️ WARNING setup {disabled}

Snacks.terminal ~
- ✅ OK shell configured
  - `vim.o.shell`: /bin/bash
  - `parsed`: { "/bin/bash" }

Snacks.toggle ~
- ✅ OK {which-key} is installed

Snacks.words ~
- ✅ OK setup {enabled}

==============================================================================
vim.deprecated:                                                             ✅

- ✅ OK No deprecated functions detected

==============================================================================
vim.health:                                                               1 ⚠️

System Info ~
- ✅ OK Up to date (0.12.7)
- Nvim version: `v0.12.7` 
- Operating system: Linux 7.2.11-300.fc45.x86_64
- Terminal: unknown
- $TERM: xterm-ghostty

Configuration ~
- ✅ OK no issues found

Runtime ~
- ✅ OK $VIMRUNTIME: /var/home/linuxbrew/.linuxbrew/Cellar/neovim/0.12.7/share/nvim/runtime

Performance ~
- ✅ OK Build type: Release

Remote Plugins ~
- ✅ OK Up to date

Terminal ~
- key_backspace (kbs) terminfo entry: `key_backspace=\177`
- key_dc (kdch1) terminfo entry: `key_dc=\E[3~`
- $SSH_TTY="/dev/pts/2"

External Tools ~
- ✅ OK ripgrep 16.0.0 (/home/linuxbrew/.linuxbrew/bin/rg)
- ⚠️ WARNING vim.ui.open: no handler found (tried: wslview, explorer.exe, xdg-open, lemonade)
- ✅ OK git version 2.56.1 (/home/linuxbrew/.linuxbrew/bin/git)
- ✅ OK curl 8.23.0 (/home/linuxbrew/.linuxbrew/bin/curl)
  curl 8.23.0 (x86_64-pc-linux-gnu) libcurl/8.23.0 OpenSSL/4.1.1 zlib/1.3.1.zlib-ng brotli/1.2.1 zstd/1.6.0 libidn2/2.3.8 libpsl/0.23.3 libssh2/1.11.1 nghttp2/1.71.0 ngtcp2/1.26.0 nghttp3/1.19.0 mit-krb5/1.22.2 OpenLDAP/2.7.2
  Release-Date: 2026-10-14
  Protocols: dict file ftp ftps gopher gophers http https imap imaps ipfs ipns ldap ldaps mqtt mqtts pop3 pop3s rtsp scp sftp smtp smtps telnet tftp ws wss
  Features: alt-svc AsynchDNS brotli GSS-API HSTS HTTP2 HTTP3 HTTPS-proxy IDN IPv6 Kerberos Largefile libz PSL SPNEGO SSL threadsafe UnixSockets zstd

==============================================================================
vim.lsp:                                                                    ✅

- LSP log level : WARN
- Log path: /var/home/eric/.local/state/nvim/lsp.log
- Log size: 1 KB

vim.lsp: Active Features ~
- codelens
  - Active buffers:


vim.lsp: Active Clients ~
- No active clients

vim.lsp: Enabled Configurations ~
- lua_ls:
  - capabilities: {
      textDocument = {
        completion = {
          completionItem = {
            commitCharactersSupport = false,
            deprecatedSupport = true,
            documentationFormat = { "markdown", "plaintext" },
            insertReplaceSupport = true,
            insertTextModeSupport = {
              valueSet = { 1 }
            },
            labelDetailsSupport = true,
            preselectSupport = false,
            resolveSupport = {
              properties = { "documentation", "detail", "additionalTextEdits", "command", "data" }
            },
            snippetSupport = true,
            tagSupport = {
              valueSet = { 1 }
            }
          },
          completionList = {
            itemDefaults = { "commitCharacters", "editRange", "insertTextFormat", "insertTextMode", "data" }
          },
          contextSupport = true,
          insertTextMode = 1
        }
      },
      workspace = {
        fileOperations = {
          didRename = true,
          willRename = true
        }
      }
    }
  - cmd: { "lua-language-server" }
  - filetypes: lua
  - keys: { { "<leader>cl", <function 1>,
        desc = "Lsp Info",
        mode = "n"
      }, { "gd", <function 2>,
        desc = "Goto Definition",
        has = "definition",
        mode = "n"
      }, { "gr", <function 3>,
        desc = "References",
        mode = "n",
        nowait = true
      }, { "gI", <function 4>,
        desc = "Goto Implementation",
        mode = "n"
      }, { "gy", <function 5>,
        desc = "Goto T[y]pe Definition",
        mode = "n"
      }, { "gD", <function 6>,
        desc = "Goto Declaration",
        mode = "n"
      }, { "K", <function 7>,
        desc = "Hover",
        mode = "n"
      }, { "gK", <function 8>,
        desc = "Signature Help",
        has = "signatureHelp",
        mode = "n"
      }, { "<c-k>", <function 9>,
        desc = "Signature Help",
        has = "signatureHelp",
        mode = "i"
      }, { "<leader>ca", <function 10>,
        desc = "Code Action",
        has = "codeAction",
        mode = { "n", "x" }
      }, { "<leader>cc", <function 11>,
        desc = "Run Codelens",
        has = "codeLens",
        mode = { "n", "x" }
      }, { "<leader>cC", <function 12>,
        desc = "Refresh & Display Codelens",
        has = "codeLens",
        mode = { "n" }
      }, { "<leader>cR", <function 13>,
        desc = "Rename File",
        has = { "workspace/didRenameFiles", "workspace/willRenameFiles" },
        mode = { "n" }
      }, { "<leader>cr", <function 14>,
        desc = "Rename",
        has = "rename",
        mode = "n"
      }, { "<leader>cA", <function 15>,
        desc = "Source Action",
        has = "codeAction",
        mode = "n"
      }, { "]]", <function 16>,
        desc = "Next Reference",
        enabled = <function 17>,
        has = "documentHighlight",
        mode = "n"
      }, { "[[", <function 18>,
        desc = "Prev Reference",
        enabled = <function 19>,
        has = "documentHighlight",
        mode = "n"
      }, { "<a-n>", <function 20>,
        desc = "Next Reference",
        enabled = <function 21>,
        has = "documentHighlight",
        mode = "n"
      }, { "<a-p>", <function 22>,
        desc = "Prev Reference",
        enabled = <function 23>,
        has = "documentHighlight",
        mode = "n"
      }, { "<leader>co", <function 24>,
        desc = "Organize Imports",
        enabled = <function 25>,
        has = "codeAction",
        mode = "n"
      }, { "gd", <function 26>,
        desc = "Goto Definition",
        has = "definition",
        mode = "n"
      }, { "gr", <function 27>,
        desc = "References",
        mode = "n",
        nowait = true
      }, { "gI", <function 28>,
        desc = "Goto Implementation",
        mode = "n"
      }, { "gy", <function 29>,
        desc = "Goto T[y]pe Definition",
        mode = "n"
      }, { "<leader>ss", <function 30>,
        desc = "LSP Symbols",
        has = "documentSymbol",
        mode = "n"
      }, { "<leader>sS", <function 31>,
        desc = "LSP Workspace Symbols",
        has = "workspace/symbols",
        mode = "n"
      }, { "gai", <function 32>,
        desc = "C[a]lls Incoming",
        has = "callHierarchy/incomingCalls",
        mode = "n"
      }, { "gao", <function 33>,
        desc = "C[a]lls Outgoing",
        has = "callHierarchy/outgoingCalls",
        mode = "n"
      } }
  - root_dir: <function @/var/home/eric/.local/share/nvim/lazy/lazydev.nvim/lua/lazydev/integrations/lspconfig.lua:10>
  - root_markers: { { ".emmyrc.json", ".luarc.json", ".luarc.jsonc" }, { ".luacheckrc", ".stylua.toml", "stylua.toml", "selene.toml", "selene.yml" }, { ".git" } }
  - settings: {
      Lua = {
        codeLens = {
          enable = true
        },
        completion = {
          callSnippet = "Replace"
        },
        doc = {
          privateName = { "^_" }
        },
        hint = {
          arrayIndex = "Disable",
          enable = true,
          paramName = "Disable",
          paramType = true,
          semicolon = "Disable",
          setType = false
        },
        workspace = {
          checkThirdParty = false
        }
      }
    }


vim.lsp: File Watcher ~
- file watching "(workspace/didChangeWatchedFiles)" disabled on all clients

vim.lsp: Position Encodings ~
- No active clients

==============================================================================
vim.pack:                                                                   ✅

vim.pack: basics ~
- ✅ OK `vim.pack` is not used

==============================================================================
vim.provider:                                                             6 ⚠️

Clipboard (optional) ~
- ✅ OK Clipboard tool found: OSC 52

Node.js provider (optional) ~
- Node.js: 26.14.0
- ⚠️ WARNING Missing "neovim" npm (or yarn, pnpm) package.
  - ADVICE:
    - Run in shell: npm install -g neovim
    - Run in shell (if you use yarn): yarn global add neovim
    - Run in shell (if you use pnpm): pnpm install -g neovim
    - You may disable this provider (and warning) by adding `let g:loaded_node_provider = 0` to your init.vim

Perl provider (optional) ~
- ⚠️ WARNING "Neovim::Ext" cpan module is not installed
  - ADVICE:
    - See :help |provider-perl| for more information.
    - You can disable this provider (and warning) by adding `let g:loaded_perl_provider = 0` to your init.vim
- ⚠️ WARNING No usable perl executable found

Python 3 provider (optional) ~
- ⚠️ WARNING No Python executable found that can `import neovim`. Using the first available executable for diagnostics.
- ⚠️ WARNING Could not load Python :
  /home/linuxbrew/.linuxbrew/bin/python3 does not have the "neovim" module.
  /var/home/eric/.local/bin/python3.14 does not have the "neovim" module.
  python3.13 not found in search path or not executable.
  /home/linuxbrew/.linuxbrew/bin/python3.12 does not have the "neovim" module.
  python3.11 not found in search path or not executable.
  python3.10 not found in search path or not executable.
  python3.9 not found in search path or not executable.
  /usr/bin/python does not have the "neovim" module.
  - ADVICE:
    - See :help |provider-python| for more information.
    - You can disable this provider (and warning) by adding `let g:loaded_python3_provider = 0` to your init.vim
- Executable: Not found

Python virtualenv ~
- ✅ OK no $VIRTUAL_ENV

Ruby provider (optional) ~
- ⚠️ WARNING `ruby` and `gem` must be in $PATH.
  - ADVICE:
    - Install Ruby and verify that `ruby` and `gem` commands work.

==============================================================================
vim.treesitter:                                                             ✅

Treesitter features ~
- Treesitter ABI support: min 13, max 15
- WASM parser support: false

Treesitter parsers ~
- ✅ OK Parser: c                         ABI: 15, path: /var/home/linuxbrew/.linuxbrew/Cellar/neovim/0.12.7/lib/nvim/parser/c.so
- ✅ OK Parser: lua                       ABI: 15, path: /var/home/linuxbrew/.linuxbrew/Cellar/neovim/0.12.7/lib/nvim/parser/lua.so
- ✅ OK Parser: markdown                  ABI: 15, path: /var/home/linuxbrew/.linuxbrew/Cellar/neovim/0.12.7/lib/nvim/parser/markdown.so
- ✅ OK Parser: markdown_inline           ABI: 15, path: /var/home/linuxbrew/.linuxbrew/Cellar/neovim/0.12.7/lib/nvim/parser/markdown_inline.so
- ✅ OK Parser: query                     ABI: 15, path: /var/home/linuxbrew/.linuxbrew/Cellar/neovim/0.12.7/lib/nvim/parser/query.so
- ✅ OK Parser: vim                       ABI: 15, path: /var/home/linuxbrew/.linuxbrew/Cellar/neovim/0.12.7/lib/nvim/parser/vim.so
- ✅ OK Parser: vimdoc                    ABI: 15, path: /var/home/linuxbrew/.linuxbrew/Cellar/neovim/0.12.7/lib/nvim/parser/vimdoc.so

Treesitter queries ~
- ✅ OK apex            textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/apex
- ✅ OK astro           textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/astro
- ✅ OK bash            textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/bash
- ✅ OK bibtex          textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/bibtex
- ✅ OK c               folds           /var/home/linuxbrew/.linuxbrew/Cellar/neovim/0.12.7/share/nvim/runtime/queries/c
- ✅ OK c               highlights      /var/home/linuxbrew/.linuxbrew/Cellar/neovim/0.12.7/share/nvim/runtime/queries/c
- ✅ OK c               injections      /var/home/linuxbrew/.linuxbrew/Cellar/neovim/0.12.7/share/nvim/runtime/queries/c
- ✅ OK c               textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/c
- ✅ OK c_sharp         textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/c_sharp
- ✅ OK cmake           textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/cmake
- ✅ OK cpp             textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/cpp
- ✅ OK css             images          /var/home/eric/.local/share/nvim/lazy/snacks.nvim/queries/css
- ✅ OK css             textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/css
- ✅ OK cuda            textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/cuda
- ✅ OK dart            textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/dart
- ✅ OK dockerfile      textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/dockerfile
- ✅ OK ecma            folds           /var/home/eric/.local/share/nvim/site/queries/ecma
- ✅ OK ecma            highlights      /var/home/eric/.local/share/nvim/site/queries/ecma
- ✅ OK ecma            indents         /var/home/eric/.local/share/nvim/site/queries/ecma
- ✅ OK ecma            injections      /var/home/eric/.local/share/nvim/site/queries/ecma
- ✅ OK ecma            locals          /var/home/eric/.local/share/nvim/site/queries/ecma
- ✅ OK ecma            textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/ecma
- ✅ OK elixir          textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/elixir
- ✅ OK elm             textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/elm
- ✅ OK enforce         textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/enforce
- ✅ OK fennel          textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/fennel
- ✅ OK fish            textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/fish
- ✅ OK foam            textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/foam
- ✅ OK gdscript        textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/gdscript
- ✅ OK git_config      textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/git_config
- ✅ OK gleam           textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/gleam
- ✅ OK glimmer         textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/glimmer
- ✅ OK glsl            textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/glsl
- ✅ OK go              textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/go
- ✅ OK hack            textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/hack
- ✅ OK haskell         textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/haskell
- ✅ OK hcl             textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/hcl
- ✅ OK heex            textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/heex
- ✅ OK hlsl            textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/hlsl
- ✅ OK html            images          /var/home/eric/.local/share/nvim/lazy/snacks.nvim/queries/html
- ✅ OK html            textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/html
- ✅ OK html_tags       highlights      /var/home/eric/.local/share/nvim/site/queries/html_tags
- ✅ OK html_tags       indents         /var/home/eric/.local/share/nvim/site/queries/html_tags
- ✅ OK html_tags       injections      /var/home/eric/.local/share/nvim/site/queries/html_tags
- ✅ OK inko            textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/inko
- ✅ OK java            textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/java
- ✅ OK javascript      images          /var/home/eric/.local/share/nvim/lazy/snacks.nvim/queries/javascript
- ✅ OK javascript      textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/javascript
- ✅ OK json            textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/json
- ✅ OK jsx             folds           /var/home/eric/.local/share/nvim/site/queries/jsx
- ✅ OK jsx             highlights      /var/home/eric/.local/share/nvim/site/queries/jsx
- ✅ OK jsx             indents         /var/home/eric/.local/share/nvim/site/queries/jsx
- ✅ OK jsx             injections      /var/home/eric/.local/share/nvim/site/queries/jsx
- ✅ OK jsx             textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/jsx
- ✅ OK julia           textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/julia
- ✅ OK kotlin          textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/kotlin
- ✅ OK latex           images          /var/home/eric/.local/share/nvim/lazy/snacks.nvim/queries/latex
- ✅ OK latex           textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/latex
- ✅ OK lua             folds           /var/home/linuxbrew/.linuxbrew/Cellar/neovim/0.12.7/share/nvim/runtime/queries/lua
- ✅ OK lua             highlights      /var/home/eric/.local/share/nvim/lazy/snacks.nvim/queries/lua
- ✅ OK lua             highlights      /var/home/eric/.local/share/nvim/lazy/LazyVim/queries/lua
- ✅ OK lua             highlights      /var/home/linuxbrew/.linuxbrew/Cellar/neovim/0.12.7/share/nvim/runtime/queries/lua
- ✅ OK lua             injections      /var/home/eric/.local/share/nvim/lazy/snacks.nvim/queries/lua
- ✅ OK lua             injections      /var/home/linuxbrew/.linuxbrew/Cellar/neovim/0.12.7/share/nvim/runtime/queries/lua
- ✅ OK lua             textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/lua
- ✅ OK markdown        folds           /var/home/linuxbrew/.linuxbrew/Cellar/neovim/0.12.7/share/nvim/runtime/queries/markdown
- ✅ OK markdown        highlights      /var/home/linuxbrew/.linuxbrew/Cellar/neovim/0.12.7/share/nvim/runtime/queries/markdown
- ✅ OK markdown        images          /var/home/eric/.local/share/nvim/lazy/snacks.nvim/queries/markdown
- ✅ OK markdown        injections      /var/home/eric/.local/share/nvim/lazy/snacks.nvim/queries/markdown
- ✅ OK markdown        injections      /var/home/linuxbrew/.linuxbrew/Cellar/neovim/0.12.7/share/nvim/runtime/queries/markdown
- ✅ OK markdown        textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/markdown
- ✅ OK markdown_inline highlights      /var/home/linuxbrew/.linuxbrew/Cellar/neovim/0.12.7/share/nvim/runtime/queries/markdown_inline
- ✅ OK markdown_inline images          /var/home/eric/.local/share/nvim/lazy/snacks.nvim/queries/markdown_inline
- ✅ OK markdown_inline injections      /var/home/linuxbrew/.linuxbrew/Cellar/neovim/0.12.7/share/nvim/runtime/queries/markdown_inline
- ✅ OK matlab          textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/matlab
- ✅ OK nasm            textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/nasm
- ✅ OK nim             textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/nim
- ✅ OK nix             textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/nix
- ✅ OK norg            images          /var/home/eric/.local/share/nvim/lazy/snacks.nvim/queries/norg
- ✅ OK ocaml           textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/ocaml
- ✅ OK odin            textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/odin
- ✅ OK perl            textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/perl
- ✅ OK php             textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/php
- ✅ OK php_only        textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/php_only
- ✅ OK python          textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/python
- ✅ OK ql              textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/ql
- ✅ OK query           folds           /var/home/linuxbrew/.linuxbrew/Cellar/neovim/0.12.7/share/nvim/runtime/queries/query
- ✅ OK query           highlights      /var/home/linuxbrew/.linuxbrew/Cellar/neovim/0.12.7/share/nvim/runtime/queries/query
- ✅ OK query           textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/query
- ✅ OK r               textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/r
- ✅ OK readline        textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/readline
- ✅ OK rst             textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/rst
- ✅ OK ruby            textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/ruby
- ✅ OK rust            textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/rust
- ✅ OK scala           textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/scala
- ✅ OK scss            images          /var/home/eric/.local/share/nvim/lazy/snacks.nvim/queries/scss
- ✅ OK scss            textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/scss
- ✅ OK slang           textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/slang
- ✅ OK supercollider   textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/supercollider
- ✅ OK svelte          images          /var/home/eric/.local/share/nvim/lazy/snacks.nvim/queries/svelte
- ✅ OK svelte          textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/svelte
- ✅ OK swift           textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/swift
- ✅ OK systemverilog   textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/systemverilog
- ✅ OK tact            textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/tact
- ✅ OK terraform       textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/terraform
- ✅ OK toml            textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/toml
- ✅ OK tsx             images          /var/home/eric/.local/share/nvim/lazy/snacks.nvim/queries/tsx
- ✅ OK tsx             textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/tsx
- ✅ OK twig            textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/twig
- ✅ OK typescript      textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/typescript
- ✅ OK typst           images          /var/home/eric/.local/share/nvim/lazy/snacks.nvim/queries/typst
- ✅ OK v               textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/v
- ✅ OK vim             folds           /var/home/linuxbrew/.linuxbrew/Cellar/neovim/0.12.7/share/nvim/runtime/queries/vim
- ✅ OK vim             highlights      /var/home/linuxbrew/.linuxbrew/Cellar/neovim/0.12.7/share/nvim/runtime/queries/vim
- ✅ OK vim             injections      /var/home/linuxbrew/.linuxbrew/Cellar/neovim/0.12.7/share/nvim/runtime/queries/vim
- ✅ OK vim             textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/vim
- ✅ OK vimdoc          highlights      /var/home/linuxbrew/.linuxbrew/Cellar/neovim/0.12.7/share/nvim/runtime/queries/vimdoc
- ✅ OK vimdoc          injections      /var/home/linuxbrew/.linuxbrew/Cellar/neovim/0.12.7/share/nvim/runtime/queries/vimdoc
- ✅ OK vue             images          /var/home/eric/.local/share/nvim/lazy/snacks.nvim/queries/vue
- ✅ OK vue             textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/vue
- ✅ OK wgsl            textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/wgsl
- ✅ OK wgsl_bevy       textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/wgsl_bevy
- ✅ OK yaml            textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/yaml
- ✅ OK zig             textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/zig
- ✅ OK zsh             textobjects     /var/home/eric/.local/share/nvim/lazy/nvim-treesitter-textobjects/queries/zsh

==============================================================================
which-key:                                                                5 ⚠️

- ✅ OK Most of these checks are for informational purposes only.
  WARNINGS should be treated as a warning, and don't necessarily indicate a problem with your config.
  Please |DON'T| report these warnings as an issue.

Checking your config ~
- ✅ OK |mini.icons| is installed
- ✅ OK |nvim-web-devicons| is installed

Checking for issues with your mappings ~
- ✅ OK No issues reported

checking for overlapping keymaps ~
- ⚠️ WARNING In mode `n`, <gc> overlaps with <gcc>, <gco>, <gcO>:
  - <gc>: Toggle comment
  - <gcc>: Toggle comment line
  - <gco>: Add Comment Below
  - <gcO>: Add Comment Above
- ⚠️ WARNING In mode `x`, <a> overlaps with <an>, <a%>, <ai>, <al>:
  - <a>: around
  - <an>: next
  - <ai>: indent
  - <al>: last
- ⚠️ WARNING In mode `x`, <i> overlaps with <in>, <ii>, <il>:
  - <i>: inside
  - <in>: next
  - <ii>: indent
