vim9script

#import autoload '' as

export def AddWord(word: string): void
	const WD: string = tolower(escape(trim(word), '\'))
	if WD ==# ''
		return
	endif
	execute ':1s/$/\r' .. WD .. '/'
enddef
