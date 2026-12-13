-- TEMPORARY FORK (nvim 0.13): upstream vim-tpipeline breaks on Neovim 0.13.
-- 0.13 validates the `fillchar` passed to nvim_eval_statusline() and rejects
-- anything that is not exactly one display cell wide. tpipeline's default
-- fillchar is the control char \x1f, which renders as "^_" (two cells), so
-- every statusline update throws:
--   E5108: Lua: .../tpipeline/main.lua:39: Invalid 'fillchar': expected one
--   single-width character
-- The fix is upstream PR vimpostor/vim-tpipeline#81 (opened 2026-12-10): it
-- evaluates with the single-width noncharacter U+FDD0 and swaps back after
-- the highlight groups are inserted, leaving the split logic untouched.
-- Until that PR is merged, track the author's fork branch. The exact commit
-- is pinned in nvim-pack-lock.json.
--
-- TO REVERT once #81 is merged:
--   1. restore src to 'https://github.com/vimpostor/vim-tpipeline'
--   2. drop the `version` field
--   3. run :packupdate vim-tpipeline
vim.pack.add {
  { src = 'https://github.com/tun43p/vim-tpipeline', version = 'fix-nvim-0.13-fillchar' },
}

vim.opt.termguicolors = true

-- Only hide nvim's own statusline/cmdline when tpipeline will actually pipe it
-- into tmux. Outside tmux (or in a GUI) tpipeline's plugin guard bails out, so
-- laststatus=0 would leave no statusline at all — keep nvim's normal one there.
if vim.env.TMUX and vim.env.TMUX ~= '' and #vim.api.nvim_list_uis() > 0 then
  vim.opt.laststatus = 0
  vim.opt.cmdheight = 0
end

-- Don't clear vimbridge on FocusLost — keep last nvim status visible when switching panes
vim.g.tpipeline_focuslost = 0

-- Don't prepend StatusLine bg (let lualine handle its own background)
vim.g.tpipeline_preservebg = 1

-- tpipeline autoembed; #S is rendered via window_start_flag in tmux config
vim.g.tpipeline_embedopts = {
  "status-left '#(cat #{socket_path}-\\#{session_id}-vimbridge)'",
  "status-right '#(cat #{socket_path}-\\#{session_id}-vimbridge-R)'",
}
