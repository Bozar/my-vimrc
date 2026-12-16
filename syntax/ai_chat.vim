vim9script

runtime! syntax/text.vim

# `autoload/ai_chat.vim`
syntax match aiLabel /\v\C^\={3}BEGIN_[][:upper:][:digit:]_[]+$/
syntax match aiLabel /\v\C^\={3}END_[][:upper:][:digit:]_[]+$/

highlight link aiLabel Identifier
