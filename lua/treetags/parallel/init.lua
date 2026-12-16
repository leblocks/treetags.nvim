local BufferedWriter = require('treetags.database.buffer')
local database = require('treetags.database')
local main_utils = require('treetags.main.utils')
local parse = require('treetags.parse')
local utils = require('treetags.parallel.utils')
local data = require('treetags.parallel.worker.io')

local M = {}

-- TODO pull out methods into parallel/utils
-- TODO tests once finished
-- TODO use object as input?
-- AGENT TODO documentation
M.__parse = function(parallelism, buffer_size, kinds_filter, extensions)
    local start = os.time()
    local files = parse.__get_source_files(extensions)
    local file_batches = main_utils.__batch(files, parallelism)

    main_utils.__log('dropping database')
    database.__drop_db()

    local db = database.__get_db()
    local job_ids = {}
    local worker_ids = {}

    -- TODO spawn jobs with selected batch_size to not overwork workers
    -- use batch_size and parallelism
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

        local job_id = utils.__spawn_job(worker_id, file_batch)
        table.insert(job_ids, job_id)
        table.insert(worker_ids, worker_id)
    end

    -- replace with something that does not block on event loop
    -- wait for all jobs
    vim.fn.jobwait(job_ids)

    -- start reading outputs and populate db
    local writer = BufferedWriter:new(database.__get_db(), buffer_size)
    for _, worker_id in ipairs(worker_ids) do
        utils.__process_worker_output(worker_id, writer)
    end

    writer:flush()
    main_utils.__log('creating indexes')
    database.__create_indexes()
    local elapsed = os.difftime(os.time(), start)
    main_utils.__log(
        string.format('processed %d files with %d parallel workers in %d seconds', #files, parallelism, elapsed)
    )
end

return M
