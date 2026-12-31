vim9script

runtime! syntax/text.vim

# `autoload/quick_copy.vim`
syntax match qcpLabel /\v\C^\={3}BEGIN_[][:upper:][:digit:]_[]+$/
syntax match qcpLabel /\v\C^\={3}END_[][:upper:][:digit:]_[]+$/

highlight link qcpLabel Identifier
