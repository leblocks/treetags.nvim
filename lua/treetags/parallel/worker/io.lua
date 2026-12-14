-- AGENT TODO documentation, defines methods to
-- handle worker input and output

local utils = require('treetags.main.utils')

local M = {}

M.__WORKER_ID_ENV_VARIABLE = 'NEOVIM_TREETAGS_WORKER_ID'

local get_worker_file = function(worker_id, name)
    if worker_id == nil or worker_id < 0 then
        error('bad worker id passed "' .. worker_id .. '"')
    end

    -- add dirname to not mix workers from different projects
    local dirname = vim.fs.basename(vim.fn.getcwd())
    local file = string.format('treetags_worker_%s_%d_%s.bin', dirname, worker_id, name)
    return vim.fs.joinpath(vim.fn.stdpath('state'), file)
end

M.__get_worker_input_file = function(worker_id)
    return get_worker_file(worker_id, 'input')
end

M.__get_worker_output_file = function(worker_id)
    return get_worker_file(worker_id, 'output')
end

M.__write_payload = function(file_path, payload)
    utils.__open_file(file_path, 'w+b', function(f)
        local binary = vim.mpack.encode(payload)
        f:write(binary)
        f:flush()
    end)
end

M.__read_payload = function(file_path)
    return utils.__open_file(file_path, 'rb', function(f)
        local binary = f:read('*a')
        return vim.mpack.decode(binary)
    end)
end

return M
