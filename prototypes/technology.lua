local nuclear_power = data.raw.technology["nuclear-power"]
nuclear_power.effects = nuclear_power.effects or {}
for i, effect in pairs(nuclear_power.effects) do
    if effect.recipe and effect.recipe == "heat-exchanger" then
        table.insert(nuclear_power.effects, i, {type="unlock-recipe", recipe="cyr-low-temperature-heat-exchanger"})
        break
    end
end
table.insert(nuclear_power.effects, {type="unlock-recipe", recipe="cyr-reactor-interface"})
table.insert(nuclear_power.effects, {type="unlock-recipe", recipe="cyr-fuel-rod"})
table.insert(nuclear_power.effects, {type="unlock-recipe", recipe="cyr-control-rod"})
table.insert(nuclear_power.effects, {type="unlock-recipe", recipe="cyr-moderating-control-rod"})
table.insert(nuclear_power.effects, {type="unlock-recipe", recipe="cyr-moderator-rod"})
table.insert(nuclear_power.effects, {type="unlock-recipe", recipe="cyr-reflector-rod"})
table.insert(nuclear_power.effects, {type="unlock-recipe", recipe="cyr-directional-reflector-rod"})
table.insert(nuclear_power.effects, {type="unlock-recipe", recipe="cyr-connector-rod"})
table.insert(nuclear_power.effects, {type="unlock-recipe", recipe="cyr-reactor-fluid-interface"})
table.insert(nuclear_power.effects, {type="unlock-recipe", recipe="cyr-steam-channel"})
table.insert(nuclear_power.effects, {type="unlock-recipe", recipe="cooling-tower"})
table.insert(nuclear_power.effects, {type="unlock-recipe", recipe="scattering-neutron-cell"})
data.raw.technology["uranium-processing"].effects = data.raw.technology["uranium-processing"].effects or {}
table.insert(data.raw.technology["uranium-processing"].effects, {type="unlock-recipe", recipe = "cyr-nuclear-waste-from-uranium-235"})
table.insert(data.raw.technology["uranium-processing"].effects, {type="unlock-recipe", recipe = "cyr-nuclear-waste-from-uranium-238"})
data.raw.technology["atomic-bomb"].effects = data.raw.technology["atomic-bomb"].effects or {}
table.insert(data.raw.technology["atomic-bomb"].effects, 1, {type="unlock-recipe", recipe = "depleted-lithium-target-reprocessing"})
table.insert(data.raw.technology["atomic-bomb"].effects, 1, {type="unlock-recipe", recipe = "lithium-target"})
table.insert(data.raw.technology["atomic-bomb"].effects, 1, {type="unlock-recipe", recipe = "cyr-atomic-bomb-tritium"})

local better_atomic_bomb = table.deepcopy(data.raw.recipe["atomic-bomb"])
better_atomic_bomb.ingredients = {
    {type="item", name="explosives", amount=20},
    {type="item", name="processing-unit", amount=15},
    {type="item", name="uranium-235", amount=5},
    {type="item", name="tritium", amount=10},
    {type="fluid", name="water", amount=100}
}
better_atomic_bomb.categories = {"crafting-with-fluid"}
better_atomic_bomb.name = "cyr-atomic-bomb-tritium"
better_atomic_bomb.icons = {{icon="__base__/graphics/icons/atomic-bomb.png"}, {icon="__Krastorio2Assets__/icons/items/tritium.png", scale=0.35, shift={-10, -10}}}
data:extend({better_atomic_bomb})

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
                recipe = "uranium-starter-cell",
            },
            {
                type = "unlock-recipe",
                recipe = "thorium-fuel-cycle-cell-reprocessing",
            },
            {
                type = "unlock-recipe",
                recipe = "thorium-fuel-cell-reprocessing",
            },
            {
                type = "unlock-recipe",
                recipe = "cyr-nuclear-waste-from-thorium-232",
            },
            {
                type = "unlock-recipe",
                recipe = "cyr-nuclear-waste-from-uranium-233",
            },
            {
                type = "unlock-recipe",
                recipe = "cyr-nuclear-waste-from-uranium-232",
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
data.raw.technology["nuclear-fuel-reprocessing"].effects = data.raw.technology["nuclear-fuel-reprocessing"].effects or {}
table.insert(data.raw.technology["nuclear-fuel-reprocessing"].effects, {type="unlock-recipe", recipe="cyr-nuclear-waste-from-plutonium-240"})
table.insert(data.raw.technology["nuclear-fuel-reprocessing"].effects, {type="unlock-recipe", recipe="cyr-nuclear-waste-from-plutonium-239"})
data:extend({
    {
        prerequisites = {"nuclear-fuel-reprocessing", "nuclearcraft-thorium"},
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
            {
                type = "unlock-recipe",
                recipe = "cyr-nuclear-waste-from-americium-241"
            }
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