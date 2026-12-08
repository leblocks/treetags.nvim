local M = {}

M.__encode = function(payload)
    return vim.base64.encode(vim.mpack.encode(payload))
end

M.__decode = function(payload)
    return vim.mpack.decode(vim.base64.decode(payload))
end

-- TODO test this one on different OS's
M.__get_stream_reader = function(prefix)
    return function(_, data, _)
        if not data then
            return
        end
        for _, chunk in ipairs(data) do
            if chunk ~= '' then
                vim.print(string.format('[%s] %s\n', prefix, chunk))
            end
        end
    end
end

return M
