vim9script

import autoload 'word_collector.vim' as WC

nnoremap <buffer> <silent> <cr>
	\ :call <sid>WC.AddWord(@*)<cr>
