vim9script

import autoload 'state.vim' as ST

const TOP_WIN_NR: number = 3
const BOT_WIN_NR: number = TOP_WIN_NR + 1
const WIN_NRS: list<number> = [TOP_WIN_NR, BOT_WIN_NR]

const YES: number = 1
const NO: number = -1
const UNKNOWN: number = 0

export def Bind(): void
	if winnr('$') !=# BOT_WIN_NR
		return
	endif
	const CUR_WIN_NR: number = winnr()
	if IsBind()
		SetBindOff()
		unsilent echo 'Scrollbind: OFF'
	else
		SetBindOn()
		unsilent echo 'Scrollbind: ON'
	endif
	execute ':' .. CUR_WIN_NR .. 'wincmd w'
enddef

def IsBind(): bool
	var bind_stat: number = UNKNOWN
	var is_bind: bool = v:false
	# If two windows have opposite `scrollbind` state, treat them both as
	# binded. Otherwise, set `bind_stat` to `YES` or `NO`.
	for i: number in WIN_NRS
		execute ':' .. i .. 'wincmd w'
		is_bind = &scrollbind
		if is_bind && (bind_stat < UNKNOWN)
			return v:true
		elseif (! is_bind) && (bind_stat > UNKNOWN)
			return v:true
		else
			bind_stat = is_bind ? YES : NO
		endif
	endfor
	# Treat the default result `UNKNOWN` as bind. Scrollbind windows only
	# if all windows are explicitly NOT binded right now.
	return bind_stat >= UNKNOWN
enddef

def SetBindOff(): void
	for i: number in WIN_NRS
		execute ':' .. i .. 'wincmd w'
		set noscrollbind
	endfor
enddef

def SetBindOn(): void
	for i: number in WIN_NRS
		execute ':' .. i .. 'wincmd w'
		ST.SaveState()
		normal! gg
		set scrollbind
		ST.LoadState()
	endfor
enddef
