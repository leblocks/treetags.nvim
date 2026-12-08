local parse = require('treetags.parse')
local utils = require('treetags.parallel.utils')
local main_utils = require('treetags.main.utils')

local M = {}

local command = {
    'nvim',
    '--headless',
    '-c',
    'lua require("treetags.parallel.worker")',
    '-c',
    'qall!',
}

-- AGENT TODO documentation
M.__parse = function(parallelism, buffer_size, kinds_filter, extensions)
    local files = parse.__get_source_files(extensions)
    local file_batches = main_utils.__batch(files, parallelism)

    local jobs = {}

    for i, file_batch in ipairs(file_batches) do
        local payload =
            utils.__encode({ id = i, paths = file_batch, kinds_filter = kinds_filter, buffer_size = buffer_size })

        local job_id = vim.fn.jobstart(command, {
            cwd = vim.fn.getcwd(),
            -- TODO why output goes only to stderr?
            -- on_stdout = utils.__get_stream_reader('stdout'),
            on_stderr = utils.__get_stream_reader('stderr'),
            on_exit = function(j, code, event)
                vim.print(string.format('[exit job=%d code=%d event=%s]', j, code, tostring(event)))
            end,
        })

        -- TODO handle properly
        if job_id <= 0 then
            utils.__log('failed to start job')
            return nil
        end

        vim.fn.chansend(job_id, payload)
        vim.fn.chanclose(job_id, 'stdin')
        table.insert(jobs, job_id)
    end

    vim.fn.jobwait(jobs)
end

return M
