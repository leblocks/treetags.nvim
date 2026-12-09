local utils = require('treetags.parallel.utils')

local os = require('os')

-- TODO add guards for headless only run
-- TODO handle failures
-- TODO put this one inside constants
local worker_id = tonumber(os.getenv('NEOVIM_TREETAGS_WORKER_ID'))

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
        path_id = input[i].id,
        kind = 'test kind',
        name = input[i].path,
        row = 1,
        column = 1,
    })
end

local output_path = utils.__get_worker_output_file(worker_id)
utils.__write_payload(output_path, output)
