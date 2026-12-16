-- AGENT TODO workers must log info only into a file
-- do not pollute stdout \ stderr

-- TODO add test to not commit this stuff enabled by mistake
vim.g.treetags_worker_logging = false

local get_worker_log_file = function(worker_id)
    local file_name = string.format('treetags_worker_%d.log', worker_id)
    return vim.fs.joinpath(vim.fn.stdpath('state'), file_name)
end

return function(worker_id, message)
    if not vim.g.treetags_worker_logging then
        return
    end

    local path = get_worker_log_file(worker_id)
    local file, err = io.open(path, 'a+')

    if not file then
        error('could not open log file ' .. path .. ' error: ' .. err)
        return
    end

    file:write(string.format('[%d][worker-%d] %s\n', os.time(), worker_id, message))
    file:flush()
    file:close()
end
