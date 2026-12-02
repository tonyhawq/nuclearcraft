
local hit_effects = require("__base__.prototypes.entity.hit-effects")
local sounds = require("__base__.prototypes.entity.sounds")

data:extend({
    {
        type = "recipe",
        name = "cyr-nuclear-waste-disposal",
        energy_required = 10,
       categories = {"crafting-with-fluid"},
        subgroup = "nuclear-waste",
        order = "zzz",
        enabled = false,
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/nuclear-waste.png",
                icon_size = 64,
            },
            {
                icon = "__control-your-rods__/graphics/icons/driller.png",
                icon_size = 64,
            },
        },
        ingredients = {
            {type="item", name="electric-mining-drill", amount=1},
            {type="item", name="cyr-nuclear-waste", amount=50},
            {type="item", name="concrete", amount=10},
        },
        results = {}
    }
})
table.insert(data.raw.technology["nuclear-power"].effects or {}, {type="unlock-recipe", recipe="cyr-nuclear-waste-disposal"})
data:extend({
    {
        type = "generator",
        name = "cyr-high-temperature-steam-turbine",
        icon = "__Krastorio2Assets__/icons/entities/advanced-steam-turbine.png",
        flags = {"placeable-neutral","player-creation"},
        minable = {mining_time = 0.3, result = "cyr-high-temperature-steam-turbine"},
        max_health = 300,
        corpse = "steam-turbine-remnants",
        dying_explosion = "steam-turbine-explosion",
        alert_icon_shift = util.by_pixel(0, -12),
        effectivity = 1,
        fluid_usage_per_tick = 2,
        maximum_temperature = 1500,
        burns_fluid = false,
        resistances =
        {
        {
            type = "fire",
            percent = 70
        }
        },
        collision_box = {{-2, -3.8}, {2, 3.8}},
        selection_box = {{-2, -4}, {2, 4}},
        fluid_box =
        {
            volume = 200,
            pipe_covers = pipecoverspictures(),
            pipe_picture = require("__base__.prototypes.entity.assembler-pictures").assembler2pipepictures,
            pipe_connections =
            {
                { flow_direction = "input-output", direction = defines.direction.south, position = {-0.5, 3.5} },
                { flow_direction = "input-output", direction = defines.direction.north, position = {-0.5, -3.5} }
            },
            production_type = "input",
            filter = "steam",
        },
        minimum_input_temperature = 500,
        energy_source =
        {
            type = "electric",
            usage_priority = "secondary-output"
        },
        horizontal_animation =
        {
            layers =
            {
                {
                    filename = "__Krastorio2Assets__/buildings/advanced-steam-turbine/advanced-steam-turbine-H.png",
                    width = 469,
                    height = 270,
                    frame_count = 6,
                    line_length = 2,
                    run_mode = "backward",
                    scale = 0.58,
                    shift = util.by_pixel(0, -16)
                },
                {
                    filename = "__Krastorio2Assets__/buildings/advanced-steam-turbine/advanced-steam-turbine-mask-H.png",
                    width = 469,
                    height = 270,
                    frame_count = 6,
                    line_length = 2,
                    tint = {156, 137, 104},
                    run_mode = "backward",
                    scale = 0.58,
                    shift = util.by_pixel(0, -16)
                },
                {
                    filename = "__Krastorio2Assets__/buildings/advanced-steam-turbine/advanced-steam-turbine-sh-H.png",
                    width = 514,
                    height = 225,
                    frame_count = 6,
                    line_length = 3,
                    draw_as_shadow = true,
                    shift = util.by_pixel(16, 32),
                    run_mode = "backward",
                    scale = 0.5
                }
            }
        },
        vertical_animation =
        {
            layers =
            {
                {
                    filename = "__Krastorio2Assets__/buildings/advanced-steam-turbine/advanced-steam-turbine-V.png",
                    width = 330,
                    height = 500,
                    frame_count = 6,
                    line_length = 6,
                    shift = util.by_pixel(0.0, 0.0),
                    run_mode = "backward",
                    scale = 0.54
                },
                {
                    filename = "__Krastorio2Assets__/buildings/advanced-steam-turbine/advanced-steam-turbine-mask-V.png",
                    width = 330,
                    height = 500,
                    frame_count = 6,
                    line_length = 6,
                    tint = {156, 137, 104},
                    shift = util.by_pixel(0.0, 0.0),
                    run_mode = "backward",
                    scale = 0.54
                },
                {
                    filename = "__Krastorio2Assets__/buildings/advanced-steam-turbine/advanced-steam-turbine-sh-V.png",
                    width = 350,
                    height = 425,
                    frame_count = 6,
                    line_length = 6,
                    draw_as_shadow = true,
                    shift = util.by_pixel(32,32),
                    run_mode = "backward",
                    scale = 0.5
                }
            }
        },
        smoke =
        {
            {
                name = "turbine-smoke",
                north_position = {2.0, -2.5},
                east_position = {3.2, 1},
                frequency = 10 / 32,
                starting_vertical_speed = 0.08,
                starting_frame_deviation = 60
            }
        },
        impact_category = "metal-large",
        open_sound = sounds.machine_open,
        close_sound = sounds.machine_close,
        working_sound =
        {
            sound =
            {
                filename = "__base__/sound/steam-turbine.ogg",
                volume = 0.49,
                modifiers = volume_multiplier("main-menu", 0.7),
                speed_smoothing_window_size = 60,
                advanced_volume_control = {attenuation = "exponential"},
                audible_distance_modifier = 0.8,
            },
            match_speed_to_activity = true,
            max_sounds_per_prototype = 3,
            fade_in_ticks = 4,
            fade_out_ticks = 20
        },
        perceived_performance = {minimum = 0.25, performance_to_activity_rate = 2.0},
    },
})
data:extend({
    {
        prerequisites = {"utility-science-pack", "nuclear-power"},
        type = "technology",
        name = "nuclearcraft-high-temperature",
        icons = {
            {
                icon = "__space-exploration-graphics__/graphics/technology/big-heat-exchanger.png",
                icon_size = 128,
            }
        },
        unit = {
            count = 500,
            time = 45,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"chemical-science-pack", 1},
                {"utility-science-pack", 1},
            }
        },
        effects = {
            {
                type = "unlock-recipe",
                recipe = "cyr-high-temperature-heat-pipe",
            },
            {
                type = "unlock-recipe",
                recipe = "cyr-high-temperature-heat-exchanger",
            },
            {
                type = "unlock-recipe",
                recipe = "cyr-high-temperature-steam-turbine",
            },
        }
    },
})