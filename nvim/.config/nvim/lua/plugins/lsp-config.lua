return {
	{
		"williamboman/mason.nvim",
		config = function()
			require("mason").setup()
		end,
	},
	{
		"williamboman/mason-lspconfig.nvim",
		config = function()
			require("mason-lspconfig").setup({
				ensure_installed = { "lua_ls", "ts_ls", "jdtls", "kotlin_language_server" },
			})
		end,
	},
	{
		"neovim/nvim-lspconfig",
		config = function()
			local capabilities = require("cmp_nvim_lsp").default_capabilities()

			vim.lsp.config("*", { capabilities = capabilities })

			local mason_packages = vim.fn.stdpath("data") .. "/mason/packages"
			local lombok_jar = mason_packages .. "/jdtls/lombok.jar"
			local cache_dir = (vim.env.XDG_CACHE_HOME or vim.uv.os_homedir() .. "/.cache") .. "/jdtls"
			vim.lsp.config("jdtls", {
				cmd = {
					"jdtls",
					"--jvm-arg=-javaagent:" .. lombok_jar,
					"-configuration", cache_dir .. "/config",
					"-data", cache_dir .. "/workspace",
				},
			})

			vim.lsp.enable({ "lua_ls", "ts_ls", "kotlin_language_server", "jdtls" })

			vim.keymap.set("n", "K", vim.lsp.buf.hover, { desc = "Hover" })
			vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })
			vim.keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, { desc = "Code action" })
		end,
	},
}
