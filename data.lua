local heat_interface = table.deepcopy(data.raw["heat-interface"]["heat-interface"])
local heat_pipe = table.deepcopy(data.raw["heat-pipe"]["heat-pipe"])
local circuit_interface = table.deepcopy(data.raw["constant-combinator"]["constant-combinator"])
local connector = {
    type = "simple-entity-with-owner",
    name = "nc-connector",
    collision_box = {{-0.5, -0.5}, {0.5, 0.5}},
    selection_box = {{-0.5, -0.5}, {0.5, 0.5}},
}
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
heat_interface.heat_buffer.min_temperature_gradient = 1
heat_pipe.name = "nc-heat-pipe"
heat_pipe.minable = nil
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
data:extend({{
    type = "sprite",
    name = "cyr-yellow-selector-32x32",
    filename = "__core__/graphics/cursor-boxes-32x32.png",
    x = 0,
    y = 0,
    width = 64,
    height = 64
}})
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
require("prototypes.recipe")
require("prototypes.technology")
require("prototypes.shortcut")

if mods.Krastorio2 then
    require("prototypes.krastorio")
else
    require("prototypes.vanilla-additions")
end

NUCLEARCRAFT_ALLOWED_FUELS = {
    "uranium-fuel-cell",
    "thorium-fuel-cell",
    "thorium-fuel-cycle-cell",
    "plutonium-fuel-cell",
    "mox-fuel-cell",
    "americium-fuel-cell",
    "creative-fuel-cell"
}