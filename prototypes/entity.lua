local mask = {layers={item=true, meltable=true, floor=true, car=true, water_tile=true, transport_belt=true, is_lower_object=true}}

local hit_effects = require("__base__.prototypes.entity.hit-effects")
local sounds = require("__base__.prototypes.entity.sounds")

data:extend({
    {
        type = "constant-combinator",
        name = "cyr-fuel-rod",
        flags = {"placeable-neutral", "player-creation"},
        icons = {
            {
                icon = "__control-your-rods__/graphics/entity/green.png",
                icon_size = 64,
            }
        },
        collision_mask = mask,
        activity_led_light_offsets = table.deepcopy(data.raw["constant-combinator"]["constant-combinator"].activity_led_light_offsets),
        circuit_wire_connection_points = table.deepcopy(data.raw["constant-combinator"]["constant-combinator"].circuit_wire_connection_points),
        circuit_wire_max_distance = 16,
        max_health = 500,
        collision_box = {{-0.4,-0.4},{0.4,0.4}},
        selection_box = {{-0.5,-0.5},{0.5,0.5}},
        open_sound = { filename = "__base__/sound/metallic-chest-open.ogg", volume=0.43 },
        close_sound = { filename = "__base__/sound/metallic-chest-close.ogg", volume = 0.43 },    
        map_color = {94,140,99},
        minable = {result="cyr-fuel-rod",mining_time=0.5},
        integration_patch = {
            north = {
                filename = "__control-your-rods__/graphics/entity/fuel-rod.png",
                width = 64,
                height = 64,
                scale = 0.5,
            },
            east = {
                filename = "__control-your-rods__/graphics/entity/fuel-rod.png",
                width = 64,
                height = 64,
                scale = 0.5,
            },
            south = {
                filename = "__control-your-rods__/graphics/entity/fuel-rod.png",
                width = 64,
                height = 64,
                scale = 0.5,
            },
            west = {
                filename = "__control-your-rods__/graphics/entity/fuel-rod.png",
                width = 64,
                height = 64,
                scale = 0.5,
            },
        }
    },
    {
        type = "constant-combinator",
        name = "cyr-salt-fuel-rod",
        flags = {"placeable-neutral", "player-creation"},
        icons = {
            {
                icon = "__control-your-rods__/graphics/entity/halfpink.png",
                icon_size = 64,
            }
        },
        collision_mask = mask,
        activity_led_light_offsets = table.deepcopy(data.raw["constant-combinator"]["constant-combinator"].activity_led_light_offsets),
        circuit_wire_connection_points = table.deepcopy(data.raw["constant-combinator"]["constant-combinator"].circuit_wire_connection_points),
        circuit_wire_max_distance = 16,
        max_health = 500,
        collision_box = {{-0.4,-0.4},{0.4,0.4}},
        selection_box = {{-0.5,-0.5},{0.5,0.5}},
        open_sound = { filename = "__base__/sound/metallic-chest-open.ogg", volume=0.43 },
        close_sound = { filename = "__base__/sound/metallic-chest-close.ogg", volume = 0.43 },    
        map_color = {94,140,99},
        minable = {result="cyr-salt-fuel-rod",mining_time=0.5},
        integration_patch = {
            north = {
                filename = "__control-your-rods__/graphics/entity/salt-fuel-rod.png",
                width = 64,
                height = 64,
                scale = 0.5,
            },
            east = {
                filename = "__control-your-rods__/graphics/entity/salt-fuel-rod.png",
                width = 64,
                height = 64,
                scale = 0.5,
            },
            south = {
                filename = "__control-your-rods__/graphics/entity/salt-fuel-rod.png",
                width = 64,
                height = 64,
                scale = 0.5,
            },
            west = {
                filename = "__control-your-rods__/graphics/entity/salt-fuel-rod.png",
                width = 64,
                height = 64,
                scale = 0.5,
            },
        }
    },
    {
        type = "constant-combinator",
        name = "cyr-control-rod",
        flags = {"placeable-neutral", "player-creation"},
        icons = {
            {
                icon = "__control-your-rods__/graphics/entity/yellow.png",
                icon_size = 64,
            }
        },
        cyr = {},
        collision_mask = mask,
        activity_led_light_offsets = table.deepcopy(data.raw["constant-combinator"]["constant-combinator"].activity_led_light_offsets),
        circuit_wire_connection_points = table.deepcopy(data.raw["constant-combinator"]["constant-combinator"].circuit_wire_connection_points),
        circuit_wire_max_distance = 16,
        max_health = 500,
        collision_box = {{-0.4,-0.4},{0.4,0.4}},
        selection_box = {{-0.5,-0.5},{0.5,0.5}},
        map_color = {255,255,40},
        minable = {result="cyr-control-rod",mining_time=0.5},
        integration_patch = {
            north = {
                filename = "__control-your-rods__/graphics/entity/control-rod.png",
                width = 64,
                height = 64,
                scale = 0.5,
            },
            east = {
                filename = "__control-your-rods__/graphics/entity/control-rod.png",
                width = 64,
                height = 64,
                scale = 0.5,
            },
            south = {
                filename = "__control-your-rods__/graphics/entity/control-rod.png",
                width = 64,
                height = 64,
                scale = 0.5,
            },
            west = {
                filename = "__control-your-rods__/graphics/entity/control-rod.png",
                width = 64,
                height = 64,
                scale = 0.5,
            },
        }
    },
    {
        type = "constant-combinator",
        name = "cyr-moderating-control-rod",
        flags = {"placeable-neutral", "player-creation"},
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/cyr-regulating-moderator-icon.png",
                icon_size = 64,
            }
        },
        collision_mask = mask,
        activity_led_light_offsets = table.deepcopy(data.raw["constant-combinator"]["constant-combinator"].activity_led_light_offsets),
        circuit_wire_connection_points = table.deepcopy(data.raw["constant-combinator"]["constant-combinator"].circuit_wire_connection_points),
        circuit_wire_max_distance = 16,
        max_health = 500,
        collision_box = {{-0.4,-0.4},{0.4,0.4}},
        selection_box = {{-0.5,-0.5},{0.5,0.5}},
        map_color = {255,255,40},
        minable = {result="cyr-moderating-control-rod",mining_time=0.5},
        integration_patch = {
            north = {
                filename = "__control-your-rods__/graphics/entity/moderating-control-rod.png",
                width = 64,
                height = 64,
                scale = 0.5,
            },
            east = {
                filename = "__control-your-rods__/graphics/entity/moderating-control-rod.png",
                width = 64,
                height = 64,
                scale = 0.5,
            },
            south = {
                filename = "__control-your-rods__/graphics/entity/moderating-control-rod.png",
                width = 64,
                height = 64,
                scale = 0.5,
            },
            west = {
                filename = "__control-your-rods__/graphics/entity/moderating-control-rod.png",
                width = 64,
                height = 64,
                scale = 0.5,
            },
        }
    },
    {
        type = "simple-entity-with-owner",
        name = "cyr-connector-rod",
        flags = {"placeable-neutral", "player-creation"},
        inventory_size = 1,
        max_health = 500,
        collision_box = {{-0.4,-0.4},{0.4,0.4}},
        selection_box = {{-0.5,-0.5},{0.5,0.5}},
        map_color = {128,128,128},
        minable = {result="cyr-connector-rod", mining_time=0.5},
        icons = {
            {
                icon = "__control-your-rods__/graphics/entity/base-rod.png",
                icon_size = 64,
            }
        },
        collision_mask = mask,
        integration_patch = {
            filename = "__control-your-rods__/graphics/entity/base-rod.png",
            width = 64,
            height = 64,
            scale = 0.5,
        }
    },
    {
        type = "simple-entity-with-owner",
        name = "cyr-moderator-rod",
        flags = {"placeable-neutral", "player-creation"},
        inventory_size = 1,
        localised_description = {"nuclearcraft.moderator-description", "80"},
        max_health = 500,
        collision_box = {{-0.4,-0.4},{0.4,0.4}},
        selection_box = {{-0.5,-0.5},{0.5,0.5}},
        map_color = {255,0,255},
        minable = {result="cyr-moderator-rod", mining_time=0.5},
        icons = {
            {
                icon = "__control-your-rods__/graphics/entity/purple.png",
                icon_size = 64,
            }
        },
        collision_mask = mask,
        integration_patch = {
            filename = "__control-your-rods__/graphics/entity/moderator-rod.png",
            width = 64,
            height = 64,
            scale = 0.5,
        }
    },
    {
        type = "simple-entity-with-owner",
        name = "cyr-source-rod",
        flags = {"placeable-neutral", "player-creation"},
        inventory_size = 1,
        max_health = 500,
        collision_box = {{-0.4,-0.4},{0.4,0.4}},
        selection_box = {{-0.5,-0.5},{0.5,0.5}},
        map_color = {255,0,0},
        minable = {result="cyr-source-rod", mining_time=0.5},
        icons = {
            {
                icon = "__control-your-rods__/graphics/entity/red.png",
                icon_size = 64,
            }
        },
        collision_mask = mask,
        integration_patch = {
            filename = "__control-your-rods__/graphics/entity/source-rod.png",
            width = 64,
            height = 64,
            scale = 0.5,
        }
    },
    {
        type = "simple-entity-with-owner",
        name = "cyr-reflector-rod",
        flags = {"placeable-neutral", "player-creation"},
        inventory_size = 1,
        max_health = 500,
        collision_box = {{-0.4,-0.4},{0.4,0.4}},
        selection_box = {{-0.5,-0.5},{0.5,0.5}},
        map_color = {0,255,0},
        localised_description = {"nuclearcraft.reflector-description", "5", "2"},
        minable = {result="cyr-reflector-rod", mining_time=0.5},
        icons = {
            {
                icon = "__control-your-rods__/graphics/entity/lime.png",
                icon_size = 64,
            }
        },
        collision_mask = mask,
        integration_patch = {
            filename = "__control-your-rods__/graphics/entity/reflector-rod.png",
            width = 64,
            height = 64,
            scale = 0.5,
        }
    },
    {
        type = "simple-entity-with-owner",
        name = "cyr-directional-reflector-rod",
        flags = {"placeable-neutral", "player-creation"},
        inventory_size = 1,
        max_health = 500,
        collision_box = {{-0.4,-0.4},{0.4,0.4}},
        selection_box = {{-0.5,-0.5},{0.5,0.5}},
        map_color = {0,255,0},
        localised_description = {"nuclearcraft.reflector-description", "5", "4"},
        minable = {result="cyr-directional-reflector-rod", mining_time=0.5},
        icons = {
            {
                icon = "__control-your-rods__/graphics/entity/halfgreen.png",
                icon_size = 64,
            }
        },
        collision_mask = mask,
        integration_patch = {
            north = {
                filename = "__control-your-rods__/graphics/entity/control-your-rods-fork/directional-reflector-rod-north.png",
                width = 64,
                height = 64,
                scale = 0.5,
            },
            south = {
                filename = "__control-your-rods__/graphics/entity/control-your-rods-fork/directional-reflector-rod-south.png",
                width = 64,
                height = 64,
                scale = 0.5,
            },
            east = {
                filename = "__control-your-rods__/graphics/entity/control-your-rods-fork/directional-reflector-rod-east.png",
                width = 64,
                height = 64,
                scale = 0.5,
            },
            west = {
                filename = "__control-your-rods__/graphics/entity/control-your-rods-fork/directional-reflector-rod-west.png",
                width = 64,
                height = 64,
                scale = 0.5,
            },
        }
    },
    {
        type = "container",
        name = "cyr-reactor-interface",
        flags = {"placeable-neutral", "player-creation"},
        inventory_size = 10,
        circuit_wire_max_distance = 16,
        circuit_connector = table.deepcopy(data.raw.container["steel-chest"].circuit_connector),
        max_health = 500,
        collision_box = {{-0.4,-0.4},{0.4,0.4}},
        selection_box = {{-0.5,-0.5},{0.5,0.5}},
        map_color = {0,0,255},
        open_sound = { filename = "__base__/sound/metallic-chest-open.ogg", volume=0.43 },
        close_sound = { filename = "__base__/sound/metallic-chest-close.ogg", volume = 0.43 },    
        minable = {result="cyr-reactor-interface", mining_time=0.5},
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/reactor-interface.png",
                icon_size = 64,
            }
        },
        collision_mask = mask,
        picture =
        {
            layers =
            {
                {
                    filename = "__control-your-rods__/graphics/entity/reactor-interface.png",
                    priority = "extra-high",
                    width = 68,
                    height = 84,
                    shift = util.by_pixel(0, -3),
                    scale = 0.5
                },
                {
                    filename = "__base__/graphics/entity/infinity-chest/infinity-chest-shadow.png",
                    priority = "extra-high",
                    width = 116,
                    height = 48,
                    shift = util.by_pixel(12, 6),
                    draw_as_shadow = true,
                    scale = 0.5
                }
            },
        },
    },
})

data:extend({
    {
        type = "simple-entity",
        name = "cyr-open-fuel-rod",
        icon = "__control-your-rods__/graphics/entity/base-rod.png",
        flags = {},
        minable = {mining_time=5},
        subgroup = "storage-remnants",
        max_health = 2000,
        created_smoke = nil,
        resistances = {
            {
                type = "explosion",
                percent = 100,
            },
            {
                type = "physical",
                percent = 100,
            },
            {
                type = "fire",
                percent = 100,
            },
            {
                type = "acid",
                percent = 100,
            },
            {
                type = "electric",
                percent = 100,
            },
            {
                type = "laser",
                percent = 100,
            },
        },
        order = "a-b-a",
        collision_box = {{-0.5, -0.5}, {0.5, 0.5}},
        selection_box = {{-0.5, -0.5}, {0.5, 0.5}},
        selectable_in_game = true,
        picture =
        {
            filename = "__control-your-rods__/graphics/entity/rod-remnants.png",
            line_length = 1,
            width = 75,
            height = 75,
            direction_count = 1,
            shift = util.by_pixel(0, 0),
            scale = 0.5
        },
        collision_mask = {layers={}},
    },
})
local steam_channel_picture = {
                layers = {
                        {
                            filename = "__control-your-rods__/graphics/entity/steam-channel.png",
                            width = 64,
                            height = 64,
                            scale = 0.5,
                        }
                    }
                }
local salt_channel_picture = {
        layers = {
            {
                filename = "__control-your-rods__/graphics/entity/salt-channel.png",
                width = 64,
                height = 64,
                scale = 0.5
            }
        }
}
data:extend({
    {
        type = "boiler",
        name = "cyr-steam-channel",
        icons = {
            {
                icon = "__control-your-rods__/graphics/entity/white.png",
            }
        },
        flags = {"placeable-neutral", "player-creation"},
        minable = {mining_time = 0.5, result = "cyr-steam-channel"},
        max_health = 250,
        collision_box = {{-0.4,-0.4},{0.4,0.4}},
        selection_box = {{-0.5,-0.5},{0.5,0.5}},
        map_color = {0,255,0},
        localised_description = {"nuclearcraft.steam-channel-description", {"entity-description.cyr-steam-channel"}, "50MW", "500°C", "80%", "60%"},
        impact_category = "metal",
        mode = "output-to-separate-pipe",
        damaged_trigger_effect = hit_effects.entity(),
        collision_mask = mask,
        burning_cooldown = 30,
        target_temperature = 500,
        fluid_box =
        {
            volume = 200,
            pipe_connections =
            {
                { connection_type = "linked", linked_connection_id = 1 },
                { connection_type = "linked", linked_connection_id = 2 },
            },
            production_type = "input",
            filter = "water"
        },
        output_fluid_box =
        {
            volume  = 200,
            pipe_connections =
            {
                { connection_type = "linked", linked_connection_id = 3 },
                { connection_type = "linked", linked_connection_id = 4 },
            },
            production_type = "output",
            filter = "steam"
        },
        energy_consumption = "50MW",
        energy_source =
        {
            type = "heat",
            max_temperature = 2500,
            specific_heat = "1MJ",
            max_transfer = "2GW",
            min_working_temperature = 500,
            connections =
            {
                {
                    position = {0, 0},
                    direction = defines.direction.north
                },
                {
                    position = {0, 0},
                    direction = defines.direction.south
                },
                {
                    position = {0, 0},
                    direction = defines.direction.west
                },
                {
                    position = {0, 0},
                    direction = defines.direction.east
                },
            },
        },
        working_sound =
        {
            sound =
            {
                filename = "__base__/sound/heat-exchanger.ogg",
                volume = 0.65,
                modifiers = volume_multiplier("main-menu", 0.7),
                audible_distance_modifier = 0.5,
            },
            fade_in_ticks = 4,
            fade_out_ticks = 20
        },
        open_sound = sounds.steam_open,
        close_sound = sounds.steam_close,
        integration_patch = {
            north = steam_channel_picture,
            south = steam_channel_picture,
            east = steam_channel_picture,
            west = steam_channel_picture
        }
    },
})
data:extend({
    {
        type = "boiler",
        name = "cyr-salt-channel",
        icons = {
            {
                icon = "__control-your-rods__/graphics/entity/pink.png",
            }
        },
        flags = {"placeable-neutral", "player-creation"},
        minable = {mining_time = 0.5, result = "cyr-salt-channel"},
        max_health = 250,
        collision_box = {{-0.4,-0.4},{0.4,0.4}},
        selection_box = {{-0.5,-0.5},{0.5,0.5}},
        map_color = {0,255,0},
        localised_description = {"nuclearcraft.steam-channel-description", {"entity-description.cyr-salt-channel"}, "200MW", "1500°C", "20%", "10%"},
        impact_category = "metal",
        mode = "output-to-separate-pipe",
        damaged_trigger_effect = hit_effects.entity(),
        collision_mask = mask,
        burning_cooldown = 30,
        target_temperature = 1500,
        fluid_box =
        {
            volume = 200,
            pipe_connections =
            {
                { connection_type = "linked", linked_connection_id = 1 },
                { connection_type = "linked", linked_connection_id = 2 },
            },
            production_type = "input",
            filter = "cyr-molten-salt"
        },
        output_fluid_box =
        {
            volume  = 200,
            pipe_connections =
            {
                { connection_type = "linked", linked_connection_id = 3 },
                { connection_type = "linked", linked_connection_id = 4 },
            },
            production_type = "output",
            filter = "cyr-hot-molten-salt"
        },
        energy_consumption = "200MW",
        energy_source =
        {
            type = "heat",
            max_temperature = 2500,
            specific_heat = "1MJ",
            max_transfer = "2GW",
            min_working_temperature = 1500,
            connections =
            {
                {
                    position = {0, 0},
                    direction = defines.direction.north
                },
                {
                    position = {0, 0},
                    direction = defines.direction.south
                },
                {
                    position = {0, 0},
                    direction = defines.direction.west
                },
                {
                    position = {0, 0},
                    direction = defines.direction.east
                },
            },
        },
        working_sound =
        {
            sound =
            {
                filename = "__base__/sound/heat-exchanger.ogg",
                volume = 0.65,
                modifiers = volume_multiplier("main-menu", 0.7),
                audible_distance_modifier = 0.5,
            },
            fade_in_ticks = 4,
            fade_out_ticks = 20
        },
        open_sound = sounds.steam_open,
        close_sound = sounds.steam_close,
        integration_patch = {
            north = salt_channel_picture,
            south = salt_channel_picture,
            east = salt_channel_picture,
            west = salt_channel_picture
        }
    },
})
data:extend({
    {
        type = "storage-tank",
        name = "cyr-reactor-fluid-interface",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/reactor-fluid-interface.png"
            }
        },
        flags = {"placeable-player", "player-creation"},
        minable = {mining_time = 0.5, result = "cyr-reactor-fluid-interface"},
        max_health = 500,
        collision_box = {{-0.4,-0.4},{0.4,0.4}},
        selection_box = {{-0.5,-0.5},{0.5,0.5}},
        fluid_box =
        {
        volume = 300,
            pipe_covers = pipecoverspictures(),
            pipe_connections =
            {
                { direction = defines.direction.north, position = {0, 0}, hide_connection_info=true },
                { connection_type = "linked", linked_connection_id = 1 },
            },
        },
        window_bounding_box = {{-0.125, 0.6875}, {0.1875, 1.1875}},
        pictures =
        {
            picture =
            {
                north = {
                    filename = "__control-your-rods__/graphics/entity/reactor-fluid-interface-north.png",
                    width = 128,
                    height = 128,
                    scale = 0.5
                },
                south = {
                    filename = "__control-your-rods__/graphics/entity/reactor-fluid-interface-south.png",
                    width = 128,
                    height = 128,
                    scale = 0.5
                },
                east = {
                    filename = "__control-your-rods__/graphics/entity/reactor-fluid-interface-east.png",
                    width = 128,
                    height = 128,
                    scale = 0.5
                },
                west = {
                    filename = "__control-your-rods__/graphics/entity/reactor-fluid-interface-west.png",
                    width = 128,
                    height = 128,
                    scale = 0.5
                },
            },
        },
        flow_length_in_ticks = 360,
        impact_category = "metal-large",
        open_sound = sounds.metal_large_open,
        close_sound = sounds.metal_large_close,
        working_sound =
        {
            sound = {filename = "__base__/sound/storage-tank.ogg", volume = 0.6, audible_distance_modifier = 0.5},
            match_volume_to_activity = true,
            max_sounds_per_prototype = 3
        },
        default_fluid_temperature_signal = {type = "virtual", name = "signal-T"},
    },
    {
        type = "storage-tank",
        name = "nc-fluidbox",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/arrow.png"
            }
        },
        flags = {"not-on-map", "not-deconstructable", "not-blueprintable", "hide-alt-info", "not-upgradable"},
        max_health = 500,
        collision_box = {{-0.4,-0.4},{0.4,0.4}},
        selection_box = {{-0.5,-0.5},{0.5,0.5}},
        hidden = true,
        selectable_in_game = false,
        collision_mask = {layers = {}},
        fluid_box =
        {
        volume = 100,
            pipe_connections =
            {
                { connection_type = "linked", linked_connection_id = 1 },
                { connection_type = "linked", linked_connection_id = 2 },
            },
        },
        window_bounding_box = {{-0.125, 0.6875}, {0.1875, 1.1875}},
        pictures = {},
        flow_length_in_ticks = 360,
        impact_category = "metal-large",
        open_sound = sounds.metal_large_open,
        close_sound = sounds.metal_large_close,
        working_sound =
        {
            sound = {filename = "__base__/sound/storage-tank.ogg", volume = 0.6, audible_distance_modifier = 0.5},
            match_volume_to_activity = true,
            max_sounds_per_prototype = 3
        },
        default_fluid_temperature_signal = {type = "virtual", name = "signal-T"},
    },
})
data:extend({
    {
        type = "corpse",
        name = "rod-remnants",
        icon = "__control-your-rods__/graphics/entity/base-rod.png",
        hidden_in_factoriopedia = true,
        flags = {"placeable-neutral", "building-direction-8-way", "not-on-map"},
        subgroup = "storage-remnants",
        order = "a-b-a",
        selection_box = {{-0.5, -0.5}, {0.5, 0.5}},
        tile_width = 1,
        tile_height = 1,
        selectable_in_game = false,
        time_before_removed = 60 * 60 * 15, -- 15 minutes
        expires = false,
        final_render_layer = "remnants",
        remove_on_tile_placement = false,
        animation =
        {
            filename = "__control-your-rods__/graphics/entity/rod-remnants.png",
            line_length = 1,
            width = 75,
            height = 75,
            direction_count = 1,
            shift = util.by_pixel(0, 0),
            scale = 0.5
        }
    },
})

local function make_composite(thing)
    thing.created_effect = {
        type = "direct",
        action_delivery = {
            type = "instant",
            source_effects = {
                type = "script",
                effect_id = "built"
            }
        }
    }
end

make_composite(data.raw["simple-entity-with-owner"]["cyr-connector-rod"])
make_composite(data.raw["constant-combinator"]["cyr-fuel-rod"])
make_composite(data.raw["constant-combinator"]["cyr-control-rod"])
make_composite(data.raw["constant-combinator"]["cyr-moderating-control-rod"])
make_composite(data.raw["simple-entity-with-owner"]["cyr-moderator-rod"])
make_composite(data.raw["simple-entity-with-owner"]["cyr-source-rod"])
make_composite(data.raw["simple-entity-with-owner"]["cyr-reflector-rod"])
make_composite(data.raw["container"]["cyr-reactor-interface"])
make_composite(data.raw["storage-tank"]["cyr-reactor-fluid-interface"])
make_composite(data.raw["boiler"]["cyr-steam-channel"])

data:extend({
    {
        type = "recipe-category",
        name = "water-cooling",
    }
})

data:extend({
    {
        type = "furnace",
        name = "cooling-tower",
        icon = "__control-your-rods__/graphics/icons/cooling-tower.png",
        icon_size = 32,
        flags = {"placeable-neutral", "placeable-player", "player-creation"},
        minable = {hardness = 0.2, mining_time = 0.5, result = "cooling-tower"},
        max_health = 500,
        corpse = "medium-remnants",
        icon_draw_specification = {scale = 0},
        resistances =
        {
            {
                type = "fire",
                percent = 70
            }
        },
        collision_box = {{-1.3, -1.3}, {1.3, 1.3}},
        selection_box = {{-1.5, -1.5}, {1.5, 1.5}},
        drawing_box = {{-1.5, -1.5}, {1.5, 1.5}},
        fluid_boxes =
        {
            {
                production_type = "input",
                volume = 1000,
                pipe_covers = pipecoverspictures(), ---@diagnostic disable-line
                pipe_connections =
                {
                    {flow_direction="input", direction = defines.direction.west --[[@as number]], position = {-1, -1}},  --{position = {-2, -1},type = "input"},
                    {flow_direction="input", direction = defines.direction.west --[[@as number]], position = {-1, 1}},   --{position = {-2, 1},type = "input"},
                    {flow_direction="input", direction = defines.direction.north --[[@as number]], position = {-1, -1}}, --{position = {-1, -2},type = "input"},
                    {flow_direction="input", direction = defines.direction.south --[[@as number]], position = {-1, 1}}   --{position = {-1, 2},type = "input"}
                }
            },
            {
                production_type = "output",
                volume = 1000,
                pipe_covers = pipecoverspictures(), ---@diagnostic disable-line
                pipe_connections =
                {
                    {flow_direction="output", direction = defines.direction.north --[[@as number]], position = {1, -1}}, --{position = {1, -2},type = "output"},
                    {flow_direction="output", direction = defines.direction.south --[[@as number]], position = {1, 1}},  --{position = {1, 2},type = "output"},
                    {flow_direction="output", direction = defines.direction.east --[[@as number]], position = {1, -1}},  --{position = {2, -1},type = "output"},
                    {flow_direction="output", direction = defines.direction.east --[[@as number]], position = {1, 1}}    --{position = {2, 1},type = "output"}
                }
            }
        },
        source_inventory_size = 0,
        result_inventory_size = 0,
        crafting_categories = {"water-cooling"},
        energy_usage = "230kW",
        crafting_speed = 1,
        energy_source =
        {
            type = "electric",
            usage_priority = "primary-input",
            emissions = 0,
            drain = "20kW",
        },
        graphics_set =
        {
            animation =
            {
                layers=
                {
                    {
                        filename = "__control-your-rods__/graphics/entity/cooling-tower-hr.png",
                        width = 308,
                        height = 310,
                        frame_count = 1,
                        shift = {0.695, -0.66},
                        scale = 0.505
                    },
                    {
                        filename = "__control-your-rods__/graphics/entity/cooling-tower-hr-shadow.png",
                        width = 308,
                        height = 310,
                        frame_count = 1,
                        shift = {0.695, -0.66},
                        scale = 0.505,
                        draw_as_shadow = true,
                    }
                }
            }
        }
    }
})
make_composite(data.raw.furnace["cooling-tower"])
local lthe = table.deepcopy(data.raw.boiler["heat-exchanger"])
lthe.name = "cyr-low-temperature-heat-exchanger"
lthe.minable.result = "cyr-low-temperature-heat-exchanger" ---@diagnostic disable-line
lthe.energy_source--[[@as LuaHeatEnergySourcePrototype]].min_working_temperature = 165
lthe.target_temperature = 165
lthe.pictures.north.structure.layers[1] = { ---@diagnostic disable-line
  filename = "__control-your-rods__/graphics/other/hr-heatex-N-idle.png",
  width = 269,
  height = 221,
  shift = util.by_pixel(-1.25, 5.25),
  scale = 0.5
}
lthe.pictures.east.structure.layers[1] = { ---@diagnostic disable-line
  filename = "__control-your-rods__/graphics/other/hr-heatex-E-idle.png",
  width = 211,
  height = 301,
  shift = util.by_pixel(-1.75, 1.25),
  scale = 0.5
}
lthe.pictures.south.structure.layers[1] = { ---@diagnostic disable-line
  filename = "__control-your-rods__/graphics/other/hr-heatex-S-idle.png",
  width = 260,
  height = 201,
  shift = util.by_pixel(4, 10.75),
  scale = 0.5
}
lthe.pictures.west.structure.layers[1] = { ---@diagnostic disable-line
  filename = "__control-your-rods__/graphics/other/hr-heatex-W-idle.png",
  width = 196,
  height = 273,
  shift = util.by_pixel(1.5, 7.75),
  scale = 0.5
}
data:extend({lthe})
local function _make_heat_pipe_pictures(path, name_prefix, data, draw_as_glow, tint)
  local all_pictures = {}
  local func = draw_as_glow and apply_heat_pipe_glow or function(t) return t end
  for key, t in pairs(data) do
    if t.empty then
      all_pictures[key] = { priority = "extra-high", filename = "__core__/graphics/empty.png", width = 1, height = 1 }
    else
      local tile_pictures = {}
      for i = 1, (t.variations or 1) do
        local sprite = func
        {
          priority = "extra-high",
          filename = path .. name_prefix .. "-" .. (t.name or string.gsub(key, "_", "-")) .. (t.ommit_number and ".png" or ("-" .. tostring(i) .. ".png")),
          width = (t.width or 32) * 2,
          height = (t.height or 32) * 2,
          tint = tint,
          scale = 0.5,
          shift = t.shift
        }
        table.insert(tile_pictures, sprite)
      end
      all_pictures[key] = tile_pictures
    end
  end
  return all_pictures
end

local ihp = table.deepcopy(data.raw["heat-pipe"]["heat-pipe"])
ihp.name = "cyr-high-temperature-heat-pipe"
ihp.minable.result = "cyr-high-temperature-heat-pipe" ---@diagnostic disable-line
ihp.icons = {
    {
        icon = "__control-your-rods__/graphics/icons/high-temperature-heat-pipe.png",
        icon_size = 64
    }
}
ihp.heat_buffer.specific_heat = "5MJ"
ihp.heat_buffer.max_temperature = 2000
ihp.heat_buffer.max_transfer = "2GW"
ihp.connection_sprites = _make_heat_pipe_pictures("__base__/graphics/entity/heat-pipe/", "heat-pipe", ---@diagnostic disable-line
    {
      single = { name = "straight-vertical-single", ommit_number = true },
      straight_vertical = { variations = 6 },
      straight_horizontal = { variations = 6 },
      corner_right_up = { name = "corner-up-right", variations = 6 },
      corner_left_up = { name = "corner-up-left", variations = 6 },
      corner_right_down = { name = "corner-down-right", variations = 6 },
      corner_left_down = { name = "corner-down-left", variations = 6 },
      t_up = {},
      t_down = {},
      t_right = {},
      t_left = {},
      cross = { name = "t" },
      ending_up = {},
      ending_down = {},
      ending_right = {},
      ending_left = {}
    }, nil, {0.6, 0.9, 1})

ihp.heat_glow_sprites = make_heat_pipe_pictures("__base__/graphics/entity/heat-pipe/", "heated", ---@diagnostic disable-line
    {
      single = { empty = true },
      straight_vertical = { variations = 6 },
      straight_horizontal = { variations = 6 },
      corner_right_up = { name = "corner-up-right", variations = 6 },
      corner_left_up = { name = "corner-up-left", variations = 6 },
      corner_right_down = { name = "corner-down-right", variations = 6 },
      corner_left_down = { name = "corner-down-left", variations = 6 },
      t_up = {},
      t_down = {},
      t_right = {},
      t_left = {},
      cross = { name = "t" },
      ending_up = {},
      ending_down = {},
      ending_right = {},
      ending_left = {}
    }, true)
data:extend({ihp})
data:extend({
    {
      type = "boiler",
      name = "cyr-high-temperature-heat-exchanger",
      icon = "__space-exploration-graphics__/graphics/icons/big-heat-exchanger.png",
      icon_size = 64,
      burning_cooldown = 20,
      collision_box = {{-2.3,-2.3},{2.3,2.3}},
      selection_box = {{-2.5,-2.5},{2.5,2.5}},
      drawing_box_vertical_extension = 1.5,
      corpse = "heat-exchanger-remnants",
      dying_explosion = "heat-exchanger-explosion",
      energy_consumption = "100MW",
      energy_source = {
        connections = {
          {
            direction = defines.direction.south,
            position = {
              x=0,
              y=2
            }
          }
        },
        heat_glow = {
          east = {
            filename = "__base__/graphics/entity/heat-exchanger/heatex-E-heated.png",
            height = 62,
            priority = "extra-high",
            shift = {
              -0.6875-1.5,
              -0.375-0.5
            },
            width = 60
          },
          north = {
            filename = "__base__/graphics/entity/heat-exchanger/heatex-N-heated.png",
            height = 70,
            priority = "extra-high",
            shift = {
              0,
              0.25+1
            },
            tint = {
              b = 0.75,
              g = 0.85,
              r = 1
            },
            width = 38
          },
          south = {
            filename = "__base__/graphics/entity/heat-exchanger/heatex-S-heated.png",
            height = 40,
            priority = "extra-high",
            shift = {
              0,
              -1.125-1
            },
            tint = nil,
            width = 28
          },
          west = {
            filename = "__base__/graphics/entity/heat-exchanger/heatex-W-heated.png",
            height = 64,
            priority = "extra-high",
            shift = {
              0.625+1.5,
              -0.375-0.5
            },
            width = 60
          }
        },
        heat_picture = {
          east = {
            blend_mode = "additive",
            filename = "__space-exploration-graphics-3__/graphics/entity/big-heat-exchanger/east_heated.png",
            frame_count = 1,
            line_length = 1,
            width = 128,
            height = 128,
            shift = {-2,-0.5},
            scale = 0.5,
          },
          north = {
            blend_mode = "additive",
            filename = "__space-exploration-graphics-3__/graphics/entity/big-heat-exchanger/north_heated.png",
            frame_count = 1,
            line_length = 1,
            width = 64,
            height = 160,
            shift = {0,1.25},
            scale = 0.5,
          },
          south = {
            blend_mode = "additive",
            filename = "__space-exploration-graphics-3__/graphics/entity/big-heat-exchanger/south_heated.png",
            frame_count = 1,
            line_length = 1,
            width = 64,
            height = 64,
            shift = {0,-2.5},
            scale = 0.5,
          },
          west = {
            blend_mode = "additive",
            filename = "__space-exploration-graphics-3__/graphics/entity/big-heat-exchanger/west_heated.png",
            frame_count = 1,
            line_length = 1,
            width = 128,
            height = 128,
            shift = {2,-0.5},
            scale = 0.5,
          },
        },
        heat_pipe_covers = {
          east = {
            blend_mode = "additive",
            filename = "__base__/graphics/entity/heat-exchanger/heatex-endings-heated.png",
            frame_count = 1,
            height = 64,
            priority = "high",
            scale = 0.5,
            width = 64,
            x = 64,
            y = 0
          },
          north = {
            blend_mode = "additive",
            filename = "__base__/graphics/entity/heat-exchanger/heatex-endings-heated.png",
            frame_count = 1,
            height = 64,
            priority = "high",
            scale = 0.5,
            width = 64,
            x = 0,
            y = 0
          },
          south = {
            blend_mode = "additive",
            filename = "__base__/graphics/entity/heat-exchanger/heatex-endings-heated.png",
            frame_count = 1,
            height = 64,
            priority = "high",
            scale = 0.5,
            width = 64,
            x = 128,
            y = 0
          },
          west = {
            blend_mode = "additive",
            filename = "__base__/graphics/entity/heat-exchanger/heatex-endings-heated.png",
            frame_count = 1,
            height = 64,
            priority = "high",
            scale = 0.5,
            width = 64,
            x = 192,
            y = 0
          }
        },
        max_temperature = 2000,
        max_transfer = "1GW",
        min_working_temperature = 1500,
        minimum_glow_temperature = 350,
        pipe_covers = pipecoverspictures(),
        specific_heat = "1MJ",
        type = "heat"
      },
      target_temperature = 1500,
      fire = {},
      fire_glow = {},
      flags = {
        "placeable-neutral",
        "player-creation"
      },
      fluid_box = {
        volume = 100 * 20,
        filter = "water",
        pipe_connections = {
          {
            position = {
              -2,
              1
            },
            flow_direction = "input-output",
            direction = defines.direction.west,
          },
          {
            position = {
              2,
              1
            },
            flow_direction = "input-output",
            direction = defines.direction.east
          }
        },
        pipe_covers = {
          east = {
            layers = {
              {
                filename = "__base__/graphics/entity/pipe-covers/pipe-cover-east.png",
                height = 128,
                priority = "extra-high",
                scale = 0.5,
                width = 128
              },
              {
                draw_as_shadow = true,
                filename = "__base__/graphics/entity/pipe-covers/pipe-cover-east-shadow.png",
                height = 128,
                priority = "extra-high",
                scale = 0.5,
                width = 128
              }
            }
          },
          north = {
            layers = {
              {
                filename = "__base__/graphics/entity/pipe-covers/pipe-cover-north.png",
                height = 128,
                priority = "extra-high",
                scale = 0.5,
                width = 128
              },
              {
                draw_as_shadow = true,
                filename = "__base__/graphics/entity/pipe-covers/pipe-cover-north-shadow.png",
                height = 128,
                priority = "extra-high",
                scale = 0.5,
                width = 128
              }
            }
          },
          south = {
            layers = {
              {
                filename = "__base__/graphics/entity/pipe-covers/pipe-cover-south.png",
                height = 128,
                priority = "extra-high",
                scale = 0.5,
                width = 128
              },
              {
                draw_as_shadow = true,
                filename = "__base__/graphics/entity/pipe-covers/pipe-cover-south-shadow.png",
                height = 128,
                priority = "extra-high",
                scale = 0.5,
                width = 128
              }
            }
          },
          west = {
            layers = {
              {
                filename = "__base__/graphics/entity/pipe-covers/pipe-cover-west.png",
                height = 128,
                priority = "extra-high",
                scale = 0.5,
                width = 128
              },
              {
                draw_as_shadow = true,
                filename = "__base__/graphics/entity/pipe-covers/pipe-cover-west-shadow.png",
                height = 128,
                priority = "extra-high",
                scale = 0.5,
                width = 128
              }
            }
          }
        },
        production_type = "input-output"
      },
      max_health = 250,
      minable = {mining_time = 0.1, result = "cyr-high-temperature-heat-exchanger"},
      mode = "output-to-separate-pipe",
      output_fluid_box = {
        volume = 100,
        filter = "steam",
        production_type = "output",
        pipe_connections = {{position = {0, -2}, flow_direction = "output", direction = defines.direction.north}},
        pipe_covers = pipecoverspictures(),
      },
      resistances = {{percent = 75, type = "fire"}},
      pictures =
      {
        east = {
            structure = {
                layers = {
                    {
                        filename = "__space-exploration-graphics-3__/graphics/entity/big-heat-exchanger/east.png",
                        frame_count = 1,
                        line_length = 1,
                        width = 384,
                        height = 384,
                        shift = {0,-0.5},
                        scale = 0.5,
                    },
                    {
                        draw_as_shadow = true,
                        filename = "__space-exploration-graphics-3__/graphics/entity/big-heat-exchanger/east_shadow.png",
                        frame_count = 1,
                        line_length = 1,
                        width = 512,
                        height = 352,
                        shift = {1,0.25},
                        scale = 0.5,
                    },
                }
            },
        },
        north = {
            structure = {
                layers = {
                    {
                        filename = "__space-exploration-graphics-3__/graphics/entity/big-heat-exchanger/north.png",
                        frame_count = 1,
                        line_length = 1,
                        width = 384,
                        height = 384,
                        shift = {0,-0.5},
                        scale = 0.5,
                    },
                    {
                        draw_as_shadow = true,
                        filename = "__space-exploration-graphics-3__/graphics/entity/big-heat-exchanger/north_shadow.png",
                        frame_count = 1,
                        line_length = 1,
                        width = 512,
                        height = 320,
                        shift = {1.5,0.5},
                        scale = 0.5,
                    },
                }
            },
        },
        south = {
            structure = {
                layers = {
                    {
                        filename = "__space-exploration-graphics-3__/graphics/entity/big-heat-exchanger/south.png",
                        frame_count = 1,
                        line_length = 1,
                        width = 384,
                        height = 384,
                        shift = {0,-0.5},
                        scale = 0.5,
                    },
                    {
                        draw_as_shadow = true,
                        filename = "__space-exploration-graphics-3__/graphics/entity/big-heat-exchanger/south_shadow.png",
                        frame_count = 1,
                        line_length = 1,
                        width = 512,
                        height = 256,
                        shift = {1.5,0.5},
                        scale = 0.5,
                    },
                }
            },
        },
        west = {
            structure = {
                layers = {
                    {
                        filename = "__space-exploration-graphics-3__/graphics/entity/big-heat-exchanger/west.png",
                        frame_count = 1,
                        line_length = 1,
                        width = 384,
                        height = 384,
                        shift = {0,-0.5},
                        scale = 0.5,
                    },
                    {
                        draw_as_shadow = true,
                        filename = "__space-exploration-graphics-3__/graphics/entity/big-heat-exchanger/west_shadow.png",
                        frame_count = 1,
                        line_length = 1,
                        width = 448,
                        height = 352,
                        shift = {1,0.25},
                        scale = 0.5,
                    },
                }
            },
        }
    },
    open_sound = sounds.machine_open,
    close_sound = sounds.machine_close,
    impact_category = "metal",
    working_sound = {
        fade_in_ticks = 10,
        fade_out_ticks = 30,
        max_sounds_per_type = 3,
        sound = {
        filename = "__base__/sound/boiler.ogg",
        volume = 0.8
        }
    }
    }
})