function WARN(message)
    local db = debug.getinfo(2)
    if not db then
        error("debug.getinfo returned nil") 
    end
    local text = "Warning (line "..tostring(db.currentline).." in "..tostring(db.source).."): "..message
    if storage.WARN_DOES_ERROR then
        error(text.."\nTo disable warnings-as-errors, run \"/cyrerr\" in the console (tidle ~)")
    else
        game.print(text)
    end
end

function WAINFO(message)
    local doerror = storage.WARN_DOES_ERROR
    storage.WARN_DOES_ERROR = false
    WARN(message)
    storage.WARN_DOES_ERROR = doerror
end

Serialize = require("__control-your-rods__.scripts.serialize")
require("__control-your-rods__.scripts.typeutils")
TagUtil = require("__control-your-rods__.scripts.tagutil")
Formula = require("__control-your-rods__.scripts.formula")
Schedule = require("__control-your-rods__.scripts.schedule")
Rods = require("__control-your-rods__.scripts.rods")
InterfaceGUI = require("__control-your-rods__.scripts.interface-gui")
RodGUI = require("__control-your-rods__.scripts.rod-gui")
ControlRodGUI = require("__control-your-rods__.scripts.control-rod-gui")
FluidPortGUI = require("__control-your-rods__.scripts.fluid-interface-gui")
SteamChannelGUI = require("__control-your-rods__.scripts.steam-channel-gui")
Remnants = require("__control-your-rods__.scripts.remnants")
Cooling = require("__control-your-rods__.scripts.cooling-towers")
Cameras = require("__control-your-rods__.scripts.camera-surface")
Explorer = require("__control-your-rods__.scripts.formula-explorer")
Hover = require("__control-your-rods__.scripts.hover")
require("__control-your-rods__.scripts.remote")

---@type CYR.Storage    
storage = storage --[[@as CYR.Storage]]

--TODO: allow ctrl-c ctrl-v to save fuel request config.

commands.add_command("dbgcyr", "Debug mode", function ()
    storage.debug = not (storage.debug or false)
    game.print((storage.debug and "Enabling" or "Disabling").." debug mode.")
end)

commands.add_command("debugrodgui", "logs the state of the currently opened fuel rod gui", function(data)
    if not data.player_index then
        return
    end
    local player = game.players[data.player_index]
    local root = player.gui.screen[RodGUI.root]
    if not root or not root.tags or not root.tags.id then
        game.print("No opened gui found.")
        return
    end
    local rod = storage.rods[root.tags.id]
    log(Serialize(rod, {name="debugrodgui"}))
end)

commands.add_command("cyrerr", "Enable/disable warnings being errors", function ()
    storage.WARN_DOES_ERROR = not (storage.WARN_DOES_ERROR or false)
    game.print((storage.WARN_DOES_ERROR and "Warnings will be treated as errors." or "Warnings will be ignored."))
end)

script.on_init(function()
    Rods.setup()
    Schedule.setup()
    Remnants.setup()
    Cooling.setup()
    Cameras.setup()
    Hover.setup()
    Formula.setup()
    Explorer.setup()
end)

script.on_load(function ()
    Cameras.on_load()
    Formula.on_load()
    Explorer.on_load()
end)

script.on_nth_tick(15, function (_)
    for _, player in pairs(game.connected_players) do
        InterfaceGUI.update(player)
        ControlRodGUI.update(player)
        FluidPortGUI.update(player)
        SteamChannelGUI.update(player)
    end
    if storage.shortcut_actions then
        for _, action in pairs(storage.shortcut_actions) do
            local player = game.players[action.player_index]
            if not prototypes.shortcut[action.shortcut] then
                goto continue
            end
            if action.type == "enable" then
                player.set_shortcut_available(action.shortcut, true)
            elseif action.type == "disable" then
                player.set_shortcut_available(action.shortcut, false)
            end
            ::continue::
        end 
        storage.shortcut_actions = {}
    end
end)

script.on_configuration_changed(function(event)
    Formula.setup()
    Rods.setup()
    Rods.on_configuration_changed(event.new_version)
    Schedule.setup()
    Remnants.setup()
    Cooling.setup()
    Hover.setup()
    Explorer.setup()
end)

script.on_event(defines.events.on_player_rotated_entity, function(event)
    Hover.on_rotated(event)
end)

script.on_event(defines.events.on_lua_shortcut, function (event)
    if event.prototype_name == "control-your-rods-explorer" then
        local player = game.get_player(event.player_index) --[[@as LuaPlayer]]
        Explorer.open(player)
        return
    end
    local name = event.prototype_name:gsub("^cyr%-explorer%-shortcut%-", "")
    if Explorer.has_page(name) then
        local player = game.get_player(event.player_index) --[[@as LuaPlayer]]
        return Explorer.open_page(name, player)
    end
end)

script.on_nth_tick(math.ceil(60 / settings.startup["nc-interpolation-tickrate"].value --[[@as number]]), function ()
    for _, player in pairs(game.connected_players) do
        RodGUI.update(player)
    end
end)

---@param reactor Reactor
local function update_reactor_rods(reactor)
    reactor.last_tick = game.tick
    local reactor_controllers = reactor.controllers
    for _, controller in pairs(reactor_controllers) do
        Rods.update_controller(controller, reactor)
    end
    local reactor_control_rods = reactor.control_rods
    for _, control_rod in pairs(reactor_control_rods) do
        Rods.update_control_rod(control_rod)
    end
    reactor.fuels = {}
    reactor.dumps = {}
    if reactor.need_fuel > 0 and next(reactor.inputs) then
        Rods.get_available_fuels(reactor)
    end
    if reactor.need_waste > 0 and next(reactor.outputs) then
        Rods.get_available_dumps(reactor)
    end
    local steam_channels = reactor.steam_channels
    for _, steam_channel in pairs(steam_channels) do
        Rods.update_steam_channel(steam_channel)
    end
end

script.on_event(defines.events.on_tick, function(event)
    Remnants.update()
    Cooling.update()
    for _, reactor in pairs(storage.reactors) do
        if reactor.fission_paused then
            if game.tick - reactor.last_tick > 1 then
                reactor.last_tick = game.tick
                Rods.update_reactor_pause_animation(reactor)
            end
        else
            ---@cast reactor Reactor
            if next(reactor.fuel_rods) then
                local score = reactor.score
                score = score + reactor.add_score
                if score > 0 then
                    local k = reactor.k
                    local v
                    local fuel_rods = reactor.fuel_rods
                    while score > 0 do
                        score = score - 1
                        k, v = next(fuel_rods, k)
                        if not v then
                            update_reactor_rods(reactor)
                            k, v = next(fuel_rods, k)
                        end
                        ---@cast v FuelRod
                        -- because this code only runs if fuel_rods contains something, v is guaranteed to have a value.
                        Rods.update_fuel_rod(v)
                        if reactor.melting_down then
                            break
                        end
                    end
                    reactor.k = k
                end
                reactor.score = score
            elseif game.tick - reactor.last_tick > 15 then
                update_reactor_rods(reactor)
            end
        end
    end
end)

script.on_event(defines.events.on_player_setup_blueprint, function (event)
    local record = event.record
    if not event.record then
        -- this is probably a very bad idea
        record = event.stack --[[@as LuaRecord]]
    end
    ---@cast record LuaRecord
    Rods.on_blueprint_made(record, event.mapping)
end)

script.on_event(defines.events.on_built_entity, function (event)
    Rods.on_built(event.entity, event.tags)
end)

script.on_event(defines.events.on_robot_built_entity, function (event)
    Rods.on_built(event.entity, event.tags)
end)

script.on_event(defines.events.on_script_trigger_effect, function(event)
    if event.effect_id == "built" then
        if not event.source_entity then
            WARN("Expected event on_script_trigger_effect to have a source_entity since effect_id was type built")
            return
        end
        Rods.on_built(event.source_entity)
        Cooling.on_built(event.source_entity)
    elseif event.effect_id == "cap-land" then
        if not event.source_entity then
            WARN("Expected event on_script_trigger_effect to have a source_entity since effect_id was type cap-land")
            return
        end
        Remnants.on_cap_land(event.source_entity)
    end
end)

script.on_event(defines.events.on_object_destroyed, function(event)
    Rods.on_destroyed(event)
    Cooling.on_destroyed(event)
end)

script.on_event(defines.events.on_entity_died, function(event)
    Rods.on_entity_died(event.entity)
end)

script.on_event(defines.events.on_post_entity_died, function(event)
    if event.ghost and event.unit_number then
        Rods.on_post_entity_died(event.unit_number, event.ghost)
    end
end)

script.on_event(defines.events.on_selected_entity_changed, function(event)
    Hover.on_selected_entity_changed(event)
end)

script.on_event("cyroverride-copy-entity-settings", function(event)
    ---@cast event EventData.CustomInputEvent
    local player = game.players[event.player_index]
    Rods.on_copy_entity_settings(player)
end)

script.on_event("cyroverride-pes", function(event)
    ---@cast event EventData.CustomInputEvent
    local player = game.players[event.player_index] ---@diagnostic disable-line
    Rods.on_paste_entity_settings(player)
end)

local shortcuts_to_remove = {
    "cyr-explorer-shortcut-fuel-rod",
    "cyr-explorer-shortcut-control-rod",
    "cyr-explorer-shortcut-moderator-rod",
    "cyr-explorer-shortcut-reflector-rod",
    "cyr-explorer-shortcut-reactor-interface",
    "cyr-explorer-shortcut-formula-uranium",
    "cyr-explorer-shortcut-formula-thorium",
    "cyr-explorer-shortcut-formula-thorium-cycle",
    "cyr-explorer-shortcut-formula-americium",
    "cyr-explorer-shortcut-formula-plutonium",
    "cyr-explorer-shortcut-formula-mox",
}

script.on_event(defines.events.on_player_created, function(event)
    storage.shortcut_actions = storage.shortcut_actions or {}    
    local player = game.players[event.player_index]
    for _, shortcut in pairs(shortcuts_to_remove) do
        -- this is so stupid
        player.set_shortcut_available(shortcut, false)
        -- sometimes it doesn't work if I reset available to true so we need another hack
    end
    for _, name in pairs(shortcuts_to_remove) do
        ---@type EnableShortcutAction
        local action = {
            player_index = player.index,
            shortcut = name,
            type = "enable"
        }
        table.insert(storage.shortcut_actions, action)
    end
end)

script.on_event(defines.events.on_entity_settings_pasted, function(event)
    Rods.on_paste(event.source, event.destination, game.get_player(event.player_index) --[[@as LuaPlayer]])
end)

script.on_event(defines.events.on_gui_value_changed, function (event)
    local player = game.get_player(event.player_index) --[[@as LuaPlayer]]
    RodGUI.value_changed(event, player)
    Explorer.on_value_changed(event.element)
end)

script.on_event(defines.events.on_gui_confirmed, function (event)
    local player = game.get_player(event.player_index) --[[@as LuaPlayer]]
    RodGUI.on_gui_confirmed(event, player)
    InterfaceGUI.on_gui_confirmed(event, player)
end)

script.on_event(defines.events.on_gui_opened, function(event)
    local player = game.get_player(event.player_index) --[[@as LuaPlayer]]
    local entity = event.entity --[[@as LuaEntity]]
    InterfaceGUI.open(player, entity)
    RodGUI.open(player, entity)
    FluidPortGUI.open(player, entity)
    SteamChannelGUI.open(player, entity)
    ControlRodGUI.open(player, entity)
end)

script.on_event(defines.events.on_gui_text_changed, function(event)
    Explorer.gui_text_changed(event.element, event.text)
    RodGUI.gui_text_changed(event.element, game.get_player(event.player_index) --[[@as LuaPlayer]])
end)

script.on_event(defines.events.on_gui_selection_state_changed, function(event)
    local player = game.get_player(event.player_index) --[[@as LuaPlayer]]
    Explorer.on_gui_selection_state_changed(event.element)
    FluidPortGUI.on_gui_selection_state_changed(event, player)
    SteamChannelGUI.on_gui_selection_state_changed(event, player)
    RodGUI.on_gui_selection_state_changed(event, player)
end)

script.on_event(defines.events.on_gui_closed, function(event)
    local player = game.get_player(event.player_index) --[[@as LuaPlayer]]
    InterfaceGUI.close(player)
    RodGUI.on_close(event, player)
    ControlRodGUI.on_close(event, player)
    FluidPortGUI.on_close(event, player)
    SteamChannelGUI.on_close(event, player)
    Explorer.on_close(event, player)
end)

script.on_event(defines.events.on_gui_switch_state_changed, function(event)
    local player = game.get_player(event.player_index) --[[@as LuaPlayer]]
    InterfaceGUI.on_gui_switch_state_changed(event, player)
    RodGUI.on_gui_switch_state_changed(event, player)
    FluidPortGUI.on_gui_switch_state_changed(event, player)
end)

script.on_event(defines.events.on_player_mined_entity, function (event)
    local player = game.get_player(event.player_index) --[[@as LuaPlayer]]
    Rods.on_player_mined(player, event.entity)
end)

script.on_event(defines.events.on_robot_mined_entity, function (event)
    Rods.on_robot_mined(event.entity)
end)

script.on_event(defines.events.on_gui_click, function(event)
    local player = game.get_player(event.player_index) --[[@as LuaPlayer]]
    InterfaceGUI.player_clicked_gui(event, player)
    RodGUI.player_clicked_gui(event, player)
    ControlRodGUI.player_clicked_gui(event, player)
    Explorer.player_clicked_gui(event, player)
    FluidPortGUI.player_clicked_gui(event, player)
    SteamChannelGUI.player_clicked_gui(event, player)
end)

script.on_event(defines.events.on_gui_elem_changed, function(event)
    local player = game.get_player(event.player_index) --[[@as LuaPlayer]]
    RodGUI.player_changed_elem(event, player)
    InterfaceGUI.player_changed_elem(event, player)
end)