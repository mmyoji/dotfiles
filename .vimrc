vim9script

# Use Vim settings, rather than Vi settings (much better!).
# This must be first, because it changes other options as a side effect.
set nocompatible

syntax on

# Don't use Ex mode, use Q for formatting
map Q gq

# CTRL-U in insert mode deletes a lot.  Use CTRL-G u to first break undo,
# so that you can undo CTRL-U after inserting a line break.
imap <C-U> <C-G>u<C-U>

set ambiwidth=double
set backspace=indent,eol,start
set encoding=utf-8
set expandtab
set history=1000
set hlsearch
set ignorecase
set incsearch
set nobackup
set noswapfile
set nowrap
set nowritebackup
set number
set ruler
set shiftwidth=2
set showcmd
set showmatch
set signcolumn=yes
set smartcase
set smartindent
set smarttab
set tabstop=2
set termguicolors
set title
set updatetime=300

if has('vim_starting')
  set rtp+=~/.vim/plugged/vim-plug
  if !isdirectory(expand('~/.vim/plugged/vim-plug'))
    echo 'install vim-plug...'
    call system('mkdir -p ~/.vim/plugged/vim-plug')
    call system('git clone https://github.com/junegunn/vim-plug.git ~/.vim/plugged/vim-plug/autoload')
  endif
endif

g:clipboard = {
  name: 'WslClipboard',
  copy: {
    '+': 'clip.exe',
    '*': 'clip.exe',
  },
  paste: {
    '+': 'powershell.exe -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))',
    '*': 'powershell.exe -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))',
  },
  cache_enabled: 0,
}

# vimgrep, grep, Grep opens quickfix-window automatically
autocmd QuickFixCmdPost *grep* cwindow

# Run `:so ~/.vimrc` and `:PlugInstall` whenever adding a new plug.
legacy call plug#begin('~/.vim/plugged')
legacy Plug 'junegunn/vim-plug', { 'dir': '~/.vim/plugged/vim-plug/autoload' }
legacy Plug 'ayu-theme/ayu-vim'
legacy Plug 'nathanaelkane/vim-indent-guides'
legacy Plug 'ntpeters/vim-better-whitespace'
legacy Plug 'vim-scripts/grep.vim'
legacy Plug 'tpope/vim-surround'
legacy Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
legacy Plug 'junegunn/fzf.vim'
legacy Plug 'digitaltoad/vim-pug'
legacy Plug 'yegappan/lsp'
legacy call plug#end()

# ayu
g:ayucolor = "mirage"
colorscheme ayu

# vim-indent-guides
g:indent_guides_enable_on_vim_startup = 1

# grep.vim
nmap <expr> gr ':Rgrep<CR>'
if executable('rg')
  set grepprg=rg
endif
g:Grep_Skip_Dirs       = join(['.svn', '.git', 'log', 'tags', 'coverage', 'vendor', 'node_modules', 'dist'], ' ')
g:Grep_Default_Options = '-I' # ignore binary files

# fzf.vim
nmap <C-p> :GFiles<CR>

# LSP
const lspOpts = {
  autoHighlightDiags:   v:true,
  showDiagOnStatusLine: v:true,
}
autocmd User LspSetup g:LspOptionsSet(lspOpts)

final lspServers: list<dict<any>> = []

const tscPath = getcwd() .. '/node_modules/.bin/tsc'
if executable(tscPath)
  lspServers->add({
    name: 'typescript',
    filetype: ['typescript', 'javascript', 'typescriptreact', 'javascriptreact'],
    path: tscPath,
    args: ['--lsp', '--stdio'],
  })
endif

if executable('deno')
  const denoConfig1 = getcwd() .. '/deno.json'
  const denoConfig2 = getcwd() .. '/deno.jsonc'
  if filereadable(denoConfig1) || filereadable(denoConfig2)
    lspServers->add({
      name: 'deno',
      filetype: ['typescript', 'javascript', 'typescriptreact', 'javascriptreact'],
      path: 'deno',
      args: ['lsp'],
    })
  endif
endif

const oxlintPath = getcwd() .. '/node_modules/.bin/oxlint'
if executable(oxlintPath)
  lspServers->add({
    name: 'oxlint',
    filetype: ['typescript', 'javascript', 'typescriptreact', 'javascriptreact'],
    path: oxlintPath,
    args: ['--lsp'],
    initializationOptions: {
      settings: { typeAware: true },
    },
  })
endif

autocmd User LspSetup g:LspAddServer(lspServers)

def OnLspBufferEnabled()
  nmap <buffer> gd :LspGotoImpl<CR>
  nmap <buffer> gl :LspShowReferences<CR>
  nmap <buffer> K :LspHover<CR>
  nmap <buffer> <leader>oi :LspOrganizeImports<CR>
  nmap <buffer> <leader>rn :LspRename<CR>
enddef
augroup MyLspMappings
  autocmd!
  autocmd User LspAttached OnLspBufferEnabled()
augroup END
