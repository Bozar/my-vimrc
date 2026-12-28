vim9script

import autoload 'state.vim' as ST

const PAT_SEPARATOR: string = '\v(\t|-\>)\zs.'
const PAT_WORD: string = '\v^#* *(.{-})(\t|-\>).*$'
const ALT_SEPARATOR: string = '->'

export def MoveCursor(): void
	ST.SaveState()
	execute 'normal! 0'
	if search(PAT_SEPARATOR, 'ce', line('.')) ># 0
		ST.DropState()
		return
	endif
	ST.LoadState()
enddef

export def SwitchSeparator(ln_begin: number, ln_end: number): void
	ST.SaveState()
	execute ':' .. ln_begin
	execute 'normal! 0'
	const RANGE: string = ':' .. ln_begin .. ',' .. ln_end
	if search('\t', 'c', ln_end) ># 0
		execute RANGE .. 's/' .. '\t/' .. ALT_SEPARATOR .. '/g'
	elseif search(ALT_SEPARATOR, 'c', ln_end) ># 0
		execute RANGE .. 's/' .. ALT_SEPARATOR .. '/' .. '\t' .. '/g'
	endif
	ST.LoadState()
enddef

export def CopyWord(): void
	@* = substitute(getline('.'), PAT_WORD, '\1', '')
enddef

export def PasteLine(line: string): void
	const TEXT: string = escape(
		substitute(trim(line), '\%x00', '', 'g'), '/\~&'
	)
	execute ':s/\v\t[^\t]*/' .. '\t' .. TEXT .. '/e'
enddef

export def FormatWord(ln_begin: number, ln_end: number): void
	const RANGE: string = ':' .. ln_begin .. ',' .. ln_end
	execute RANGE .. 's/$/\t\t/e'
enddef
