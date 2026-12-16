local utils = require('treetags.main.utils')
local io = require('treetags.parallel.worker.io')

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

M.__spawn_job = function(worker_id, file_batch)
    local COMMAND = {
        'nvim',
        '--headless',
        '-c',
        'lua require("treetags.parallel.worker")',
        '-c',
        'qall!',
    }

    local on_exit = function(j, code, event)
        utils.__log(string.format('finished parsing %d files ', #file_batch))
        utils.__log(
            string.format('[worker finished job=%d code=%d event=%s]', j, code, tostring(event)),
            '',
            vim.log.levels.DEBUG
        )
    end

    local job_id = vim.fn.jobstart(COMMAND, {
        cwd = vim.fn.getcwd(),
        env = { [io.__WORKER_ID_ENV_VARIABLE] = worker_id },
        on_stdout = M.__get_stream_reader(string.format('[stdout][%d]', worker_id)),
        on_stderr = M.__get_stream_reader(string.format('[stderr][%d]', worker_id)),
        on_exit = on_exit,
    })

    if job_id <= 0 then
        utils.__log('failed to start job ' .. job_id .. ' worker ' .. worker_id)
    end

    return job_id
end

M.__process_worker_output = function(worker_id, writer)
    local path = io.__get_worker_output_file(worker_id)
    local worker_output = io.__read_payload(path)
    local finished = false

    utils.__scheduled_iteration(worker_output, function(count, entry, entries)
        writer:add_to_buffer(entry.table_name, entry.row)
        if count == #entries then
            local removed, err = pcall(vim.fs.rm, path)
            if not removed then
                utils.__log('failed to remove: ' .. path .. ' error: ' .. err, vim.log.levels.DEBUG)
            end
            finished = true
        end
    end)

    -- TODO define timout
    vim.wait(100000, function() return finished end)
end

return M
