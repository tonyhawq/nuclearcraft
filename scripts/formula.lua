local formula = {}

formula.max = 1000000

local max = math.max
local min = math.min
local sqrt= math.sqrt
local pow = math.pow
local mlog = math.log

local placeholder = 1

formula.return_labels = {
    flux = {{"nuclearcraft.slow-flux"}, {"nuclearcraft.fast-flux"}},
}

local function voidf() end

---@param chunk string
---@return string
local function add_libs(chunk)
    return [[local _dt
    local min = math.min
    local max = math.max
    local function const_rate(val)
        return val * _dt
    end
    local function dtadd(a, b)
        return a + (b * _dt)
    end
    local function mul_persec(a, b)
        return a * (b ^ _dt)
    end
    local function dtdiv(a, b)
        return a / (b ^ _dt)
    end
    ]]..chunk
    -- ..(chunk:gsub("(return%s+function%s*%b())(%s+)","%1%2            _dt = dt\n", 1))
end

---@type table<string, FuelCharacteristic>
formula.characteristics = {
    ["uranium"] = {
        flux_str = [[return function (s, f, t, dt)
            local output = math.max(s*2.5, 0.1)
            return math.min(output * 0.1, 1000000), math.min(output * 0.9, 1000000)
        end]],
        power_str = [[return function (slow_flux, fast_flux)
            return slow_flux + fast_flux
        end]],
        efficiency_str = [[local log = math.log return function (slow_flux, fast_flux, temperature)
            return min(max(13.36 * log(temperature / 151, 10), max(0.1, temperature / 330)), 15)
        end]],
        flux = voidf,
        efficiency = voidf,
        power = voidf,
        flux_significant_variable = "s",
        power_significant_variable = "s",
        efficiency_significant_variable = "t",
        max_fast_flux = placeholder,
        max_slow_flux = placeholder,
        max_efficiency = 15,
        max_power = 40,
        name = "uranium",
        self_starting = true,
    },
    ["thorium"] = {
        flux_str = [[return function (s, f, t, dt)
            if s < 0.5 then
                return 0, 0
            end
            local output = s * 2.5
            return math.min(output * 0.1, 1000000), math.min(output * 0.9, 1000000)
        end]],
        power_str = [[return function (slow_flux, fast_flux)
            return slow_flux + fast_flux
        end]],
        efficiency_str = [[return function (slow_flux, fast_flux, temperature)
            return math.max(1000/math.max(temperature - 200, 41.65) + 1, 1)
        end]],
        flux = voidf,
        efficiency = voidf,
        power = voidf,
        flux_significant_variable = "s",
        power_significant_variable = "s",
        efficiency_significant_variable = "t",
        max_fast_flux = placeholder,
        max_slow_flux = placeholder,
        max_efficiency = placeholder,
        max_power = placeholder,
        name = "thorium",
        self_starting = false,
    },
    ["thorium-cycle"] = {
        flux_str = [[return function (s, f, t, dt)
            if s < 0.5 then
                return 0, 0
            end
            local output = s * 2.5
            return math.min(output * 0.1, 1000000), math.min(output * 0.9, 1000000)
        end]],
        power_str = [[return function (slow_flux, fast_flux)
            return slow_flux + fast_flux
        end]],
        efficiency_str = [[return function (slow_flux, fast_flux, temperature)
            return math.max(2000/math.max(temperature - 200, 41.65) + 1, 1)
        end]],
        flux = voidf,
        efficiency = voidf,
        power = voidf,
        flux_significant_variable = "s",
        power_significant_variable = "s",
        efficiency_significant_variable = "t",
        max_fast_flux = placeholder,
        max_slow_flux = placeholder,
        max_efficiency = placeholder,
        max_power = placeholder,
        name = "thorium-cycle",
        self_starting = false,
    },
    ["americium"] = {
        flux_str = [[return function (s, f, t, dt)
            return t / 100 + 5, t / 100 + 5
        end]],
        power_str = [[return function (slow_flux, fast_flux)
            return slow_flux + fast_flux
        end]],
        efficiency_str = [[return function (slow_flux, fast_flux, temperature)
            return 1
        end]],
        flux = voidf,
        efficiency = voidf,
        power = voidf,
        flux_significant_variable = "s",
        power_significant_variable = "s",
        efficiency_significant_variable = "t",
        max_fast_flux = placeholder,
        max_slow_flux = placeholder,
        max_efficiency = 1,
        max_power = 60,
        name = "americium",
        self_starting = true,
    },
    ["plutonium"] = {
        flux_str = [[return function (s, f, t, dt)
            return 0, math.max(s * 2.5, 0.1)
        end]],
        power_str = [[return function (slow_flux, fast_flux)
            return slow_flux + fast_flux
        end]],
        efficiency_str = [[return function (s, f, t)
            return math.max(-f/(s+0.1) + 15, 0.5)
        end]],
        flux = voidf,
        efficiency = voidf,
        power = voidf,
        flux_significant_variable = "s",
        power_significant_variable = "s",
        efficiency_significant_variable = "f",
        max_fast_flux = placeholder,
        max_slow_flux = placeholder,
        max_efficiency = placeholder,
        max_power = placeholder,
        name = "plutonium",
        self_starting = true,
    },
    ["mox"] = {
        flux_str = [[return function (s, f, t, dt)
            local output = math.max((s+f) * 1.5, 0.1)
            return output / 2, output / 2
        end]],
        power_str = [[return function (slow_flux, fast_flux)
            return slow_flux + fast_flux
        end]],
        efficiency_str = [[return function (s, f, t)
            return math.max(-s/(f+0.1) + 15, 0.5)
        end]],
        flux = voidf,
        efficiency = voidf,
        power = voidf,
        flux_significant_variable = "s",
        power_significant_variable = "s",
        efficiency_significant_variable = "s",
        max_fast_flux = placeholder,
        max_slow_flux = placeholder,
        max_efficiency = placeholder,
        max_power = placeholder,
        name = "mox",
        self_starting = true,
    },
}

---@param val Argname|Argnumber
---@return Argnumber
function formula.argname_to_argnum(val)
    if type(val) == "number" then
        if val ~= 1 and val ~= 2 and val ~= 3 then
            error("Expected value in formula.argname_to_argnum (that was a number) to be an IntegrationNumber (1, 2, or 3), instead was "..tostring(val))
        end
        return val --[[@as Argnumber]]
    end
    if val == "s" then
        return 1
    elseif val == "f" then
        return 2
    elseif val == "t" then
        return 3
    end
    return 1
end

---@param chunk string
---@return function
local function _safeload(chunk)
    local func = load(add_libs(chunk))
    if not func then
        error("loader was nil")
    end
    local got = func()
    if type(got) ~= "function" then
        error("Couldn't load \""..chunk.."\", wrong load type: "..type(got))
    end
    return got
end

---@param chunk string?
---@return function?
local function _safeload_nil(chunk)
    if not chunk then
        return nil
    end
    return _safeload(chunk)
end

---@param chunk string
---@return function
function formula.load_formula(chunk)
    return _safeload(chunk)
end

---@param val any
---@param want_type string|string[]
---@param message string
local function assert_type(val, want_type, message)
    if type(want_type) == "table" then
        for _, possible in pairs(want_type) do
            if type(val) == possible then
                return
            end
        end
        error(message.." (value was of type "..type(val)..")")
    else
        if type(val) ~= want_type then
            error(message.." (value was of type "..type(val)..")")
        end
    end
end

---@param cfg FuelCharacteristic
function formula.assert_character_well_formed(cfg)
    assert_type(cfg.name, "string","must specify name.")
    assert_type(cfg.power, "function", "power must be a function.")
    assert_type(cfg.efficiency, "function", "efficiency must be a function.")
    assert_type(cfg.flux, "function", "flux must be a function.")
    assert_type(cfg.max_efficiency, "number", "must specify max_efficiency.")
    assert_type(cfg.max_fast_flux, "number", "must specify max_fast_flux.")
    assert_type(cfg.max_slow_flux, "number", "must specify max_slow_flux.")
    assert_type(cfg.max_power, "number", "must specify max_power.")
    assert_type(cfg.target_fast_flux, {"function", "nil"}, "must specify target_fast_flux as a function.")
    assert_type(cfg.target_slow_flux, {"function", "nil"}, "must specify target_slow_flux as a function.")
    if type(cfg.target_fast_flux) ~= type(cfg.target_slow_flux) then
        error("Define neither target_fast_flux and target_slow_flux or define both.") 
    end
end

for _, characteristic in pairs(formula.characteristics) do
    characteristic.power = _safeload(characteristic.power_str)
    characteristic.flux = _safeload(characteristic.flux_str)
    characteristic.efficiency = _safeload(characteristic.efficiency_str)
    characteristic.target_fast_flux = _safeload_nil(characteristic.target_fast_flux_str)
    characteristic.target_slow_flux = _safeload_nil(characteristic.target_slow_flux_str)
    formula.assert_character_well_formed(characteristic)
end

---@type table<string, Fuel>
formula.fuels = {
    ["creative-fuel-cell"] = {
        item = "creative-fuel-cell",
        burnt_item = "depleted-uranium-fuel-cell",
        character_name = "uranium",
        fuel_remaining = 200,
        total_fuel = 200,
        buffered = 0,
        buffered_out = 0,
    },
    ["uranium-fuel-cell"] = {
        item = "uranium-fuel-cell",
        burnt_item = "depleted-uranium-fuel-cell",
        character_name = "uranium",
        fuel_remaining = 8000,
        total_fuel = 8000,
        buffered = 0,
        buffered_out = 0,
    },
    ["thorium-fuel-cell"] = {
        item = "thorium-fuel-cell",
        burnt_item = "depleted-thorium-fuel-cell",
        character_name = "thorium",
        fuel_remaining = 12000,
        total_fuel = 12000,
        buffered = 0,
        buffered_out = 0,
    },
    ["thorium-fuel-cycle-cell"] = {
        item = "thorium-fuel-cycle-cell",
        burnt_item = "depleted-thorium-fuel-cycle-cell",
        character_name = "thorium-cycle",
        fuel_remaining = 12000,
        total_fuel = 12000,
        buffered = 0,
        buffered_out = 0,
    },
    ["americium-fuel-cell"] = {
        item = "americium-fuel-cell",
        burnt_item = "depleted-americium-fuel-cell",
        character_name = "americium",
        fuel_remaining = 5000,
        total_fuel = 5000,
        buffered = 0,
        buffered_out = 0,
    },
    ["plutonium-fuel-cell"] = {
        item = "plutonium-fuel-cell",
        burnt_item = "depleted-plutonium-fuel-cell",
        character_name = "plutonium",
        fuel_remaining = 5000,
        total_fuel = 5000,
        buffered = 0,
        buffered_out = 0,
    },
    ["mox-fuel-cell"] = {
        item = "mox-fuel-cell",
        burnt_item = "depleted-mox-fuel-cell",
        character_name = "mox",
        fuel_remaining = 5000,
        total_fuel = 5000,
        buffered = 0,
        buffered_out = 0,
    },
}

---@type table<string, BurntFuel>
formula.burnt_items = {
    ["depleted-uranium-fuel-cell"] = {
        item = "depleted-uranium-fuel-cell",
        from = {"uranium-fuel-cell", "creative-fuel-cell"},
    },
    ["depleted-thorium-fuel-cell"] = {
        item = "depleted-thorium-fuel-cell",
        from = {"thorium-fuel-cell"},
    },
    ["depleted-thorium-fuel-cycle-cell"] = {
        item = "depleted-thorium-fuel-cycle-cell",
        from = {"thorium-fuel-cell"},
    },
    ["depleted-americium-fuel-cell"] = {
        item = "depleted-americium-fuel-cell",
        from = {"americium-fuel-cell"},
    },
    ["depleted-plutonium-fuel-cell"] = {
        item = "depleted-plutonium-fuel-cell",
        from = {"plutonium-fuel-cell"},
    },
    ["depleted-mox-fuel-cell"] = {
        item = "depleted-mox-fuel-cell",
        from = {"mox-fuel-cell"},
    },
}

return formula