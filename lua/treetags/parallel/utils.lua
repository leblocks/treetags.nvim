-- this methods are meant for usage only in worker

local M = {}

local TREETAGS_FOLDER = '.treetags.nvim'

local get_worker_file = function(worker_id, name)
    if worker_id == nil or worker_id < 0 then
        error('bad worker id passed "' .. worker_id .. '"')
    end
    -- store files with input\output in the current working directory
    -- under .treetags.nvim folder
    return vim.fs.joinpath(vim.fn.getcwd(), TREETAGS_FOLDER, name)
end

M.__get_worker_input_file = function(worker_id)
    return get_worker_file(worker_id, string.format('worker_input_%d.bin', worker_id))
end

M.__get_worker_output_file = function(worker_id)
    return get_worker_file(worker_id, string.format('worker_output_%d.bin', worker_id))
end

M.__write_payload = function(file_path, payload)
    local file, err = io.open(file_path, 'w+b')

    if not file then
        error('could not open file ' .. file_path .. ' error: ' .. err)
        return
    end

    local binary = vim.mpack.encode(payload)
    file:write(binary)
    file:flush()
    file:close()
end

M.__read_payload = function(path, payload)
end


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
