-- DOCS https://github.com/EmmyLuaLs/emmylua-analyzer-rust/blob/main/docs/config/emmyrc_json_EN.md
--- -----------------------------------------------------------------------------

---@type vim.lsp.Config
return {
	settings = {
		Lua = {
			-- https://github.com/EmmyLuaLs/emmylua-analyzer-rust/blob/main/docs/external_format/external_formatter_options_EN.md
			format = {
				externalTool = {
					program = "stylua",
					args = { "-", "--stdin-filepath", "${file}" },
					timeout = 4000
				}
			},
			diagnostics = {
				disable = {}
			},
			completion = {
				callSnippet = true,
				postfix = "." -- useful for `table.insert` and the like
			},
			codeLens = { -- reference count, `vim.lsp.codelens.refresh`
				enable = true
			},
			signature = {
				detailSignatureHelper = true
			},
			strict = {
				requirePath = true,
				typeCall = true
			}
		}
	}
}
