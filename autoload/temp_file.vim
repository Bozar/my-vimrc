vim9script

import autoload 'state.vim' as ST

# Temp file name
export const DEFAULT_NAME: string = 'tmp'

# Temp file type
export const LOC: string = 'loc'
export const NPAD: string = 'npad'
export const BUFL: string = 'bufl'

const BACKUP_EXTENSION: string = '.bak'

export def GotoTempWindow(
	file_extension: string, file_name: string = DEFAULT_NAME,
	is_new_win: bool = v:true
): void
	const FILE_NAME: string = GetTempFileName(file_extension, file_name)
	const WIN_NUMBER: number = GetTempWindowNumber(FILE_NAME)
	if WIN_NUMBER ># 0
		execute ':' .. WIN_NUMBER .. 'wincmd w'
	else
		if is_new_win
			split
		endif
		OpenTempFile(FILE_NAME)
	endif
enddef

export def GotoTempBuffer(
	file_extension: string, file_name: string = DEFAULT_NAME
): void
	const FILE_NAME: string = GetTempFileName(file_extension, file_name)
	OpenTempFile(FILE_NAME)
enddef

export def GetTempFileName(
	file_extension: string, file_name: string = DEFAULT_NAME,
	has_path: bool = v:true
): string
	const FILE_NAME: string = file_name .. '.' .. file_extension
	if has_path
		return expand(GetTempDirectory() .. '/' .. FILE_NAME)
	else
		return FILE_NAME
	endif
enddef

export def SaveLoadText(): void
	const BACKUP_FILE: string = expand('%') .. BACKUP_EXTENSION
	const PROMPTS: list<string> = ['Load', 'Save']
	popup_menu(PROMPTS, {
		title: ' Stash ',
		callback: (id: number, result: number) => {
			SaveLoad(result, BACKUP_FILE)
		}
	})
enddef

export def OpenTempFile(full_file_name: string): void
	const BUF_NR: number = bufnr(full_file_name)
	if BUF_NR ># 0
		execute ':' .. BUF_NR .. 'buffer'
	else
		execute 'edit ' .. fnameescape(full_file_name)
	endif
enddef

# When 'autochdir' is on, use 'fnamemodify()' to get absolute path.
# https://www.reddit.com/r/vim/comments/1ctvfnz/
# https://vi.stackexchange.com/questions/3016/
def GetTempWindowNumber(file_name: string): number
	const CURRENT_WIN: number = winnr()
	var win_number: number = 0
	for i: number in range(1, winnr('$'))
		if fnamemodify(bufname(winbufnr(i)), ':p') ==# file_name
			win_number = i
			break
		endif
	endfor
	return win_number
enddef

def GetTempDirectory(): string
	const TMP_WIN: string = $TEMP
	const TMP_LINUX: string = '/var/tmp'
	return (len(TMP_WIN) ># 0) ? TMP_WIN : TMP_LINUX
enddef

# Callback `result`, `index + 1`: ['Load', 'Save']
def SaveLoad(result: number, backup: string): void
	if result <# 1
		return
	endif

	ST.SaveState()
	if result ==# 1
		if filereadable(backup)
			:%delete _
			:0put = readfile(backup)
			:$delete _
		endif
	elseif result ==# 2
		execute 'write! ' .. fnameescape(backup)
		:%delete
	endif
	ST.LoadState()
enddef
