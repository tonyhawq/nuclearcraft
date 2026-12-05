return {
---@class (exact) FuelRodPrototype
---@field name string
---@field slow_cross_section number
---@field fast_cross_section number
---@field affectable_distance number
---@field minimum_cross_section_modifier number
---@field maximum_cross_section_modifier number
    ---@type table<string, FuelRodPrototype>
    fuel_rods = {
        ["fuel-rod"] = {
            name = "fuel-rod",
            slow_cross_section = 0.5,
            fast_cross_section = 0.5,
            affectable_distance = 10,
            minimum_cross_section_modifier = 0.5,
            maximum_cross_section_modifier = 1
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
        ["control-rod"] = {
            name = "control-rod",
            minimum_absorption = 0,
            maximum_absorption = 50,
            minimum_relative_absorption = 0,
            maximum_relative_absorption = 5,
            moderation = 0,
        },
        ["moderating-control-rod"] = {
            name = "moderating-control-rod",
            minimum_absorption = 0,
            maximum_absorption = 15,
            minimum_relative_absorption = 0,
            maximum_relative_absorption = 2.5,
            moderation = 0.7
        },
    },
    moderator_rods = {
        ["moderator-rod"] = {
            name = "moderator-rod",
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
        ["reflector-rod"] = {
            name = "reflector-rod",
            reflection_distance = 5,
            bounce_limit = 2,
            directional = true,
            scattering = 0.9,
        },
        ["directional-reflector-rod"] = {
            name = "directional-reflector-rod",
            reflection_distance = 5,
            bounce_limit = 4,
            scattering = 0.9,
            directional = true,
            angle = 90,
        }
    },
    source_rods = {
        ["source-rod"] = {
            name = "source-rod",
            efficiency_penalty = 0.5,
            slow_flux = 5,
            fast_flux = 5,
        }
    }
}