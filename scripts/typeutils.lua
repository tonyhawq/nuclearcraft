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

---@param val string
function INFO(val)
    game.print(val, {skip=defines.print_skip.never})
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
