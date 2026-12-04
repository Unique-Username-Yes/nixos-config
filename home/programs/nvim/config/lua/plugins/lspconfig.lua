local servers = {
  "bashls",
  "lua_ls",
  "pyright",
  -- dev shell servers
  "nixd"
}

return {
  "neovim/nvim-lspconfig",
  event = { "BufReadPre", "BufNewFile" },
  dependencies = { "saghen/blink.cmp" },
  config = function()
    vim.lsp.config("*", {
      capabilities = require("blink.cmp").get_lsp_capabilities(),
    })

    vim.lsp.config("lua_ls", {
      settings = { Lua = { diagnostics = { globals = { "vim" } } } },
    })

    vim.lsp.config("nixd", {
      on_init = function(client)
        local root = client.root_dir
        if not root or vim.fn.filereadable(root .. "/flake.nix") == 0 then
          return -- not a flake: nixd runs with its defaults
        end

        local flake = ('(builtins.getFlake "%s")'):format(root)
        local nixd = {
          nixpkgs = { expr = ("import %s.inputs.nixpkgs { }"):format(flake) },
          formatting = { command = { "nixfmt" } },
        }

        if vim.fn.isdirectory(root .. "/hosts/desktop") == 1 then
          nixd.options = {
            nixos = { expr = flake .. ".nixosConfigurations.desktop.options" },
            home_manager = {
              expr = flake .. ".nixosConfigurations.desktop.options.home-manager.users.type.getSubOptions []",
            },
          }
        end

        client.config.settings = vim.tbl_deep_extend("force", client.config.settings or {}, { nixd = nixd })
        client:notify("workspace/didChangeConfiguration", { settings = client.config.settings })
      end,
    })

    for _, name in ipairs(servers) do
      local cmd = vim.lsp.config[name] and vim.lsp.config[name].cmd
      if type(cmd) == "table" and vim.fn.executable(cmd[1]) == 1 then
        vim.lsp.enable(name)
      end
    end
  end,
}
