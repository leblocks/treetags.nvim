local utils = require('treetags.main.utils')
-- this methods are meant for usage only in worker

local M = {}

-- TODO add current folder name as a file marker to make output intput files unique
local get_worker_file = function(worker_id, name)
    if worker_id == nil or worker_id < 0 then
        error('bad worker id passed "' .. worker_id .. '"')
    end
    -- store files with input\output in the current working directory
    -- under .treetags.nvim folder
    return vim.fs.joinpath(vim.fn.stdpath('state'), name)
end

local open_file = function(path, mode, callback)
    local file, err = io.open(path, mode)

    if not file then
        error('could not open file ' .. path .. ' error: ' .. err)
        return
    end

    local result = callback(file)

    -- make sure file is closed
    pcall(function()
        file:close()
    end, nil)

    return result
end

M.__get_worker_input_file = function(worker_id)
    return get_worker_file(worker_id, string.format('treetags_worker_input_%d.bin', worker_id))
end

M.__get_worker_output_file = function(worker_id)
    return get_worker_file(worker_id, string.format('treetags_worker_output_%d.bin', worker_id))
end

M.__write_payload = function(file_path, payload)
    open_file(file_path, 'w+b', function(f)
        local binary = vim.mpack.encode(payload)
        f:write(binary)
        f:flush()
        f:close()
    end)
end

M.__read_payload = function(file_path)
    return open_file(file_path, 'rb', function(f)
        local binary = f:read('*a')
        f:close()
        return vim.mpack.decode(binary)
    end)
end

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

M.__WORKER_ID_ENV_VARIABLE = 'NEOVIM_TREETAGS_WORKER_ID'

return M
