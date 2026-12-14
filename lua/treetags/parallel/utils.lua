local utils = require('treetags.main.utils')

local M = {}

-- TODO test this one on different OS's
M.__get_stream_reader = function(prefix)
    return function(_, data, _)
        if not data then
            return
        end
        for _, chunk in ipairs(data) do
            if chunk ~= '' then
                utils.__log(string.format('%s \n', chunk), prefix, vim.log.levels.DEBUG)
            end
        end
    end
end

return M
