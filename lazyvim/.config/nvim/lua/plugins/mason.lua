return {
  -- LSPs, formatters, linters and debuggers installed (and kept installed) by Mason.
  -- LazyVim extras add their own tools too; listing them here makes the setup explicit.
  {
    "mason-org/mason.nvim",
    opts = {
      ensure_installed = {
        -- lua
        "stylua",
        "shfmt",

        -- react / typescript / web
        "vtsls",
        "prettier",
        "eslint_d",
        "tailwindcss-language-server",
        "js-debug-adapter",

        -- python (basedpyright is the LSP, ruff lints + formats)
        "basedpyright",
        "ruff",
        "debugpy",

        -- go
        "gopls",
        "gofumpt",
        "goimports",
        "golangci-lint",
        "delve",
        "gomodifytags",
        "impl",

        -- sql / postgres
        "sqlfluff",

        -- json / yaml / markdown / docker
        "json-lsp",
        "yaml-language-server",
        "marksman",
        "markdownlint-cli2",
        "markdown-toc",
        "hadolint",
        "dockerfile-language-server",
        "docker-compose-language-service",
      },
    },
  },
}
