local utils = require('treetags.main.utils')

local M = {}

local extensions_to_skip = {}

-- TODO test
-- AGENT TODO docstring
---@return vim.treesitter.LanguageTree
M.__get_language_tree = function(file_content, parser_name)
    -- TODO
end

-- AGENT TODO documentation
M.__should_skip_extension = function(extension)
    return utils.__contains(extensions_to_skip, extension)
end

M.__get_parser_name = function(file_path)
    local parser_name = parse.__get_parser_name(file_path)

    if not parser_name then
        -- TODO log
        return nil
    end

    if not vim.treesitter.language.add(parser_name) then
        -- TODO log
        return nil
    end
end

M.__get_query = function(parser_name)
    return vim.treesitter.query.get(parser_name, 'locals')
end

M.__skip_extension_next_time = function(extension)
    table.insert(extensions_to_skip, extension)
end

M.__parse_file = function(file_path, path_id)
    local extension = vim.fs.ext(file_path)

    if M.__should_skip_extension(extension) then
        utils.__log('skipping file extension: ' .. extension, nil, vim.log.levels.DEBUG)
        return nil
    end

    local parser_name = ''
end

return M
