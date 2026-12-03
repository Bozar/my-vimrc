vim9script

export const ABBREVIATION: dict<any> = {
	'vv;': 'local',
	'cc;': 'readonly',
	'rt;': 'return<esc>h',
	'ct;': 'continue<esc>h',
	'bk;': 'break<esc>h',
	'db;': '# shellcheck disable=SC<esc>h',
}

export const TEXT_BLOCK: dict<any> = {
	'jj;': [
		'#! %FS%usr%FS%bin%FS%bash',
		'%I%%P%',
		'',
		'main() {',
		'}',
		'',
		'main \"$@\"',
	],
	'fu;': [
		'%P%() {',
		'}',
	],
	'if;': [
		'if %I%%P%; then',
		'#elif ; then',
		'#else',
		'fi',
	],
	'for;': [
		'for %I%%P% in %P%; do',
		'done',
	],
	'sw;': [
		'case %I%%P% in',
		'%S%%P%)',
		'%S%;;',
		'%S%#*)',
		'%S%#;;',
		'esac',
	],
	'wh;': [
		'while %I%%P%; do',
		'done',
	],
}
