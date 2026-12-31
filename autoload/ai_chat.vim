vim9script

import autoload 'state.vim' as ST

# NOTE: A marker only contains: `0-9`, `A-Z`, `_`, and a keyword inside `[]`.
# For example, `THIS_IS_[M]ARKER_1`, `[THAT]_IS_MARKER_2`.
# Markers appear in pairs in an `ai_chat` file:
# `^===BEGIN_{MARKER}$` and `^===END_{MARKER}$`.

const HEAD_BEGIN: string = '===BEGIN_'
const HEAD_END: string = '===END_'
const MAX_MARKER_PER_LINE: number = 5
const MARKER_CHAT: string = '[C]HAT'

export def CopySnippet(): void
	const RAW_MARKER: string = GetMarker()
	if RAW_MARKER ==# ''
		return
	endif

	final INPUT_TO_MARKER: dict<string> = {}
	final PROMPT: list<string> = []
	ParseMarker(RAW_MARKER, INPUT_TO_MARKER, PROMPT)
	const OPTION: list<string> = sort(values(INPUT_TO_MARKER))
	var is_upper_case: bool = v:false
	popup_menu(OPTION, {
		title: ' Snippet ',
		# A single letter can be entered as a shortcut key. Other
		# `key: string` can only selected by menu operation.
		filter: (id: number, key: string) => {
			if (key =~# '[a-zA-Z]') && (key ==# toupper(key))
				is_upper_case = v:true
			endif
			return FilterOption(
				id, tolower(key), OPTION, INPUT_TO_MARKER
			)
		},
		callback: (id: number, result: number) => {
			if result <# 1
				return
			endif
			if is_upper_case
				DelLine(OPTION[result - 1])
			else
				CopyLine(OPTION[result - 1])
			endif
		}
	})
enddef

export def AddLabel(): void
	const MARKER: string = toupper(getline('.'))
	execute ':s/^.*$/' .. HEAD_BEGIN .. MARKER .. '\r'
		.. HEAD_END .. MARKER .. '/'
enddef

export def DelLine(marker: string = '[C]HAT'): void
	const LINE_NUMBERS: list<number> = GetLineNumber(marker)
	if len(LINE_NUMBERS) <# 2
		return
	endif
	const LN_BEGIN: number = LINE_NUMBERS[0]
	const LN_END: number = LINE_NUMBERS[1]
	silent execute ':' .. LN_BEGIN .. ',' .. LN_END .. ' d _'
enddef

# Gemini teaches me a clever trick to nest `[]` inside `[]`: `[][]`.
# REFER: `:h /\]`.
def GetMarker(): string
	ST.SaveState()
	const SAVE_REG: string = @a
	@a = ''
	const PATTERN: string =
		'^' .. HEAD_BEGIN .. '[][:upper:][:digit:]_[]\+$'
	if search(PATTERN, 'cnw') ># 0
		execute 'g/' .. PATTERN .. '/y A'
	endif
	ST.LoadState()

	const OUTPUT: string = @a
	@a = SAVE_REG
	return OUTPUT
enddef

def ParseMarker(
	raw_marker: string, out_marker: dict<string>, out_prompt: list<string>
): void
	const MKS: list<string> = uniq(sort(split(
		substitute(raw_marker, HEAD_BEGIN, '', 'g'), '\n'
	)))
	#unsilent echo MKS
	var marker_key: string = ''
	var prompt_line: list<string> = []
	for i: string in MKS
		marker_key = tolower(matchstr(i, '\v\[\zs.{-}\ze\]'))
		if (marker_key ==# '') || has_key(out_marker, marker_key)
			continue
		endif
		out_marker[marker_key] = i
		if len(prompt_line) >=# MAX_MARKER_PER_LINE
			add(out_prompt, join(prompt_line, ', '))
			prompt_line = []
		endif
		add(prompt_line, i)
	endfor
	# Add the last line.
	add(out_prompt, join(prompt_line, ', '))
enddef

def CopyLine(marker: string): void
	const LINE_NUMBERS: list<number> = GetLineNumber(marker)
	if len(LINE_NUMBERS) <# 2
		return
	endif
	const LN_BEGIN: number = LINE_NUMBERS[0]
	const LN_END: number = LINE_NUMBERS[1]
	const SAVE_REG: string = @a
	silent execute ':' .. LN_BEGIN .. ',' .. LN_END .. ' y a'
	# [GEMINI] In Vim9 script (`:def` functions), the compiler validates
	# every line of code before execution, meaning an unreachable branch
	# containing `@*` or `@+` still triggers a compile-time error if Vim was
	# built without `+clipboard`.
	if has('clipboard')
		setreg('*', @a)
	endif
	setreg('"', @a)
	@a = SAVE_REG
enddef

# Avoid using `j/k/x` as a `key` if possible. They will be hijacked here.
def FilterOption(
	id: number, key: string,
	option: list<string>, input_dict: dict<string>
): bool
	const IDX: number = index(option, get(input_dict, key, ''))
	if IDX >=# 0
		# The `result` in `callback()` is 1 greater than the actual
		# index value.
		popup_close(id, IDX + 1)
		return v:true
	endif
	return popup_filter_menu(id, key)
enddef

def GetLineNumber(marker: string): list<number>
	const LBL_BEGIN: string = '^\V\C\^' .. HEAD_BEGIN .. marker .. '\$'
	const LBL_END: string = '^\V\C\^' .. HEAD_END .. marker .. '\$'
	const LN_BEGIN: number = search(LBL_BEGIN, 'cnw')
	const TRY_END: number = search(LBL_END, 'cnw')
	const LN_LAST: number = line('$')
	const LN_END: number = (TRY_END ==# 0) ? LN_LAST : TRY_END

	# 1. `BEGIN` is not found.
	# 2. `BEGIN` is the last line.
	# 3. `BEGIN` is after `END`.
	if (LN_BEGIN ==# 0) || (LN_BEGIN ==# LN_LAST)
		|| ((LN_BEGIN + 1 >=# LN_END) && (LN_END <# LN_LAST))
		return []
	endif
	const EDIT_BEGIN: number = LN_BEGIN + 1
	const EDIT_END: number = (LN_END ==# LN_LAST) ? LN_END : (LN_END - 1)
	return [EDIT_BEGIN, EDIT_END]
enddef
