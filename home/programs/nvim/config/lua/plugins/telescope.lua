return {
    'nvim-telescope/telescope.nvim', version = '*',
    dependencies = {
        'nvim-lua/plenary.nvim',
        {
          dir = vim.fn.stdpath("data") .. "/nix/telescope-fzf-native",
          name = "telescope-fzf-native.nvim",
        },
    }
}
