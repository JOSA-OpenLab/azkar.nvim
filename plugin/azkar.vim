" azkar.nvim - Islamic reminders for Neovim
" Maintainer: JOSA-OpenLab
" License: MIT

if exists('g:loaded_azkar')
  finish
endif
let g:loaded_azkar = 1

" Minimum Neovim version check
if !has('nvim-0.7')
  echoerr 'azkar.nvim requires Neovim 0.7 or later'
  finish
endif
