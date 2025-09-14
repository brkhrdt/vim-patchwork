" patch-patcher.vim
" A Vim package to generate a unified diff (patch) between the current buffer and the file on disk.
" Author: Your Name
" Version: 0.1.0


if exists('g:loaded_patch_patcher')
  finish
endif
let g:loaded_patch_patcher = 1

" User setting: where to output the patch (buffer or file)
let g:loaded_patchwork = 1
  let g:patch_patcher_output = 'buffer'

" User setting: patch command for heredoc output
if !exists('g:patchwork_output')
  let g:patchwork_output = 'buffer'
endif
if !exists('g:patch_patcher_command')
  let g:patch_patcher_command = 'patch -b -V t'
endif

if !exists('g:patchwork_command')
  let g:patchwork_command = 'patch -b -V t'
endif
" User setting: diff command for generating the patch (without --label)
if !exists('g:patch_patcher_diff_command')
  let g:patch_patcher_diff_command = 'diff -u'
endif
if !exists('g:patchwork_diff_command')
  let g:patchwork_diff_command = 'diff -u'
endif

function! s:PatchworkCreate()
  let l:tmpfile = tempname()
  let l:origfile = expand('%:p')
  if !filereadable(l:origfile)
    echoerr 'patch-patcher: File on disk not found.'
    return
  endif
  " Write current buffer to a temp file
  execute 'silent! write! ++enc=utf-8 ' . fnameescape(l:tmpfile)
  " Run diff with custom labels so both headers show the original file path, --label is always included
  let l:label = l:origfile
  let l:cmd = g:patchwork_diff_command . ' --label ' . shellescape(l:label) . ' --label ' . shellescape(l:label) . ' ' . shellescape(l:origfile) . ' ' . shellescape(l:tmpfile)
  let l:patch = system(l:cmd)
  call delete(l:tmpfile)
  if v:shell_error != 0 && empty(l:patch)
    echoerr 'patch-patcher: Failed to generate patch.'
    return
  endif
  let l:heredoc = []
  call add(l:heredoc, g:patchwork_command . ' << PATCH')
  call extend(l:heredoc, split(l:patch, "\n"))
  call add(l:heredoc, 'PATCH')
  if g:patchwork_output ==# 'file'
    let l:patchfile = l:origfile . '.patch'
    call writefile(l:heredoc, l:patchfile)
    echom 'Patch written to ' . l:patchfile
  else
    " Show patch in a new buffer, ready to copy-paste
    new
    setlocal buftype=nofile bufhidden=wipe noswapfile
    call setline(1, l:heredoc)
    setlocal nomodifiable
    file patchwork.diff
  endif
endfunction

command! PatchworkCreate call <SID>PatchworkCreate()

nnoremap <silent> <leader>pw :PatchworkCreate<CR>

" End of patch-patcher.vim
