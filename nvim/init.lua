vim.g.localRepos = vim.env.HOME .. "/Developer"
vim.g.notesDir = vim.env.HOME .. "/Notes"
vim.g.iCloudSync = vim.env.HOME .. "/Library/Mobile Documents/com~apple~CloudDocs/Tech/nvim-data"
vim.g.serverAddress = "/tmp/nvim_server.pipe"
vim.g.openaiApiKeyFile = vim.env.HOME
	.. "/Library/Mobile Documents/com~apple~CloudDocs/Tech/api-keys/openai-api-key.txt"

--------------------------------------------------------------------------------

-- re-open last file
vim.api.nvim_create_autocmd("VimEnter", {
	callback = vim.schedule_wrap(function()
		local notOpenedWithArgs = vim.fn.argc(-1) == 0
		if notOpenedWithArgs and vim.g.neovide then
			local lastFile = vim.iter(vim.v.oldfiles):find(function(file)
				local notGitCommitMsg = vim.fs.basename(file) ~= "COMMIT_EDITMSG"
				local exists = vim.uv.fs_stat(file) ~= nil
				return exists and notGitCommitMsg
			end)
			if lastFile then vim.cmd.edit(lastFile) end
		end
	end),
})

--------------------------------------------------------------------------------
require("config.utils") -- load first for its globals

local sRequire = require("config.utils").safeRequire

sRequire("config.options") -- before plugins, so they are available for them
sRequire("config.neovide-gui-settings") -- have gui settings during plugin installation

sRequire("config.nvim-pack") -- loads plugins
sRequire("personal-plugins.messages-to-notify") -- after plugins, since needing notification plugin
sRequire("config.colorscheme") -- after plugins, since needing colorscheme plugin

sRequire("config.autocmds")
sRequire("config.keybindings")

sRequire("personal-plugins.git-conflict")
sRequire("config.spellfixes")
--------------------------------------------------------------------------------
