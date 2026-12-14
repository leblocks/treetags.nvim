local worker_io = require('treetags.parallel.worker.io')

describe('treetags.parallel.worker.io', function()
    it('__get_worker_input_file - happy', function()
        local path = worker_io.__get_worker_input_file(1)
        assert(path:match('1_input.bin$'))
    end)

    it('__get_worker_input_file - nil', function()
        local success, _ = pcall(worker_io.__get_worker_input_file, nil)
        assert(not success)
    end)

    it('__get_worker_input_file - negative', function()
        local success, _ = pcall(worker_io.__get_worker_input_file, -1)
        assert(not success)
    end)

    it('__get_worker_output_file - happy', function()
        local path = worker_io.__get_worker_output_file(1)
        assert(path:match('1_output.bin$'))
    end)

    it('__get_worker_output_file - nil', function()
        local success, _ = pcall(worker_io.__get_worker_output_file, nil)
        assert(not success)
    end)

    it('__get_worker_output_file - negative', function()
        local success, _ = pcall(worker_io.__get_worker_output_file, -1)
        assert(not success)
    end)

    it('__write_payload', function()
        local path = worker_io.__get_worker_input_file(1)
        local payload = { 'this is a test payload', test = { 'another test' } }
        worker_io.__write_payload(path, payload)
    end)

    it('__read_payload', function()
        local path = worker_io.__get_worker_input_file(1)
        local payload = { one = 'this is a test payload', two = { 'another test' } }
        worker_io.__write_payload(path, payload)
        local decoded = worker_io.__read_payload(path)
        assert(decoded.one == payload.one)
        assert(decoded.two[1] == payload.two[1])
    end)
end)
