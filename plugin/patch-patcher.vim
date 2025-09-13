" patch-patcher.vim
" A Vim package to generate a unified diff (patch) between the current buffer and the file on disk.
" Author: Your Name
" Version: 0.1.0

if exists('g:loaded_patch_patcher')
  finish
endif
let g:loaded_patch_patcher = 1

" User setting: where to output the patch (buffer or file)
if !exists('g:patch_patcher_output')
  let g:patch_patcher_output = 'buffer'
endif

function! s:PatchPatcherCreate()
  let l:tmpfile = tempname()
  let l:origfile = expand('%:p')
  if !filereadable(l:origfile)
    echoerr 'patch-patcher: File on disk not found.'
    return
  endif
  " Write current buffer to a temp file
  execute 'silent! write! ++enc=utf-8 ' . fnameescape(l:tmpfile)
  " Run diff with custom labels so both headers show the original file path
  let l:label = l:origfile
  let l:cmd = 'diff -u --label ' . shellescape(l:label) . ' --label ' . shellescape(l:label) . ' ' . shellescape(l:origfile) . ' ' . shellescape(l:tmpfile)
  let l:patch = system(l:cmd)
  call delete(l:tmpfile)
  if v:shell_error != 0 && empty(l:patch)
    echoerr 'patch-patcher: Failed to generate patch.'
    return
  endif
  if g:patch_patcher_output ==# 'file'
    let l:patchfile = l:origfile . '.patch'
    call writefile(split(l:patch, "\n"), l:patchfile)
    echom 'Patch written to ' . l:patchfile
  else
    " Show patch in a new buffer
    new
    setlocal buftype=nofile bufhidden=wipe noswapfile
    call setline(1, split(l:patch, "\n"))
    setlocal nomodifiable
    file patch-patcher.diff
  endif
endfunction

command! PatchPatcherCreate call <SID>PatchPatcherCreate()

nnoremap <silent> <leader>pp :PatchPatcherCreate<CR>

" End of patch-patcher.vim
