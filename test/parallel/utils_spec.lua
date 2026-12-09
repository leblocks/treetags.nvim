local utils = require('treetags.parallel.utils')

describe('treetags.parallel.utils', function()
    it('__get_worker_input_file - happy', function()
        local path = utils.__get_worker_input_file(1)
        assert(path:match('worker_input_1.bin$'))
    end)

    it('__get_worker_input_file - nil', function()
        local success, _ = pcall(utils.__get_worker_input_file, nil)
        assert(not success)
    end)

    it('__get_worker_input_file - negative', function()
        local success, _ = pcall(utils.__get_worker_input_file, -1)
        assert(not success)
    end)

    it('__get_worker_output_file - happy', function()
        local path = utils.__get_worker_output_file(1)
        assert(path:match('worker_output_1.bin$'))
    end)

    it('__get_worker_output_file - nil', function()
        local success, _ = pcall(utils.__get_worker_output_file, nil)
        assert(not success)
    end)

    it('__get_worker_output_file - negative', function()
        local success, _ = pcall(utils.__get_worker_output_file, -1)
        assert(not success)
    end)

    it('__write_payload', function()
        local path = utils.__get_worker_input_file(1)
        local payload = { 'this is test payload', test = { 'another test' } }
        utils.__write_payload(path, payload)
    end)
end)
