vim9script

export const ABBREVIATION: dict<any> = {
	'==': '==#',
	'!=': '!=#',
	'>>': '>#',
	'>=': '>=#',
	'<<': '<#',
	'<=': '<=#',
	'=~': '=~#',
	'!~': '!~#',
	'is;': 'is#',
	'isn;': 'isnot#',
	'ex;': 'execute',
	'vd;': 'void',
	'ss;': 'string<esc>h',
	'nn;': 'number<esc>h',
	'll;': 'list<%P%><esc>h',
	'dd;': 'dict<%P%><esc>h',
	'tt;': 'v:true<esc>h',
	'ff;': 'v:false<esc>h',
	'rt;': 'return<esc>h',
	'ct;': 'continue<esc>h',
	'bk;': 'break<esc>h',
}

export const TEXT_BLOCK: dict<any> = {
	'jj;': [
		'vim9script',
		'',
		"#import autoload '' as",
		'',
		'%I%%P%',
	],
	'fuu;': [
		'export def %I%%P%(%P%): %P%',
		'%S%%P%',
		'enddef',
	],
	'fu;': [
		'def %I%%P%(%P%): %P%',
		'%S%%P%',
		'enddef',
	],
	'if;': [
		'if %I%%P%',
		'#elseif',
		'#else',
		'endif',
	],
	'for;': [
		'for i: %P% in %I%%P%',
		'endfor',
	],
	'wh;': [
		'while %I%%P%',
		'endwhile',
	],
	'cc;': [
		'const %I%%P%: %P% =',
	],
	'vv;': [
		'var %I%%P%: %P% =',
	],
	'try;': [
		'try',
		'%S%%P%',
		'catch %FS%^Vim%BS%%((%BS%a%BS%+)%BS%)%BS%=:E%I%%P%:%FS%',
		'endtry',
	],
}
