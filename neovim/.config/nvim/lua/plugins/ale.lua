return {
  "dense-analysis/ale",
  event = { "BufReadPre", "BufNewFile" },
  init = function()
    -- nvim-lspconfig owns LSP-protocol features (diagnostics, hover,
    -- go-to-definition) here; keep ALE to its own linters/fixers only.
    vim.g.ale_disable_lsp = 1

    vim.g.ale_linters = {
      go = { "gofmt", "golangci-lint" },
      rust = { "cargo" },
    }
    vim.g.ale_fixers = {
      go = { "gofmt", "goimports" },
      rust = { "rustfmt" },
    }
  end,
}
