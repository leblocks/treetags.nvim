local BufferedWriter = require('treetags.database.buffer')
local database = require('treetags.database')
local main_utils = require('treetags.main.utils')
local parse = require('treetags.parse')
local utils = require('treetags.parallel.utils')
local data = require('treetags.parallel.worker.io')

local M = {}

local COMMAND = {
    'nvim',
    '--headless',
    '-c',
    'lua require("treetags.parallel.worker")',
    '-c',
    'qall!',
}

-- TODO pull out methods into parallel/utils
-- TODO tests once finished
-- TODO use object as input?
-- AGENT TODO documentation
M.__parse = function(parallelism, buffer_size, kinds_filter, extensions)
    local start = os.time()
    local files = parse.__get_source_files(extensions)
    table.sort(files, function(a, b) return a > b end)
    local file_batches = main_utils.__batch(files, parallelism)

    main_utils.__log('dropping database')
    database.__drop_db()

    local db = database.__get_db()
    local job_ids = {}
    local worker_ids = {}

    for worker_id, file_batch in ipairs(file_batches) do
        -- prepare payload files with ids in the db
        local worker_input = { kinds_filter = kinds_filter, files = {} }
        for _, file_path in ipairs(file_batch) do
            local path = vim.fs.normalize(file_path)
            local _, id = db:insert('files', { path = path })
            table.insert(worker_input.files, { id = id, path = path })
        end

        local worker_input_file = data.__get_worker_input_file(worker_id)
        data.__write_payload(worker_input_file, worker_input)

        local on_exit = function(j, code, event)
            main_utils.__log(string.format('finished parsing %d files ', #file_batch))
            main_utils.__log(
                string.format('[worker finished job=%d code=%d event=%s]', j, code, tostring(event)),
                '',
                vim.log.levels.DEBUG
            )
        end

        local job_id = vim.fn.jobstart(COMMAND, {
            cwd = vim.fn.getcwd(),
            env = { [data.__WORKER_ID_ENV_VARIABLE] = worker_id },
            on_stdout = utils.__get_stream_reader(string.format('[stdout][%d]', worker_id)),
            on_stderr = utils.__get_stream_reader(string.format('[stderr][%d]', worker_id)),
            on_exit = on_exit,
        })

        -- TODO handle properly
        if job_id <= 0 then
            data.__log('failed to start job')
            return nil
        end

        table.insert(job_ids, job_id)
        table.insert(worker_ids, worker_id)
    end

    -- replace with something that does not block on event loop
    -- wait for all jobs
    vim.fn.jobwait(job_ids)

    local processed = 0
    -- start reading outputs and populate db
    local writer = BufferedWriter:new(database.__get_db(), buffer_size)
    for _, worker_id in ipairs(worker_ids) do
        local path = data.__get_worker_output_file(worker_id)
        local worker_output = data.__read_payload(path)

        for _, entry in ipairs(worker_output) do
            writer:add_to_buffer(entry.table_name, entry.row)
            processed = processed + 1
        end

        local removed, err = pcall(vim.fs.rm, path)
        if not removed then
            main_utils.__log('failed to remove: ' .. path .. ' error: ' .. err, vim.log.levels.DEBUG)
        end
    end

    writer:flush()
    main_utils.__log('creating indexes')
    database.__create_indexes()
    local elapsed = os.difftime(os.time(), start)
    main_utils.__log(
        string.format('processed %d definitions in %d files with %d parallel workers in %d seconds', processed, #files,
            parallelism, elapsed)
    )
end

return M
