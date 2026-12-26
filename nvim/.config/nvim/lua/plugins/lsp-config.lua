--- Find a stable JDK for JVM-based language servers.
---
--- The system default JDK here is 25, which is too new for
--- kotlin-language-server and jdtls: their bundled Kotlin/IntelliJ runtime
--- crashes with `java.lang.IllegalArgumentException: 25.0.5.1` when parsing
--- the Java version. Prefer JAVA_HOME, then a JDK 17/21 from ~/.jdks or
--- common system locations.
local function find_java_home()
	if vim.env.JAVA_HOME and vim.env.JAVA_HOME ~= "" then
		return vim.env.JAVA_HOME
	end

	local function has_java(dir)
		return dir ~= nil
			and (vim.uv.fs_stat(dir .. "/bin/java") ~= nil
				or vim.uv.fs_stat(dir .. "/Contents/Home/bin/java") ~= nil)
	end

	local candidates = {}

	local jdks_dir = vim.fn.expand("~/.jdks")
	local handle = vim.uv.fs_scandir(jdks_dir)
	if handle then
		while true do
			local name = vim.uv.fs_scandir_next(handle)
			if not name then
				break
			end
			table.insert(candidates, jdks_dir .. "/" .. name)
		end
	end

	vim.list_extend(candidates, {
		"/usr/lib/jvm/java-21-openjdk",
		"/usr/lib/jvm/java-17-openjdk",
		"/usr/lib/jvm/java-21-openjdk-amd64",
	})

	-- Prefer LTS 17/21, which the bundled Kotlin compiler understands.
	for _, dir in ipairs(candidates) do
		if (dir:find("21", 1, true) or dir:find("17", 1, true)) and has_java(dir) then
			return dir
		end
	end
	for _, dir in ipairs(candidates) do
		if has_java(dir) then
			return dir
		end
	end
	return nil
end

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

			local java_home = find_java_home()
			if java_home then
				vim.lsp.config("kotlin_language_server", { cmd_env = { JAVA_HOME = java_home } })
			end

			local mason_packages = vim.fn.stdpath("data") .. "/mason/packages"
			local lombok_jar = mason_packages .. "/jdtls/lombok.jar"
			local cache_dir = (vim.env.XDG_CACHE_HOME or vim.uv.os_homedir() .. "/.cache") .. "/jdtls"
			local jdtls_config = {
				cmd = {
					"jdtls",
					"--jvm-arg=-javaagent:" .. lombok_jar,
					"-configuration", cache_dir .. "/config",
					"-data", cache_dir .. "/workspace",
				},
			}
			if java_home then
				jdtls_config.cmd_env = { JAVA_HOME = java_home }
			end
			vim.lsp.config("jdtls", jdtls_config)

			vim.lsp.enable({ "lua_ls", "ts_ls", "kotlin_language_server", "jdtls" })

			vim.keymap.set("n", "K", vim.lsp.buf.hover, { desc = "Hover" })
			vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })
			vim.keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, { desc = "Code action" })
		end,
	},
}
