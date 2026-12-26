return {
    on_init = function(client)
        -- K shows only the types and docs from basedpyright
        client.server_capabilities.hoverProvider = false
    end,
}
