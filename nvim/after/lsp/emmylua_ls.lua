-- DOCS https://github.com/EmmyLuaLs/emmylua-analyzer-rust/blob/main/docs/config/emmyrc_json_EN.md
--------------------------------------------------------------------------------

---@type vim.lsp.Config
return {
	-- Disable formatting in favor of `stylua`
	-- (could also configure via `settings.format.externalTool`, but that conflicts with
	-- conform also recognizing stylua as LSP https://github.com/EmmyLuaLs/emmylua-analyzer-rust/blob/main/docs/external_format/external_formatter_options_EN.md)
	on_attach = function(client, _bufnr)
		client.server_capabilities.documentFormattingProvider = false
		client.server_capabilities.documentRangeFormattingProvider = false
	end,

	---@type lspconfig.settings.emmylua_ls
	settings = {
		emmylua = {
			diagnostics = {
				disable = {
					"unnecessary-if", -- BUG almost only false positives…
				},
				globals = { "vim" }, -- when working on nvim plugins that lack a `.luarc.json`
			},
			completion = {
				callSnippet = true,
				postfix = ".", -- useful for `table.insert` and the like
			},
			codeLens = { -- reference count, `vim.lsp.codelens.refresh`
				enable = true,
			},
			strict = {
				requirePath = false, -- BUG cannot properly resolve paths like `require("undotree")`
				typeCall = true,
			},
		},
	},
}
