local formula = {}

formula.max = 1000000

local max = math.max
local min = math.min
local sqrt= math.sqrt
local pow = math.pow
local mlog = math.log

-- possible fuel efficiency formula \min\left(\max\left(-\left(\frac{x}{100}^{2}\right)+15,0\right)+\max\left(\left(\frac{x-500}{700}\right)^{3},1\right),15\right)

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

formula.reserved_character_name = "RESERVED"

---@param val Argname|Argnumber
---@return Argname
function formula.argnum_to_argname(val)
    if type(val) == "string" then
        if val ~= "t" and val ~= "s" and val ~= "f" then
            error("Expected value in formula.argnum_to_argname (that was a string) to be an IntegrationName (t, f, or s), instead was "..tostring(val)) 
        end
        return val --[[@as Argname]]
    end
    if val == 1 then
        return "s"
    elseif val == 2 then
        return "f"
    elseif val == 3 then
        return "t"
    end
    return "s"
end

---@param chunk string
---@return function
local function _safeload(chunk)
    local func, errmsg = load(add_libs(chunk))
    if not func then
        log("loader was nil (error "..tostring(errmsg)..") when trying to load chunk "..tostring(chunk))
        error("Loader was nil in _safeload: "..tostring(errmsg))
    end
    local got = func()
    if type(got) ~= "function" then
        log("got a value of type "..type(got).." when loading chunk "..tostring(chunk))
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


---@type table<string, FuelCharacteristic>
formula.characteristics = {}
function formula.on_load()
    log("formula.on_load")
    formula.characteristics = {}
    for name, prototype in pairs(storage.loaded_fuel_characteristics or {}) do
        if name == formula.reserved_character_name then
            error("Attempted to create a characteristic with name \""..tostring(name).."\", which is reserved.") 
        end
        log("  loading prototype "..tostring(name))
        if formula.characteristics[name] then
            error("Attempted to overwrite characteristic with name "..tostring(name).." (and registered name "..tostring(formula.characteristics[name].name)..") with new characteristic (registered name "..tostring(prototype.name)..")") 
        end
        if name ~= prototype.name then
            error("Attempted to register characteristic \""..tostring(name).."\" that had different registered name: "..tostring(prototype.name))
        end
        formula.characteristics[name] = {
            efficiency = _safeload(prototype.efficiency),
            efficiency_significant_variable = prototype.efficiency_significant_variable,
            flux = _safeload(prototype.flux),
            flux_significant_variable = prototype.flux_significant_variable,
            generates_power = prototype.generates_power,
            max_efficiency = prototype.max_efficiency,
            max_fast_flux = prototype.max_fast_flux,
            max_power = prototype.max_power,
            max_slow_flux = prototype.max_slow_flux,
            name = prototype.name,
            power = _safeload(prototype.power),
            power_significant_variable = prototype.power_significant_variable,
            self_starting = prototype.self_starting,
            target_fast_flux = _safeload_nil(prototype.target_fast_flux),
            target_slow_flux = _safeload_nil(prototype.target_slow_flux),
            mj_per_unit = prototype.mj_per_unit,
            min_burnup_temp = prototype.min_burnup_temp or 0,
            max_burnup_temp = prototype.max_burnup_temp or 1000,
            prototype = prototype,
        }
        formula.assert_character_well_formed(formula.characteristics[name])
    end
end

---@return table<int, FuelCharacteristic>
function formula.get_sorted_characteristics()
    ---@type FuelCharacteristic[]
    local collected = {}
    for _, character in pairs(formula.characteristics) do
        table.insert(collected, character)
    end
    table.sort(collected, function(a, b)
        return a.prototype.order < b.prototype.order
    end)
    return collected
end

function formula.setup()
    log("formula.setup")
    local loaded = prototypes.mod_data["cyr-characters"].data
    storage.loaded_fuel_characteristics = {}
    for name, proto in pairs(loaded) do
        storage.loaded_fuel_characteristics[name] = ASSERT_NO_LUAFUNCTIONS(proto, "FuelCharacteristicPrototypes cannot contain lua functions.") --[[@as FuelCharacteristicPrototype]]
    end
    log("calling formula.on_load from formula.setup")
    formula.on_load()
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
    ["uranium-starter-cell"] = {
        item = "uranium-starter-cell",
        burnt_item = "cyr-nuclear-waste",
        character_name = "uranium",
        fuel_remaining = 150,
        total_fuel = 150,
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
    ["scattering-neutron-cell"] = {
        item = "scattering-neutron-cell",
        burnt_item = "cyr-nuclear-waste",
        character_name = "scattercell",
        fuel_remaining = 500,
        total_fuel = 500,
        buffered = 0,
        buffered_out = 0,
    },
    ["lithium-target"] = {
        item = "lithium-target",
        burnt_item = "depleted-lithium-target",
        character_name = "lithium",
        fuel_remaining = 250,
        total_fuel = 250,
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
    ["cyr-nuclear-waste"] = {
        item = "cyr-nuclear-waste",
        from = {"scattering-neutron-cell", "uranium-starter-cell"}
    },
    ["depleted-lithium-target"] = {
        item = "depleted-lithium-target",
        from = {"lithium-target"}
    }
}

return formula