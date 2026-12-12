local heat_interface = table.deepcopy(data.raw["heat-interface"]["heat-interface"])
local heat_pipe = table.deepcopy(data.raw["heat-pipe"]["heat-pipe"])
local circuit_interface = table.deepcopy(data.raw["constant-combinator"]["constant-combinator"])
local connector = {
    type = "simple-entity-with-owner",
    name = "nc-connector",
    collision_box = {{-0.5, -0.5}, {0.5, 0.5}},
    selection_box = {{-0.5, -0.5}, {0.5, 0.5}},
}
if data.raw.fluid["steam"].max_temperature < 1500 then
    data.raw.fluid["steam"].max_temperature = 1500 
end
local function apply_flags(thing)
    local flags = {"not-on-map", "not-deconstructable", "not-blueprintable", "hide-alt-info", "not-upgradable"}
    thing.flags = flags
    thing.selectable_in_game = false
    thing.hidden = true
    thing.collision_mask = {layers={}}
end
circuit_interface.name = "nc-circuit-interface"
circuit_interface.sprites = nil
circuit_interface.minable = nil
heat_interface.collision_box = {{-0.5, -0.5}, {0.5, 0.5}}
heat_interface.name = "nc-fuel-rod-heat"
heat_interface.picture = nil
heat_interface.heat_buffer.specific_heat = "0.5MJ"
heat_interface.heat_buffer.default_temperature = 0
heat_interface.heat_buffer.min_working_temperature = 0
heat_interface.heat_buffer.max_temperature = 3000
heat_interface.heat_buffer.max_transfer = "5GW"
heat_interface.heat_buffer.min_temperature_gradient = 2
heat_pipe.name = "nc-heat-pipe"
heat_pipe.minable = nil
heat_pipe.next_upgrade = nil
heat_pipe.heat_glow_sprites = nil
heat_pipe.heat_buffer.specific_heat = "0.5MJ"
heat_pipe.connection_sprites = nil
heat_pipe.heat_buffer.max_temperature = 3000
heat_pipe.heat_buffer.max_transfer = "5GW"
apply_flags(heat_interface)
apply_flags(heat_pipe)
apply_flags(connector)
apply_flags(circuit_interface)
data:extend({heat_interface, heat_pipe, connector, circuit_interface})

local uthor_power = [[return function (slow_flux, fast_flux)
                    local combined = slow_flux + fast_flux
                    if combined < 50 then
                        return combined
                    end
                    if combined < 150 then
                        return combined / 2 + 25
                    end
                    if combined < 300 then
                        return combined / 4 + 62.5
                    end
                    return combined / 10 + 107.5
                end]]

---@type FuelCharacteristicPrototypeExplorerSettings
local uthor_explorer_settings = {
    f_default = 100,
    f_maximum = 300,
    s_default = 100,
    s_maximum = 300
}

local default_mj_per_unit = 10

---@type table<string, FuelCharacteristicPrototype>
local characters = {
            ["uranium"] = {
                mj_per_unit = default_mj_per_unit,
                flux = [[return function (s, f, t, dt)
                    local output = max((s+f)*2.5, 0.1)
                    return min(output * 0.1, 1000000), min(output * 0.9, 1000000)
                end]],
                power = uthor_power,
                efficiency = [[local log = math.log return function (slow_flux, fast_flux, temperature)
                    if temperature > 300 then
                        return min(1 + 14 * ((temperature - 300) / 1700)^2, 15)
                    end
                    return 0.1 + 0.9 * (temperature / 300)^2
                end]],
                slow_coeff = 1,
                fast_coeff = 0.1,
                flux_significant_variable = "s",
                power_significant_variable = "s",
                efficiency_significant_variable = "t",
                max_fast_flux = 150,
                max_slow_flux = 150,
                max_efficiency = 15,
                max_power = 100,
                name = "uranium",
                self_starting = true,
                generates_power = true,
                order = "a",
                description = {"nuclearcraft.character-description-uranium"},
                explorer_settings = uthor_explorer_settings,
            },
            ["cyr-molten-uranium-salt"] = {
                mj_per_unit = default_mj_per_unit,
                flux = [[return function (s, f, t, dt)
                    local output = max((s+f)*2.5, 0.1)
                    return min(output * 0.1, 1000000), min(output * 0.9, 1000000)
                end]],
                power = uthor_power,
                efficiency = [[local log = math.log return function (slow_flux, fast_flux, temperature)
                    if temperature > 300 then
                        return min(1 + 14 * ((temperature - 300) / 1700)^2, 15)
                    end
                    return 0.1 + 0.9 * (temperature / 300)^2
                end]],
                slow_coeff = 1,
                fast_coeff = 0.1,
                flux_significant_variable = "s",
                power_significant_variable = "s",
                efficiency_significant_variable = "t",
                max_fast_flux = 150,
                max_slow_flux = 150,
                max_efficiency = 15,
                max_power = 100,
                name = "cyr-molten-uranium-salt",
                self_starting = true,
                generates_power = true,
                order = "a",
                description = {"nuclearcraft.character-description-uranium"},
                explorer_settings = uthor_explorer_settings,
                min_burnup_temp = 0,
                max_burnup_temp = 1000,
            },
            ["thorium"] = {
                mj_per_unit = default_mj_per_unit,
                flux = [[return function (s, f, t, dt)
                    if s < 0.5 then
                        return 0, 0
                    end
                    local output = (s+f) * 2.5
                    return min(output * 0.1, 1000000), min(output * 0.9, 1000000)
                end]],
                power = [[return function (s, f, t)
                    return s + f
                end]],
                efficiency = [[return function (slow_flux, fast_flux, temperature)
                    return max(1000/max(temperature - 200, 41.65) + 1, 1)
                end]],
                slow_coeff = 1,
                fast_coeff = 0.1,
                flux_significant_variable = "s",
                power_significant_variable = "s",
                efficiency_significant_variable = "t",
                max_fast_flux = 150,
                max_slow_flux = 150,
                max_efficiency = 15,
                max_power = 40,
                name = "thorium",
                self_starting = false,
                generates_power = true,
                order = "b",
                description = {"nuclearcraft.character-description-thorium"},
                explorer_settings = uthor_explorer_settings,
            },
            ["thorium-cycle"] = {
                mj_per_unit = default_mj_per_unit,
                flux = [[return function (s, f, t, dt)
                    if s < 0.5 then
                        return 0, 0
                    end
                    local output = (s+f) * 2.5
                    return min(output * 0.1, 1000000), min(output * 0.9, 1000000)
                end]],
                power = uthor_power,
                efficiency = [[return function (slow_flux, fast_flux, temperature)
                    return max(2000/max(temperature - 200, 41.65) + 1, 1)
                end]],
                slow_coeff = 1,
                fast_coeff = 0.1,
                flux_significant_variable = "s",
                power_significant_variable = "s",
                efficiency_significant_variable = "t",
                max_fast_flux = 150,
                max_slow_flux = 150,
                max_efficiency = 15,
                max_power = 40,
                name = "thorium-cycle",
                self_starting = false,
                generates_power = true,
                order = "c",
                description = {"nuclearcraft.character-description-thorium-cycle"},
                explorer_settings = uthor_explorer_settings,
            },
            ["americium"] = {
                mj_per_unit = default_mj_per_unit,
                flux = [[return function (s, f, t, dt)
                    return t / 100 + 5, t / 100 + 5
                end]],
                power = [[return function (slow_flux, fast_flux)
                    return slow_flux + fast_flux
                end]],
                efficiency = [[return function (slow_flux, fast_flux, temperature)
                    return 1
                end]],
                slow_coeff = 0.1,
                fast_coeff = 0.1,
                flux_significant_variable = "s",
                power_significant_variable = "s",
                efficiency_significant_variable = "t",
                max_fast_flux = 10,
                max_slow_flux = 10,
                max_efficiency = 1,
                max_power = 60,
                name = "americium",
                self_starting = true,
                generates_power = true,
                order = "f",
                description = {"nuclearcraft.character-description-americium"},
                explorer_settings = {},
            },
            ["plutonium"] = {
                mj_per_unit = default_mj_per_unit,
                flux = [[return function (s, f, t, dt)
                    return max(s * 2.5 + 0.1, 0.1), 0
                end]],
                power = [[return function (slow_flux, fast_flux)
                    return slow_flux + fast_flux
                end]],
                efficiency = [[return function (s, f, t)
                    return max(-f/(s+0.1) + 15, 0.5)
                end]],
                slow_coeff = 1,
                fast_coeff = 1,
                flux_significant_variable = "s",
                power_significant_variable = "s",
                efficiency_significant_variable = "f",
                max_fast_flux = 999,
                max_slow_flux = 999,
                max_efficiency = 15,
                max_power = 40,
                name = "plutonium",
                self_starting = true,
                generates_power = true,
                order = "d",
                description = {"nuclearcraft.character-description-plutonium"},
                explorer_settings = {},
            },
            ["mox"] = {
                mj_per_unit = default_mj_per_unit,
                flux = [[return function (s, f, t, dt)
                    local output = max((s+f) * 1.5, 0.1)
                    return output / 2, output / 2
                end]],
                power = [[return function (slow_flux, fast_flux)
                    return slow_flux + fast_flux
                end]],
                efficiency = [[return function (s, f, t)
                    return math.max(-s/(f+0.1) + 15, 0.5)
                end]],
                slow_coeff = 1,
                fast_coeff = 1,
                flux_significant_variable = "s",
                power_significant_variable = "s",
                efficiency_significant_variable = "s",
                max_fast_flux = 999,
                max_slow_flux = 999,
                max_efficiency = 15,
                max_power = 40,
                name = "mox",
                self_starting = true,
                generates_power = true,
                order = "e",
                description = {"nuclearcraft.character-description-mox"},
                explorer_settings = {},
            },
            ["scattercell"] = {
                mj_per_unit = default_mj_per_unit,
                flux = [[return function (s, f, t, dt)
                    return s, f
                end]],
                power = [[return function (slow_flux, fast_flux)
                    return slow_flux * 0.9 + fast_flux * 0.1
                end]],
                efficiency = [[return function (s, f, t)
                    return max((t/-100)+15, 0.5)
                end]],
                slow_coeff = 1,
                fast_coeff = 1,
                flux_significant_variable = "s",
                power_significant_variable = "s",
                efficiency_significant_variable = "t",
                max_fast_flux = 10,
                max_slow_flux = 10,
                max_efficiency = 15,
                max_power = 40,
                name = "scattercell",
                self_starting = false,
                generates_power = false,
                order = "g",
                description = {"nuclearcraft.character-description-scattercell"},
                explorer_settings = {},
            },
            ["lithium"] = {
                mj_per_unit = default_mj_per_unit,
                flux = [[return function (s, f, t, dt)
                    return 0, f
                end]],
                power = [[return function (slow_flux, fast_flux)
                    return slow_flux * 0.9 + fast_flux * 0.1
                end]],
                efficiency = [[local sqrt = math.sqrt
                return function (s, f, t)
                    if t > 300 then
                        return min(sqrt((t-300)/8)+1, 15)
                    else
                        return 1
                    end
                end]],
                slow_coeff = 0.5,
                fast_coeff = 0.1,
                flux_significant_variable = "s",
                power_significant_variable = "s",
                efficiency_significant_variable = "t",
                max_fast_flux = 10,
                max_slow_flux = 10,
                max_efficiency = 15,
                max_power = 40,
                name = "lithium",
                self_starting = false,
                generates_power = false,
                order = "f",
                description = {"nuclearcraft.character-description-lithium"},
                explorer_settings = {},
            },
}
data:extend({
    {
        type = "mod-data",
        name = "cyr-characters",
        data = characters
    }
})
---@param stage integer
local function deactivated_fuel_rod_sprite(stage)
    data:extend({{
        type = "sprite",
        name = "cyr-deactivated-fuel-rod-"..stage,
        filename = "__control-your-rods__/graphics/entity/deactivated-fuel-rod-"..stage..".png",
        x = 0,
        y = 0,
        width = 64,
        height = 94
    }})
end

for _, i in pairs({1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29}) do
    deactivated_fuel_rod_sprite(i)
end

data:extend({
    {
        type = "sound",
        name = "cyr-fuel-rod-open",
        filename = "__base__/sound/open-close/silo-open.ogg",
        min_speed = 0.9,
        max_speed = 1.1
    },
    {
        type = "sound",
        name = "cyr-fuel-rod-close",
        filename = "__base__/sound/open-close/silo-close.ogg",
        min_speed = 0.9,
        max_speed = 1.1
    },
})

data:extend({{
    type = "sprite",
    name = "cyr-yellow-line-32x16",
    filename = "__control-your-rods__/graphics/icons/yellow-line.png",
    x = 0,
    y = 0,
    width = 32,
    height = 16
}})
data:extend({{
    type = "sprite",
    name = "cyr-mono-line-32x16",
    filename = "__control-your-rods__/graphics/icons/mono-line.png",
    x = 0,
    y = 0,
    width = 32,
    height = 16
}})
data:extend({{
    type = "sprite",
    name = "cyr-mono-elbow-32x32",
    filename = "__control-your-rods__/graphics/icons/mono-elbow.png",
    x = 0,
    y = 0,
    width = 32,
    height = 32
}})
data:extend({{
    type = "sprite",
    name = "cyr-yellow-selector-32x32",
    filename = "__core__/graphics/cursor-boxes-32x32.png",
    x = 0,
    y = 0,
    width = 64,
    height = 64
}})
data:extend({
    {
        type = "sprite",
        name = "cyr-trash-sprite",
        filename = "__core__/graphics/icons/mip/trash.png",
        width = 32,
        height = 32
    }
})
data:extend({{
    type = "sprite",
    name = "cyr-red-selector-32x32",
    filename = "__core__/graphics/cursor-boxes-32x32.png",
    x = 64,
    y = 0,
    width = 64,
    height = 64
}})
data:extend({{
    type = "sprite",
    name = "cyr-blue-selector-32x32",
    filename = "__core__/graphics/cursor-boxes-32x32.png",
    x = 64 * 2,
    y = 0,
    width = 64,
    height = 64
}})
data:extend({{
    type = "sprite",
    name = "cyr-green-selector-32x32",
    filename = "__core__/graphics/cursor-boxes-32x32.png",
    x = 64 * 3,
    y = 0,
    width = 64,
    height = 64
}})
data:extend({{
    type = "sprite",
    name = "cyr-mono-selector-32x32",
    filename = "__core__/graphics/cursor-boxes-32x32.png",
    x = 64 * 4,
    y = 0,
    width = 64,
    height = 64
}})
data:extend({{
    type = "sprite",
    name = "cyr-alert-no-reactor",
    filename = "__control-your-rods__/graphics/icons/no-reactor.png",
    width = 64,
    height = 64
}})
data:extend({
    {
        type = "custom-input",
        key_sequence = "",
        linked_game_control = "copy-entity-settings",
        action = "lua",
        name = "cyroverride-copy-entity-settings"
    }
})
data:extend({
    {
        type = "custom-input",
        key_sequence = "",
        linked_game_control = "paste-entity-settings",
        action = "lua",
        name = "cyroverride-pes"
    }
})
data:extend({
    {
        type = "sound",
        name = "cyr-geiger",
        filename = "__base__/sound/item/nuclear-inventory-move.ogg",
        min_speed = 0.9,
        max_speed = 1.1
    }
})
data:extend({
    {
        type = "sound",
        name = "cyr-fuel-rod",
        filename = "__base__/sound/nuclear-reactor-2.ogg",
        min_speed = 0.75,
        max_speed = 1.25
    }
})
data:extend({
    {
        type = "sound",
        name = "cyr-beepy",
        filename = "__base__/sound/combinator.ogg",
        min_speed = 0.75,
        max_speed = 1.25
    }
})

require("prototypes.projectiles")
require("prototypes.entity")
require("prototypes.signal")
require("prototypes.item")
require("prototypes.fluid")
require("prototypes.recipe")
require("prototypes.technology")
require("prototypes.shortcut")

if mods.Krastorio2 then
    require("prototypes.krastorio")
else
    require("prototypes.vanilla-additions")
end

require("styles")