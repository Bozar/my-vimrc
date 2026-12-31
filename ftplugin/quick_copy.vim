vim9script

import autoload 'quick_copy.vim' as QCP

nnoremap <buffer> <silent> <cr>
	\ :call <sid>QCP.CopySnippet()<cr>
nnoremap <buffer> <silent> <c-cr>
	\ :call <sid>QCP.DelLine('QUICK_[C]OPY')<cr>

nnoremap <buffer> <silent> <leader>fc
	\ :call <sid>QCP.AddLabel()<cr>

# NOTE:
# 1. Press `v` to enter visual mode. The line cannot be empty. Otherwise it may
# not work properly.
# 2. `s[<c-r>"]<esc>h`: Use `h` to move cursor back when the last character in
# the line is selected.
vnoremap <buffer> <silent> <leader>fc
	\ s[<c-r>"]<esc>h
	\ :call <sid>QCP.AddLabel()<cr>
