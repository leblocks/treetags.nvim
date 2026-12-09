local utils = require('treetags.main.utils')

describe('utils', function()
    it('__block_on_processing - stops on processing', function()
        vim.g.treetags_processing = true

        local called = false
        utils.__block_on_processing(function()
            called = true
        end)

        assert(not called)

        -- restore global value
        vim.g.treetags_processing = false
    end)

    it('__block_on_processing - returns result', function()
        vim.g.treetags_processing = false
        local called = false
        local result = utils.__block_on_processing(function()
            called = true
            return 42
        end)

        assert(called)
        assert(result == 42)
    end)

    it('__scheduled_iteration - empty table', function()
        local called = false
        utils.__scheduled_iteration({}, function(_, _, _)
            called = true
        end)
        assert(not called)
    end)

    it('__scheduled_iteration - nil', function()
        local called = false
        utils.__scheduled_iteration(nil, function(_, _, _)
            called = true
        end)
        assert(not called)
    end)

    it('__scheduled_iteration - happy path', function()
        local entries = {
            'test',
            'test1',
            'test2',
            'test3',
        }

        local call_count = 0

        utils.__scheduled_iteration(entries, function(i, item, items)
            assert(items[i] == item)
            assert(entries[i] == item)
            assert(#items == #entries)
            call_count = call_count + 1
        end)

        vim.wait(1000, function()
            return call_count == #entries
        end)

        assert(call_count == #entries)
    end)

    it('__escape_ansi - escapes correctly', function()
        local tests = {
            {
                expected_output = 'processed 100/10188 of files',
                input = '^[[?9001h^[[?1004h^[[?25l^[[2J^[[m^[[H^[[?25hprocessed 100/10188 of files',
            },
            {
                expected_output = 'processed 100/448 of files',
                input = '^[[?9001h^[[?1004h^[[?25l^[[2J^[[m^[[H^[[?25hprocessed 100/448 of files',
            },
            {
                expected_output = 'processed 400/448 of files',
                input = 'processed 400/448 of files^[[?9001l^[[?1004l',
            },
            {
                expected_output = 'treetags: "processed 100/10188 of files processed 100/10188 of files',
                input = 'treetags: \27[?9001h\27[?1004h\27[?25l\27[2J\27[m\27[H\27['
                    .. '?25h"processed 100/10188 of files processed 100/10188 of files',
            },
        }

        for _, test in ipairs(tests) do
            assert(test.expected_output, utils.__escape_ansi(test.input))
        end
    end)

    it('__escape_ansi - does not escapes regular string', function()
        assert('test' == utils.__escape_ansi('test'))
    end)

    it('__log - level OFF', function()
        vim.g.treetags_debug_level = vim.log.levels.OFF
        local calls = 0
        vim.notify = function(_, level)
            calls = calls + 1
        end

        utils.__log('test', '', vim.log.levels.TRACE)
        utils.__log('test', '', vim.log.levels.DEBUG)
        utils.__log('test', '', vim.log.levels.INFO)
        utils.__log('test', '', vim.log.levels.WARN)
        utils.__log('test', '', vim.log.levels.ERROR)

        assert(calls == 0)
    end)

    it('__log - level TRACE', function()
        vim.g.treetags_debug_level = vim.log.levels.TRACE
        local calls = 0
        vim.notify = function(_, _)
            calls = calls + 1
        end

        utils.__log('test', '', vim.log.levels.TRACE)
        utils.__log('test', '', vim.log.levels.DEBUG)
        utils.__log('test', '', vim.log.levels.INFO)
        utils.__log('test', '', vim.log.levels.WARN)
        utils.__log('test', '', vim.log.levels.ERROR)

        assert(calls == 5)
    end)

    it('__log - level DEBUG', function()
        vim.g.treetags_debug_level = vim.log.levels.DEBUG
        local calls = 0
        vim.notify = function(_, _)
            calls = calls + 1
        end

        utils.__log('test', '', vim.log.levels.TRACE)
        utils.__log('test', '', vim.log.levels.DEBUG)
        utils.__log('test', '', vim.log.levels.INFO)
        utils.__log('test', '', vim.log.levels.WARN)
        utils.__log('test', '', vim.log.levels.ERROR)

        assert(calls == 4)
    end)

    it('__log - level INFO', function()
        vim.g.treetags_debug_level = vim.log.levels.INFO
        local calls = 0
        vim.notify = function(_, _)
            calls = calls + 1
        end

        utils.__log('test', '', vim.log.levels.TRACE)
        utils.__log('test', '', vim.log.levels.DEBUG)
        utils.__log('test', '', vim.log.levels.INFO)
        utils.__log('test', '', vim.log.levels.WARN)
        utils.__log('test', '', vim.log.levels.ERROR)

        assert(calls == 3)
    end)

    it('__log - level ERROR', function()
        vim.g.treetags_debug_level = vim.log.levels.ERROR
        local calls = 0
        vim.notify = function(_, _)
            calls = calls + 1
        end

        utils.__log('test', '', vim.log.levels.TRACE)
        utils.__log('test', '', vim.log.levels.DEBUG)
        utils.__log('test', '', vim.log.levels.INFO)
        utils.__log('test', '', vim.log.levels.WARN)
        utils.__log('test', '', vim.log.levels.ERROR)

        assert(calls == 1)
    end)

    it('__contains - happy path', function()
        local dummy = { 'banana', 'apple' }
        assert(utils.__contains(dummy, 'apple'))
        assert(not utils.__contains(dummy, 'meow'))
    end)

    it('__contains - nill entries', function()
        assert(not utils.__contains(nil, 'apple'))
    end)

    it('__contains - empty entries', function()
        assert(not utils.__contains({}, 'apple'))
    end)

    it('__group - empty or null entries', function()
        assert(#utils.__group({}, 0) == 0)
        assert(#utils.__group(nil, 0) == 0)
    end)

    it('__group - negative length', function()
        local entries = { 1, 2, 3, 4, 5 }
        local groups = utils.__group(entries, -1)
        assert(#groups == 1)
        assert(#groups[1] == #entries)
    end)

    it('__group - length is larger than entries size', function()
        local entries = { 1, 2, 3, 4, 5 }
        local groups = utils.__group(entries, 10000000000)
        assert(#groups == 1)
        assert(#groups[1] == #entries)
    end)

    it('__group - length is equal to entries size', function()
        local entries = { 1, 2, 3, 4, 5 }
        local groups = utils.__group(entries, #entries)
        assert(#groups == 1)
        assert(#groups[1] == #entries)
    end)

    it('__group - happy flow', function()
        local entries = { 1, 2, 3, 4, 5 }
        local groups = utils.__group(entries, 2)
        assert(#groups[1] == 2)
        assert(groups[1][1] == 1)
        assert(groups[1][2] == 2)
        assert(#groups[2] == 2)
        assert(groups[2][1] == 3)
        assert(groups[2][2] == 4)
        assert(#groups[3] == 1)
        assert(groups[3][1] == 5)
    end)

    it('__group - happy flow - length 1', function()
        local entries = { 1, 2, 3, 4, 5 }
        local groups = utils.__group(entries, 1)
        assert(#groups == #entries)
        assert(#groups[1] == 1)
        assert(groups[1][1] == 1)
        assert(#groups[2] == 1)
        assert(groups[2][1] == 2)
        assert(#groups[3] == 1)
        assert(groups[3][1] == 3)
        assert(#groups[4] == 1)
        assert(groups[4][1] == 4)
        assert(#groups[5] == 1)
        assert(groups[5][1] == 5)
    end)

    it('__batch - happy flow even', function()
        local entries = {}
        for i = 1, 100 do
            table.insert(entries, i)
        end

        local batches = utils.__batch(entries, 5)
        assert(#batches == 5)
        for _, batch in ipairs(batches) do
            assert(#batch == 20)
        end
    end)

    it('__batch - happy flow odd', function()
        local entries = {}
        for i = 1, 49 do
            table.insert(entries, i)
        end

        local batches = utils.__batch(entries, 5)

        assert(#batches == 6)
        assert(#batches[1] == 9)
        assert(#batches[2] == 9)
        assert(#batches[3] == 9)
        assert(#batches[4] == 9)
        assert(#batches[5] == 9)
        assert(#batches[6] == 4)
    end)
end)
