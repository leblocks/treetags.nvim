local BufferedWriter = require('treetags.database.buffer')
local database = require('treetags.database')
local history = require('treetags.parse.history')
local parse = require('treetags.parse')
local parse_utils = require('treetags.parse.utils')
local utils = require('treetags.main.utils')

local M = {}

local DROP_FILES_GROUP_SIZE = 100
local DROP_FILES_TIMEOUT_MS = 10000

local drop_files = function(files, timeout)
    if files == nil or #files == 0 then
        return
    end

    local finished = false
    local grouped = utils.__group(files, DROP_FILES_GROUP_SIZE)
    utils.__log('dropping ' .. #files .. ' changed files')
    utils.__scheduled_iteration(grouped, function(count, group, _)
        utils.__log('dropping ' .. #group .. ' files', '', vim.log.levels.DEBUG)
        database.__drop_by_paths(group)

        if count == #grouped then
            finished = true
        end
    end)
    vim.wait(timeout, function()
        return finished
    end)
end

---@param params? TreetagsDatabaseInitParams
M.__init_database = function(params)
    vim.g.treetags_processing = true
    -- TODO is it needed?
    -- vim.g._ts_force_sync_parsing = true
    params = params or {}
    local extensions = params.extensions or {}
    local kinds_filter = params.kinds_filter or {}
    local buffer_size = params.buffer_size or 1000
    local incremental = params.incremental or false
    local paths = params.paths or {}

    local start = os.time()
    local writer = BufferedWriter:new(database.__get_db(), buffer_size)
    local last_commit = history.__get_last_parsed_commit()

    local files = {}

    if #paths > 0 then
        -- normalize input
        for _, path in ipairs(paths) do
            table.insert(files, vim.fs.normalize(path))
        end
        drop_files(files, DROP_FILES_TIMEOUT_MS)
    elseif incremental and last_commit ~= '' then
        -- do not drop by file name if there is no history
        -- in that case __get_changed_source_files will return all files
        local changed_files = parse.__get_changed_source_files(nil, extensions)
        drop_files(changed_files, DROP_FILES_TIMEOUT_MS)

        -- 'd' filter out files that were deleted
        -- so we won't try to reparse those
        files = parse.__get_changed_source_files('d', extensions)
    else
        files = parse.__get_source_files(extensions)
        utils.__log('dropping whole database')
        database.__drop_db()
    end

    local finish = function()
        writer:flush()
        utils.__log('creating indexes')
        database.__create_indexes()
        -- store new entry in parsing history
        local current_commit = parse_utils.__get_commit_hash()
        history.__add_parse_history_entry(current_commit)

        local elapsed = os.difftime(os.time(), start)
        utils.__log('finished processing files ' .. elapsed .. 's elapsed')

        vim.g.treetags_processing = false
        vim.g._ts_force_sync_parsing = false
    end

    if #files == 0 then
        finish()
        return
    end

    utils.__scheduled_iteration(files, function(counter, item, items)
        parse.__parse_file(item, kinds_filter, writer)

        if counter % 100 == 0 then
            utils.__log(string.format('processed %s/%s of files', counter, #items), '')
        end

        if counter == #items then
            finish()
        end
    end)
end

return M
