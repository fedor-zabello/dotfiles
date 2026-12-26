return {
	"nvim-treesitter/nvim-treesitter",
	opts = {
		ensure_installed = { "lua", "vim", "vimdoc", "javascript", "typescript", "kotlin" },
		auto_install = true,
		highlight = { enable = true },
		indent = { enable = true },
	},
}
