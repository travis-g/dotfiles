" .vimrc

" GENERAL {{{
" shared with nvim, see ~/.vim/shared.vim
source ~/.vim/shared.vim
"set ttymouse=urxvt
" }}}

" BEHAVIOR {{{
"set nobackup
set tags+=~/.vim/systags
" }}}

" DISPLAY {{{
syntax on

set statusline=-
set laststatus=0 noruler " rulerformat=%-28(%=%M%H%R\ %t%<\ %l,%c%V%8(%)%P%)

set fillchars=vert:│,fold:-,stl:─,stlnc:┈
" }}}

" FORMATTING {{{
set fdm=syntax      " set foldmethod
" }}}

" AUTOCOMMANDS {{{
set omnifunc=syntaxcomplete#Complete
au FileType c       set omnifunc=ccomplete#Complete
au FileType cpp     set omnifunc=ccomplete#Complete
au FileType html    set omnifunc=htmlcomplete#CompleteTags
au FileType css     set omnifunc=csscomplete#CompleteCSS
" }}}

" PLUGINS {{{
" https://github.com/junegunn/vim-plug
if isdirectory(expand('~/.vim/plugged'))
  call plug#begin('~/.vim/plugged')

  Plug 'junegunn/goyo.vim'
  Plug 'tpope/vim-speeddating'
  Plug 'jceb/vim-orgmode'

  call plug#end()
endif
" }}}

" vim: set ts=2 sw=2 sts=2 tw=78 et fdm=marker:
