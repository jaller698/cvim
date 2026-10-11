return {
  '3rd/time-tracker.nvim',
  dependencies = {
    '3rd/sqlite.nvim',
  },
  event = 'VeryLazy',
  opts = {
    data_file = '~/Documents/neovim-time-tracker.db',
  },
}
