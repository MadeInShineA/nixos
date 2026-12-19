# Language servers. Apart from nixd they are NOT installed here: they come from project
# flakes (direnv), and a server is only enabled when its binary is on PATH.
{ lib, ... }:
let
  servers = [
    "nixd" # nix
    "tinymist" # typst
    "codebook" # spell checking
    "taplo" # toml
    "vue_ls" # vue
    "vtsls" # typescript (needed by vue_ls)
    "intelephense" # php
    "nushell" # nu
    "dockerls" # dockerfile
    "metals" # scala
    "hls" # haskell
    "r_language_server" # r
    "clangd" # c / cpp / cuda
    "gleam" # gleam
    "jdtls" # java
    "gopls" # go
    "rust_analyzer" # rust
    "ruff" # python (lint + format)
    "basedpyright" # python (types)
    "lua_ls" # lua
    "marksman" # markdown
    "html" # html (vscode-langservers-extracted)
    "cssls" # css (vscode-langservers-extracted)
    "jsonls" # json (vscode-langservers-extracted)
    "eslint" # js/ts lint (vscode-langservers-extracted)
  ];

  # Completion of packages and NixOS / home-manager options, taken from this
  # config's flake (the checkout in ~/nixos)
  flake = ''(builtins.getFlake "/home/madeinshinea/nixos")'';
  nixdSettings = {
    formatting.command = [ "nixfmt" ];
    nixpkgs.expr = "import ${flake}.inputs.nixpkgs { }";
    options = {
      nixos.expr = "${flake}.nixosConfigurations.laptop.options";
      home-manager.expr = "${flake}.nixosConfigurations.laptop.options.home-manager.users.type.getSubOptions [ ]";
    };
  };
in
{
  flake.modules.nixvim.nvim =
    { lib, pkgs, ... }:
    {
      # Default server configs (cmd, filetypes, root markers)
      plugins.lspconfig.enable = true;

      # nixd is bundled (the others come from project flakes); anything already on PATH wins
      extraPackagesAfter = with pkgs; [ nixd ];

      lsp = {
        inlayHints.enable = true;

        # Configure every server without installing or starting it ...
        servers =
          lib.recursiveUpdate
            (lib.genAttrs servers (_: {
              enable = true;
              package = null;
              activate = false;
            }))
            {
              rust_analyzer.config.settings.rust-analyzer.check.command = "clippy";
              nixd.config.settings.nixd = nixdSettings;
            };

        # Also built in (Neovim 0.11+): grn rename, gra code action,
        # grr references, gri implementation, grt type definition,
        # gO document symbols, K hover, <C-s> signature help (insert mode)
        keymaps = [
          {
            key = "gd";
            lspBufAction = "definition";
            options.desc = "Goto definition";
          }
          {
            key = "gy";
            lspBufAction = "type_definition";
            options.desc = "Goto type definition";
          }
          {
            key = "<leader>r";
            lspBufAction = "rename";
            options.desc = "Rename";
          }
          {
            mode = [
              "n"
              "v"
            ];
            key = "<leader>a";
            lspBufAction = "code_action";
            options.desc = "Code action";
          }
        ];
      };

      # ... then start only the ones whose binary is available
      # (re-run when the environment changes, e.g. by ./direnv.nix)
      lsp.luaConfig.post = ''
        function _G.enable_available_lsp_servers()
          for _, name in ipairs(${lib.nixvim.toLuaObject servers}) do
            local cmd = vim.lsp.config[name] and vim.lsp.config[name].cmd
            if not vim.lsp.is_enabled(name)
              and (type(cmd) == "function" or (type(cmd) == "table" and vim.fn.executable(cmd[1]) == 1)) then
              vim.lsp.enable(name)
            end
          end
        end
        _G.enable_available_lsp_servers()

        -- Inlay hints are requested once on attach, while the server is still
        -- indexing (empty result). Re-request them when it finishes some work.
        vim.api.nvim_create_autocmd("LspProgress", {
          pattern = "end",
          callback = function(ev)
            vim.lsp.handlers["workspace/inlayHint/refresh"](nil, nil, { client_id = ev.data.client_id, method = "workspace/inlayHint/refresh" })
          end,
        })
      '';

      keymaps = [
        {
          mode = "n";
          key = "<leader>h";
          action.__raw = ''
            function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
            end
          '';
          options.desc = "Toggle inlay hints";
        }
      ];
    };
}
