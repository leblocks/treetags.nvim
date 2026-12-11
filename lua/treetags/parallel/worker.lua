-- TODO tests?
if #vim.api.nvim_list_uis() ~= 0 then
    -- AGENT TODO check grammar in the message
    error('treetags.parallel.worker must be called from headless neovim instance')
end

local os = require('os')
local parse = require('treetags.parse')
local utils = require('treetags.parallel.utils')
local main_utils = require('treetags.main.utils')

-- TODO handle failures
local worker_id = tonumber(os.getenv(utils.__WORKER_ID_ENV_VARIABLE))
local worker_input_path = utils.__get_worker_input_file(worker_id)
local worker_input = utils.__read_payload(worker_input_path)

-- TODO common pattern, wrap!
local success, err = pcall(vim.fs.rm, worker_input_path)
if not success then
    main_utils.__log('failed to clean input file: ' .. worker_input_path .. ' err: ' .. err, '')
end

local worker_output = {}

for _, file in ipairs(worker_input.files) do
    table.insert(worker_output, {
        table_name = 'definitions',
        row = {
            path_id = file.id,
            kind = 'test kind',
            name = file.path,
            row = 1,
            column = 1,
        },
    })
end

local worker_output_path = utils.__get_worker_output_file(worker_id)
utils.__write_payload(worker_output_path, worker_output)
