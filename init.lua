vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

vim.g.terminal_command = 'fish'

vim.g.clipboard = {
    name = 'OSC 52',
    copy = {
        ['+'] = require 'vim.ui.clipboard.osc52'.copy('+'),
    },
    paste = {
        ['+'] = require 'vim.ui.clipboard.osc52'.paste('+'),
    },
}

vim.opt.termguicolors = true

vim.opt.mouse = 'a'

vim.opt.number = true
vim.opt.relativenumber = true

vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.smartindent = true

vim.opt.updatetime = 250

vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

vim.opt.cursorline = true

vim.opt.inccommand = 'split'

vim.opt.scrolloff = 10
vim.opt.scroll = 10

-- Move selected lines up and down
vim.keymap.set('v', 'J', ":m '>+1<CR>gv=gv", { desc = 'Move selected line down' })
vim.keymap.set('v', 'K', ":m '<-2<CR>gv=gv", { desc = 'Move selected line up' })

-- banner comment
vim.api.nvim_create_user_command('BannerFill', 'normal! 80A/<Esc>80|lD', {})

-- Paste without overwriting paste buffer
vim.keymap.set('v', 'p', 'P')

-- Save undo history
vim.opt.undofile = true

-- command for when I typo ':w'
vim.api.nvim_create_user_command('Write', function() vim.cmd.write() end, {})

-- standard behavior keeps highlight after searching
vim.opt.hlsearch = true
vim.keymap.set('n', '<Esc>', function() vim.cmd.nohlsearch() end)

-- diagnostics
vim.opt.signcolumn = 'yes' -- horrible jumping when diagnostics appear and disappear
vim.diagnostic.config {
    virtual_text = true,
    signs = true,
    underline = true,
    update_in_insert = true,
    severity_sort = true,
}
vim.keymap.set('n', 'gl', vim.diagnostic.open_float, { desc = 'Open Float' })

---@param src string
local function gh(src) return 'https://github.com/' .. src end

vim.pack.add { gh 'folke/tokyonight.nvim' }
vim.cmd.colorscheme 'tokyonight-night'

vim.pack.add { gh 'neovim/nvim-lspconfig', gh 'mason-org/mason.nvim' }
require 'mason'.setup()

vim.lsp.enable 'rust_analyzer'
vim.lsp.config('rust_analyzer', {
    settings = {
        ['rust-analyzer'] = {
            check = {
                command = 'clippy',
            },
        },
    },
})

vim.lsp.config('basedpyright', {
    settings = {
        basedpyright = {
            analysis = {
                typeCheckingMode = 'standard',
                autoImportCompletions = true,
            },
        },
    },
})

vim.lsp.config('tinymist', {
    settings = {
        typstExtraArgs = { '--features=html' },
    },
})

vim.lsp.enable('racket_langserver')

vim.lsp.enable 'hls'
vim.lsp.config('hls', {
    filetypes = { 'haskell', 'lhaskell', 'cabal' },
})

require 'my.mason-auto-enable'.setup()

vim.api.nvim_create_autocmd('LspAttach', {
    callback = function(event)
        vim.keymap.set('n', 'gh', vim.lsp.buf.hover, { buffer = event.buf, desc = 'LSP: Hover' })
        vim.keymap.set('n', '<leader>cn', vim.lsp.buf.rename, { buffer = event.buf, desc = 'LSP: Rename' })
        vim.keymap.set('n', '<leader>ca', require 'fzf-lua'.lsp_code_actions,
            { buffer = event.buf, desc = 'LSP: Code Actions' })
        vim.keymap.set('n', 'gd', require 'fzf-lua'.lsp_definitions,
            { buffer = event.buf, desc = 'LSP: Go To Definition' })
        vim.keymap.set('n', 'gD', require 'fzf-lua'.lsp_declarations,
            { buffer = event.buf, desc = 'LSP: Go To Definition' })
        vim.keymap.set('n', 'gr', require 'fzf-lua'.lsp_references,
            { buffer = event.buf, desc = 'LSP: Find References' })

        local client = vim.lsp.get_client_by_id(event.data.client_id)
        if client and client.server_capabilities.documentHighlightProvider then
            vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
                buffer = event.buf,
                callback = vim.lsp.buf.document_highlight,
            })
            vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
                buffer = event.buf,
                callback = vim.lsp.buf.clear_references,
            })
        end
    end
})

vim.api.nvim_create_autocmd('BufWritePre', {
    callback = function()
        vim.lsp.buf.format { async = false }
    end
})

vim.pack.add { { src = gh 'saghen/blink.cmp', version = 'v1' } }
require 'blink.cmp'.setup {
    keymap = {
        preset = 'default',
        ['<Tab>'] = {
            function(cmp)
                if cmp.snippet_active() then
                    return cmp.accept()
                else
                    return cmp.select_and_accept()
                end
            end,
            'snippet_forward',
            'fallback',
        },
    },
    sources = {
        default = { 'lsp', 'path', 'buffer' },
    },
    completion = {
        documentation = { auto_show = true }
    }
}

vim.pack.add { gh 'ibhagwan/fzf-lua' }
require 'fzf-lua'.setup {
    keymap = {
        fzf = {
            ["ctrl-u"] = 'half-page-up',
            ["ctrl-d"] = 'half-page-down',
            ["ctrl-q"] = 'select-all+accept',
        }
    },
    winopts = {
        border = 'none',
        preview = {
            border = 'none',
        },
    },
    ui_select = true,
}
vim.keymap.set('n', '<leader>sf', require 'fzf-lua'.git_files, { desc = 'search git files' })
vim.keymap.set('n', '<leader>sF', require 'fzf-lua'.files, { desc = 'search files in cwd' })
vim.keymap.set('n', '<leader>/', require 'fzf-lua'.grep_curbuf, { desc = 'search current buffer' })
vim.keymap.set('n', '<leader>ds', require 'fzf-lua'.lsp_document_symbols, { desc = 'current buffer symbols' })
vim.keymap.set('n', '<leader>dd', require 'fzf-lua'.diagnostics_document, { desc = 'current buffer diagnostics' })

vim.keymap.set('n', '<leader>sg', require 'fzf-lua'.live_grep, { desc = 'search text in project (old binding)' })
vim.keymap.set('n', '<leader>w/', require 'fzf-lua'.live_grep, { desc = 'search text in project' })
vim.keymap.set('n', '<leader>wd', require 'fzf-lua'.diagnostics_workspace, { desc = 'workspace diagnostics' })
vim.keymap.set('n', '<leader>ws', require 'fzf-lua'.lsp_workspace_symbols, { desc = 'workspace diagnostics' })

vim.pack.add { gh 'j-hui/fidget.nvim' }
require 'fidget'.setup {
    progress = {
        display = {
            progress_icon = {
                pattern = 'moon',
                period = 1,
            },
        },
    },
}

vim.pack.add { { src = gh 'nvim-treesitter/nvim-treesitter' } }
vim.api.nvim_create_autocmd('FileType', {
    callback = function()
        pcall(vim.treesitter.start)
        -- vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end,
})

vim.pack.add { gh 'stevearc/oil.nvim', gh 'nvim-mini/mini.icons' }
require 'mini.icons'.setup()
require 'oil'.setup {
    default_file_explorer = true,
    columns = {
        'icon'
    },
    lsp_file_methods = {
        autosave_changes = true,
    },
    view_options = {
        show_hidden = true,
    }
}
vim.keymap.set('n', '<leader>pv', require 'oil'.open, { desc = 'Open File Explorer' })

vim.pack.add { gh 'lewis6991/gitsigns.nvim' }
require 'gitsigns'.setup()

vim.pack.add { gh 'nvim-lualine/lualine.nvim', gh 'nvim-tree/nvim-web-devicons' }
require 'nvim-web-devicons'.setup()
require 'lualine'.setup {
    options = {
        icons_enabled = true,
        component_separators = { left = '', right = '' },
        section_separators = { left = '', right = '' },
    },
    sections = {
        lualine_a = {
            { 'mode', fmt = function(mode) return mode:sub(1, 1) end },
        },
        lualine_c = {
            { 'filename', path = 1 --[[Relative path]] },
        },
        lualine_x = {
            {
                function()
                    local clients = vim.iter(vim.lsp.get_clients { bufnr = 0 })
                        :map(function(c) return c.name end)
                        :totable()
                    return table.concat(clients, '|')
                end,
            },
            'encoding',
            'filetype',
        },
    },
}

vim.pack.add { gh 'chomosuke/typst-preview.nvim' }

vim.pack.add { "https://github.com/Julian/lean.nvim" }
vim.g.lean_config = { mappings = true }

require 'my.bookmarks'.setup()
vim.keymap.set('n', '<leader>e', require 'my.bookmarks'.edit_bookmarks, { desc = 'Edit Bookmarks' })
vim.keymap.set('n', '<leader>a', require 'my.bookmarks'.add_buffer, { desc = 'Add Buffer To Bookmarks' })
for i = 1, 9 do
    vim.keymap.set('n', '<leader>' .. i, function() require 'my.bookmarks'.jump_to_boookmark(i) end,
        { desc = 'Jump To Bookmark ' .. i })
end

-- run :TSInstall comment
vim.api.nvim_set_hl(0, "@comment.todo", { link = "Todo" })
