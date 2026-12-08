local utils = require('treetags.parallel.utils')
local main_utils = require('treetags.main.utils')

local stdin = io.stdin:read('*a')
local payload = utils.__decode(stdin)

vim.g.treetags_processing = false
vim.g.treetags_debug_level = vim.log.levels.TRACE

-- TODO temporary example
for i = 1, #payload.paths do
    -- do not call regular parse here
    -- db writes should be done in the original worker caller, worker will only pass
    -- parsed data back
    -- main_utils.__log('parsing ' .. payload.paths[i], string.format('[%s] ', payload.id), vim.log.levels.DEBUG)
    -- main_utils.__log(string.format('processed [%d/%d]', i, #payload.paths), string.format('[%s] ', payload.id), vim.log.levels.DEBUG)
end

-- TODO put 600000 into utils parallel (or constants)
vim.wait(600000, function()
    -- TODO make sure we have some kind of timeout if
    -- some stuff is not processed in a blocking wayt
    return vim.g.treetags_processing == false
end)
