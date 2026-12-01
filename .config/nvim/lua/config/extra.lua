return {
    extras = {
        "lang.lua",
        "lang.python",
        "lang.tex",
    },
    lsp = {
        ["lua-language-server"] = {
            setup = {
                settings = {
                    Lua = {
                        diagnostics = {
                            globals = {
                                "vim",
                                "pandoc",
                                "FORMAT",
                                "PANDOC_API_VERSION",
                                "PANDOC_DOCUMENT",
                                "PANDOC_READER_OPTIONS",
                                "PANDOC_SCRIPT_FILE",
                                "PANDOC_STATE",
                                "PANDOC_VERSION",
                                "PANDOC_WRITER_OPTIONS",
                            },
                        },
                    },
                },
            },
        },
    },
}
