
---@type table<string, FuelCharacteristicPrototype>
local cprototypes = data.raw["mod-data"]["cyr-characters"].data ---@diagnostic disable-line

data:extend({
    {
        type = "fluid",
        name = "cyr-molten-salt",
        subgroup = "fluid",
        default_temperature = 500,
        max_temperature = 1500,
        heat_capacity = "2kJ",
        base_color = {0.5, 0.5, 0.5},
        flow_color = {1.0, 1.0, 1.0},
        icon = "__control-your-rods__/graphics/icons/molten-salt.png",
        order = "a[fluid]-z[molten-salt]-a[cold]",
        auto_barrel = false
    },
    {
        type = "fluid",
        name = "cyr-molten-uranium-salt",
        localised_description = {
            "",
            {"fluid-description.cyr-molten-uranium-salt"}, "\n",
            {"nuclearcraft.liquid-fuel-description",
            {"nuclearcraft.character-uthor-flux"},
            {"nuclearcraft.character-uthor-power"},
            {"nuclearcraft.character-uranium-efficiency"},
            tostring(cprototypes.uranium.slow_coeff * 100), tostring(cprototypes.uranium.fast_coeff * 100),
            {"nuclearcraft.self-starting"},
            "10MJ",
            "1000",
            "[shortcut=cyr-explorer-shortcut-formula-uranium] [color=#55adff]See in explorer..[/color]"}
        },
        subgroup = "fluid",
        default_temperature = 0,
        max_temperature = 1000,
        heat_capacity = "0.01MJ",
        base_color = {0.75, 0.5, 0.5},
        flow_color = {1.0, 1.0, 1.0},
        icon = "__control-your-rods__/graphics/icons/uranium-salt.png",
        order = "a[fluid]-z[molten-salt]-a[cold]",
        auto_barrel = false
    },
    {
        type = "fluid",
        name = "cyr-hot-molten-salt",
        subgroup = "fluid",
        default_temperature = 1500,
        max_temperature = 1500,
        heat_capacity = "2kJ",
        icon = "__control-your-rods__/graphics/icons/hot-molten-salt.png",
        base_color = {252, 186, 3},
        flow_color = {252, 252, 3},
        order = "a[fluid]-z[molten-salt]-b[hot]",
        auto_barrel = false
    },
})