

data:extend({
    {
        type = "recipe",
        name = "cooling-tower",
        enabled = false,
        main_product = "cooling-tower",
        ingredients = {
            {type="item", name="heat-exchanger", amount=1},
            {type="item", name="concrete", amount=50},
            {type="item", name="advanced-circuit", amount=25},
        },
        results = {
            {type="item", name="cooling-tower", amount=1}
        }
    },
    {
        type = "recipe",
        name = "cyr-connector-rod",
        enabled = false,
        main_product = "cyr-connector-rod",
        ingredients = {
            {type="item", name="steel-plate", amount=25},
            {type="item", name="concrete", amount=50},
            {type="item", name="copper-plate", amount=25},
        },
        results = {
            {type="item", name="cyr-connector-rod", amount=1}
        }
    },
    {
        type = "recipe",
        name = "cyr-low-temperature-heat-exchanger",
        enabled = false,
        main_product = "cyr-low-temperature-heat-exchanger",
        ingredients = {
            {type="item", name="steel-plate", amount=20},
            {type="item", name="copper-plate", amount=50},
            {type="item", name="pipe", amount=10},
        },
        results = {
            {type="item", name="cyr-low-temperature-heat-exchanger", amount=1}
        }
    },
    {
        type = "recipe",
        name = "cyr-high-temperature-heat-pipe",
        enabled = false,
        categories = {"crafting-with-fluid"},
        main_product = "cyr-high-temperature-heat-pipe",
        ingredients = {
            {type="item", name="heat-pipe", amount=1},
            {type="item", name="low-density-structure", amount=1},
            {type="fluid", name="lubricant", amount=5},
        },
        results = {
            {type="item", name="cyr-high-temperature-heat-pipe", amount=1}
        }
    },
    {
        type = "recipe",
        name = "cyr-high-temperature-heat-exchanger",
        enabled = false,
        main_product = "cyr-high-temperature-heat-exchanger",
        ingredients = {
            {type="item", name="heat-exchanger", amount=10},
            {type="item", name="processing-unit", amount=20},
            {type="item", name="low-density-structure", amount=10},
        },
        results = {
            {type="item", name="cyr-high-temperature-heat-exchanger", amount=1}
        }
    },
    {
        type = "recipe",
        name = "cyr-high-temperature-steam-turbine",
        enabled = false,
        main_product = "cyr-high-temperature-steam-turbine",
        ingredients = {
            {type="item", name="steam-turbine", amount=5},
            {type="item", name="low-density-structure", amount=10},
            {type="item", name="processing-unit", amount=10},
        },
        results = {
            {type="item", name="cyr-high-temperature-steam-turbine", amount=1}
        }
    },
    {
        type = "recipe",
        name = "cyr-fuel-rod",
        enabled = false,
        main_product = "cyr-fuel-rod",
        ingredients = {
            {type="item", name="steel-plate", amount=100},
            {type="item", name="concrete", amount=100},
            {type="item", name="copper-plate", amount=100},
            {type="item", name="advanced-circuit", amount=25},
        },
        results = {
            {type="item", name="cyr-fuel-rod", amount=1}
        }
    },
    {
        type = "recipe",
        name = "cyr-salt-fuel-rod",
        enabled = false,
        main_product = "cyr-salt-fuel-rod",
        ingredients = {
            {type="item", name="steel-plate", amount=100},
            {type="item", name="concrete", amount=100},
            {type="item", name="copper-plate", amount=100},
            {type="item", name="advanced-circuit", amount=25},
        },
        results = {
            {type="item", name="cyr-salt-fuel-rod", amount=1}
        }
    },
    {
        type = "recipe",
        name = "cyr-control-rod",
        enabled = false,
        main_product = "cyr-control-rod",
        ingredients = {
            {type="item", name="steel-plate", amount=100},
            {type="item", name="concrete", amount=100},
            {type="item", name="copper-plate", amount=100},
            {type="item", name="engine-unit", amount=100},
            {type="item", name="advanced-circuit", amount=25},
        },
        results = {
            {type="item", name="cyr-control-rod", amount=1}
        }
    },
    {
        type = "recipe",
        name = "cyr-moderator-rod",
        enabled = false,
        main_product = "cyr-moderator-rod",
        ingredients = {
            {type="item", name="steel-plate", amount=100},
            {type="item", name="concrete", amount=100},
            {type="item", name="advanced-circuit", amount=25},
            {type="item", name="coal", amount=100},
        },
        results = {
            {type="item", name="cyr-moderator-rod", amount=1}
        }
    },
    {
        type = "recipe",
        name = "cyr-moderating-control-rod",
        enabled = false,
        main_product = "cyr-moderating-control-rod",
        ingredients = {
            {type="item", name="cyr-moderator-rod", amount=1},
            {type="item", name="cyr-control-rod", amount=1},
            {type="item", name="cyr-connector-rod", amount=1},
        },
        results = {
            {type="item", name="cyr-moderating-control-rod", amount=1}
        }
    },
    {
        type = "recipe",
        name = "cyr-reflector-rod",
        enabled = false,
        main_product = "cyr-reflector-rod",
        ingredients = {
            {type="item", name="steel-plate", amount=100},
            {type="item", name="concrete", amount=100},
            {type="item", name="advanced-circuit", amount=25},
            {type="item", name="uranium-238", amount=50},
            {type="item", name="copper-plate", amount=100},
        },
        results = {
            {type="item", name="cyr-reflector-rod", amount=1}
        }
    },
    {
        type = "recipe",
        name = "cyr-directional-reflector-rod",
        enabled = false,
        main_product = "cyr-directional-reflector-rod",
        ingredients = {
            {type="item", name="cyr-reflector-rod", amount=1},
        },
        results = {
            {type="item", name="cyr-directional-reflector-rod", amount=1}
        }
    },
    {
        type = "recipe",
        name = "cyr-reactor-interface",
        enabled = false,
        main_product = "cyr-reactor-interface",
        ingredients = {
            {type="item", name="steel-plate", amount=100},
            {type="item", name="concrete", amount=100},
            {type="item", name="advanced-circuit", amount=100},
        },
        results = {
            {type="item", name="cyr-reactor-interface", amount=1}
        }
    },
    {
        type = "recipe",
        name = "cyr-reactor-fluid-interface",
        enabled = false,
        main_product = "cyr-reactor-fluid-interface",
        ingredients = {
            {type="item", name="steel-plate", amount=100},
            {type="item", name="concrete", amount=100},
            {type="item", name="advanced-circuit", amount=100},
        },
        results = {
            {type="item", name="cyr-reactor-fluid-interface", amount=1}
        }
    },
    {
        type = "recipe",
        name = "cyr-steam-channel",
        enabled = false,
        main_product = "cyr-steam-channel",
        ingredients = {
            {type="item", name="steel-plate", amount=100},
            {type="item", name="concrete", amount=100},
            {type="item", name="pump", amount=10},
        },
        results = {
            {type="item", name="cyr-steam-channel", amount=1}
        }
    },
    {
        type = "recipe",
        name = "cyr-salt-channel",
        enabled = false,
        main_product = "cyr-salt-channel",
        ingredients = {
            {type="item", name="low-density-structure", amount=25},
            {type="item", name="concrete", amount=100},
            {type="item", name="processing-unit", amount=25},
        },
        results = {
            {type="item", name="cyr-salt-channel", amount=1}
        }
    },
    {
        type = "recipe",
        name = "cyr-molten-uranium-salt",
        categories = {"chemistry"},
        enabled = false,
        main_product = "cyr-molten-uranium-salt",
        subgroup = "fluid-recipes",
        order = "d[cyr]-a[salt]-c[uranium]-a[create]",
        energy_required = 4,
        ingredients = {
            {type="fluid", name="cyr-molten-salt", amount=80},
            {type="item", name="uranium-235", amount=1},
        },
        results = {
            {type="fluid", name="cyr-molten-uranium-salt", amount=80}
        }
    },
    {
        type = "recipe",
        name = "cyr-molten-uranium-salt-reprocessing",
        categories = {"chemistry"},
        enabled = false,
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/uranium-salt-reprocessing.png"
            }
        },
        subgroup = "fluid-recipes",
        order = "d[cyr]-a[salt]-c[uranium]-b[reprocess]",
        energy_required = 4,
        allow_decomposition = false,
        ingredients = {
            {type="fluid", name="cyr-molten-uranium-salt", amount=80, minimum_temperature=500},
        },
        results = {
            {type="item", name="plutonium-240", amount=1, independent_probability=0.125},
            {type="item", name="plutonium-239", amount=1, independent_probability=0.125},
            {type="item", name="uranium-238", amount=1, independent_probability=0.5},
        }
    },
    {
        type = "recipe",
        name = "cyr-fresh-molten-uranium-salt-reprocessing",
        categories = {"chemistry"},
        enabled = false,
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/uranium-salt-reprocessing-fuel.png"
            }
        },
        subgroup = "fluid-recipes",
        order = "d[cyr]-a[salt]-c[uranium]-b[reprocess]-b[fresh]",
        energy_required = 4,
        allow_decomposition = false,
        ingredients = {
            {type="fluid", name="cyr-molten-uranium-salt", amount=80, minimum_temperature=250, maximum_temperature=500},
        },
        results = {
            {type="item", name="plutonium-240", amount=1, independent_probability=0.25},
            {type="item", name="plutonium-239", amount=1, independent_probability=0.25},
            {type="item", name="uranium-238", amount=1, independent_probability=0.5},
            {type="fluid", name="cyr-molten-uranium-salt", amount=40},
        }
    },
    {
        type = "recipe",
        name = "cyr-molten-salt",
        categories = {"chemistry"},
        enabled = false,
        main_product = "cyr-molten-salt",
        subgroup = "fluid-recipes",
        order = "d[cyr]-a[salt]-a[create]",
        energy_required = 10,
        ingredients = {
            {type="item", name="stone", amount=3},
        },
        results = {
            {type="fluid", name="cyr-molten-salt", amount=10}
        }
    },
    {
        type = "recipe",
        name = "cyr-steam-from-molten-salt",
        categories = {"chemistry"},
        icon = "__control-your-rods__/graphics/icons/steam-molten-salt.png",
        subgroup = "fluid-recipes",
        order = "d[cyr]-a[salt]-b[heat-exchange]",
        enabled = false,
        allow_decomposition = false,
        energy_required = 1,
        ingredients = {
            {type="fluid", name="cyr-hot-molten-salt", amount=50},
            {type="fluid", name="water", amount=20},
        },
        results = {
            {type="fluid", name="cyr-molten-salt", amount=50},
            {type="fluid", name="steam", amount=320, temperature=1500},
        }
    },
    {
        type = "recipe",
        name = "nc-steam-cooling",
        categories = {"water-cooling"},
        enabled = true,
        hidden = true,
        energy_required = 0.1,
        ingredients =
        {
            {type="fluid", name="steam", amount=30}
        },
        results =
        {
            {type="fluid", name="water", amount=3}
        },
        icon = "__base__/graphics/icons/fluid/water.png",
        icon_size = 64,
        subgroup = "fluid-recipes",
        order = "z"
    },
    {
        type = "recipe",
        name = "thorium-232",
       categories = {"chemistry"},
        enabled = false,
        energy_required = 2,
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/thorium-232.png",
            }
        },
        main_product = "thorium-232",
        ingredients =
        {
            {type="fluid", name="steam", amount=500, temperature=500},
            {type="item", name="uranium-ore", amount=1},
            {type="fluid", name="sulfuric-acid", amount=20},
        },
        results =
        {
            {type="item", name="thorium-232", amount=1, shared_probability={min=0, max=0.1}},
            {type="item", name="stone", amount=1, shared_probability={min=0.25, max=1}},
            {type="fluid", name="water", amount=50},
        },
        icon_size = 64,
        subgroup = "isotopes",
        order = "b[thorium]-a"
    },
    {
        type = "recipe",
        name = "scattering-neutron-cell",
       categories = {"crafting"},
        enabled = false,
        energy_required = 2,
        main_product = "scattering-neutron-cell",
        ingredients =
        {
            {type="item", name="steel-plate", amount=25},
            {type="item", name="plastic-bar", amount=5},
        },
        results =
        {
            {type="item", name="scattering-neutron-cell", amount=5},
        },
    },
    {
        type = "recipe",
        name = "uranium-starter-cell",
       categories = {"crafting"},
        enabled = false,
        energy_required = 2,
        main_product = "uranium-starter-cell",
        ingredients =
        {
            {type="item", name="depleted-uranium-fuel-cell", amount=1},
            {type="item", name="uranium-fuel-cell", amount=1},
        },
        results =
        {
            {type="item", name="uranium-starter-cell", amount=4},
        },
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
            {type="item", name="stone", amount=15},
            {type="item", name="steel-plate", amount=5},
            {type="fluid", name="sulfuric-acid", amount=15},
        },
        results =
        {
            {type="item", name="lithium-target", amount=1},
        },
    },
    {
        type = "recipe",
        name = "mox-fuel-cell",
       categories = {"crafting"},
        enabled = false,
        energy_required = 2,
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/base-cell.png",
            },
            {
                icon = "__control-your-rods__/graphics/icons/mox-fuel-cell-light.png",
            },
        },
        main_product = "mox-fuel-cell",
        ingredients =
        {
            {type="item", name="depleted-uranium-fuel-cell", amount=1},
            {type="item", name="plutonium-239", amount=1},
        },
        results =
        {
            {type="item", name="mox-fuel-cell", amount=1},
        },
        icon_size = 64,
    },
    {
        type = "recipe",
        name = "plutonium-fuel-cell",
       categories = {"crafting"},
        enabled = false,
        energy_required = 2,
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/base-cell.png",
            },
            {
                icon = "__control-your-rods__/graphics/icons/plutonium-fuel-cell-light.png",
            },
        },
        main_product = "plutonium-fuel-cell",
        ingredients =
        {
            {type="item", name="iron-plate", amount=1},
            {type="item", name="plutonium-240", amount=1},
        },
        results =
        {
            {type="item", name="plutonium-fuel-cell", amount=1},
        },
        icon_size = 64,
    },
    {
        type = "recipe",
        name = "americium-fuel-cell",
       categories = {"crafting"},
        enabled = false,
        energy_required = 2,
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/base-cell.png",
            },
            {
                icon = "__control-your-rods__/graphics/icons/americium-fuel-cell-light.png",
            },
        },
        main_product = "americium-fuel-cell",
        ingredients =
        {
            {type="item", name="iron-plate", amount=1},
            {type="item", name="americium-241", amount=1},
        },
        results =
        {
            {type="item", name="americium-fuel-cell", amount=1},
        },
        icon_size = 64,
    },
})
data:extend({
    {
        type = "recipe",
        name = "thorium-fuel-cycle-cell",
       categories = {"crafting"},
        enabled = false,
        energy_required = 2,
        main_product = "",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/base-cell.png",
            },
            {
                icon = "__control-your-rods__/graphics/icons/thorium-fuel-cycle-cell-light.png",
            },
        },
        ingredients =
        {
            {type="item", name="iron-plate", amount=1},
            {type="item", name="uranium-235", amount=1},
            {type="item", name="thorium-232", amount=29},
        },
        results =
        {
            {type="item", name="thorium-fuel-cycle-cell", amount=10},
        },
        icon_size = 64,
        subgroup = "fuel-cells",
        order = "aba",
    },
    {
        type = "recipe",
        name = "thorium-fuel-cycle-cell-2",
       categories = {"crafting"},
        enabled = false,
        energy_required = 2,
        main_product = "",
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/base-cell.png",
            },
            {
                icon = "__control-your-rods__/graphics/icons/thorium-fuel-cycle-cell-light.png",
            },
        },
        ingredients =
        {
            {type="item", name="iron-plate", amount=1},
            {type="item", name="uranium-233", amount=1},
            {type="item", name="thorium-232", amount=19},
        },
        results =
        {
            {type="item", name="thorium-fuel-cycle-cell", amount=10},
        },
        icon_size = 64,
        subgroup = "fuel-cells",
        order = "abb",
    },
    {
        type = "recipe",
        name = "thorium-fuel-cell",
       categories = {"crafting"},
        enabled = false,
        energy_required = 2,
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/base-cell.png",
            },
            {
                icon = "__control-your-rods__/graphics/icons/thorium-fuel-cell-light.png",
            },
        },
        main_product = "thorium-fuel-cell",
        ingredients =
        {
            {type="item", name="iron-plate", amount=1},
            {type="item", name="uranium-233", amount=1},
            {type="item", name="thorium-232", amount=9},
        },
        results =
        {
            {type="item", name="thorium-fuel-cell", amount=10},
        },
        icon_size = 64,
    },
    {
        type = "recipe",
        name = "thorium-fuel-cycle-cell-reprocessing",
       categories = {"centrifuging"},
        enabled = false,
        energy_required = 15,
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/base-cell.png",
            },
            {
                icon = "__control-your-rods__/graphics/icons/thorium-fuel-cycle-cell-light.png",
            },
            {
                icon = "__control-your-rods__/graphics/icons/arrow.png",
            },
        },
        ingredients =
        {
            {type="item", name="depleted-thorium-fuel-cycle-cell", amount=1},
        },
        results =
        {
            {type="item", name="uranium-238", --[[replacement from u232]] amount=1},
            {type="item", name="uranium-233", amount=2},
        },
        icon_size = 64,
        subgroup = "fuel-reprocessing",
        order = "b"
    },
    {
        type = "recipe",
        name = "thorium-fuel-cell-reprocessing",
       categories = {"centrifuging"},
        enabled = false,
        energy_required = 15,
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/base-cell.png",
            },
            {
                icon = "__control-your-rods__/graphics/icons/thorium-fuel-cell-light.png",
            },
            {
                icon = "__control-your-rods__/graphics/icons/arrow.png",
            },
        },
        ingredients =
        {
            {type="item", name="depleted-thorium-fuel-cell", amount=1},
        },
        results =
        {
            {type="item", name="uranium-232", amount=1},
            {type="item", name="uranium-233", amount=1, independent_probability=0.5},
        },
        icon_size = 64,
        subgroup = "fuel-reprocessing",
        order = "c"
    },
    {
        type = "recipe",
        name = "mox-fuel-cell-reprocessing",
       categories = {"centrifuging"},
        enabled = false,
        energy_required = 15,
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/base-cell.png",
            },
            {
                icon = "__control-your-rods__/graphics/icons/mox-fuel-cell-light.png",
            },
            {
                icon = "__control-your-rods__/graphics/icons/arrow.png",
            },
        },
        ingredients =
        {
            {type="item", name="depleted-mox-fuel-cell", amount=1},
        },
        results =
        {
            {type="item", name="uranium-238", amount=1},
            {type="item", name="plutonium-240", amount=1, independent_probability=0.5},
            {type="item", name="uranium-233", amount=1, independent_probability=0.5},
        },
        icon_size = 64,
        subgroup = "fuel-reprocessing",
        order = "d"
    },
    {
        type = "recipe",
        name = "plutonium-fuel-cell-reprocessing",
       categories = {"centrifuging"},
        enabled = false,
        energy_required = 15,
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/base-cell.png",
            },
            {
                icon = "__control-your-rods__/graphics/icons/plutonium-fuel-cell-light.png",
            },
            {
                icon = "__control-your-rods__/graphics/icons/arrow.png",
            },
        },
        ingredients =
        {
            {type="item", name="depleted-plutonium-fuel-cell", amount=1},
        },
        results =
        {
            {type="item", name="uranium-232", amount=5},
            {type="item", name="americium-241", amount=1},
        },
        icon_size = 64,
        subgroup = "fuel-reprocessing",
        order = "e"
    },
    {
        type = "recipe",
        name = "americium-fuel-cell-reprocessing",
       categories = {"centrifuging"},
        enabled = false,
        energy_required = 15,
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/base-cell.png",
            },
            {
                icon = "__control-your-rods__/graphics/icons/americium-fuel-cell-light.png",
            },
            {
                icon = "__control-your-rods__/graphics/icons/arrow.png",
            },
        },
        ingredients =
        {
            {type="item", name="depleted-americium-fuel-cell", amount=1},
        },
        results =
        {
            {type="item", name="uranium-232", amount=5},
            {type="item", name="plutonium-240", amount=1},
        },
        icon_size = 64,
        subgroup = "fuel-reprocessing",
        order = "f"
    },
    {
        type = "recipe",
        name = "depleted-lithium-target-reprocessing",
        categories = {"centrifuging"},
        enabled = false,
        energy_required = 15,
        icons = {
            {
                icon = "__control-your-rods__/graphics/icons/depleted-lithium-target.png",
            },
            {
                icon = "__control-your-rods__/graphics/icons/arrow.png",
            },
        },
        ingredients =
        {
            {type="item", name="depleted-lithium-target", amount=1},
        },
        results =
        {
            {type="item", name="tritium", amount=1},
        },
        icon_size = 64,
        subgroup = "fuel-reprocessing",
        order = "g"
    },
})

---@param thing table
---@return data.IconData[]
local function toicons(thing)
    if thing.icon then
        return {{
            icon = thing.icon,
            icon_size = thing.icon_size or 64,
        }}
    end
    if thing.icons then
        return table.deepcopy(thing.icons)
    end
    error("No icons found in "..serpent.block(thing))
end

---@param name string
---@param amount number
local function make_waste_recipe(name, amount)
    local recipe = {
            type = "recipe",
            name = "cyr-nuclear-waste-from-"..name,
            enabled = false,
            localised_name = {"nuclearcraft.waste-from", {"item-name."..name}},
            icons = {
                {
                    icon = "__control-your-rods__/graphics/icons/nuclear-waste.png",
                    icon_size = 64,
                }
            },
            main_product = "cyr-nuclear-waste",
            ingredients = {
                {type="item", name="barrel", amount=1},
                {type="item", name="concrete", amount=5},
                {type="item", name=name, amount=amount},
            },
            results = {
                {type="item", name="cyr-nuclear-waste", amount=1}
            }
    }
    local other_icons = toicons(data.raw.item[name])
    for _, icon in pairs(other_icons) do
        icon.shift = {16, 16}
        icon.scale = 0.4
        table.insert(recipe.icons, icon)
    end
    data:extend({recipe})

end
make_waste_recipe("uranium-238", 15)
make_waste_recipe("uranium-235", 5)
make_waste_recipe("plutonium-239", 5)
make_waste_recipe("plutonium-240", 5)
make_waste_recipe("uranium-232", 5)
make_waste_recipe("thorium-232", 5)
make_waste_recipe("uranium-233", 5)
make_waste_recipe("americium-241", 5)
make_waste_recipe("tritium", 25)
data.raw.recipe["uranium-fuel-cell"].subgroup = "fuel-cells"
data.raw.recipe["uranium-fuel-cell"].order = "a"
local reprocessing = data.raw.recipe["nuclear-fuel-reprocessing"]
reprocessing.ingredients = {{type="item", name="depleted-uranium-fuel-cell", amount=1}}
reprocessing.results = {
    {type="item", name="uranium-238", amount=1},
    {type="item", name="plutonium-239", amount=1, independent_probability=0.25},
    {type="item", name="plutonium-240", amount=1, independent_probability=0.25},
}
reprocessing.energy_required = 15
reprocessing.subgroup = "fuel-reprocessing"
reprocessing.order = "a"