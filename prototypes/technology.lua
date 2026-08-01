local nuclear_power = data.raw.technology["nuclear-power"]
nuclear_power.effects = nuclear_power.effects or {}
for i, effect in pairs(nuclear_power.effects) do
    if effect.recipe and effect.recipe == "heat-exchanger" then
        table.insert(nuclear_power.effects, i, {type="unlock-recipe", recipe="cyr-low-temperature-heat-exchanger"})
        break
    end
end
table.insert(nuclear_power.effects, {type="unlock-recipe", recipe="reactor-interface"})
table.insert(nuclear_power.effects, {type="unlock-recipe", recipe="fuel-rod"})
table.insert(nuclear_power.effects, {type="unlock-recipe", recipe="control-rod"})
table.insert(nuclear_power.effects, {type="unlock-recipe", recipe="moderator-rod"})
table.insert(nuclear_power.effects, {type="unlock-recipe", recipe="reflector-rod"})
table.insert(nuclear_power.effects, {type="unlock-recipe", recipe="connector-rod"})
table.insert(nuclear_power.effects, {type="unlock-recipe", recipe="cooling-tower"})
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
data:extend({
    {
        prerequisites = {"nuclear-power"},
        type = "technology",
        name = "nuclearcraft-thorium",
        icons = {
            {
                icon = "__control-your-rods__/graphics/technology/thorium.png",
                icon_size = 256,
            }
        },
        unit = {
            count = 400,
            time = 30,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"chemical-science-pack", 1},
            }
        },
        effects = {
            {
                type = "unlock-recipe",
                recipe = "thorium-232",
            },
            {
                type = "unlock-recipe",
                recipe = "thorium-fuel-cycle-cell",
            },
            {
                type = "unlock-recipe",
                recipe = "thorium-fuel-cycle-cell-2",
            },
            {
                type = "unlock-recipe",
                recipe = "thorium-fuel-cell",
            },
            {
                type = "unlock-recipe",
                recipe = "thorium-fuel-cycle-cell-reprocessing",
            },
            {
                type = "unlock-recipe",
                recipe = "thorium-fuel-cell-reprocessing",
            },
        }
    },
})
data.raw.technology["nuclear-fuel-reprocessing"].prerequisites = {"nuclear-power"}
data.raw.technology["nuclear-fuel-reprocessing"].unit = {
    count = 400,
    time = 30,
    ingredients = {
        {"automation-science-pack", 1},
        {"logistic-science-pack", 1},
        {"chemical-science-pack", 1},
    }
}
data:extend({
    {
        prerequisites = {"nuclear-fuel-reprocessing"},
        type = "technology",
        name = "nuclearcraft-plutonium",
        icons = {
            {
                icon = "__control-your-rods__/graphics/technology/plutonium.png",
                icon_size = 256,
            }
        },
        icon_size = 256,
        unit = {
            count = 400,
            time = 30,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"chemical-science-pack", 1},
            }
        },
        effects = {
            {
                type = "unlock-recipe",
                recipe = "mox-fuel-cell",
            },
            {
                type = "unlock-recipe",
                recipe = "mox-fuel-cell-reprocessing",
            },
            {
                type = "unlock-recipe",
                recipe = "plutonium-fuel-cell",
            },
            {
                type = "unlock-recipe",
                recipe = "plutonium-fuel-cell-reprocessing",
            },
        }
    },
    {
        prerequisites = {"nuclearcraft-plutonium"},
        type = "technology",
        name = "nuclearcraft-americium",
        icons = {
            {
                icon = "__control-your-rods__/graphics/technology/americium.png",
                icon_size = 256,
            }
        },
        icon_size = 256,
        unit = {
            count = 400,
            time = 30,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"chemical-science-pack", 1},
            }
        },
        effects = {
            {
                type = "unlock-recipe",
                recipe = "americium-fuel-cell",
            },
            {
                type = "unlock-recipe",
                recipe = "americium-fuel-cell-reprocessing",
            },
        }
    },
})