vim9script

import autoload 'vocab.vim' as VB

nnoremap <buffer> <silent> <leader>fc
	\ :call <sid>VB.SwitchSeparator(line('.'), line('.'))<cr>
vnoremap <buffer> <silent> <leader>fc
	\ <esc>:call <sid>VB.SwitchSeparator(line("'<"), line("'>"))<cr>

nnoremap <buffer> <silent> <leader>fd
	\ :call <sid>VB.FormatWord(line('.'), line('.'))<cr>
vnoremap <buffer> <silent> <leader>fd
	\ <esc>:call <sid>VB.FormatWord(line("'<"), line("'>"))<cr>

nnoremap <buffer> <silent> <cr>
	\ :call <sid>VB.MoveCursor()<cr>
nnoremap <buffer> <silent> <c-cr>
	\ :call <sid>VB.CopyWord()<cr>
nnoremap <buffer> <silent> <s-cr>
	\ :call <sid>VB.PasteLine(@*)<cr>
