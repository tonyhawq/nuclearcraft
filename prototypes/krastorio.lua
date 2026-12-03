data.raw.item["cyr-high-temperature-steam-turbine"] = nil
data.raw.recipe["cyr-high-temperature-steam-turbine"] = nil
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
                recipe = "kr-advanced-steam-turbine",
            },
        }
    },
})
data.raw.technology["kr-fusion-energy"].prerequisites = {"kr-lithium-processing", "kovarex-enrichment-process", "nuclearcraft-high-temperature"}
local t = data.raw.technology["kr-fusion-energy"].effects or {}
for k, v in pairs(t) do
    if v.recipe and v.recipe == "kr-advanced-steam-engine" then
        t[k] = nil
        break 
    end
end
data.raw["generator"]["kr-advanced-steam-turbine"].maximum_temperature = 1500
data:extend({
    {
        type = "recipe",
        name = "fuel-rod",
        enabled = false,
        main_product = "fuel-rod",
        ingredients = {
            {type="item", name="steel-plate", amount=100},
            {type="item", name="concrete", amount=100},
            {type="item", name="heat-pipe", amount=5},
            {type="item", name="advanced-circuit", amount=25},
        },
        results = {
            {type="item", name="fuel-rod", amount=1}
        }
    },
    {
        type = "recipe",
        name = "control-rod",
        enabled = false,
        main_product = "control-rod",
        ingredients = {
            {type="item", name="kr-rare-metals", amount=100},
            {type="item", name="concrete", amount=100},
            {type="item", name="kr-electronic-components", amount=100},
            {type="item", name="engine-unit", amount=100},
            {type="item", name="advanced-circuit", amount=25},
        },
        results = {
            {type="item", name="control-rod", amount=1}
        }
    },
    {
        type = "recipe",
        name = "moderator-rod",
        enabled = false,
        main_product = "moderator-rod",
        ingredients = {
            {type="item", name="steel-plate", amount=100},
            {type="item", name="concrete", amount=100},
            {type="item", name="kr-rare-metals", amount=25},
            {type="item", name="kr-coke", amount=100},
        },
        results = {
            {type="item", name="moderator-rod", amount=1}
        }
    },
    {
        type = "recipe",
        name = "reflector-rod",
        enabled = false,
        main_product = "reflector-rod",
        ingredients = {
            {type="item", name="kr-silicon", amount=100},
            {type="item", name="concrete", amount=100},
            {type="item", name="kr-rare-metals", amount=50},
            {type="item", name="copper-plate", amount=100},
        },
        results = {
            {type="item", name="reflector-rod", amount=1}
        }
    },
    {
        type = "recipe",
        name = "reactor-interface",
        enabled = false,
        main_product = "reactor-interface",
        ingredients = {
            {type="item", name="steel-plate", amount=100},
            {type="item", name="concrete", amount=100},
            {type="item", name="kr-electronic-components", amount=100},
            {type="item", name="advanced-circuit", amount=100},
        },
        results = {
            {type="item", name="reactor-interface", amount=1}
        }
    },
    {
        type = "recipe",
        name = "lithium-target",
        categories = {"chemistry"},
        enabled = false,
        energy_required = 2,
        main_product = "lithium-target",
        ingredients =
        {
            {type="item", name="lithium", amount=5},
            {type="item", name="steel-plate", amount=5},
            {type="item", name="glass", amount=5},
        },
        results =
        {
            {type="item", name="lithium-target", amount=1},
        },
    },
})