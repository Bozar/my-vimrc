vim9script

#import autoload '' as

export def AddWord(word: string): void
	# `:h /\%x`
	# [GEMINI] In Vim, `^@` represents the ASCII NUL character (hex `0x00`,
	# decimal `0`).
	const WD: string = escape(
		substitute(tolower(trim(word)), '\%x00', '', 'g'), '/\~&'
	)
	if WD ==# ''
		return
	endif
	execute ':1s/$/\r' .. WD .. '/'
enddef
