if #vim.api.nvim_list_uis() ~= 0 then
    -- AGENT TODO check grammar in the message
    error('treetags.parallel.worker must be called from headless neovim instance')
end

local os = require('os')
local utils = require('treetags.parallel.utils')

-- TODO handle failures
local worker_id = tonumber(os.getenv(utils.__WORKER_ID_ENV_VARIABLE))
local input_path = utils.__get_worker_input_file(worker_id)
local input = utils.__read_payload(input_path)

-- TODO common pattern, wrap!
local success, err = pcall(vim.fs.rm, input_path)
if not success then
    error('failed to clean input file: ' .. input_path .. ' err: ' .. err)
end

local output = {}
for i = 1, #input do
    -- TODO do here actual parsing
    table.insert(output, {
        table_name = 'definitions',
        row = {
            path_id = input[i].id,
            kind = 'test kind',
            name = input[i].path,
            row = 1,
            column = 1,
        },
    })
end

local output_path = utils.__get_worker_output_file(worker_id)
utils.__write_payload(output_path, output)
