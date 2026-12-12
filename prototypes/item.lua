
---@type table<string, FuelCharacteristicPrototype>
local cprototypes = data.raw["mod-data"]["cyr-characters"].data ---@diagnostic disable-line

data:extend({
    {
        type = "item-subgroup",
        name = "fuel-cells",
        group = "intermediate-products",
        order = "ibb",
    },
    {
        type = "item-subgroup",
        name = "depleted-fuel-cells",
        group = "intermediate-products",
        order = "ibc",
    },
    {
        type = "item-subgroup",
        name = "isotopes",
        group = "intermediate-products",
        order = "iba",
    },
    {
        type = "item-subgroup",
        name = "fuel-reprocessing",
        group = "intermediate-products",
        order = "ibd",
    },
    {
        type = "item-subgroup",
        name = "nuclear-waste",
        group = "intermediate-products",
        order = "ibe",
    },
    {
        type = "item-subgroup",
        name = "heat-energy",
        group = "production",
        order = "bb",
    },
    {
        type = "item-subgroup",
        name = "reactor-infrastructure",
        group = "production",
        order = "bc",
    },
})
data.raw.recipe["uranium-processing"].subgroup = "isotopes"
data.raw.recipe["uranium-processing"].order = "aa"
data.raw.recipe["kovarex-enrichment-process"].subgroup = "isotopes"
data.raw.recipe["kovarex-enrichment-process"].order = "ab"
data:extend({
    {
        type = "item",
        name = "cyr-low-temperature-heat-exchanger",
        icons = {
            {
                icon = "__control-your-rods__/graphics/other/pre-heated-exchanger-item.png",
            }
        },
        place_result = "cyr-low-temperature-heat-exchanger",
        subgroup = "heat-energy",
        order = "b-a",
        stack_size = 50,
    },
})
data.raw.item["heat-exchanger"].order = "b-b"
data.raw.item["heat-pipe"].order = "a-a"
data.raw.item["heat-pipe"].subgroup = "heat-energy"
data.raw.item["heat-exchanger"].subgroup = "heat-energy"
data:extend({
    {
        type = "item",
        name = "cyr-high-temperature-heat-pipe",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/high-temperature-heat-pipe.png",
                icon_size = 64
            }
        },
        place_result = "cyr-high-temperature-heat-pipe",
        subgroup = "heat-energy",
        order = "a-b",
        stack_size = 50,
    },
    {
        type = "item",
        name = "cyr-high-temperature-heat-exchanger",
        icons = {
            {
                icon = "__space-exploration-graphics__/graphics/icons/big-heat-exchanger.png",
            }
        },
        place_result = "cyr-high-temperature-heat-exchanger",
        subgroup = "heat-energy",
        order = "b-c",
        stack_size = 50,
    },
    {
        type = "item",
        name = "cyr-high-temperature-steam-turbine",
        icons = {
            {
                icon = "__Krastorio2Assets__/icons/entities/advanced-steam-turbine.png",
            }
        },
        place_result = "cyr-high-temperature-steam-turbine",
        subgroup = "heat-energy",
        order = "c-b",
        stack_size = 50,
    },
})
data.raw.item["steam-turbine"].subgroup = "heat-energy"
data.raw.item["steam-turbine"].order = "c-a"
data:extend({
    {
        type = "item",
        name = "cyr-fuel-rod",
        icons = {
            {
                icon = "__control-your-rods__/graphics/entity/green.png",
            }
        },
        place_result = "cyr-fuel-rod",
        subgroup = "reactor-infrastructure",
        order = "b-a",
        stack_size = 50,
    },
    {
        type = "item",
        name = "cyr-salt-fuel-rod",
        icons = {
            {
                icon = "__control-your-rods__/graphics/entity/halfpink.png",
            }
        },
        place_result = "cyr-salt-fuel-rod",
        subgroup = "reactor-infrastructure",
        order = "b-b",
        stack_size = 50,
    },
    {
        type = "item",
        name = "cyr-control-rod",
        icons = {
            {
                icon = "__control-your-rods__/graphics/entity/yellow.png",
            }
        },
        place_result = "cyr-control-rod",
        subgroup = "reactor-infrastructure",
        order = "c",
        stack_size = 50,
    },
    {
        type = "item",
        name = "cyr-moderating-control-rod",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/cyr-regulating-moderator-icon.png",
            }
        },
        place_result = "cyr-moderating-control-rod",
        subgroup = "reactor-infrastructure",
        order = "d[b]",
        stack_size = 50,
    },
    {
        type = "item",
        name = "cyr-moderator-rod",
        icons = {
            {
                icon = "__control-your-rods__/graphics/entity/purple.png",
            }
        },
        place_result = "cyr-moderator-rod",
        subgroup = "reactor-infrastructure",
        order = "d",
        stack_size = 50,
    },
    {
        type = "item",
        name = "cyr-connector-rod",
        icons = {
            {
                icon = "__control-your-rods__/graphics/entity/base-rod.png",
            }
        },
        place_result = "cyr-connector-rod",
        subgroup = "reactor-infrastructure",
        order = "g",
        stack_size = 50,
    },
    {
        type = "item",
        name = "cyr-source-rod",
        icons = {
            {
                icon = "__control-your-rods__/graphics/entity/red.png",
            }
        },
        place_result = "cyr-source-rod",
        subgroup = "reactor-infrastructure",
        order = "e",
        stack_size = 50,
    },
    {
        type = "item",
        name = "cyr-reflector-rod",
        icons = {
            {
                icon = "__control-your-rods__/graphics/entity/lime.png",
            }
        },
        place_result = "cyr-reflector-rod",
        subgroup = "reactor-infrastructure",
        order = "f",
        stack_size = 50,
    },
    {
        type = "item",
        name = "cyr-directional-reflector-rod",
        icons = {
            {
                icon = "__control-your-rods__/graphics/entity/halfgreen.png",
            }
        },
        place_result = "cyr-directional-reflector-rod",
        subgroup = "reactor-infrastructure",
        order = "f-b",
        stack_size = 50,
    },
    {
        type = "item",
        name = "cyr-steam-channel",
        icons = {
            {
                icon = "__control-your-rods__/graphics/entity/white.png",
            }
        },
        place_result = "cyr-steam-channel",
        subgroup = "reactor-infrastructure",
        order = "g",
        stack_size = 50,
    },
    {
        type = "item",
        name = "cyr-salt-channel",
        icons = {
            {
                icon = "__control-your-rods__/graphics/entity/pink.png",
            }
        },
        place_result = "cyr-salt-channel",
        subgroup = "reactor-infrastructure",
        order = "g-b",
        stack_size = 50,
    },
    {
        type = "item",
        name = "cyr-reactor-interface",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/reactor-interface.png",
            }
        },
        place_result = "cyr-reactor-interface",
        subgroup = "reactor-infrastructure",
        order = "a",
        stack_size = 50,
    },
    {
        type = "item",
        name = "cyr-reactor-fluid-interface",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/reactor-fluid-interface.png",
            }
        },
        place_result = "cyr-reactor-fluid-interface",
        subgroup = "reactor-infrastructure",
        order = "a-b",
        stack_size = 50,
    },
    {
        type = "item",
        name = "cooling-tower",
        icon = "__control-your-rods__/graphics/icons/cooling-tower.png",
        icon_size = 32,
        subgroup = "energy",
        order = "b[steam-power]-d[cooling-tower]",
        place_result = "cooling-tower",
        stack_size = 10,
    },
    {
        type = "item",
        name = "cyr-nuclear-waste",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/nuclear-waste.png",
            },
        },
        subgroup = "nuclear-waste",
        order = "a",
        stack_size = 500,
    },
})
data.raw.item["uranium-fuel-cell"].subgroup = "fuel-cells"
data.raw.item["uranium-fuel-cell"].order = "a"
data.raw.item["depleted-uranium-fuel-cell"].subgroup = "depleted-fuel-cells"
data.raw.item["depleted-uranium-fuel-cell"].order = "a"
data:extend({
    {
        type = "item",
        name = "thorium-fuel-cycle-cell",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/base-cell.png",
            },
            {
                icon = "__control-your-rods__/graphics/icons/thorium-fuel-cycle-cell-light.png",
            },
        },
        localised_description = {
            "nuclearcraft.fuel-description",
            {"nuclearcraft.character-uthor-flux"},
            {"nuclearcraft.character-uthor-power"},
            {"nuclearcraft.character-thorium-cycle-efficiency"},
            tostring(cprototypes["thorium-cycle"].slow_coeff * 100), tostring(cprototypes["thorium-cycle"].fast_coeff * 100),
            {"nuclearcraft.not-self-starting"},
            "[item=depleted-thorium-fuel-cycle-cell]",
            "[shortcut=cyr-explorer-shortcut-formula-thorium-cycle] [color=#55adff]See in explorer..[/color]"
        },
        subgroup = "fuel-cells",
        order = "ab",
        stack_size = 50,
        fuel_value = "12GJ",
        fuel_categories = {"nuclear"},
        burnt_result = "depleted-thorium-fuel-cycle-cell",
    },
    {
        type = "item",
        name = "thorium-fuel-cell",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/base-cell.png",
            },
            {
                icon = "__control-your-rods__/graphics/icons/thorium-fuel-cell-light.png",
            },
        },
        localised_description = {
            "nuclearcraft.fuel-description",
            {"nuclearcraft.character-uthor-flux"},
            {"nuclearcraft.character-uthor-power"},
            {"nuclearcraft.character-thorium-efficiency"},
            tostring(cprototypes.thorium.slow_coeff * 100), tostring(cprototypes.thorium.fast_coeff * 100),
            {"nuclearcraft.not-self-starting"},
            "[item=depleted-thorium-fuel-cell]",
            "[shortcut=cyr-explorer-shortcut-formula-thorium] [color=#55adff]See in explorer..[/color]"
        },
        subgroup = "fuel-cells",
        order = "ac",
        stack_size = 50,
        fuel_value = "12GJ",
        fuel_categories = {"nuclear"},
        burnt_result = "depleted-thorium-fuel-cell",
    },
    {
        type = "item",
        name = "plutonium-fuel-cell",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/base-cell.png",
            },
            {
                icon = "__control-your-rods__/graphics/icons/plutonium-fuel-cell-light.png",
            },
        },
        localised_description = {
            "nuclearcraft.fuel-description",
            {"nuclearcraft.character-plutonium-flux"},
            {"nuclearcraft.character-plutonium-power"},
            {"nuclearcraft.character-plutonium-efficiency"},
            tostring(cprototypes.plutonium.slow_coeff * 100), tostring(cprototypes.plutonium.fast_coeff * 100),
            {"nuclearcraft.self-starting"},
            "[item=depleted-plutonium-fuel-cell]",
            "[shortcut=cyr-explorer-shortcut-formula-plutonium] [color=#55adff]See in explorer..[/color]"
        },
        subgroup = "fuel-cells",
        order = "ae",
        stack_size = 50,
        fuel_value = "20GJ",
        fuel_categories = {"nuclear"},
        burnt_result = "depleted-plutonium-fuel-cell",
    },
    {
        type = "item",
        name = "mox-fuel-cell",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/base-cell.png",
            },
            {
                icon = "__control-your-rods__/graphics/icons/mox-fuel-cell-light.png",
            },
        },
        localised_description = {
            "nuclearcraft.fuel-description",
            {"nuclearcraft.character-mox-flux"},
            {"nuclearcraft.character-mox-power"},
            {"nuclearcraft.character-mox-efficiency"},
            tostring(cprototypes.mox.slow_coeff * 100), tostring(cprototypes.mox.fast_coeff * 100),
            {"nuclearcraft.self-starting"},
            "[item=depleted-mox-fuel-cell]",
            "[shortcut=cyr-explorer-shortcut-formula-mox] [color=#55adff]See in explorer..[/color]"
        },
        subgroup = "fuel-cells",
        order = "ad",
        stack_size = 50,
        fuel_value = "20GJ",
        fuel_categories = {"nuclear"},
        burnt_result = "depleted-mox-fuel-cell",
    },
    {
        type = "item",
        name = "americium-fuel-cell",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/base-cell.png",
            },
            {
                icon = "__control-your-rods__/graphics/icons/americium-fuel-cell-light.png",
            },
        },
        localised_description = {
            "nuclearcraft.fuel-description",
            {"nuclearcraft.character-americium-flux"},
            {"nuclearcraft.character-americium-power"},
            {"nuclearcraft.character-americium-efficiency"},
            tostring(cprototypes.americium.slow_coeff * 100), tostring(cprototypes.americium.fast_coeff * 100),
            {"nuclearcraft.self-starting"},
            "[item=depleted-americium-fuel-cell]",
            "[shortcut=cyr-explorer-shortcut-formula-americium] [color=#55adff]See in explorer..[/color]"
        },
        subgroup = "fuel-cells",
        order = "af",
        stack_size = 50,
        fuel_value = "5GJ",
        fuel_categories = {"nuclear"},
        burnt_result = "depleted-americium-fuel-cell",
    },
    {
        type = "item",
        name = "uranium-starter-cell",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/uranium-starter-cell.png",
            },
        },
        localised_description = {
            "",
            {"item-description.uranium-starter-cell"},
            "\n",
            {
                "nuclearcraft.fuel-description",
                {"nuclearcraft.character-uthor-flux"},
                {"nuclearcraft.character-uthor-power"},
                {"nuclearcraft.character-uranium-efficiency"},
                tostring(cprototypes.uranium.slow_coeff * 100), tostring(cprototypes.uranium.fast_coeff * 100),
                {"nuclearcraft.self-starting"},
                "[item=cyr-nuclear-waste]",
                "[shortcut=cyr-explorer-shortcut-formula-uranium] [color=#55adff]See in explorer..[/color]"
            }
        },
        subgroup = "fuel-cells",
        order = "aab",
        stack_size = 50,
        fuel_value = "150MJ",
        fuel_categories = {"nuclear"},
        burnt_result = "cyr-nuclear-waste",
    },
    {
        type = "fuel-category",
        name = "irradiable",
    },
    {
        type = "item",
        name = "scattering-neutron-cell",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/scattering-neutron-cell.png",
            },
        },
        localised_description = {
            "",
            {"item-description.scattering-neutron-cell"},
            "\n",
            {
                "nuclearcraft.fuel-description",
                {"nuclearcraft.character-scattercell-flux"},
                {"nuclearcraft.character-scattercell-power"},
                {"nuclearcraft.character-scattercell-efficiency"},
                tostring(cprototypes.scattercell.slow_coeff * 100), tostring(cprototypes.scattercell.fast_coeff * 100),
                {"nuclearcraft.not-self-starting"},
                "[item=cyr-nuclear-waste]",
                ""
            }
        },
        subgroup = "fuel-cells",
        order = "azz",
        stack_size = 50,
        fuel_value = "0.5GJ",
        fuel_categories = {"irradiable"},
        burnt_result = "cyr-nuclear-waste",
    },
    {
        type = "item",
        name = "lithium-target",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/lithium-target.png",
            },
        },
        localised_description = {
            "",
            {"item-description.lithium-target"},
            "\n",
            {
                "nuclearcraft.fuel-description",
                {"nuclearcraft.character-lithium-flux"},
                {"nuclearcraft.character-lithium-power"},
                {"nuclearcraft.character-lithium-efficiency"},
                tostring(cprototypes.lithium.slow_coeff * 100), tostring(cprototypes.lithium.fast_coeff * 100),
                {"nuclearcraft.not-self-starting"},
                "[item=depleted-lithium-target]",
                ""
            }
        },
        subgroup = "fuel-cells",
        order = "azb",
        stack_size = 50,
        fuel_value = "0.25GJ",
        fuel_categories = {"irradiable"},
        burnt_result = "depleted-lithium-target",
    },
    {
        type = "item",
        name = "depleted-lithium-target",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/depleted-lithium-target.png",
            },
        },
        subgroup = "depleted-fuel-cells",
        order = "zz",
        stack_size = 50,
    },
})
if not data.raw.item.tritium then
data:extend({
    {
        type = "item",
        name = "tritium",
        icons = {
            {
                icon = "__Krastorio2Assets__/icons/items/tritium.png",
            },
        },
        subgroup = "isotopes",
        order = "z[other]-a[tritium]",
        stack_size = 50,
    },
})
end
data:extend({
    {
        type = "item",
        name = "depleted-thorium-fuel-cycle-cell",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/base-cell.png",
            },
            {
                icon = "__control-your-rods__/graphics/icons/depleted-thorium-fuel-cycle-cell-light.png",
            },
        },
        subgroup = "depleted-fuel-cells",
        order = "bb",
        stack_size = 50,
    },
    {
        type = "item",
        name = "depleted-thorium-fuel-cell",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/base-cell.png",
            },
            {
                icon = "__control-your-rods__/graphics/icons/depleted-thorium-fuel-cell-light.png",
            },
        },
        subgroup = "depleted-fuel-cells",
        order = "bc",
        stack_size = 50,
    },
    {
        type = "item",
        name = "depleted-plutonium-fuel-cell",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/base-cell.png",
            },
            {
                icon = "__control-your-rods__/graphics/icons/depleted-plutonium-fuel-cell-light.png",
            },
        },
        subgroup = "depleted-fuel-cells",
        order = "be",
        stack_size = 50,
    },
    {
        type = "item",
        name = "depleted-mox-fuel-cell",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/base-cell.png",
            },
            {
                icon = "__control-your-rods__/graphics/icons/depleted-mox-fuel-cell-light.png",
            },
        },
        subgroup = "depleted-fuel-cells",
        order = "bd",
        stack_size = 50,
    },
    {
        type = "item",
        name = "depleted-americium-fuel-cell",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/base-cell.png",
            },
            {
                icon = "__control-your-rods__/graphics/icons/depleted-americium-fuel-cell-light.png",
            },
        },
        subgroup = "depleted-fuel-cells",
        order = "bf",
        stack_size = 50,
    },
    {
        type = "item",
        name = "thorium-232",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/thorium-232.png",
            },
        },
        subgroup = "isotopes",
        order = "b[thorium]-a",
        stack_size = 50,
    },
})
data.raw.item["uranium-235"].subgroup = "isotopes"
data.raw.item["uranium-235"].order = "a[uranium]-a"
data.raw.item["uranium-238"].subgroup = "isotopes"
data.raw.item["uranium-238"].order = "a[uranium]-b"
data:extend({
    {
        type = "item",
        name = "uranium-233",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/uranium-233.png",
            },
        },
        subgroup = "isotopes",
        order = "a[uranium]-c",
        stack_size = 50,
    },
    {
        type = "item",
        name = "uranium-232",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/uranium-232.png",
            },
        },
        subgroup = "isotopes",
        order = "a[uranium]-d",
        stack_size = 50,
    },
    {
        type = "item",
        name = "plutonium-239",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/plutonium-239.png",
            },
        },
        subgroup = "isotopes",
        order = "c[plutonium]-a",
        stack_size = 50,
    },
    {
        type = "item",
        name = "plutonium-240",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/plutonium-240.png",
            },
        },
        subgroup = "isotopes",
        order = "c[plutonium]-b",
        stack_size = 50,
    },
    {
        type = "item",
        name = "americium-241",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/americium-241.png",
            },
        },
        subgroup = "isotopes",
        order = "d[americium]-a",
        stack_size = 50,
    },
})

data.raw.item["uranium-fuel-cell"].localised_description = {
    "nuclearcraft.fuel-description",
    {"nuclearcraft.character-uthor-flux"},
    {"nuclearcraft.character-uthor-power"},
    {"nuclearcraft.character-uranium-efficiency"},
    tostring(cprototypes.uranium.slow_coeff * 100), tostring(cprototypes.uranium.fast_coeff * 100),
    {"nuclearcraft.self-starting"},
    "[item=depleted-uranium-fuel-cell]",
    "[shortcut=cyr-explorer-shortcut-formula-uranium] [color=#55adff]See in explorer..[/color]"
}

data:extend({
    {
        type = "item",
        name = "creative-fuel-cell",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/base-cell.png",
                tint = {1,0,1}
            },
        },
        localised_description = {
            "item-description.creative-fuel-cell",
            "nuclearcraft.fuel-description",
            {"nuclearcraft.character-uthor-flux"},
            {"nuclearcraft.character-uthor-power"},
            {"nuclearcraft.character-uranium-efficiency"},
            tostring(cprototypes.uranium.slow_coeff * 100), tostring(cprototypes.uranium.fast_coeff * 100),
            {"nuclearcraft.self-starting"},
            "[item=depleted-uranium-fuel-cell]",
            "[shortcut=cyr-explorer-shortcut-formula-uranium] [color=#55adff]See in explorer..[/color]"
        },
        subgroup = "fuel-cells",
        order = "azzz",
        stack_size = 50,
        fuel_value = "0.2GJ",
        fuel_categories = {"nuclear"},
        burnt_result = "depleted-uranium-fuel-cell",
    },
})