---@param pos SimplePos?
---@return Vec2
function TOVEC2(pos)
    if not pos then
        return {x=0, y=0}
    end
    ---@type number
    local x = pos.x or pos[1] or 0.0 ---@diagnostic disable-line
    ---@type number
    local y = pos.y or pos[2] or 0.0 ---@diagnostic disable-line
    return {x=x, y=y}
end

---@param val string|LocalisedString
function INFO(val)
    game.print(val, {skip=defines.print_skip.never})
end

---@generic T
---@param val T
---@return T
function SHALLOW_COPY(val)
    if type(val) == "table" then
        local new = {}
        for k, v in pairs(val) do
            new[k] = v
        end
        return new
    end
    return val
end

---@param a number|integer
---@param b number|integer|nil
---@return number|integer
function MAXornil(a, b)
    if b then
        return math.max(a,b)
    end
    return a
end

---@param a number|integer
---@param b number|integer|nil
---@return number|integer
function MINornil(a, b)
    if b then
        return math.min(a, b) 
    end
    return a
end

---@param tbl any
---@param errormsg string
---@param visited table<table, bool>
local function _assert_no_luafunctions_impl(tbl, errormsg, visited)
    if type(tbl) == "function" then
        error(errormsg)
    end
    if type(tbl) ~= "table" then
        return
    end
    if visited[tbl] then
        return
    end
    visited[tbl] = true
    for k, v in pairs(tbl) do
        _assert_no_luafunctions_impl(k, errormsg, visited)
        _assert_no_luafunctions_impl(v, errormsg, visited)
    end
end

local function isnil(val)
    return val == nil
end

---@class (exact) CreateEntityWithParentCfg
---@field destructible bool

---@param parent LuaEntity
---@param surf LuaSurface
---@param cfg LuaSurface.create_entity_param
---@param extracfg CreateEntityWithParentCfg?
---@return LuaEntity
function CREATE_ENTITY_WITH_PARENT(parent, surf, cfg, extracfg)
    local entity = surf.create_entity(cfg)
    if not entity then
        error("Attempted to create an entity with cfg "..Serialize(cfg, {name="cfg"}).." and parent "..parent.name..", but created entity was nil.") 
    end
    if extracfg then
        if not isnil(extracfg.destructible) then
            entity.destructible = extracfg.destructible
        end
    end
    local id = script.register_on_object_destroyed(entity)
    storage.parents_to_kill[id] = parent
    return entity
end

---@param val any
---@return boolean
function ISINT(val)
    if type(val) ~= "number" then
        return false
    end
    return math.floor(val) == math.ceil(val)
end

---@param a SimplePos
---@param b SimplePos
---@return number
function VEC2DISTANCE(a, b)
    a = TOVEC2(a)
    b = TOVEC2(b)
    return math.sqrt((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y))
end

---@param lstrs LocalisedString[]
---@param limit int?
---@param limit_value LocalisedString?
function CONCAT_LSTRING(lstrs, limit, limit_value)
    local concatenated = {""}
    local working = concatenated
    local i = 1
    local depth = 1
    local total = 0
    limit = limit or 999
    for _, str in pairs(lstrs) do
        table.insert(working, str)
        i = i + 1
        total = total + 1
        if i >= 19 then
            depth = depth + 1
            if depth >= 20 then
                return concatenated
            end
            local newworking = {""}
            i = 1
            table.insert(working, newworking)
            working = newworking 
        end
        if total >= limit then
            table.insert(working, limit_value)
            return concatenated
        end
    end
    return concatenated
end

---@generic T
---@param tbl T
---@param errormsg string
---@return T
function ASSERT_NO_LUAFUNCTIONS(tbl, errormsg)
    if type(tbl) ~= "table" then
        if type(tbl) == "function" then
            error(errormsg)
        end
        return tbl
    end
    local visited = {[tbl] = true}
    for k, v in pairs(tbl) do
        _assert_no_luafunctions_impl(k, errormsg, visited)
        _assert_no_luafunctions_impl(v, errormsg, visited)
    end
    return tbl
end

---@param a SimplePos|number
---@param b number?
---@return string
function TOGPSTAG(a, b)
    if type(a) == "number" and type(b) == "number" then
        return "[gps="..a..", "..b.."]"
    elseif type(a) == "table" and type(b) == "nil" then
        local vec = TOVEC2(a)
        return "[gps="..vec.x..", "..vec.y.."]"
    else
        error("Incoherent types passed to TOGPSTAG. Expected either number, number or table, nil.")
    end
end

---@return MapPosition
function TOMP(...)
    local args = {...}
    local argc = #args
    if argc == 0 then
        error("TOMP called with no args")
    end
    if argc == 1 then
        local arg = args[1]
        if type(arg) ~= "table" then
            error("TOMP called with only one arg that wasn't a table, instead was "..type(arg)..": "..tostring(arg))
        end
        return {x=arg.x or arg[1] or 0.0, y=arg.y or arg[2] or 0.0}
    elseif argc == 2 then
        local x = args[1]
        local y = args[2]
        if type(x) ~= "number" or type(y) ~= "number" then
            error("TOMP called with two arguments where one/both were non-numbers: (x: "..type(x).." = "..tostring(x)..", y: "..type(y).." = "..tostring(y)..")") 
        end
        return {x=x, y=y}
    end
    error("TOMP called with an unexpected number of arguments: "..tostring(argc)..", expected 1 or 2 arguments.")
end

---@param tbl table
function TABLE_EMPTY(tbl)
    if type(tbl) ~= "table" then
        error("TABLE_EMPTY called with a value that was not a table, was "..type(tbl)) 
    end
    return next(tbl) == nil
end

---@param val any
---@return boolean
function VALID_ENTITY(val)
    if type(val) ~= "userdata" then
        return false
    end
    if val.valid then
        return true
    end
    return false
end

---@param a SimplePos
---@param b SimplePos
---@return Vec2
function VEC2ADD(a, b)
    a = TOVEC2(a)
    b = TOVEC2(b)
    return {x=a.x + b.x, y=a.y + b.y}
end

---@param a SimplePos
---@param b number
---@return Vec2
function VEC2MUL(a, b)
    a = TOVEC2(a)
    return {x=a.x*b, y=a.y*b}
end

---@param deg number
function DEGTORAD(deg)
    return deg * (math.pi / 180)
end

---@param rad number
function RADTODEG(rad)
    return rad * (180 / math.pi)
end

---@param color Color
---@return Color
function TORGBA255(color)
    local new = {}
    new.r = color[1] or color.r or 0
    new.g = color[2] or color.g or 0
    new.b = color[3] or color.b or 0
    new.a = color[4] or color.a or 1
    if new.r <= 1 and new.g <= 1 and new.b <= 1 and new.a <= 1 then
        new.r = new.r * 255
        new.g = new.g * 255
        new.b = new.b * 255
        new.a = new.a * 255
    end
    new[1] = nil
    new[2] = nil
    new[3] = nil
    new[4] = nil
    return new
end

---@param color Color
---@return Color
function TOPREMUL(color)
    color = TORGBA255(color)
    local r = color.r or 0
    local g = color.g or 0
    local b = color.b or 0
    local a = color.a or 255
    color.r = r * (a / 255)
    color.g = g * (a / 255)
    color.b = b * (a / 255)
    return color
end

COLORS = {}

---@param a number
function COLORS.with_transparency(color, a)
    local new = TORGBA255(color)
    if a <= 1 then
        a = a * 255
    end
    new.a = a
    return TOPREMUL(new)
end
