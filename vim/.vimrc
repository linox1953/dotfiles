" This is a compromise that allows the user to copy text from the
"   terminal with the mouse and move the cursor in the command line.
" To copy to the clipboard from the document body, select the desired
"   text, press the right mouse button (RMB) to show context menu,
"   and then select 'Copy'. When using the command line, like after
"   typing ':%s/foot/bar/', use SHIFT+RMB > Copy to copy and click
"   the mouse button to position the cursor.
" Use `set mouse=nvi` to enable mouse controls and copy-paste when
"   shift is pressed.
"
set mouse=c

" 终端 Vim 的光标形状：普通模式方块，插入模式竖线，替换模式下划线
let &t_SI = "\e[6 q"
let &t_EI = "\e[2 q"
let &t_SR = "\e[4 q"

" Vim 启动时先切回普通模式方块光标
autocmd VimEnter * call system("printf '\\033[2 q' > /dev/tty")

" fcitx5 输入法自动切换
if executable('fcitx5-remote')
  function! s:Fcitx2en() abort
    if trim(system('fcitx5-remote')) ==# '2'
      let b:inputtoggle = 1
      call system('fcitx5-remote -c')
    endif
  endfunction

  function! s:Fcitx2zh() abort
    if get(b:, 'inputtoggle', 0) == 1
      call system('fcitx5-remote -o')
      let b:inputtoggle = 0
    endif
  endfunction

  augroup FcitxToggle
    autocmd!
    if exists('##InsertLeavePre')
      autocmd InsertLeavePre * if reg_executing() ==# '' | call s:Fcitx2en() | endif
    else
      autocmd InsertLeave *    if reg_executing() ==# '' | call s:Fcitx2en() | endif
    endif
    autocmd InsertEnter    * if reg_executing() ==# '' | call s:Fcitx2zh() | endif
    autocmd CmdlineEnter [/\?] if reg_executing() ==# '' | call s:Fcitx2zh() | endif
    autocmd CmdlineLeave [/\?] if reg_executing() ==# '' | call s:Fcitx2en() | endif
  augroup END

  set ttimeoutlen=150
endif
