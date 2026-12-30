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
	popup_menu(OPTION, {
		title: ' Snippet ',
		filter: (id: number, key: string) => {
			return FilterOption(id, key, OPTION, INPUT_TO_MARKER)
		},
		callback: (id: number, result: number) => {
			if result <# 1
				return
			endif
			CopyLine(OPTION[result - 1])
		}
	})
enddef

export def AddLabel(): void
	const MARKER: string = toupper(getline('.'))
	execute ':s/^.*$/' .. HEAD_BEGIN .. MARKER .. '\r'
		.. HEAD_END .. MARKER .. '/'
enddef

# NOTE: Expand this function if I need to clear text outside `chat` block.
export def ClearChat(): void
	const LABEL: string = '^' .. HEAD_BEGIN .. '\[C\]HAT$'
	const LINE_NR: number = search(LABEL, 'cnw')
	if (LINE_NR ==# 0) || (LINE_NR ==# line('$'))
		return
	endif
	ST.SaveState()
		execute ':/' .. LABEL .. '/+1,$ d _'
	ST.LoadState()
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
	const PAT_BEGIN: string = '\V\C\^' .. HEAD_BEGIN .. marker .. '\$'
	const PAT_END: string = '\V\C\^' .. HEAD_END .. marker .. '\$'
	if search(PAT_BEGIN, 'cnw') ==# 0
		return
	endif
	const SAVE_REG: string = @a
	if search(PAT_END, 'cnw') ==# 0
		silent execute ':/' .. PAT_BEGIN .. '/+1,$y a'
	else
		silent execute ':/' .. PAT_BEGIN .. '/+1,'
			.. '/' .. PAT_END .. '/-1' .. 'y a'
	endif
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

# Avoid using `j/k` as a `key` if possible. They will be hijacked here.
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
