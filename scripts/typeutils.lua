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

---@param a SimplePos|number
---@param b number?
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