vim9script

import autoload 'my_command.vim' as MC
import autoload 'format_text.vim' as FT
import autoload 'snippet.vim' as SNP

augroup my_command
	autocmd GUIEnter * call MC.MaximizeWindow(MC.IS_WINDOWS, MC.IS_GUI)
	autocmd InsertLeave * call MC.SwitchIme(
		\MC.IS_WINDOWS, MC.IS_GUI, v:false
	\)
	autocmd InsertEnter * call MC.SwitchIme(
		\MC.IS_WINDOWS, MC.IS_GUI, v:true
	\)
	autocmd FileType * call SNP.LoadSnippet(
		\expand('<amatch>'), expand('<afile>:e')
	\)
	autocmd WinEnter * checktime
augroup END

command -bar -nargs=* FormatText silent call <sid>FT.AutoFormat(<f-args>)
