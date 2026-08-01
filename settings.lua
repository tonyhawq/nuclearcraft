data:extend({
    {
        type = "int-setting",
        name = "nc-interpolation-tickrate",
        setting_type = "startup",
        default_value = 60,
        minimum_value = 1,
        maximum_value = 60,
    }
})
data:extend({
    {
        type = "int-setting",
        name = "cyrvis-reflector-bounces",
        setting_type = "runtime-per-user",
        default_value = 2,
        minimum_value = 0,
    }
})
data:extend({
    {
        type = "bool-setting",
        name = "cyrvis-enable-fuelrod",
        setting_type = "runtime-per-user",
        default_value = true
    }
})
data:extend({
    {
        type = "bool-setting",
        name = "cyrvis-enable-interface",
        setting_type = "runtime-per-user",
        default_value = true
    }
})
data:extend({
    {
        type = "bool-setting",
        name = "cyrvis-enable-controlrod",
        setting_type = "runtime-per-user",
        default_value = true
    }
})
data:extend({
    {
        type = "bool-setting",
        name = "cyrvis-enable-reflector",
        setting_type = "runtime-per-user",
        default_value = true
    }
})