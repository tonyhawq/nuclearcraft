return {
---@class (exact) FuelRodPrototype
---@field name string
---@field slow_cross_section number
---@field fast_cross_section number
---@field affectable_distance number
---@field minimum_cross_section_modifier number
---@field maximum_cross_section_modifier number
---@field fuel_type "item"|"fluid"
---@field fluid_data FuelRodPrototype.fluid_data?

---@class (exact) FuelRodPrototype.fluid_data
---@field fluidbox_a integer
---@field fluidbox_b integer
---@field volume number
    ---@type table<string, FuelRodPrototype>
    fuel_rods = {
        ["cyr-fuel-rod"] = {
            name = "cyr-fuel-rod",
            slow_cross_section = 0.5,
            fast_cross_section = 0.5,
            affectable_distance = 10,
            minimum_cross_section_modifier = 0.5,
            maximum_cross_section_modifier = 1,
            fuel_type = "item",
            -- base_efficiency = 1,
        },
        ["cyr-salt-fuel-rod"] = {
            name = "cyr-salt-fuel-rod",
            slow_cross_section = 0.5,
            fast_cross_section = 0.5,
            affectable_distance = 10,
            minimum_cross_section_modifier = 0.5,
            maximum_cross_section_modifier = 1,
            fuel_type = "fluid",
            fluid_data = {
                fluidbox_a = 1,
                fluidbox_b = 2,
                volume = 100,
            },
            -- base_efficiency = 1,
        },
    },
---@class (exact) ControlRodPrototype
---@field name string
---@field minimum_absorption number
---@field maximum_absorption number
---@field moderation number
---@field minimum_relative_absorption number
---@field maximum_relative_absorption number
    ---@type table<string, ControlRodPrototype>
    control_rods = {
        ["cyr-control-rod"] = {
            name = "cyr-control-rod",
            minimum_absorption = 0,
            maximum_absorption = 50,
            minimum_relative_absorption = 0,
            maximum_relative_absorption = 5,
            moderation = 0,
        },
        ["cyr-moderating-control-rod"] = {
            name = "cyr-moderating-control-rod",
            minimum_absorption = 0,
            maximum_absorption = 15,
            minimum_relative_absorption = 0,
            maximum_relative_absorption = 2.5,
            moderation = 0.7
        },
    },
    moderator_rods = {
        ["cyr-moderator-rod"] = {
            name = "cyr-moderator-rod",
            conversion = 0.8,
        }
    },
---@class (exact) ReflectorRodPrototype
---@field name string
---@field bounce_limit int
---@field reflection_distance int
---@field scattering number
---@field directional bool
---@field angle int?
    ---@type table<string, ReflectorRodPrototype>
    reflector_rods = {
        ["cyr-reflector-rod"] = {
            name = "cyr-reflector-rod",
            reflection_distance = 5,
            bounce_limit = 2,
            directional = true,
            scattering = 0.9,
        },
        ["cyr-directional-reflector-rod"] = {
            name = "cyr-directional-reflector-rod",
            reflection_distance = 5,
            bounce_limit = 4,
            scattering = 0.9,
            directional = true,
            angle = 90,
        }
    },
---@class (exact) SteamChannelPrototype
---@field name string
---@field range number
---@field input_fluidbox_a integer
---@field input_fluidbox_b integer
---@field output_fluidbox_a integer
---@field output_fluidbox_b integer
---@field input_volume number
---@field output_volume number
---@field max_moderation number
---@field min_moderation number
---@field min_temperature number
    ---@type table<string, SteamChannelPrototype>
    steam_channels = {
        ["cyr-steam-channel"] = {
            name = "steam-channel",
            input_fluidbox_a = 1,
            input_fluidbox_b = 2,
            output_fluidbox_a = 3,
            output_fluidbox_b = 4,
            range = 3, -- one fuel rod must be within this range
            input_volume = 200,
            output_volume = 200,
            max_moderation = 0.8,
            min_moderation = 0.4,
            min_temperature = 500,
        },
        ["cyr-salt-channel"] = {
            name = "salt-channel",
            input_fluidbox_a = 1,
            input_fluidbox_b = 2,
            output_fluidbox_a = 3,
            output_fluidbox_b = 4,
            range = 3,
            input_volume = 200,
            output_volume = 200,
            max_moderation = 0.2,
            min_moderation = 0.1,
            min_temperature = 1500,
        }
    },
    source_rods = {
        ["cyr-source-rod"] = {
            name = "cyr-source-rod",
            efficiency_penalty = 0.5,
            slow_flux = 5,
            fast_flux = 5,
        }
    }
}