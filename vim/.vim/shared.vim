" Settings shared between Vim and Neovim, sourced from ~/.vimrc and nvim init.lua

" GENERAL {{{
set mouse=

" set spell per-file type in autocommands
set spellfile=$HOME/Dropbox/spell.utf-8.add

set autoread
set autowrite

filetype indent on
" }}}

" BEHAVIOR {{{
set ignorecase
set smartcase

" backup files, don't .swp
set noswapfile
set directory^=$HOME/.vim/swap//
set nowritebackup
set backupdir=$HOME/.vim/backup//
set undofile
set undodir=$HOME/.vim/undo//

set virtualedit=block
" }}}

" DISPLAY {{{
set encoding=utf-8
set wildmenu
set modeline
set modelines=3

set list lcs=tab:│\ ,nbsp:¬
" }}}

" FORMATTING {{{
set smartindent     " smart indent
set et              " notabs
set sw=4            " shiftwidth
set sts=4           " softtabstop

set lbr             " enable line break
set sbr=>           " line break indicator

set splitright      " open vsplits on the right
" }}}

" MAPPING {{{
" Treat wrapped lines separately by default
map <Down> gj
map <Up> gk
imap <silent> <Down> <C-o>gj
imap <silent> <Up>   <C-o>gk
" }}}

" AUTOCOMMANDS {{{
au FileType         make set noet
au FileType markdown set spell
" }}}
