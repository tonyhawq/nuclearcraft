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