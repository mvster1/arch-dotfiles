" Plugins: add a line like  Plug 'user/repo'  between begin and end,
" restart nvim and run :PlugInstall
call plug#begin(stdpath('config') . '/plugged')
Plug 'jiangmiao/auto-pairs'
Plug 'neovim/nvim-lspconfig'
call plug#end()

set number expandtab shiftwidth=4 tabstop=4
set mousescroll=ver:1,hor:2   " lines per scroll step (default 3)
set autocomplete complete=o,. completeopt=menuone,noselect,popup

" Python: ty (completion, types) and ruff (mistakes, formatting on save)
lua << LUA
vim.lsp.enable({ 'ty', 'ruff' })
vim.diagnostic.config({ virtual_text = true })
vim.api.nvim_create_autocmd('BufWritePre', {
  pattern = '*.py',
  callback = function() vim.lsp.buf.format({ name = 'ruff' }) end,
})
LUA

" light mode: use the terminal's background (#fafafa), not nvim's gray one.
" Changing 'background' reloads the colours, but keeps a Normal group changed
" here, so dark mode has to put nvim's own colours back.
function! s:TerminalBackground() abort
  if &background ==# 'light'
    highlight Normal guifg=NvimDarkGrey2 guibg=NONE ctermbg=NONE
  else
    highlight Normal guifg=NvimLightGrey2 guibg=NvimDarkGrey2
  endif
endfunction
augroup terminal_background
  autocmd!
  autocmd ColorScheme,VimEnter * call s:TerminalBackground()
  autocmd OptionSet background call s:TerminalBackground()
augroup END
