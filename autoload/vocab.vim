vim9script

import autoload 'state.vim' as ST

const PLACEHOLDER_TAB: string = '->'
const PATTERN_WORD: string = '\v^#* *(.{-})(\t|-\>).*$'

export def MoveCursor(): void
	ST.SaveState()
	execute 'normal! 0'
	const SEPARATOR: list<string> = ['\t', PLACEHOLDER_TAB]
	for i: string in SEPARATOR
		if search(i .. '\zs.', 'ce', line('.')) ># 0
			ST.DropState()
			return
		endif
	endfor
	ST.LoadState()
enddef

export def SwitchTab(begin: number, end: number): void
	ST.SaveState()
	execute ':' .. begin
	execute 'normal! 0'
	if search('\t', 'c', end) ># 0
		execute ':' .. begin .. ',' .. end .. 's/'
			.. '\t/' .. PLACEHOLDER_TAB .. '/g'
	elseif search(PLACEHOLDER_TAB, 'c', end) ># 0
		execute ':' .. begin .. ',' .. end .. 's/'
			.. PLACEHOLDER_TAB .. '/\t' .. '/g'
	endif
	ST.LoadState()
enddef

export def CopyWord(): void
	@* = substitute(getline('.'), PATTERN_WORD, '\1', '')
enddef

export def PasteLine(): void
	const LINE: string = substitute(@*, '\%x00', ' ', 'g')
	execute ':s/\t\t/\t' .. LINE .. '\t/e'
enddef

export def FormatWord(begin: number, end: number): void
	execute ':' .. begin .. ',' .. end .. 's/$/\t\t' .. @" .. '/e'
enddef
