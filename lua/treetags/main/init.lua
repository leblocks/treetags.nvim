---Options used when rebuilding a treetags database.
---@class TreetagsDatabaseInitParams
---@field extensions? string[] File extensions to parse; empty parses every file returned by fd.
---@field kinds_filter? string[] Definition kinds to exclude; empty stores every kind.
---@field buffer_size? number Entries to buffer before flushing to the database; defaults to 1000.
---@field incremental? boolean Incrementally reparse changed Git-tracked files.
---@field paths? string[] Explicit paths to drop and reparse; when non-empty, extensions and incremental are ignored.
--- AGENT TODO better description
---@field parallelism? number Number of parallel neovim processes to do parsing; defaults to 1.

---An indexed Tree-sitter definition.
---@class Treetag
---@field column number
---@field kind string
---@field name string
---@field row number
---@field path string

---An indexed file record.
---@class TreetagFile
---@field id number
---@field path string

local database = require('treetags.database')
local database_utils = require('treetags.database.utils')
local query = require('treetags.database.query')
local parallel = require('treetags.parallel')

local M = {}

vim.g.treetags_processing = false
vim.g.treetags_debug_level = vim.log.levels.TRACE

---Clear and asynchronously rebuild the definition index for the current working directory.
---@param params? TreetagsDatabaseInitParams
M.__init_database = function(params)
    vim.g.treetags_processing = true
    params = params or {}
    local extensions = params.extensions or {}
    local kinds_filter = params.kinds_filter or {}
    local buffer_size = params.buffer_size or 5000
    local parallelism = params.parallelism or 1
    parallel.__parse(parallelism, buffer_size, kinds_filter, extensions)
end

---Return all indexed definitions.
---@return Treetag[]
M.__get_all_treetags = function()
    local db = database.__get_db()
    return database_utils.__safe_db_call(function()
        return db:eval(query.get_all_tags())
    end)
end

---Return indexed definitions whose name exactly matches `name`.
---@param name? string Name of a treetag.
---@return Treetag[]
M.__get_treetag_by_name = function(name)
    local db = database.__get_db()
    return database_utils.__safe_db_call(function()
        return db:eval(query.get_tags_by_name(name))
    end)
end

---Return indexed definitions whose name contains `name`.
---Matching intentionally remains case-sensitive to preserve source-language identifier casing.
---@param name? string Partial name of a treetag.
---@return Treetag[]
M.__get_treetag_by_name_glob = function(name)
    local db = database.__get_db()
    return database_utils.__safe_db_call(function()
        return db:eval(query.get_tags_by_name_glob(name))
    end)
end

---Return all indexed files.
---@return TreetagFile[]
M.__get_all_parsed_files = function()
    local db = database.__get_db()
    return database_utils.__safe_db_call(function()
        return db:eval(query.get_all_parsed_files())
    end)
end

---Return indexed files whose path contains `name`.
---Matching intentionally remains case-sensitive.
---@param name? string Partial path of a file.
---@return TreetagFile[]
M.__get_parsed_files_by_name_glob = function(name)
    local db = database.__get_db()
    return database_utils.__safe_db_call(function()
        return db:eval(query.get_parsed_files_by_name_glob(name))
    end)
end

return M
