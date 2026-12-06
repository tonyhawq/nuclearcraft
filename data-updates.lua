local NUCLEARCRAFT_ALLOWED_FUELS = require("__control-your-rods__.scripts.formula").fuels

local fuel_rod = data.raw["constant-combinator"]["cyr-fuel-rod"]
local desc = {
    "",
    {"entity-description.cyr-fuel-rod"},
    "\n",
    {"nuclearcraft.accepted-fuels-label"},
}
local working = desc
for k, fuel in pairs(NUCLEARCRAFT_ALLOWED_FUELS) do
    local size = #working
    if size >= 18 then
        table.insert(working, {""})
        working = working[#working] --[[@as table]]
    end
    table.insert(working, "[item="..tostring(fuel.item).."]")
    if next(NUCLEARCRAFT_ALLOWED_FUELS, k) then
        table.insert(working, "\n")
    end
end
table.insert(desc, {"nuclearcraft.newline-fuel-rod-shortcut"})

fuel_rod.localised_description = desc

if data.raw["heat-interface"]["ee-infinity-heat-pipe"] then
    data.raw["heat-interface"]["ee-infinity-heat-pipe"].heat_buffer.max_temperature = 2000
end