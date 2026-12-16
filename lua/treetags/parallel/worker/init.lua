-- AGENT TODO documentation, describe this worker script
if #vim.api.nvim_list_uis() ~= 0 then
    -- AGENT TODO check grammar in the message
    error('treetags.parallel.worker must be called from headless neovim instance')
end

local os = require('os')
local log = require('treetags.parallel.worker.log')
local data = require('treetags.parallel.worker.io')
local utils = require('treetags.main.utils')
local parse = require('treetags.parse')

local worker_id = tonumber(os.getenv(data.__WORKER_ID_ENV_VARIABLE))
local logger = function(message) log(worker_id, message) end
logger('starting worker')

local worker_input_path = data.__get_worker_input_file(worker_id)
logger('reading payload from ' .. worker_input_path)

local worker_input = data.__read_payload(worker_input_path)
logger(vim.inspect(worker_input))

local success, err = pcall(vim.fs.rm, worker_input_path)
if not success then
    logger('failed to clean input file: ' .. worker_input_path .. ' err: ' .. err)
end

local worker_output = {}


local finished = false
utils.__scheduled_iteration(worker_input.files, function(count, file, files)
     local definitions = parse.__parse_file(file.path, file.id, worker_input.kinds_filter, logger)
     for i = 1, #definitions do
         worker_output[#worker_output + 1] = definitions[i]
     end

     if count == #files then
      finished = true
     end
end)

-- TODO timeout
vim.wait(10000, function() return finished end)

-- for _, file in ipairs(worker_input.files) do
--     local definitions = parse.__parse_file(file.path, file.id, worker_input.kinds_filter, logger)
--     for i = 1, #definitions do
--         worker_output[#worker_output + 1] = definitions[i]
--     end
-- end

local worker_output_path = data.__get_worker_output_file(worker_id)
data.__write_payload(worker_output_path, worker_output)
