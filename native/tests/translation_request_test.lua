-- In-memory files only: no user configuration, translation service or hooks.
package.path = "lua/?.lua;" .. package.path
local phonetic_enabled = false
package.preload.input_translation_state = function()
    return {
        set_composition_visible = function() end,
        is_enabled = function() return true end,
        is_phonetic_enabled = function() return phonetic_enabled end,
    }
end
package.preload.socket = function()
    return { gettime = function() return 100 end }
end

local requests, emoji_requests = {}, {}
local cache = {}
local open_handles = 0
io.open = function(path, mode)
    if mode == "a" then
        local rows
        if path:match("input_translation.requests.tsv$") then rows = requests end
        if path:match("input_translation.emoji.requests.tsv$") then rows = emoji_requests end
        assert(rows, "unexpected request path")
        open_handles = open_handles + 1
        return {
            write = function(_, ...)
                rows[#rows + 1] = table.concat({...})
            end,
            close = function() open_handles = open_handles - 1 end,
        }
    end
    assert(mode == "r")
    local lines = {}
    if path:match("translation.providers.yaml$") then
        lines = {"providers:", "  mac_dictionary:", "    enabled: true"}
    elseif path:match("input_translation.cache.tsv$") then
        lines = cache
    elseif path:match("others/emoji%-map.txt$") then
        lines = {"😀 笑脸"}
    else
        assert(path:match("input_translation.emoji.cache.tsv$"), "unexpected read path")
    end
    return {
        lines = function()
            local index = 0
            return function()
                index = index + 1
                return lines[index]
            end
        end,
        close = function() end,
    }
end

local filter = dofile(arg and arg[1] or "lua/input_translation_filter.lua")
local context = { input = "ni", properties = { _translation_input_generation = "1" } }
function context:get_property(name) return self.properties[name] or "" end
function context:set_property(name, value) self.properties[name] = value end
function context:has_menu() return false end
local config = {}
function config:get_string() return nil end
function config:get_int() return nil end
local env = { engine = { context = context, schema = { config = config } } }
local candidate = { text = "你好", type = "phrase", comment = "" }
function candidate:to_shadow_candidate(kind, text, comment)
    return { type = kind, text = text, comment = comment }
end
local input = {}
function input:iter()
    local delivered = false
    return function()
        if delivered then return nil end
        delivered = true
        return candidate
    end
end
yield = coroutine.yield
local function render()
    local task = coroutine.create(function() filter(input, env) end)
    local ok, row = coroutine.resume(task)
    assert(ok, row)
    assert(open_handles == 0, "requests must close before Rime stops pulling")
    return row
end
local function generation(row)
    return row:match("\t([^\t\n]*)\n$")
end

assert(render().comment == "")
assert(#requests == 1)
render()
assert(#requests == 1, "deduplicate repeated filters within the same input")

-- Fast typing can keep the same first candidate while cancelling its request.
context.input = "nihao"
context.properties._translation_input_generation = "2"
render()
assert(#requests == 2, "new input must retry the cancelled candidate immediately")
assert(generation(requests[2]) == "2")

-- A reused menu gets recomposed after the debounce, even with identical input.
context.properties._translation_input_generation = "3"
render()
assert(#requests == 3, "new key generation must not inherit the old retry delay")
render()
assert(#requests == 3)

cache = {"en\t你好\thello\t\tgoogle"}
context.properties._translation_cache_generation = "1"
assert(render().comment:find("hello", 1, true), "show cached translation without moving selection")
local request_count = #requests

phonetic_enabled = true
context.properties._translation_selected_text = candidate.text
context.properties._translation_input_generation = "4"
render()
assert(#requests == request_count + 1 and requests[#requests]:find("\tphonetic\t4\n", 1, true))
context.properties._translation_input_generation = "5"
render()
assert(#requests == request_count + 2, "cancelled phonetic requests also need a new generation")

candidate.text = "😀"
context.properties._translation_selected_text = ""
render()
assert(#emoji_requests == 1 and generation(emoji_requests[1]) == "5")
render()
assert(#emoji_requests == 1)
context.properties._translation_input_generation = "6"
render()
assert(#emoji_requests == 2 and generation(emoji_requests[2]) == "6")
print("PASS: immediate retry after input changes, reused menus, same-input deduplication, cache display, phonetics, Emoji and lazy iterator cleanup")
