" WalexNET Graphite — native Vim / Neovim colorscheme
set background=dark
highlight clear
if exists("syntax_on")
  syntax reset
endif
let g:colors_name = 'walexnet-graphite'

highlight Normal guifg=#d8dee9 guibg=#171b22 ctermfg=253 ctermbg=234 gui=NONE cterm=NONE
highlight Comment guifg=#84919e guibg=NONE ctermfg=246 ctermbg=NONE gui=italic cterm=NONE
highlight Constant guifg=#e5c07b guibg=NONE ctermfg=180 ctermbg=NONE gui=NONE cterm=NONE
highlight String guifg=#a3be8c guibg=NONE ctermfg=150 ctermbg=NONE gui=NONE cterm=NONE
highlight Character guifg=#a3be8c guibg=NONE ctermfg=150 ctermbg=NONE gui=NONE cterm=NONE
highlight Number guifg=#e5c07b guibg=NONE ctermfg=180 ctermbg=NONE gui=NONE cterm=NONE
highlight Boolean guifg=#b48ead guibg=NONE ctermfg=139 ctermbg=NONE gui=NONE cterm=NONE
highlight Float guifg=#e5c07b guibg=NONE ctermfg=180 ctermbg=NONE gui=NONE cterm=NONE
highlight Identifier guifg=#d8dee9 guibg=NONE ctermfg=253 ctermbg=NONE gui=NONE cterm=NONE
highlight Function guifg=#45c4b0 guibg=NONE ctermfg=79 ctermbg=NONE gui=NONE cterm=NONE
highlight Statement guifg=#ff7043 guibg=NONE ctermfg=209 ctermbg=NONE gui=bold cterm=bold
highlight Conditional guifg=#ff7043 guibg=NONE ctermfg=209 ctermbg=NONE gui=NONE cterm=NONE
highlight Repeat guifg=#ff7043 guibg=NONE ctermfg=209 ctermbg=NONE gui=NONE cterm=NONE
highlight Label guifg=#ff7043 guibg=NONE ctermfg=209 ctermbg=NONE gui=NONE cterm=NONE
highlight Operator guifg=#8aacc4 guibg=NONE ctermfg=110 ctermbg=NONE gui=NONE cterm=NONE
highlight Keyword guifg=#ff7043 guibg=NONE ctermfg=209 ctermbg=NONE gui=NONE cterm=NONE
highlight Exception guifg=#ff7043 guibg=NONE ctermfg=209 ctermbg=NONE gui=NONE cterm=NONE
highlight PreProc guifg=#b48ead guibg=NONE ctermfg=139 ctermbg=NONE gui=NONE cterm=NONE
highlight Type guifg=#8aacc4 guibg=NONE ctermfg=110 ctermbg=NONE gui=NONE cterm=NONE
highlight StorageClass guifg=#8aacc4 guibg=NONE ctermfg=110 ctermbg=NONE gui=NONE cterm=NONE
highlight Structure guifg=#8aacc4 guibg=NONE ctermfg=110 ctermbg=NONE gui=NONE cterm=NONE
highlight Typedef guifg=#8aacc4 guibg=NONE ctermfg=110 ctermbg=NONE gui=NONE cterm=NONE
highlight Special guifg=#45c4b0 guibg=NONE ctermfg=79 ctermbg=NONE gui=NONE cterm=NONE
highlight Underlined guifg=#8aacc4 guibg=NONE ctermfg=110 ctermbg=NONE gui=underline cterm=underline
highlight Error guifg=#ef7777 guibg=#171b22 ctermfg=210 ctermbg=234 gui=bold cterm=bold
highlight Todo guifg=#e5c07b guibg=#222832 ctermfg=180 ctermbg=235 gui=bold cterm=bold
highlight CursorLine guifg=NONE guibg=#222832 ctermfg=NONE ctermbg=235 gui=NONE cterm=NONE
highlight CursorColumn guifg=NONE guibg=#222832 ctermfg=NONE ctermbg=235 gui=NONE cterm=NONE
highlight ColorColumn guifg=NONE guibg=#222832 ctermfg=NONE ctermbg=235 gui=NONE cterm=NONE
highlight LineNr guifg=#84919e guibg=#171b22 ctermfg=246 ctermbg=234 gui=NONE cterm=NONE
highlight CursorLineNr guifg=#45c4b0 guibg=#222832 ctermfg=79 ctermbg=235 gui=bold cterm=bold
highlight Visual guifg=#d8dee9 guibg=#284b63 ctermfg=253 ctermbg=24 gui=NONE cterm=NONE
highlight Search guifg=#171b22 guibg=#e5c07b ctermfg=234 ctermbg=180 gui=NONE cterm=NONE
highlight IncSearch guifg=#171b22 guibg=#ff7043 ctermfg=234 ctermbg=209 gui=bold cterm=bold
highlight MatchParen guifg=#45c4b0 guibg=#284b63 ctermfg=79 ctermbg=24 gui=bold cterm=bold
highlight StatusLine guifg=#d8dee9 guibg=#284b63 ctermfg=253 ctermbg=24 gui=bold cterm=bold
highlight StatusLineNC guifg=#84919e guibg=#222832 ctermfg=246 ctermbg=235 gui=NONE cterm=NONE
highlight VertSplit guifg=#46525f guibg=#171b22 ctermfg=239 ctermbg=234 gui=NONE cterm=NONE
highlight SignColumn guifg=#84919e guibg=#171b22 ctermfg=246 ctermbg=234 gui=NONE cterm=NONE
highlight Folded guifg=#84919e guibg=#222832 ctermfg=246 ctermbg=235 gui=NONE cterm=NONE
highlight FoldColumn guifg=#84919e guibg=#171b22 ctermfg=246 ctermbg=234 gui=NONE cterm=NONE
highlight Pmenu guifg=#d8dee9 guibg=#222832 ctermfg=253 ctermbg=235 gui=NONE cterm=NONE
highlight PmenuSel guifg=#171b22 guibg=#45c4b0 ctermfg=234 ctermbg=79 gui=NONE cterm=NONE
highlight PmenuSbar guifg=NONE guibg=#46525f ctermfg=NONE ctermbg=239 gui=NONE cterm=NONE
highlight PmenuThumb guifg=NONE guibg=#84919e ctermfg=NONE ctermbg=246 gui=NONE cterm=NONE
highlight TabLine guifg=#84919e guibg=#222832 ctermfg=246 ctermbg=235 gui=NONE cterm=NONE
highlight TabLineSel guifg=#45c4b0 guibg=#284b63 ctermfg=79 ctermbg=24 gui=bold cterm=bold
highlight TabLineFill guifg=NONE guibg=#171b22 ctermfg=NONE ctermbg=234 gui=NONE cterm=NONE
highlight NonText guifg=#46525f guibg=NONE ctermfg=239 ctermbg=NONE gui=NONE cterm=NONE
highlight SpecialKey guifg=#46525f guibg=NONE ctermfg=239 ctermbg=NONE gui=NONE cterm=NONE
highlight Whitespace guifg=#46525f guibg=NONE ctermfg=239 ctermbg=NONE gui=NONE cterm=NONE
highlight Directory guifg=#8aacc4 guibg=NONE ctermfg=110 ctermbg=NONE gui=bold cterm=bold
highlight ErrorMsg guifg=#ef7777 guibg=#171b22 ctermfg=210 ctermbg=234 gui=bold cterm=bold
highlight WarningMsg guifg=#e5c07b guibg=#171b22 ctermfg=180 ctermbg=234 gui=NONE cterm=NONE
highlight ModeMsg guifg=#45c4b0 guibg=NONE ctermfg=79 ctermbg=NONE gui=bold cterm=bold
highlight MoreMsg guifg=#45c4b0 guibg=NONE ctermfg=79 ctermbg=NONE gui=NONE cterm=NONE
highlight Question guifg=#45c4b0 guibg=NONE ctermfg=79 ctermbg=NONE gui=NONE cterm=NONE
highlight Title guifg=#45c4b0 guibg=NONE ctermfg=79 ctermbg=NONE gui=bold cterm=bold
highlight DiffAdd guifg=#a3be8c guibg=#222832 ctermfg=150 ctermbg=235 gui=NONE cterm=NONE
highlight DiffChange guifg=#e5c07b guibg=#222832 ctermfg=180 ctermbg=235 gui=NONE cterm=NONE
highlight DiffDelete guifg=#ef7777 guibg=#222832 ctermfg=210 ctermbg=235 gui=NONE cterm=NONE
highlight DiffText guifg=#171b22 guibg=#e5c07b ctermfg=234 ctermbg=180 gui=bold cterm=bold
highlight SpellBad guifg=#ef7777 guibg=NONE ctermfg=210 ctermbg=NONE gui=underline cterm=underline
highlight SpellCap guifg=#e5c07b guibg=NONE ctermfg=180 ctermbg=NONE gui=underline cterm=underline
highlight SpellRare guifg=#b48ead guibg=NONE ctermfg=139 ctermbg=NONE gui=underline cterm=underline
highlight SpellLocal guifg=#45c4b0 guibg=NONE ctermfg=79 ctermbg=NONE gui=underline cterm=underline
highlight WinSeparator guifg=#46525f guibg=#171b22 ctermfg=239 ctermbg=234 gui=NONE cterm=NONE
highlight NormalFloat guifg=#d8dee9 guibg=#222832 ctermfg=253 ctermbg=235 gui=NONE cterm=NONE
highlight FloatBorder guifg=#8aacc4 guibg=#222832 ctermfg=110 ctermbg=235 gui=NONE cterm=NONE
highlight link DiagnosticError ErrorMsg
highlight link DiagnosticWarn WarningMsg
highlight link DiagnosticInfo Directory
highlight link DiagnosticHint Special
highlight link DiagnosticOk String

highlight GraphiteStatusMode
    \ guifg=#171b22 guibg=#45c4b0 gui=bold
    \ ctermfg=234 ctermbg=79 cterm=bold

highlight GraphiteStatusPosition
    \ guifg=#d8dee9 guibg=#284b63
    \ ctermfg=253 ctermbg=24

