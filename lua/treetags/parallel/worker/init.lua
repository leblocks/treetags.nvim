-- AGENT TODO documentation, describe this worker script
if #vim.api.nvim_list_uis() ~= 0 then
    -- AGENT TODO check grammar in the message
    error('treetags.parallel.worker must be called from headless neovim instance')
end

local os = require('os')
local log = require('treetags.parallel.worker.log')
local data = require('treetags.parallel.worker.io')
local parse = require('treetags.parallel.worker.parse')

-- TODO handle failures?
local worker_id = tonumber(os.getenv(data.__WORKER_ID_ENV_VARIABLE))
log(worker_id, 'starting worker')

local worker_input_path = data.__get_worker_input_file(worker_id)
log(worker_id, 'reading payload from ' .. worker_input_path)

local worker_input = data.__read_payload(worker_input_path)
log(worker_id, vim.inspect(worker_input))

local success, err = pcall(vim.fs.rm, worker_input_path)
if not success then
    log(worker_id, 'failed to clean input file: ' .. worker_input_path .. ' err: ' .. err)
end

local worker_output = {}

for _, file in ipairs(worker_input.files) do
    log(worker_id, 'parsing ' .. file.path .. ' with id ' .. file.id)
    local result = parse.__parse_file(file.path, file.id)
    if result then
        table.insert(worker_output, result)
    end
end

local worker_output_path = data.__get_worker_output_file(worker_id)
data.__write_payload(worker_output_path, worker_output)
