return {
  "mason-org/mason-lspconfig.nvim",
  dependencies = {
    { "mason-org/mason.nvim", opts = {} },
    "neovim/nvim-lspconfig",
    "saghen/blink.cmp",
  },
  opts = {
    ensure_installed = {
      "basedpyright",
      "lua_ls",
      "bashls",
      "terraformls",
      "yamlls",
      "ts_ls",
      "cssls",
      "html",
      "helm_ls",
      "gopls",
      "rust_analyzer",
      "bicep",
    },
    -- default true: auto-calls vim.lsp.enable() for every Mason-installed
    -- server as it finishes installing.
  },
  config = function(_, opts)
    -- helm_ls's default config only attaches to filetype "helm" /
    -- "yaml.helm-values" (not plain "yaml"), so without this,
    -- templates/*.yaml only gets yamlls — which flags Helm's Go template
    -- syntax ({{ .Values.x }}) as invalid YAML. values.yaml gets the
    -- composite filetype instead, which both yamlls and helm_ls match, so
    -- it keeps YAML validation *and* gets helm_ls's values-schema support.
    vim.filetype.add({
      pattern = {
        [".*/templates/.*%.ya?ml"] = "helm",
        [".*/templates/.*%.tpl"] = "helm",
        [".*/values.*%.ya?ml"] = "yaml.helm-values",
      },
    })

    -- Merge blink.cmp's LSP capabilities into every server's default config
    -- (Mason-managed or not) before any server gets enabled.
    vim.lsp.config("*", {
      capabilities = require("blink.cmp").get_lsp_capabilities(),
    })

    -- yamlls only completes/validates when a schema is associated with the
    -- file, and plain k8s manifests don't match anything by filename. So we
    -- detect manifests by content (top-level apiVersion + kind) and add each
    -- one to yamlls's built-in "kubernetes" schema. CRDs (ArgoCD, Traefik,
    -- cert-manager, ...) are then resolved from apiVersion/kind by yamlls's
    -- CRD store, which is enabled by default.
    vim.lsp.config("yamlls", {
      settings = { yaml = { schemas = { kubernetes = {} } } },
    })

    local function is_k8s_manifest(bufnr)
      local has_api, has_kind = false, false
      for _, line in ipairs(vim.api.nvim_buf_get_lines(bufnr, 0, 50, false)) do
        has_api = has_api or line:match("^apiVersion:") ~= nil
        has_kind = has_kind or line:match("^kind:") ~= nil
      end
      return has_api and has_kind
    end

    local function attach_k8s_schema(client, bufnr)
      local path = vim.api.nvim_buf_get_name(bufnr)
      if path == "" or not is_k8s_manifest(bufnr) then
        return
      end
      local k8s = client.settings.yaml.schemas.kubernetes
      if vim.tbl_contains(k8s, path) then
        return
      end
      table.insert(k8s, path)
      client:notify("workspace/didChangeConfiguration", { settings = client.settings })
    end

    local group = vim.api.nvim_create_augroup("yamlls_kubernetes", { clear = true })
    vim.api.nvim_create_autocmd("LspAttach", {
      group = group,
      callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if client and client.name == "yamlls" then
          attach_k8s_schema(client, args.buf)
        end
      end,
    })
    -- Also re-check on save, so a new file picks up the schema once
    -- apiVersion/kind have been written.
    vim.api.nvim_create_autocmd("BufWritePost", {
      group = group,
      callback = function(args)
        for _, client in ipairs(vim.lsp.get_clients({ bufnr = args.buf, name = "yamlls" })) do
          attach_k8s_schema(client, args.buf)
        end
      end,
    })

    -- basedpyright (not plain pyright, which has no "add import" code action)
    -- doesn't watch .venv/.../site-packages (dot-dirs are excluded),
    -- so after `uv add` an import stays "unresolved" until the server
    -- restarts. uv.lock changes whenever dependencies do, so restart it
    -- when its mtime differs from the last one seen for that project root.
    -- The first check per root only records the mtime.
    local dep_mtimes = {}
    local function dep_file_mtime(root)
      for _, name in ipairs({ "uv.lock", "pyproject.toml" }) do
        local stat = vim.uv.fs_stat(root .. "/" .. name)
        if stat then
          return stat.mtime.sec * 1e9 + stat.mtime.nsec
        end
      end
    end

    local function restart_pyright_on_dep_change()
      for _, client in ipairs(vim.lsp.get_clients({ name = "basedpyright" })) do
        local root = client.root_dir
        local mtime = root and dep_file_mtime(root)
        if mtime then
          local seen = dep_mtimes[root]
          dep_mtimes[root] = mtime
          if seen and seen ~= mtime then
            vim.cmd("lsp restart basedpyright")
            return
          end
        end
      end
    end

    vim.api.nvim_create_autocmd({ "FocusGained", "ShellCmdPost", "TermLeave" }, {
      group = vim.api.nvim_create_augroup("pyright_dep_restart", { clear = true }),
      callback = restart_pyright_on_dep_change,
    })
    -- Record the baseline as soon as basedpyright attaches.
    vim.api.nvim_create_autocmd("LspAttach", {
      group = "pyright_dep_restart",
      callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if client and client.name == "basedpyright" and client.root_dir then
          dep_mtimes[client.root_dir] = dep_mtimes[client.root_dir] or dep_file_mtime(client.root_dir)
        end
      end,
    })

    vim.keymap.set("n", "<leader>lr", "<cmd>lsp restart basedpyright<cr>", { desc = "Restart basedpyright" })

    require("mason-lspconfig").setup(opts)

    -- clangd ships with Xcode Command Line Tools already, so it's not
    -- Mason-managed — nvim-lspconfig provides its default config, we just
    -- need to turn it on.
    vim.lsp.enable("clangd")
  end,
}
