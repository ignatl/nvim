-- The default patterns, plus: no new pair right after the same quote, so """ and ``` stay three
require("mini.pairs").setup({
    mappings = {
        ['"'] = { neigh_pattern = '^[^\\"]' },
        ["'"] = { neigh_pattern = "^[^%a\\']" },
        ["`"] = { neigh_pattern = "^[^\\`]" },
    },
})
