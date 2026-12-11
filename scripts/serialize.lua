--- pprint.lua: readable dumps of Lua table graphs that contain cycles or shared tables.
---
--- Each table is printed in full once in the shallowest path to it,
--- found breadth-first. (its loc) Every other place it
--- appears shows a one-line reference to that home instead.
--- 
--- Tables that appear more than once get a YAML-style anchor where they're
--- printed in full (&N). Each reference to them shows the matching alias (*N)
--- before the ref path.
---
--- Usage:
---   local pprint = require("pprint")
---   log(pprint(reactor, { name = "reactor", skip_keys = { heatmap = true } }))

---@class PPrintOptions
---@field name string?        Label for the root in output and ref paths (default "root")
---@field max_depth int?      Tables deeper than this print as "{... N entries}" (root is depth 0)
---@field width int?          Max line width for putting a table on one line (default 100)
---@field skip_keys table<any, true>?  Fields whose values are printed as <skipped>
---@field describe (fun(t: table): string?)?  Tag appended to refs (default: type#id)

local KEYWORDS = {}
for w in ([[and break do else elseif end false for function goto if in
            local nil not or repeat return then true until while]]):gmatch("%a+") do
  KEYWORDS[w] = true
end

local function is_identifier(s)
  return type(s) == "string" and not KEYWORDS[s] and s:match("^[%a_][%w_]*$") ~= nil
end

local ESC = { ['"'] = '\\"', ["\\"] = "\\\\", ["\n"] = "\\n", ["\r"] = "\\r", ["\t"] = "\\t" }
---@return string
local function quote(s)
    return '"' .. (s:gsub('[%c"\\]', function(c)
        return ESC[c] or ("\\%03d"):format(c:byte())
    end)) .. '"'
end

---@return string
local function format_number(n)
    if n ~= n then return "nan" end
    if n == math.huge then return "inf" end
    if n == -math.huge then return "-inf" end
    if n == math.floor(n) and n >= -2 ^ 53 and n <= 2 ^ 53 then
        return ("%d"):format(n)
    end
    return ("%.14g"):format(n)
end

---@return string
local function safe_tostring(v)
    local ok, s = pcall(tostring, v)
    return ok and s or ("<" .. type(v) .. ": tostring failed>")
end

--- Anything that isn't a table.
---@return string
local function scalar(v)
    local t = type(v)
    if t == "string" then return quote(v) end
    if t == "number" then return format_number(v) end
    if t == "boolean" or t == "nil" then return tostring(v) end
    if t == "function" then return "<function>" end
    return safe_tostring(v) -- userdata, thread
end

-- Key order: numbers ascending, then strings, then false/true, then anything else.
local TYPE_RANK = { number = 1, string = 2, boolean = 3 }
---@param a any
---@param b any
---@return boolean
local function key_lt(a, b)
    local ta, tb = type(a), type(b)
    local ra, rb = TYPE_RANK[ta] or 4, TYPE_RANK[tb] or 4
    if ra ~= rb then return ra < rb end
    if ra == 1 or ra == 2 then return a < b end
    if ra == 3 then return (not a) and b end
    return safe_tostring(a) < safe_tostring(b)
end

--- Sorted keys, plus whether the keys are exactly 1..n (so it can print as a list).
---@param t table
local function sorted_keys(t)
    local keys, n = {}, 0
    for k in next, t do
        n = n + 1
        keys[n] = k
    end
    table.sort(keys, key_lt)
    local seq = true
    for i = 1, n do
        if keys[i] ~= i then
        seq = false
        break
        end
    end
    return keys, seq
end

-- What goes inside [ ]. Table keys are shown by tostring and not expanded.
---@param k any
---@return string
local function bracket_key(k)
    if type(k) == "table" then return "<" .. safe_tostring(k) .. ">" end
    return scalar(k)
end

---@param k any
---@return string
local function path_segment(k)
    if is_identifier(k) then return "." .. k end
    return "[" .. bracket_key(k) .. "]"
end

---@param k any
---@return string
local function key_label(k)
  if is_identifier(k) then return k end
  return "[" .. bracket_key(k) .. "]"
end

---@param t table
local function default_describe(t)
  local ty, id = rawget(t, "type"), rawget(t, "id")
  if type(ty) ~= "string" then ty = nil end
  if type(id) == "number" then
    id = format_number(id)
  elseif type(id) ~= "string" then
    id = nil
  end
  if ty and id then return ty .. "#" .. id end
  if id then return "#" .. id end
  return ty
end

local INDENT = "  "

---@param root any
---@param opts PPrintOptions?
---@return string
local function pprint(root, opts)
    opts = opts or {}
    local name = opts.name or "root"
    local max_depth = opts.max_depth
    local width = opts.width or 100
    local skip = opts.skip_keys or {}
    local describe = opts.describe or default_describe

    if type(root) ~= "table" then
        return name .. " = " .. scalar(root)
    end

    -- first pass is a breadth-first table walk that locates each table and counts how many times
    -- it appears in the output.
    ---@type table<table, string>
    local home_path   = { [root] = name } -- table -> path string
    -- table -> parent table at its home loc
    ---@type table<table, table>
    local home_parent = {}
    ---@type table<table, any>
    -- table -> key under that parent
    local home_key    = {}
    ---@type table<table, int>
    local depth_of    = { [root] = 0 }
    ---@type table<table, int>
    local seen_count  = { [root] = 1 }
    local keys_of, seq_of = {}, {}

    local queue, head = { root }, 1
    while queue[head] do
        local t = queue[head]
        head = head + 1
        local d = depth_of[t]
        if not max_depth or d <= max_depth then
        local keys, seq = sorted_keys(t)
        keys_of[t], seq_of[t] = keys, seq
        for i = 1, #keys do
            local k = keys[i]
            local v = rawget(t, k)
            if type(v) == "table" and not skip[k] then
            seen_count[v] = (seen_count[v] or 0) + 1
            if home_path[v] == nil then
                home_path[v]   = home_path[t] .. path_segment(k)
                home_parent[v] = t
                home_key[v]    = k
                depth_of[v]    = d + 1
                queue[#queue + 1] = v
            end
            end
        end
        end
    end

    -- number anchjors in the order their tables will be printed,
    -- depth first over the tree of locs, so &1, &2, etc follow eachother
    -- in the output

    local anchor_of, next_anchor = {}, 0
    local function number_anchors(t)
        if seen_count[t] > 1 then
        next_anchor = next_anchor + 1
        anchor_of[t] = next_anchor
        end
        local keys = keys_of[t]
        if not keys then return end -- deeper than max_depth: not expanded
        for i = 1, #keys do
        local k = keys[i]
        local v = rawget(t, k)
        if type(v) == "table" and home_parent[v] == t and home_key[v] == k then
            number_anchors(v)
        end
        end
    end
    number_anchors(root)

    -- printing pass, depth first. Tables are printed as references everywhere
    -- except for their home loc.
    local function ref(v)
        local tag = describe(v)
        local alias = anchor_of[v] and ("*" .. anchor_of[v] .. " ") or ""
        return alias .. "<ref " .. home_path[v] .. (tag and ("  " .. tag) or "") .. ">"
    end

    ---@type function
    local render

    ---@param level integer indentation level of the line this table opens on.
    ---@param col integer column where the table's text starts, used for the width check.
    local function render_table(t, level, col)
        if max_depth and depth_of[t] > max_depth then
        local n = 0
        for _ in next, t do n = n + 1 end
        return n == 0 and "{}" or ("{... " .. n .. " entries}")
        end

        local keys, seq = keys_of[t] --[[@as table]], seq_of[t]
        local n = #keys
        if n == 0 then return "{}" end

        local inner = INDENT:rep(level + 1)
        local parts, one_line = {}, true
        for i = 1, n do
        local k = keys[i]
        local prefix = seq and "" or (key_label(k) .. " = ")
        local vs
        if skip[k] then
            vs = "<skipped>"
        else
            vs = render(rawget(t, k), t, k, level + 1, #inner + #prefix) --[[@as string]]
        end
        if one_line and vs:find("\n", 1, true) then one_line = false end
        parts[i] = prefix .. vs
        end

        if one_line then
        local s = "{" .. table.concat(parts, ", ") .. "}"
        if col + #s + 1 <= width then return s end -- +1 for the trailing comma
        end

        return "{\n" .. inner .. table.concat(parts, ",\n" .. inner) .. ",\n"
            .. INDENT:rep(level) .. "}"
    end

    ---@param v any
    ---@param parent table?
    ---@param key any
    ---@param level integer
    ---@param col integer
    ---@return string
    render = function(v, parent, key, level, col)
        if type(v) ~= "table" then return scalar(v) end
        if home_path[v] == nil then
        return "<" .. safe_tostring(v) .. ">" -- shouldn't happen
        end
        if home_parent[v] == parent and home_key[v] == key then
        local anchor = anchor_of[v]
        if anchor then
            local a = "&" .. anchor .. " "
            return a .. render_table(v, level, col + #a)
        end
        return render_table(v, level, col)
        end
        return ref(v)
    end

    return name .. " = " .. render(root, nil, nil, 0, #name + 3)
end

return pprint