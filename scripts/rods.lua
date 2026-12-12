local rods = {}
local pprint = require("__control-your-rods__.scripts.serialize")

local constants = require("__control-your-rods__.constants.constants")

rods.fuel_rods = constants.fuel_rods
rods.control_rods = constants.control_rods
rods.moderator_rods = constants.moderator_rods
rods.reflector_rods = constants.reflector_rods
rods.source_rods = constants.source_rods
rods.steam_channels = constants.steam_channels

rods.tickrate = 60
rods.connector_rod_name = "cyr-connector-rod"
rods.interface_name = "cyr-reactor-interface"
rods.heat_interface_name = "nc-fuel-rod-heat"
rods.circuit_interface_name = "nc-circuit-interface"
rods.heat_pipe_name = "nc-heat-pipe"
rods.connector_name = "nc-connector"
rods.fuel_rod_fluidbox_name = "nc-fluidbox"
rods.heat_interface_capacity = 0.5
rods.meltdown_temperature = 2500
local heat_interface_capacity = rods.heat_interface_capacity
local meltdown_temperature = rods.meltdown_temperature

local min = math.min
local max = math.max

---@param v any
local function isnil(v)
    return type(v) == "nil"
end
local function first(tabl)
    local _, v = next(tabl)
    return v
end

rods.default_signal = {
    temperature = {type="virtual", name="signal-temp",quality="normal"},
    power = {type="virtual", name="signal-kW",quality="normal"},
    efficiency = {type="virtual", name="signal-E",quality="normal"},
    fuel = {type="virtual", name="signal-fuel",quality="normal"},
    slow_flux = {type="virtual", name="signal-nFs",quality="normal"},
    fast_flux = {type="virtual", name="signal-nFf",quality="normal"},
    delta_flux = {type="virtual", name="signal-deltanF", quality="normal"},
    group_controller = {type="virtual", name="signal-S", quality="normal"},
}
rods.default_signal.tsig = rods.default_signal.temperature
rods.default_signal.psig = rods.default_signal.power
rods.default_signal.esig = rods.default_signal.efficiency
rods.default_signal.fsig = rods.default_signal.fuel
rods.default_signal.sfsig = rods.default_signal.slow_flux
rods.default_signal.ffsig = rods.default_signal.fast_flux
rods.default_signal.dfsig = rods.default_signal.delta_flux
rods.default_signal.gsig = rods.default_signal.group_controller

rods.restricted_signal = {
    ["signal-everything"] = "signal-everything",
    ["signal-any"] = "signal-any",
    ["signal-each"] = "signal-each",
}

---@type SoundSpec
rods.fuel_idle_sound = {
    path = "cyr-fuel-rod",
    duration_ticks = 500,
}
---@type SoundSpec
rods.beepy_sound = {
    path = "cyr-beepy-sound",
    duration_ticks = 540,
}

---@param sound PlayingSound
---@param frequency number?
---@param volume number?
local function update_sound(sound, frequency, volume)
    local tick = game.tick
    if tick >= sound.end_tick then
        game.play_sound{path=sound.spec.path, volume_modifier=volume, position=sound.position}
        sound.end_tick = tick + sound.spec.duration_ticks * (1 / max(frequency or 1, 0.1))
    end
end

---@param entity LuaEntity
function rods.on_entity_died(entity)
    local id = script.register_on_object_destroyed(entity)
    ---@type ReactorOwnedObject
    local obj = storage.rods[id] or storage.interfaces[id]
    if not obj then
        return
    end
    if not rods.is_TaggedROO(obj) then
        return
    end
    if not entity.unit_number then
        error("Expected TaggedROO object to be owned by an entity with a unit number. Owning entity is "..tostring(entity.name))
    end
    storage.ownedobject_by_unit_number[entity.unit_number] = obj
end

---@param src_unit_number int
---@param ghost LuaEntity
function rods.on_post_entity_died(src_unit_number, ghost)
    if not storage.ownedobject_by_unit_number[src_unit_number] then
        return 
    end
    local obj = storage.ownedobject_by_unit_number[src_unit_number]
    if not rods.is_TaggedROO(obj) then
        storage.ownedobject_by_unit_number[src_unit_number] = nil
        return
    end
    ghost.tags = rods.add_setting_tags(obj, ghost.tags or {})
    storage.ownedobject_by_unit_number[src_unit_number] = nil
end

function rods.setup()
    storage.interpolation_tick = storage.interpolation_tick or 0
    storage.rods = storage.rods or {}
    storage.reflectors = storage.reflectors or {}
    storage.interfaces = storage.interfaces or {}
    storage.connectors = storage.connectors or {}
    storage.moderators = storage.moderators or {}
    storage.reactors = storage.reactors or {}
    storage.open_rods = storage.open_rods or {}
    storage.last_reactor_id = storage.last_reactor_id or 0
    storage.connector_rods = storage.connector_rods or {}
    storage.ownedobject_by_unit_number = storage.ownedobject_by_unit_number or {}
    storage.parents_to_kill = storage.parents_to_kill or {}
    storage.fluid_interfaces = storage.fluid_interfaces or {}
    storage.steam_channels = storage.steam_channels or {}
end

---@param rod any
local function safe_is_fuel_rod(rod)
    if type(rod) ~= "table" then
        return false
    end
    if rod.type and rod.type == "fuel" then
        return true
    end
    if rod.entity and rod.entity.valid and rods.fuel_rods[rod.entity.name] then
        return true
    end
    return false
end

---@param connector LuaEntity
---@param owner FuelRod|ControlRod|Interface|Source|Reflector|Moderator|ConnectorRod|SteamChannel|ReactorFluidInterface
function rods.create_connector(connector, owner)
    storage.connectors[connector.unit_number --[[@as int]]] = {
        entity = connector,
        owner = owner
    } --[[@as Connector]]
end

---@param rod FuelRod
---@return ItemStackDefinition[]?
function rods.get_minable_results_from(rod)
    if not rod.fuel then
        return nil
    end
    local has_items = false
    local items = {}
    local normal_amount = 0
    if rod.fuel.buffered > 0 then
        normal_amount = rod.fuel.buffered
    end
    if rod.fuel.buffered_out or rod.fuel.fuel_remaining > 0 then
        has_items = true
        local amount = rod.fuel.buffered_out
        if rod.fuel.fuel_remaining > 0 then
            if rod.fuel.fuel_remaining == rod.fuel.total_fuel then
                normal_amount = normal_amount + 1
            else
                amount = amount + 1
            end
        end
        if amount > 0 then
            table.insert(items, {name=rod.fuel.burnt_item, count=amount})
        end
    end
    if normal_amount > 0 then
        has_items = true
        table.insert(items, {name=rod.fuel.item, count=normal_amount})
    end
    if has_items then
        return items
    end
end

---@param rod LumpStoredRod|Interface|SteamChannel|ReactorFluidInterface
---@param tags Tags
---@return Tags
function rods.add_setting_tags(rod, tags)
    local newtags = TagUtil.edit(tags)
    local cfg = {}
    if rod.type == "fuel" then
        cfg = {
            wants_min = rod.wants_min,
            wants_max = rod.wants_max,
            wants_fuel = rod.wants_fuel,
            tsig = rod.tsig,
            psig = rod.psig,
            esig = rod.esig,
            fsig = rod.fsig,
            sfsig = rod.sfsig,
            ffsig = rod.ffsig,
            dfsig = rod.dfsig,
            networked = rod.networked,
        }
    elseif rod.type == "control" then
        cfg = {
            group = rod.group,
            useg = rod.useg,
        }
    elseif rod.type == "interface" then
        cfg = {
            input = rod.input,
            output = rod.output,
            output_item = rod.output_item,
            group = rod.group,
            controller = rod.controller,
            gsig = rod.gsig,
            update_rate = rod.update_rate,
            autoassemble = rod.autoassemble,
        }
    elseif rod.type == "fluid_interface" then
        cfg = {
            fluid_circuit_id = rod.fluid_circuit_id,
            mode = rod.mode,   
        }
    elseif rod.type == "steam_channel" then
        cfg = {
            fluid_circuit_id = rod.fluid_circuit_id,
        }
    end
    newtags:set({cyrcfg = cfg})
    return newtags.cached_tags
end

---@param rod LumpStoredRod|Interface|ReactorFluidInterface|SteamChannel
---@param tags Tags
function rods.load_rod_settings(rod, tags)
    local cfg = tags.cyrcfg or {}
    if type(cfg) ~= "table" then
        return
    end
    for k, v in pairs(cfg) do
        rod[k] = v
    end
end

---@param entity LuaEntity
---@param tags Tags?
function rods.on_fuel_rod_built(entity, tags)
    local id = script.register_on_object_destroyed(entity)
    if storage.rods[id] then
        local rod = storage.rods[id]
        ---@cast rod FuelRod
        if tags then
            rods.load_rod_settings(rod, tags)
        end
        rods.set_fluid_circuit_label(rod, rod.fluid_circuit_id)
        if rod.reactor then
            rods.check_and_print_circuit_linking(rod.reactor, rods.connect_fluid_circuits(rod.reactor)) 
        end
        return
    end
    local connector = CREATE_ENTITY_WITH_PARENT(entity, entity.surface,{name=rods.connector_name, position=entity.position, force=entity.force}, {destructible = false})
    local interface = CREATE_ENTITY_WITH_PARENT(entity, entity.surface,{name=rods.heat_interface_name, position=entity.position, force=entity.force}, {destructible = false})
    local behaviour = (entity--[[@as LuaEntity]]).get_control_behavior() --[[@as LuaConstantCombinatorControlBehavior]]
    while behaviour.sections_count > 0 do
        behaviour.remove_section(1)
    end
    local section = behaviour.add_section()
    local spec = rods.fuel_rods[entity.name]
    if not spec then
        error("rods.on_fuel_rod_built has the precondition \"rods.fuel_rods[entity.name]\" is non-nil")
    end
    local fluidbox
    if spec.fuel_type == "fluid" then
        fluidbox = CREATE_ENTITY_WITH_PARENT(entity, entity.surface, {name=rods.fuel_rod_fluidbox_name, position=entity.position, force=entity.force}, {destructible=false})
    end
    local fuel_rod = {
        valid = true,
        updated_at = game.tick,
        interpolated = {},
        wants_min = 0,
        wants_max = 0,
        has_minable = true,
        fuel = nil,
        fuel_type = spec.fuel_type,
        fluidbox = fluidbox,
        type = "fuel",
        hid = -1,
        power = 0,
        fast_coeff = 0,
        slow_coeff = 0,
        idle_sound = {end_tick = 0, spec = rods.fuel_idle_sound, position=TOMP(entity.position)},
        cslow = 0,
        cfast = 0,
        flux_coeff_modifier = 1,
        fast_flux = 0,
        slow_flux = 0,
        in_slow_flux = 0,
        in_fast_flux = 0,
        affects = {},
        base_efficiency = 1,
        efficiency = 1,
        temperature = 0,
        entity = entity,
        interface = interface,
        csection = section,
        connector = connector,
        neutron_paths = {{nodes={}}, {nodes={}}, {nodes={}}, {nodes={}}},
        reactor = nil,
        visualization_mode = "simple",
        id = id,
        base_fast_flux = 0,
        base_slow_flux = 0,
        wants_fuel = nil,
        affectable_distance = spec.affectable_distance,
        delta_flux = 0,
        requested = false,
        requested_waste = false,
        tsig = Rods.default_signal.tsig,
        psig = Rods.default_signal.psig,
        esig = Rods.default_signal.esig,
        fsig = Rods.default_signal.fsig,
        sfsig = Rods.default_signal.sfsig,
        ffsig = Rods.default_signal.ffsig,
        dfsig = Rods.default_signal.dfsig,
        networked = false,
        force = entity.force --[[@as LuaForce]],
        position = TOVEC2(entity.position),
        surface = entity.surface,
        prototype = spec,
    } --[[@as FuelRod]]
    rods.set_reactor(fuel_rod, nil)
    storage.rods[id] = fuel_rod
    fuel_rod.interface.set_heat_setting{mode="add", temperature=0}
    rods.create_connector(connector, fuel_rod)
    if tags then
        rods.load_rod_settings(fuel_rod, tags)
        rods.set_fluid_circuit_label(fuel_rod, fuel_rod.fluid_circuit_id)
        if fuel_rod.reactor then
            rods.check_and_print_circuit_linking(fuel_rod.reactor, rods.connect_fluid_circuits(fuel_rod.reactor)) 
        end
    end
    rods.check_neighbors_for_autobuild(fuel_rod)
end

---@param rod ReactorOwnedObject
---@return boolean
function rods.check_neighbors_for_autobuild(rod)
    local neighbors = rods.get_neighbors(rod.entity)
    for _, neighbor --[[@as LuaEntity]] in pairs(neighbors) do
        local connector = storage.connectors[neighbor.unit_number]
        if connector and connector.owner then
            if connector.owner.reactor then
                for _, interface in pairs(connector.owner.reactor.interfaces) do
                    if interface.autoassemble then
                        local success = rods.create_reactor(interface)
                        if success then
                            return true
                        end
                    end
                end
            end
        end
    end
    return false
end

---@param interface Interface
---@param group int
---@return boolean
function rods.group_id_in_use(interface, group)
    local reactor = interface.reactor
    if not reactor then
        return false
    end
    if reactor.insertions[group] then
        local last_value = reactor.insertions[group].owners[interface.id]
        reactor.insertions[group].owners[interface.id] = nil
        if first(reactor.insertions[group].owners) then
            reactor.insertions[group].owners[interface.id] = last_value
            return true
        end
        reactor.insertions[group].owners[interface.id] = last_value
        return false
    end
    return false
end

---@param reactor Reactor
---@param group number
---@return boolean
function rods.group_id_exists(reactor, group)
    if not reactor then
        return false
    end
    if reactor.insertions[group] then
        return true
    end
    return false
end

---@param entity LuaEntity
---@param tags Tags?
function rods.on_control_rod_built(entity, tags)
    local id = script.register_on_object_destroyed(entity)
    if storage.rods[id] then
        if tags then
            rods.load_rod_settings(storage.rods[id], tags)
        end
        return
    end
    local pipe = CREATE_ENTITY_WITH_PARENT(entity, entity.surface,{name=rods.heat_pipe_name, position=entity.position, force=entity.force}, {destructible = false})
    local connector = CREATE_ENTITY_WITH_PARENT(entity, entity.surface,{name=rods.connector_name, position=entity.position, force=entity.force}, {destructible = false})
    local control_rod = {
        valid = true,
        type = "control",
        insertion = 0,
        heat_pipe = pipe,
        entity = entity,
        connector = connector,
        reactor = nil,
        surface = entity.surface,
        id = id,
        group = nil,
        moderation = 0,
        useg = false,
        beep_noise = {end_tick = 0, spec = rods.beepy_sound, position=TOMP(entity.position)},
        position = TOVEC2(entity.position),
        flat_absorption = 0,
        relative_absorption = 0,
        prototype = rods.control_rods[entity.name]
    } --[[@as ControlRod]]
    control_rod.moderation = control_rod.prototype.moderation
    rods.set_reactor(control_rod, nil)
    storage.rods[id] = control_rod
    rods.create_connector(connector, control_rod)
    if tags then
        rods.load_rod_settings(storage.rods[id], tags)
    end
    rods.check_neighbors_for_autobuild(control_rod)
end

---@param entity LuaEntity
function rods.on_connector_rod_built(entity, _)
    local id = script.register_on_object_destroyed(entity)
    if storage.connector_rods[id] then
        return
    end
    local connector = CREATE_ENTITY_WITH_PARENT(entity, entity.surface,{name=rods.connector_name, position=entity.position, force=entity.force}, {destructible = false})
    local heat_pipe = CREATE_ENTITY_WITH_PARENT(entity, entity.surface,{name=rods.heat_pipe_name, position=entity.position, force=entity.force}, {destructible = false})
    ---@type ConnectorRod
    local connector_rod = {
        valid = true,
        connector = connector,
        id = id,
        entity = entity,
        heat_pipe = heat_pipe,
        type = "connector_rod",
        surface = entity.surface,
        reactor = nil,
        position = TOVEC2(entity.position)
    }
    rods.set_reactor(connector_rod, nil)
    storage.connector_rods[id] = connector_rod
    rods.create_connector(connector, connector_rod)
    rods.check_neighbors_for_autobuild(connector_rod)
end

---@param entity LuaEntity
---@param tags Tags?
function rods.on_fluid_interface_built(entity, tags)
    local id = script.register_on_object_destroyed(entity)
    if storage.fluid_interfaces[id] then
        if tags then
            local interface = storage.fluid_interfaces[id]
            rods.load_rod_settings(interface, tags)
            FluidPortGUI.redraw_fluid_icon(interface)
            if interface.reactor then
                rods.check_and_print_circuit_linking(interface.reactor, rods.connect_fluid_circuits(interface.reactor)) 
            end
        end
        return 
    end
    local connector = CREATE_ENTITY_WITH_PARENT(entity, entity.surface, {name=rods.connector_name, position=entity.position, force=entity.force}, {destructible=false})
    ---@type ReactorFluidInterface
    local interface = {
        valid = true,
        type = "fluid_interface",
        mode = "none",
        fluid_circuit_id = nil,
        surface = entity.surface,
        entity = entity,
        id = id,
        linked_channel_count = 0,
        linked_channels = {},
        position = TOVEC2(entity.position),
        connector = connector,
        volume = entity.get_fluid_capacity(1),
        circuit_volume = entity.get_fluid_capacity(1)
    }
    if tags then
        rods.load_rod_settings(interface, tags)
    end
    rods.set_reactor(interface, nil)
    storage.fluid_interfaces[id] = interface
    rods.create_connector(connector, interface)
    rods.check_neighbors_for_autobuild(interface)
    FluidPortGUI.redraw_fluid_icon(interface)
end

---@param entity LuaEntity
---@param tags Tags?
function rods.on_steam_channel_built(entity, tags)
    local id = script.register_on_object_destroyed(entity)
    if storage.steam_channels[id] then
        if tags then
            local channel = storage.steam_channels[id]
            rods.load_rod_settings(channel, tags)
            rods.set_fluid_circuit_label(channel, channel.fluid_circuit_id)
            if channel.reactor then
                rods.check_and_print_circuit_linking(channel.reactor, rods.connect_fluid_circuits(channel.reactor)) 
            end
        end
        return
    end
    local connector = CREATE_ENTITY_WITH_PARENT(entity, entity.surface, {name=rods.connector_name, position=entity.position, force=entity.force}, {destructible=false})
    local prototype = rods.steam_channels[entity.name]
    ---@type SteamChannel
    local channel = {
        valid = true,
        type = "steam_channel",
        connector = connector,
        entity = entity,
        fluid_circuit_id = nil,
        surface = entity.surface,
        conversion = 0,
        id = id,
        position = TOVEC2(entity.position),
        prototype = prototype,
        in_volume = prototype.input_volume,
        out_volume = prototype.output_volume,
        max_conversion = prototype.max_moderation,
        min_conversion = prototype.min_moderation
    }
    entity.disabled_by_script = true
    if tags then
        rods.load_rod_settings(channel, tags)
        rods.set_fluid_circuit_label(channel, channel.fluid_circuit_id)
    end
    rods.set_reactor(channel, nil)
    storage.steam_channels[id] = channel
    rods.create_connector(connector, channel)
    rods.check_neighbors_for_autobuild(channel)
end

---@param entity LuaEntity
---@param tags Tags?
function rods.on_interface_built(entity, tags)
    local id = script.register_on_object_destroyed(entity)
    if storage.interfaces[id] then
        local interface = storage.interfaces[id]
        local was_autoassemble = interface.autoassemble
        if tags then
            rods.load_rod_settings(interface, tags)
        end
        -- interface.autoassemble may be modified in rods.load_rod_settings, so was_autoassemble may not correspond to interface.autoassemble
        if interface.autoassemble and not was_autoassemble and interface.entity.valid then
            local _ = Rods.create_reactor(interface)
        end
        return
    end
    local connector = CREATE_ENTITY_WITH_PARENT(entity, entity.surface,{name=rods.connector_name, position=entity.position, force=entity.force}, {destructible = false})
    local interface = {
        valid = true,
        type = "interface",
        input = false,
        show_statistics_pane = true,
        output = false,
        entity = entity,
        connector = connector,
        surface = entity.surface,
        reactor = nil,
        id = id,
        controller = false,
        gsig = Rods.default_signal.gsig,
        insertion = 0,
        position = TOVEC2(entity.position),
    } --[[@as Interface]]
    rods.set_reactor(interface, nil)
    storage.interfaces[id] = interface
    rods.create_connector(connector, interface)
    if tags then
        rods.load_rod_settings(storage.interfaces[id], tags)
    end
    if not rods.check_neighbors_for_autobuild(interface) and interface.autoassemble then
        local _ = Rods.create_reactor(interface)
    end
end

---@param entity LuaEntity
function rods.on_source_built(entity)
    local id = script.register_on_object_destroyed(entity)
    if storage.rods[id] then
        return
    end
    local connector = CREATE_ENTITY_WITH_PARENT(entity, entity.surface, {name=rods.connector_name, position=entity.position, force=entity.force}, {destructible = false})
    local spec = rods.source_rods[entity.name]
    if not spec then
        error("rods.on_source_built has the precondition \"rods.source_rods[entity.name]\" is non-nil")
    end
    local source = {
        valid = true,
        type = "source",
        entity = entity,
        connector = connector,
        reactor = nil,
        id = id,
        slow_flux = spec.slow_flux,
        fast_flux = spec.fast_flux,
        range = 3,
        surface = entity.surface,
        penalty = spec.efficiency_penalty,
        position = TOVEC2(entity.position),
    } --[[@as Source]]
    rods.set_reactor(source, nil)
    storage.rods[id] = source
    rods.create_connector(connector, source)
    rods.check_neighbors_for_autobuild(source)
end

---@param entity LuaEntity
function rods.on_reflector_built(entity)
    local id = script.register_on_object_destroyed(entity)
    if storage.reflectors[id] then
        return
    end
    local connector = CREATE_ENTITY_WITH_PARENT(entity, entity.surface,{name=rods.connector_name, position=entity.position, force=entity.force}, {destructible = false})
    local pipe = CREATE_ENTITY_WITH_PARENT(entity, entity.surface,{name=rods.heat_pipe_name, position=entity.position, force=entity.force}, {destructible = false})
    local spec = rods.reflector_rods[entity.name]
    if not spec then
        error("rods.on_reflector_built has the precondition \"rods.reflector_rods[entity.name]\" is non-nil")
    end
    local reflector = {
        valid = true,
        type = "reflector",
        entity = entity,
        heat_pipe = pipe,
        connector = connector,
        id = id,
        reactor = nil,
        surface = entity.surface,
        reflection_distance = spec.reflection_distance,
        bounce_limit = spec.bounce_limit,
        position = TOVEC2(entity.position),
        angle = spec.directional and spec.angle or nil
    } --[[@as Reflector]]
    if spec.angle and not ISINT(spec.angle / 90) then
        error("Attempted to create reflector with reflection angle "..tostring(spec.angle).." which is not divisible by 90")
    end
    rods.set_reactor(reflector, nil)
    storage.reflectors[id] = reflector
    rods.create_connector(connector, reflector)
    rods.check_neighbors_for_autobuild(reflector)
end

---@param entity LuaEntity
function rods.on_moderator_built(entity)
    local id = script.register_on_object_destroyed(entity)
    if storage.moderators[id] then
        return
    end
    local connector = CREATE_ENTITY_WITH_PARENT(entity, entity.surface,{name=rods.connector_name, position=entity.position, force=entity.force}, {destructible = false})
    local pipe = CREATE_ENTITY_WITH_PARENT(entity, entity.surface,{name=rods.heat_pipe_name, position=entity.position, force=entity.force}, {destructible = false})
    local spec = rods.moderator_rods[entity.name]
    if not spec then
        error("rods.on_moderator_built has the precondition \"rods.moderator_rods[entity.name]\" is non-nil")
    end
    local moderator = {
        valid = true,
        type = "mod",
        entity = entity,
        connector = connector,
        heat_pipe = pipe,
        id = id,
        reactor = nil,
        surface = entity.surface,
        conversion = spec.conversion,
        position = TOVEC2(entity.position),
    } --[[@as Moderator]]
    rods.set_reactor(moderator, nil)
    storage.moderators[id] = moderator
    rods.create_connector(connector, moderator)
    rods.check_neighbors_for_autobuild(moderator)
end

---@type table<string, fun(entity: LuaEntity, tags: Tags?)>
rods.on_built_by_name = {
    ["cyr-reactor-interface"] = rods.on_interface_built,
    ["cyr-reactor-fluid-interface"] = rods.on_fluid_interface_built,
    ["cyr-connector-rod"] = rods.on_connector_rod_built
}

rods.void = {}
local void_mt = {__call = function() end}
setmetatable(rods.void, void_mt)

---@param entity LuaEntity
---@param tags Tags?
function rods.on_built_fallback(entity, tags)
    local name = entity.name
    if rods.fuel_rods[name] then
        rods.on_fuel_rod_built(entity, tags)
    elseif rods.control_rods[name] then
        rods.on_control_rod_built(entity, tags)
    elseif rods.moderator_rods[name] then
        rods.on_moderator_built(entity)
    elseif rods.reflector_rods[name] then
        rods.on_reflector_built(entity)
    elseif rods.source_rods[name] then
        rods.on_source_built(entity)
    elseif rods.steam_channels[name] then
        rods.on_steam_channel_built(entity, tags)
    end
end

---@param record LuaRecord
---@param lmapping LuaLazyLoadedValue<table<uint32, LuaEntity>> 
function rods.on_blueprint_made(record, lmapping)
    local mapping = lmapping.get() --[[@as table<uint32, LuaEntity>]]
    for bid, ent in pairs(mapping) do
        if not rods.is_TaggedROO(ent.name) then
            goto continue
        end
        local rid = script.register_on_object_destroyed(ent)
        if not storage.rods[rid] and not storage.interfaces[rid] and not storage.steam_channels[rid] and not storage.fluid_interfaces[rid] then
            goto continue
        end
        record.set_blueprint_entity_tags(
            bid,
            rods.add_setting_tags(
                storage.rods[rid] or storage.interfaces[rid] or storage.steam_channels[rid] or storage.fluid_interfaces[rid],
                record.get_blueprint_entity_tags(bid) or {}
            )
        )
        ::continue::
    end
end

---@param entity LuaEntity
---@param tags Tags?
function rods.on_built(entity, tags)
    (rods.on_built_by_name[entity.name] or rods.on_built_fallback)(entity, tags)
end

---@param player LuaPlayer
---@param entity LuaEntity
function rods.on_player_mined(player, entity)
    if rods.fuel_rods[entity.name] then
        local rod = storage.rods[script.register_on_object_destroyed(entity)] --[[@as FuelRod?]]
        if not rod then
            return
        end
        if not rod.has_minable then
            return
        end
        local results = rods.get_minable_results_from(rod)
        if not results then
            return
        end
        rods.has_minable = false
        local surf = entity.surface
        local pos = entity.position
        local inv = player.get_main_inventory()
        for _, item in pairs(results) do
            if inv and inv.can_insert(item) then
                local count = inv.insert(item)
                if item.count == nil then
                    error("Expected item.count to be non-nil") --[[emmylua silence]]
                end
                if count < item.count then
                    count = item.count - count
                    surf.spill_item_stack{position=pos, stack={name=item.name, count=count} --[[@as ItemStackDefinition]], force=entity.force}
                end
            else
                surf.spill_item_stack{position=pos, stack=item, force=entity.force}
            end
        end
    end
end

---@param entity LuaEntity
function rods.on_robot_mined(entity)
    if rods.fuel_rods[entity.name] then
        local rod = storage.rods[script.register_on_object_destroyed(entity)] --[[@as FuelRod?]]
        if not rod then
            return
        end
        if not rod.has_minable then
            return
        end
        local results = rods.get_minable_results_from(rod)
        if not results then
            return
        end
        rods.has_minable = false
        local surf = entity.surface
        local pos = entity.position
        for _, item in pairs(results) do
            surf.spill_item_stack{position=pos, stack=item, force=entity.force}
        end
    end
end

---@param reactor Reactor
---@return ReactorReassemblyFailure[]
---@nodiscard
function rods.check_reactor_rebuildability(reactor)
    local interfaces = SHALLOW_COPY(reactor.interfaces)
    local failures = {}
    for _, interface in pairs(interfaces) do
        if interface.entity.valid and interface.autoassemble and ((not interface.reactor) or (interface.reactor == reactor)) then
            local success = Rods.create_reactor(interface)
            if not success then
                table.insert(failures, {interface=interface}) 
            end
        end
    end
    return failures
end

---@param event EventData.on_object_destroyed
function rods.on_destroyed(event)
    ---@param reactor Reactor
    ---@param pos Vec2
    local function make_text(reactor, pos)
        for _, player in pairs(reactor.force.players) do
            player.create_local_flying_text{position=TOMP(pos), text={"nuclearcraft.destruction-caused-reactor-destroyed"}}
        end
    end
    ---@param obj ReactorOwnedObject
    local function check_rebuildability(obj)
        if not obj.reactor then
            return
        end
        local failures = rods.check_reactor_rebuildability(obj.reactor)
        for _, failure in pairs(failures) do
            for _, player in pairs(obj.reactor.force.players) do
                player.create_local_flying_text{position=TOMP(failure.interface.position), text={"nuclearcraft.couldnt-autoassemble"}}
            end
        end
        if obj.reactor and obj.reactor.valid then
            make_text(obj.reactor, obj.position)
            Rods.destroy_reactor(obj.reactor)
        end
    end
    local id = event.registration_number
    if storage.parents_to_kill[id] then
        local entity = storage.parents_to_kill[id]
        if entity.valid then
            INFO("Child entity killing it's parent "..tostring(entity.name).." at "..TOGPSTAG(entity.position))
            entity.destroy()
        end
        storage.parents_to_kill[id] = nil
        return
    end
    if storage.rods[id] then
        RodGUI.on_object_destroyed(storage.rods[id])
        local rod = storage.rods[id] --[[@as FuelRod|ControlRod|Source]]
        rods.on_obj_destroyed(rod)
        if rod.opened_sprite then
            rod.opened_sprite.destroy()
        end
        if rod.fuel_icon then
            rods.unset_fuel_icon(rod --[[@as FuelRod]])
        end
        if rod.interface and rod.interface.valid then
            rod.interface.destroy()
        end
        if rod.connector and rod.connector.valid then
            rod.connector.destroy()
        end
        if rod.heat_pipe and rod.heat_pipe.valid then
            rod.heat_pipe.destroy()
        end
        if rod.fluidbox and rod.fluidbox.valid then
            rod.fluidbox.destroy()
        end
        if rod.type == "fuel" then
            rods.set_fluid_circuit_label(rod, nil)
        end
        if rod.melted_down then
            local open_rod = rod.surface.create_entity{
                name = "cyr-open-fuel-rod",
                position = TOMP(rod.position),
                force = rod.force,
            }
            if open_rod then
                local open_id = script.register_on_object_destroyed(open_rod)
                storage.open_rods[open_id] = {
                    id = open_id,
                    entity = open_rod,
                    smoke_source = rod.smoke_source
                }
                open_rod.order_deconstruction(open_rod.force)
            end
        end
        check_rebuildability(rod)
        storage.rods[id] = nil
    elseif storage.connector_rods[id] then
        local rod = storage.connector_rods[id]
        rods.on_obj_destroyed(rod)
        if rod.connector and rod.connector.valid then
            rod.connector.destroy()
        end
        if rod.heat_pipe and rod.heat_pipe.valid then
            rod.heat_pipe.destroy()
        end
        check_rebuildability(rod)
        storage.connector_rods[id] = nil
    elseif storage.open_rods[id] then
        local rod = storage.open_rods[id]
        if rod.smoke_source and rod.smoke_source.valid then
            rod.smoke_source.destroy()
        end
        storage.open_rods[id] = nil
    elseif storage.reflectors[id] then
        local reflector = storage.reflectors[id] --[[@as Reflector]]
        rods.on_obj_destroyed(reflector)
        if reflector.connector and reflector.connector.valid  then
            reflector.connector.destroy()
        end
        if reflector.heat_pipe and reflector.heat_pipe.valid then
            reflector.heat_pipe.destroy()
        end
        check_rebuildability(reflector)
        storage.reflectors[id] = nil
    elseif storage.moderators[id] then
        local moderator = storage.moderators[id] --[[@as Moderator]]
        rods.on_obj_destroyed(moderator)
        if moderator.connector and moderator.connector.valid  then
            moderator.connector.destroy()
        end
        if moderator.heat_pipe and moderator.heat_pipe.valid then
            moderator.heat_pipe.destroy()
        end
        check_rebuildability(moderator)
        storage.moderators[id] = nil
    elseif storage.interfaces[id] then
        InterfaceGUI.on_object_destroyed(storage.interfaces[id])
        local interface = storage.interfaces[id] --[[@as Interface]]
        rods.on_obj_destroyed(interface)
        if interface.connector and interface.connector.valid then
            interface.connector.destroy()
        end
        check_rebuildability(interface)
        storage.interfaces[id] = nil
    elseif storage.steam_channels[id] then
        local channel = storage.steam_channels[id]
        SteamChannelGUI.on_object_destroyed(channel)
        rods.on_obj_destroyed(channel)
        if channel.connector and channel.connector.valid then
            channel.connector.destroy()
        end
        rods.set_fluid_circuit_label(channel, nil)
        check_rebuildability(channel)
        storage.steam_channels[id] = nil
    elseif storage.fluid_interfaces[id] then
        FluidPortGUI.on_object_destroyed(storage.fluid_interfaces[id])
        local interface = storage.fluid_interfaces[id]
        rods.on_obj_destroyed(interface)
        if interface.connector and interface.connector.valid then
            interface.connector.destroy()
        end
        check_rebuildability(interface)
        storage.fluid_interfaces[id] = nil
        FluidPortGUI.remove_fluid_icon(interface)
    end
end

---@param entity LuaEntity
---@return LuaEntity[]
function rods.get_neighbors(entity)
    return rods.get_neighbors_on_surface(entity.position, entity.surface)
end

---@param position SimplePos
---@param surface LuaSurface
---@return LuaEntity[]
function rods.get_neighbors_on_surface(position, surface)
    local pos = TOVEC2(position)
    local north = surface.find_entities_filtered{position = TOMP{pos.x, pos.y - 1}, name=rods.connector_name}[1]
    local south = surface.find_entities_filtered{position =TOMP {pos.x, pos.y + 1}, name=rods.connector_name}[1]
    local east = surface.find_entities_filtered{position = TOMP{pos.x + 1, pos.y}, name=rods.connector_name}[1]
    local west = surface.find_entities_filtered{position = TOMP{pos.x - 1, pos.y}, name=rods.connector_name}[1]
    return {[1]=north, [2]=south, [3]=east, [4]=west}
end

---@return int
function rods.new_reactor_id()
    storage.last_reactor_id = storage.last_reactor_id + 1
    return storage.last_reactor_id
end

---@param rod ControlRod
function rods.update_control_rod(rod)
    if not rod.reactor then
        error("rod.update_control_rod has a precondition: \"rod.reactor\" is non-nil")
    end
    if not rod.entity.valid then
        log("rods.update_control_rod called while rod.entity is invalid: "..Serialize(rod))
        return
    end
    local insertion
    if rod.useg and rod.group then
        local group = rod.reactor.insertions[rod.group]
        if group then
            insertion = group.val
        else
            insertion = 0
        end
    else
        local target = rod.entity.get_signal({type="virtual", name="signal-S"}, defines.wire_connector_id.circuit_green, defines.wire_connector_id.circuit_red)
        insertion = max(min(target / 1000, 1), 0)
    end
    rod.insertion = insertion
    local prototype = rod.prototype
    local min_fa = prototype.minimum_absorption
    local max_fa = prototype.maximum_absorption
    local min_ra = prototype.minimum_relative_absorption / 100
    local max_ra = prototype.maximum_relative_absorption / 100
    rod.flat_absorption = min_fa + (max_fa - min_fa) * insertion
    rod.relative_absorption = max(min(min_ra + (max_ra - min_ra) * insertion, 1), 0)
end

---@param rod FuelRod
---@param count number
---@return LuaRenderObject
local function create_count_text(rod, count)
    return rendering.draw_text{
        text=string.format("%.0f", count),
        surface=rod.surface,
        target=rod.entity,
        only_in_alt_mode=true,
        color = {1,1,1,1},
        scale = 0.5,
        render_layer = "entity-info-icon",
    }
end

rods.create_count_text = create_count_text

---@param rod FuelRod
---@param item string
---@param count number
function rods.set_fuel_icon(rod, item, count)
    if rod.fuel_icon and rod.fuel_icon.item == item and rod.fuel_icon.count == count then
        return
    end
    rods.unset_fuel_icon(rod)
    local surface = rod.entity.surface
    rod.fuel_icon = {
        icon = rendering.draw_sprite{
            sprite="item."..item,
            surface=surface,
            target=rod.entity,
            only_in_alt_mode=true,
            x_scale=0.5,
            y_scale=0.5,
            render_layer = "entity-info-icon",
        },
        count_icon = create_count_text(rod, count),
        item = item,
        count = count,
    }
end

---@param rod FuelRod
function rods.unset_fuel_icon(rod)
    if not rod.fuel_icon then
        return
    end
    local icon = rod.fuel_icon --[[@as FuelIcon]]
    if icon.icon then
        icon.icon.destroy()
    end
    if icon.count_icon then
        icon.count_icon.destroy()
    end
    rod.fuel_icon = nil
end

---@param rod FuelRod
function rods.on_coeff_modifier_changed(rod)
    if rod.fuel then
        local character = Formula.characteristics[rod.fuel.character_name]
        rod.slow_coeff = character.prototype.slow_coeff * rod.prototype.slow_cross_section * rod.flux_coeff_modifier
        rod.fast_coeff = character.prototype.fast_coeff * rod.prototype.fast_cross_section * rod.flux_coeff_modifier
    else
        rod.slow_coeff = 0
        rod.fast_coeff = 0
    end
end

---@param rod FuelRod
function rods.on_fuel_changed(rod)
    if rod.fuel then
        local character = Formula.characteristics[rod.fuel.character_name]
        rod.slow_coeff = character.prototype.slow_coeff * rod.prototype.slow_cross_section * rod.flux_coeff_modifier
        rod.fast_coeff = character.prototype.fast_coeff * rod.prototype.fast_cross_section * rod.flux_coeff_modifier
        rod.fuel.burnt_item_stack_size = (prototypes.item[rod.fuel.burnt_item] or {}).stack_size
        rods.set_fuel_icon(rod, rod.fuel.item, rod.fuel.buffered + 1)
    else
        rod.slow_coeff = 0
        rod.fast_coeff = 0
        rods.unset_fuel_icon(rod)
    end
end

    -- rod.reactor should always have a value when this family of functions is called, they should not be called outside of rods.update_fuel_rod.

---@param rod FuelRod
local function request_waste(rod)
    local reactor = rod.reactor --[[@as Reactor]]
    if not rod.requested_waste then
        rod.requested_waste = true
        reactor.need_waste = reactor.need_waste + 1
    end
end

---@param rod FuelRod
local function unrequest_waste(rod)
    local reactor = rod.reactor --[[@as Reactor]]
    if rod.requested_waste then
        rod.requested_waste = false
        reactor.need_waste = reactor.need_waste - 1
    end
end

---@param rod FuelRod
local function request_fuel(rod)
    local reactor = rod.reactor --[[@as Reactor]]
    if not rod.requested then
        rod.requested = true
        reactor.need_fuel = reactor.need_fuel + 1
    end
end

---@param rod FuelRod
local function unrequest_fuel(rod)
    local reactor = rod.reactor --[[@as Reactor]]
    if rod.requested then
        rod.requested = false
        reactor.need_fuel = reactor.need_fuel - 1
    end
end

rods.request_waste = request_waste
rods.request_fuel = request_fuel

---@param rod FuelRod
---@param memo_name string
---@param buffered_in number
---@param buffered_out number
function rods.create_fuel_from_memo(rod, memo_name, buffered_in, buffered_out)
    local memo = Formula.fuels[memo_name]
    if not memo then
        error("No fuel exists with name "..tostring(memo_name))
        return
    end
    rod.fuel = {
        item = memo.item,
        burnt_item = memo.burnt_item,
        character_name = memo.character_name,
        fuel_remaining = memo.fuel_remaining,
        total_fuel = memo.total_fuel,
        buffered = math.floor(buffered_in),
        buffered_out = math.floor(buffered_out)
    }
    rods.on_fuel_changed(rod)
    unrequest_fuel(rod)
end

---@param rod FuelRod
---@param count int?
function rods.add_fuel_consumption_statistic(rod, count)
    if not rod.entity or not rod.entity.force or not rod.entity.force.get_item_production_statistics then
        return
    end
    if not rod.fuel or not prototypes.item[rod.fuel.item] then
        return
    end
    local stats = rod.entity.force.get_item_production_statistics(rod.entity.surface)
    stats.on_flow(prototypes.item[rod.fuel.item], -(count or 1))
end


---@param rod FuelRod
---@param count int?
function rods.add_fuel_production_statistic(rod, count)
    if not rod.entity or not rod.entity.force or not rod.entity.force.get_item_production_statistics then
        return
    end
    if not rod.fuel or not prototypes.item[rod.fuel.burnt_item] then
        return
    end
    local stats = rod.entity.force.get_item_production_statistics(rod.entity.surface)
    stats.on_flow(prototypes.item[rod.fuel.burnt_item], (count or 1))
end

---@param rod FuelRod
---@param reactor Reactor
---Called when rod.fuel is non-nil and rod.wants_fuel is non-nil
---Scans for interfaces that can provide this fuel, and takes that fuel from them.
---Never clears rod.fuel, can set rod.fuel to something else.
function rods.update_fuel_rod_fuel(rod, reactor)
    local swants_fuel = rod.wants_fuel
    if not swants_fuel then
        log("rods.update_fuel_rod_fuel is preconditioned on rods.wants_fuel being non-nil, however rod.wants_fuel was nil.")
        unrequest_fuel(rod)
        return
    end
    local want_fuel = reactor.fuels[swants_fuel]
    if not want_fuel or want_fuel.count <= 0 then
        return
    end
    if rod.fuel then
        local fuel = rod.fuel
        ---@cast fuel Fuel
        local count = math.floor(min(want_fuel.count, rod.wants_max - fuel.buffered))
        want_fuel.inventory.remove{name=swants_fuel, count=count} --[[@as ItemStackDefinition]]
        want_fuel.count = want_fuel.count - count
        fuel.buffered = fuel.buffered + count --[[@as integer]]
        fuel.spent_fuel = true
        if rod.fuel_icon then
            if rod.fuel_icon.count_icon then
                rod.fuel_icon.count_icon.destroy()
            end
            rod.fuel_icon.count_icon = create_count_text(rod, fuel.buffered)
        end
    else
        local count = math.floor(min(want_fuel.count, rod.wants_max + 1))
        want_fuel.inventory.remove{name=swants_fuel, count=count} --[[@as ItemStackDefinition]]
        want_fuel.count = want_fuel.count - count
        local memo = Formula.fuels[swants_fuel]
        rod.fuel = {
            item = memo.item,
            burnt_item = memo.burnt_item,
            character_name = memo.character_name,
            fuel_remaining = memo.fuel_remaining,
            total_fuel = memo.total_fuel,
            buffered = (count - 1) --[[@as integer]],
            buffered_out = 0,
            spent_fuel = true,
        }
        rods.add_fuel_consumption_statistic(rod)
        rods.on_fuel_changed(rod)
    end
    unrequest_fuel(rod)
end

---@param rod FuelRod
---@param val string?
---@param min number?
---@param max number?
function rods.set_fuel_request(rod, val, min, max)
    rod.wants_fuel = val
    if val then
        rod.wants_min = min or rod.wants_min
        rod.wants_max = max or rod.wants_max
    else
        rod.wants_min = min or rod.wants_min
        rod.wants_max = max or rod.wants_max
        if rod.requested then
            rod.requested = false
            if rod.reactor then
                rod.reactor.need_fuel = rod.reactor.need_fuel - 1
            end
        end
    end
    if rod.wants_min <= 0 or not val then
        if rod.requested then
            rod.requested = false
            if rod.reactor then
                rod.reactor.need_fuel = rod.reactor.need_fuel - 1
            end
        end
    end
end

---@param rod FuelRod
function rods.clear_circuits(rod)
    if not rod.csection or not rod.csection.valid then
        if not rod.entity.valid then
            return
        end
        rod.csection = rod.entity.get_control_behavior()--[[@as LuaConstantCombinatorControlBehavior]].add_section()
    end
    local section = rod.csection --[[@as LuaLogisticSection]]
    section.clear_slot(1)
    section.clear_slot(2)
    section.clear_slot(3)
    section.clear_slot(4)
    section.clear_slot(5)
    section.clear_slot(6)
    section.clear_slot(7)
    section.clear_slot(8)
end

---@param rod FuelRod
local function pause_rod(rod)
    rod.paused = true
    rod.slow_flux = 0
    rod.extra_ff = 0
    rod.extra_sf = 0
    rod.fast_flux = 0
    rod.in_slow_flux = 0
    rod.in_fast_flux = 0
    rod.efficiency = 0
    rod.power = 0
    rod.interface.set_heat_setting{mode="add", temperature=0}
    rods.clear_circuits(rod)
end

---@param rod FuelRod
---@param sig string
---@param value SignalID
function rods.set_signal(rod, sig, value)
    value.quality = "normal"
    rod[sig] = value
end

---@param connector Connector
---@return LuaEntity?
function rods.get_connector_heat_pipe(connector)
    if not connector.entity.valid then
        return nil
    end
    local owner = connector.owner
    if not owner then
        return nil
    end
    local pipe = owner.heat_pipe or owner.interface
    if not pipe or not pipe.valid then
        return nil 
    end
    return pipe
end

---@param rod FuelRod
function rods.meltdown(rod)
    local is_source = false
    local surface = nil
    local position = nil
    local force = nil
    local reactor = rod.reactor
    rod.melted_down = true
    if rod.entity.valid then
        surface = rod.entity.surface
        position = rod.entity.position
        force = rod.entity.force
    end
    if reactor then
        if not reactor.melting_down then
            is_source = true
            local fuel_rods = reactor.fuel_rods
            reactor.meltdown_source_pos = TOVEC2(position)
            reactor.melting_down = true
            for _, fuel_rod in pairs(fuel_rods) do
                if fuel_rod.id ~= rod.id then
                    rods.meltdown(fuel_rod)
                end
            end
        end
    end
    if surface then
        ---@cast position Vec2
        local xvel = (math.random(-100, 100)) / 600
        local sign = ((xvel > 0) and 1) or -1
        if reactor and reactor.meltdown_source_pos then
            if math.abs(position.x - reactor.meltdown_source_pos.x) > 0.1 then
                xvel = (position.x - reactor.meltdown_source_pos.x) / 10 + math.random(-100, 100) / 1200
            end
        end
        Remnants.spawn(
        surface,
        "entity.cyr-fuel-rod",
        position.x,
        position.y,
        xvel,
        (math.random(-100, 100)) / 600,
        (math.random() - 0.5) / 2 + 0.5,
        0,
        math.random() / 20 * sign,
        "cap-landed-explosion",
        force --[[@as LuaForce]]
    )
        for i = 1, math.random(1, 5) do
            Remnants.spawn(
                surface,
                "entity.small-remnants",
                position.x,
                position.y,
                (math.random(-100, 100)) / 600,
                (math.random() - 0.5) / 20,
                math.random() / 10 + 0.5,
                0,
                math.random() / 20,
                "cap-landed-explosion",
                force --[[@as LuaForce]],
                {x_scale = math.random(2, 4) / 8, y_scale = math.random(2, 4) / 8}
            )
        end
    end
    if reactor and surface then
        if is_source then
            table.insert(reactor.queued_spawns, {
                name="atomic-rocket",
                position = position,
                force = game.forces.enemy,
                target = position
            })
            rod.smoke_source = surface.create_entity{
                name="nuclear-long-lasting-smoke-source",
                position = position,
            } --[[@as LuaSurface.create_entity_param.base]]
        elseif math.random(0, 5) == 0 then
            rod.smoke_source = surface.create_entity{
                name="nuclear-long-lasting-smoke-source",
                position = position,
            } --[[@as LuaSurface.create_entity_param.base]]
        end
        table.insert(reactor.queued_spawns, {
            name="rod-meltdown-explosion",
            position = position,
            force = game.forces.enemy,
        })
        if is_source then
            for _, queued_spawn in pairs(reactor.queued_spawns) do
                reactor.surface.create_entity(queued_spawn)
            end
            rods.destroy_reactor(reactor)
        end
    else
        WARN("\"reactor\" or \"surface\" was nil inside rods.meltdown: (reactor) "..tostring(reactor).." (surface) "..tostring(surface))
    end
    rod.entity.destroy()
end

---@param last number
---@param target number
---@param dt number 
---@return number
local function blend(last, target, dt)
    if last < 1e-9 then return target end          -- startup
    if target < 1e-9 then target = 1e-9 end        -- fixes flux snapping to 0
    local v = last ^ (1 - dt) * target ^ dt
    return v < 1e-6 and 0 or v
end

---@param rod FuelRod
---@param reactor Reactor
---@return Fuel?
local function _get_item_fuel(rod, reactor)
    local fuel = rod.fuel
    if not fuel then
        -- request an input and try to fulfill it.
        if rod.wants_fuel and (rod.wants_min or 0) > 0 then
            request_fuel(rod)
            rods.update_fuel_rod_fuel(rod, reactor)
        end
        if not rod.fuel then
            -- may not be any inputs, or wants_fuel was nil.
            pause_rod(rod)
            return
        end
        fuel = rod.fuel --[[@as Fuel]]
    elseif fuel.buffered < rod.wants_min then
        -- needs more fuel to fulfill its request.
        request_fuel(rod)
        rods.update_fuel_rod_fuel(rod, reactor)
        if not rod.fuel then
            -- failsafe that should never happen, rods.update_fuelrod_fuel does not clear rod.fuel
            pause_rod(rod)
            return
        end
        fuel = rod.fuel --[[@as Fuel]]
    end
    -- past this point, fuel is non-nil.
    if fuel.fuel_remaining <= 0 then
        -- current fuel is empty. Add a burnt fuel:
        if fuel.spent_fuel then
            fuel.buffered_out = fuel.buffered_out + 1
            fuel.spent_fuel = false
            rods.add_fuel_production_statistic(rod)
        end
        if fuel.buffered_out > 0 then
            -- and request it to be removed.
            request_waste(rod)
        end
        -- if there's more fuel to burn, set the fuel_remaining and remove it.
        if fuel.buffered > 0 then
            fuel.buffered = fuel.buffered - 1
            rods.add_fuel_consumption_statistic(rod)
            fuel.fuel_remaining = fuel.total_fuel
            fuel.spent_fuel = true
            rods.on_fuel_changed(rod)
        elseif fuel.buffered_out <= 0 then
            -- no fuel to burn and none to remove
            rod.fuel = nil
            rods.on_fuel_changed(rod)
            if rod.wants_min > 0 then
                rods.update_fuel_rod_fuel(rod, reactor)
                if not rod.fuel then
                    pause_rod(rod)
                    return
                end
            else
                -- not even requesting fuel.. so just call it empty
                rods.on_fuel_changed(rod)
            end
            if rod.fuel then
                fuel = rod.fuel --[[@as Fuel]]
            else
                return
            end
        else
            -- no fuel detected but has unoutputted waste
            -- rod.fuel is non-nil.
            request_waste(rod)
            rods.on_fuel_changed(rod)
        end
        fuel = rod.fuel
    end
    if not fuel then
        WARN("Fuel was nil while updating fuel rod "..tostring(rod.id).." after fuel pass")
        return
    end
    -- fuel is non-nil past this point.
    if rod.requested_waste then
        local buffered_out = fuel.buffered_out
        local waste_product = fuel.burnt_item
        local output = reactor.dumps[waste_product]
        if buffered_out > 0 and output and output.count > 0 then
            local insertable = min(output.count, buffered_out)
            fuel.buffered_out = math.floor(buffered_out - insertable)
            output.inventory.insert{name=waste_product, count=insertable} --[[@as ItemStackDefinition]]
            output.count = output.count - insertable
        end
        if fuel.buffered_out <= 0 then
            unrequest_waste(rod)
        end
    end
    if fuel.buffered_out > (fuel.burnt_item_stack_size or 50) or fuel.fuel_remaining <= 0 then
        if fuel.fuel_remaining <= 0 and fuel.buffered <= 0 then
            rods.unset_fuel_icon(rod)
        end
        pause_rod(rod)
        return
    end
    -- fuel is guaranteed non-nil here, and everything checks out, so return it.
    return fuel
end

---@param rod FuelRod
function rods.update_fuel_rod(rod)
    rod.updated_at = game.tick
    if not rod.entity.valid then
        log("rods.update_fuel_rod was called while rod.entity was invalid")
        return 
    end
    local temperature = rod.interface.temperature --[[@as number]]
    if temperature > meltdown_temperature and not storage.debug then
        rods.meltdown(rod)
        return
    end
    local reactor = rod.reactor --[[@as Reactor]]
    local dt = 1 / reactor.update_rate
    local in_slow = blend(rod.in_slow_flux, rod.cslow + rod.base_slow_flux, dt)
    local in_fast = blend(rod.in_fast_flux, rod.cfast + rod.base_fast_flux, dt)
    rod.in_slow_flux = in_slow
    rod.in_fast_flux = in_fast
    rod.cslow = 0
    rod.cfast = 0
    local character
    local fluid
    local fuel
    local max_burnup_temp
    if rod.fuel_type == "item" then
        fuel = _get_item_fuel(rod, reactor)
        if not fuel then
            return
        end
        character = Formula.characteristics[fuel.character_name]
    elseif rod.fuel_type == "fluid" then
        if not rod.fluidbox or not rod.fluidbox.valid then
            pause_rod(rod)
            return
        end
        fluid = rod.fluidbox.get_fluid_segment_fluid(1)
        if not fluid then
            pause_rod(rod)
            return
        end
        character = Formula.characteristics[fluid.name]
        if not character then
            pause_rod(rod)
            return 
        end
        max_burnup_temp = character.max_burnup_temp
        if fluid.temperature --[[@as number]] >= (max_burnup_temp - 1) then
            pause_rod(rod)
            return
        end
        rod.slow_coeff = character.prototype.slow_coeff * rod.prototype.slow_cross_section
        rod.fast_coeff = character.prototype.fast_coeff * rod.prototype.fast_cross_section
    else
        return
    end
    rod.paused = false
    local out_slow, out_fast = character.flux(in_slow, in_fast, temperature, dt)
    local generates_power = character.generates_power
    local power
    if generates_power then
        power = character.power(out_slow, out_fast, temperature)
    else
        power = character.power(in_slow, in_fast, temperature)
    end
    local efficiency = character.efficiency(in_slow, in_fast, temperature)
    local sound_freq = min(max(power / 40, 0.4), 1.5)
    local sound_volume = min(max(power / 40, 0.1), 0.8)
    update_sound(rod.idle_sound, sound_freq, sound_volume)
    local last_slow = rod.slow_flux
    local last_fast = rod.fast_flux
    rod.slow_flux = out_slow
    rod.fast_flux = out_fast
    rod.power = power
    rod.efficiency = efficiency
    rod.delta_flux = out_slow + out_fast - last_slow - last_fast
    if fluid then
        ---@cast max_burnup_temp number
        local burnup = (power / efficiency) * dt
        local capacity = fluid.amount * character.mj_per_unit
        local temp = fluid.temperature or 0
        local remaining = capacity * (1 - temp / max_burnup_temp)
        local burned = min(burnup, max(remaining, 0))
        local new_temp = min(temp + (burned / capacity) * max_burnup_temp, max_burnup_temp)
        rod.fluid_in_temp = temp
        rod.fluid_out_temp = new_temp
        rod.fluidbox--[[@as LuaEntity]].set_fluid_segment_fluid(1, {
            name = fluid.name,
            amount = fluid.amount,
            temperature = new_temp,
        })
    end
    if fuel then
        fuel.fuel_remaining = max(fuel.fuel_remaining - (power / efficiency) * dt, 0)
    end
    if generates_power then
        rod.interface.set_heat_setting{mode="add", temperature=power / heat_interface_capacity / 60}
    else
        rod.interface.set_heat_setting{mode="add", temperature = 0}
    end
    local wasted_ff = 0.0 -- emitted fast, wasted as fast
    local wasted_sf = 0.0 -- emitted slow, wasted as slow
    local wasted_cf = 0.0 -- emitted fast, moderated to slow, then wasted
    for _, dir in pairs(rod.affects) do
        local sf = out_slow / 4
        local cf = 0.0
        local ff = out_fast / 4
        for _, affects in pairs(dir) do
            ---@cast affects Affects
            if sf + cf < 0.005 and ff < 0.005 then
                break
            end
            local relative = 1.0
            local flat = 0.0
            for _, crod in pairs(affects.control_rods) do
                relative = relative * (1 - crod.relative_absorption)
                flat = flat + crod.flat_absorption
                if relative == 0 then
                    sf, cf, ff = 0, 0, 0
                    goto fullbreak
                end
            end
            local converted = ff * (1-(1-affects.conversion) * (1-rods.get_moderation_from_moderators(affects.variable_converters)))
            ff = ff - converted
            cf = cf + converted
            local slow_total = sf + cf
            if slow_total > 0 then
                local scale = max(slow_total * relative - flat, 0) / slow_total
                sf = sf * scale
                cf = cf * scale
            end
            ff = max(ff * relative - flat, 0)
            local arod = affects.affects
            if not arod.paused then
                local slow_coeff = arod.slow_coeff
                local fast_coeff = arod.fast_coeff
                arod.cslow = arod.cslow + slow_coeff * (sf + cf)
                arod.cfast = arod.cfast + fast_coeff * ff
                sf = sf * (1 - slow_coeff)
                cf = cf * (1 - slow_coeff)
                ff = ff * (1 - fast_coeff)
            end
        end
        ::fullbreak::
        wasted_ff = wasted_ff + ff
        wasted_sf = wasted_sf + sf
        wasted_cf = wasted_cf + cf
    end
    rod.extra_sf = wasted_sf
    rod.extra_ff = wasted_ff
    rod.extra_cf = wasted_cf
    if rod.networked and rod.csection then
        if not rod.csection.valid then
            rod.csection = rod.entity.get_control_behavior()--[[@as LuaConstantCombinatorControlBehavior]].add_section()
        end
        local section = rod.csection --[[@as LuaLogisticSection]]
        local max_value = 1000000000
        section.set_slot(1, {value={type="item", name="cyr-fuel-rod", quality="normal"}, min=1})
        section.set_slot(2, {value=rod.tsig, min=min(temperature, max_value)}) ---@diagnostic disable-line
        section.set_slot(3, {value=rod.psig, min=min(rod.power * 1000, max_value)}) ---@diagnostic disable-line
        section.set_slot(4, {value=rod.esig, min=min(rod.efficiency * 100, max_value)}) ---@diagnostic disable-line
        section.set_slot(5, {value=rod.fsig, min=min(RodGUI.rod_fuel_remaining(rod), max_value)}) ---@diagnostic disable-line
        section.set_slot(6, {value=rod.sfsig, min=min(rod.slow_flux * 1000, max_value)}) ---@diagnostic disable-line
        section.set_slot(7, {value=rod.ffsig, min=min(rod.fast_flux * 1000, max_value)}) ---@diagnostic disable-line
        section.set_slot(8, {value=rod.dfsig, min=min(rod.delta_flux * 1000, max_value)}) ---@diagnostic disable-line
    end
end

---@param obj ReactorOwnedObject|string
---@return bool
function rods.is_TaggedROO(obj)
    if type(obj) == "string" then
        return (rods.fuel_rods[obj] or rods.control_rods[obj] or rods.interface_name == obj or rods.steam_channels[obj] or obj == "cyr-reactor-fluid-interface") and true or false        
    elseif type(obj) == "table" then
        return obj.type == "fuel" or obj.type == "control" or obj.type == "interface" or obj.type == "fluid_interface" or obj.type == "steam_channel"
    elseif type(obj) == "nil" then
        error("is_TaggedROO was passed a nil object.")
    else
        return false
    end
end

    -- The get_available_X functions should only be called with a valid reactor

---@param interface Interface
function rods.get_available_fuels_from(interface)
    local reactor = interface.reactor --[[@as Reactor]]
    local inventory = interface.entity.get_inventory(defines.inventory.chest) --[[@as LuaInventory]]
    local contents = inventory.get_contents()
    for _, item in pairs(contents) do
        if Formula.fuels[item.name] then
            reactor.fuels[item.name] = {from=interface, count=item.count, inventory=inventory}
        end
    end
end

---@param interface Interface
function rods.get_available_dumps_from(interface)
    local reactor = interface.reactor --[[@as Reactor]]
    if not interface.output_item then
        return
    end
    local inventory = interface.entity.get_inventory(defines.inventory.chest) --[[@as LuaInventory]]
    local slots = inventory.get_insertable_count(interface.output_item --[[@as string]])
    if slots > 0 then
        reactor.dumps[interface.output_item] = {from=interface, count=slots, inventory=inventory}
    end
end

---@param reactor Reactor
function rods.get_available_fuels(reactor)
    for _, input in pairs(reactor.inputs) do
        rods.get_available_fuels_from(input)
    end
end

---@param reactor Reactor
function rods.get_available_dumps(reactor)
    for _, output in pairs(reactor.outputs) do
        rods.get_available_dumps_from(output)
    end
end

---@param interface Interface
---@param reactor Reactor
function rods.update_controller(interface, reactor)
    if not interface.entity.valid then
        log("rods.update_controller called while interface.entity was invalid: "..Serialize(interface))
        return
    end
    interface.insertion = max(
        interface.entity.get_signal(interface.gsig, defines.wire_connector_id.circuit_green, defines.wire_connector_id.circuit_red),
        0
    )
    local group_insertion = reactor.insertions[interface.group]
    if not group_insertion then
        WARN("Expected a GroupInsertion to already have been created for group \""..tostring(interface.group).."\" before an update_controller call.")
    end
    group_insertion.val = min(max(interface.insertion / 1000, 0), 1)
end

---@class (exact) AddConnectorToReactorParam
---@field interface fun(connector: Connector, reactor: Reactor)
---@field control fun(connector: Connector, reactor: Reactor)
---@field fuel fun(connector: Connector, reactor: Reactor)
---@field source fun(connector: Connector, reactor: Reactor)
---@field reflector fun(connector: Connector, reactor: Reactor)
---@field mod fun(connector: Connector, reactor: Reactor)
---@field connector_rod fun(connector: Connector, reactor: Reactor)
---@field steam_channel fun(connector: Connector, reactor: Reactor)
---@field fluid_interface fun(connector: Connector, reactor: Reactor)

---@type AddConnectorToReactorParam
rods.add_connector_to_reactor = {
    interface = function (connector, reactor)
        reactor.connectors[connector.entity.unit_number --[[@as int]]] = connector
        rods.set_reactor(connector.owner, reactor)
        local interface = connector.owner
        ---@cast interface Interface
        if interface.input then
            reactor.inputs[interface.id] = interface
        elseif interface.output then
            reactor.outputs[interface.id] = interface
        end
        if interface.controller and interface.group then
            reactor.controllers[interface.id] = interface
            reactor.group_controllers = true
            Rods.set_interface_group(interface, interface.group)
        end
        reactor.interfaces[interface.id] = interface
    end,
    control = function (connector, reactor)
        reactor.connectors[connector.entity.unit_number --[[@as int]]] = connector
        rods.set_reactor(connector.owner, reactor)
        reactor.control_rods[connector.owner--[[@as ControlRod]].id] = connector.owner --[[@as ControlRod]]
    end,
    fuel = function (connector, reactor)
        reactor.connectors[connector.entity.unit_number --[[@as int]]] = connector
        connector.owner.hid = reactor.next_hid
        reactor.next_hid = reactor.next_hid + 1
        rods.set_reactor(connector.owner, reactor)
        local rod = connector.owner --[[@as FuelRod]]
        reactor.fuel_rods[rod.id] = rod
        if rod.fuel and rod.fuel.buffered_out and rod.fuel.buffered_out > 0 then
            request_waste(rod)
        end
        if rod.opening_state and rod.opening_state > 0 then
            reactor.fission_paused = true
            reactor.opening_state = {attempting_action = "open", min_extraction_percentage=0.0, max_extraction_percetange=0.0} 
        end
    end,
    source = function (connector, reactor)
        reactor.connectors[connector.entity.unit_number --[[@as int]]] = connector
        rods.set_reactor(connector.owner, reactor)
        reactor.sources[connector.owner--[[@as Source]].id] = connector.owner --[[@as Source]]
    end,
    reflector = function (connector, reactor)
        reactor.connectors[connector.entity.unit_number --[[@as int]]] = connector
        rods.set_reactor(connector.owner, reactor)
        reactor.reflectors[connector.owner--[[@as Reflector]].id] = connector.owner --[[@as Reflector]]
    end,
    mod = function (connector, reactor)
        reactor.connectors[connector.entity.unit_number --[[@as int]]] = connector
        rods.set_reactor(connector.owner, reactor)
        reactor.moderators[connector.owner --[[@as Moderator]].id] = connector.owner --[[@as Moderator]]
    end,
    connector_rod = function (connector, reactor)
        reactor.connectors[connector.entity.unit_number --[[@as int]]] = connector
        rods.set_reactor(connector.owner, reactor)
    end,
    steam_channel = function(connector, reactor)
        reactor.connectors[connector.entity.unit_number --[[@as int]]] = connector
        rods.set_reactor(connector.owner, reactor)
        local owner = connector.owner
        ---@cast owner SteamChannel
        reactor.steam_channels[owner.id] = owner
    end,
    fluid_interface = function(connector, reactor)
        reactor.connectors[connector.entity.unit_number --[[@as int]]] = connector
        rods.set_reactor(connector.owner, reactor)
        local owner = connector.owner
        ---@cast owner ReactorFluidInterface
        reactor.fluid_interfaces[owner.id] = owner
    end
}

---@param interface Interface
---@param group integer?
function rods.set_interface_group(interface, group)
    local last_group_id = interface.group
    interface.group = group
    if interface.reactor then
        if group then
            local reactor = interface.reactor --[[@as Reactor]]
            reactor.group_controllers = true
            reactor.controllers[interface.id] = interface
            if last_group_id and reactor.insertions[last_group_id] then
                local last_group = reactor.insertions[last_group_id]
                last_group.owners[interface.id] = nil
                if not first(last_group.owners) then
                    reactor.insertions[last_group_id] = nil
                end
            end
            reactor.insertions[group] = reactor.insertions[group] or {owners={}, val=0}
            reactor.insertions[group].owners[interface.id] = true
            reactor.add_iscore = max(table_size(reactor.controllers), 1) / 60
            reactor.ik = nil
            reactor.iscore = 0
        else
            interface.reactor.controllers[interface.id] = nil
            if not first(interface.reactor.controllers) then
                interface.reactor.group_controllers = false
            end
            if last_group_id and interface.reactor.insertions[last_group_id] then
                local last_group = interface.reactor.insertions[last_group_id]
                last_group.owners[interface.id] = nil
                if not first(last_group.owners) then
                    interface.reactor.insertions[last_group_id] = nil 
                end
            end
            interface.reactor.add_iscore = max(table_size(interface.reactor.controllers), 1) / 60
            interface.reactor.ik = nil
            interface.reactor.iscore = 0
        end
    end
end

---@param interface Interface
function rods.unset_interface_group(interface)
    interface.controller = false
    local reactor = interface.reactor
    local group = interface.group
    if reactor then
        reactor.controllers[interface.id] = nil
        if not first(reactor.controllers) then
            reactor.group_controllers = false
        end
        if group then
            local igroup = reactor.insertions[group]
            igroup.owners[interface.id] = nil
            if not first(igroup.owners) then
                reactor.insertions[group] = nil
            end
        end
    end
end

---@class (exact) ConflictingCircuitInterfaces
---@field input table<int, ReactorFluidInterface>?
---@field output table<int, ReactorFluidInterface>?
---@field input_by_circuit table<string, ReactorFluidInterface[]>?
---@field output_by_circuit table<string, ReactorFluidInterface[]>?

---@param interfaces table<int, ReactorFluidInterface>
---@return ConflictingCircuitInterfaces?
function rods.find_conflicting_fluid_circuits(interfaces)
    ---@type table<string, ReactorFluidInterface[]>
    local inputs_by_circuit = {}
    ---@type table<string, ReactorFluidInterface[]>
    local outputs_by_circuit = {}
    for _, interface in pairs(interfaces) do
        if not interface.fluid_circuit_id then
            -- pass
        elseif interface.mode == "input" then
            inputs_by_circuit[interface.fluid_circuit_id] = inputs_by_circuit[interface.fluid_circuit_id] or {}
            table.insert(inputs_by_circuit[interface.fluid_circuit_id], interface)
        elseif interface.mode == "output" then
            outputs_by_circuit[interface.fluid_circuit_id] = outputs_by_circuit[interface.fluid_circuit_id] or {}
            table.insert(outputs_by_circuit[interface.fluid_circuit_id], interface)
        end
    end
    ---@type ConflictingCircuitInterfaces
    local found = {}
    for i, conflicting in pairs(inputs_by_circuit) do
        if table_size(conflicting) == 1 then
            inputs_by_circuit[i] = nil
        else
            for _, interface in pairs(conflicting) do
                found.input = found.input or {}
                found.input[interface.id] = interface
            end
        end
    end
    for i, conflicting in pairs(outputs_by_circuit) do
        if table_size(conflicting) == 1 then
            outputs_by_circuit[i] = nil
        else
            for _, interface in pairs(conflicting) do
                found.output = found.output or {}
                found.output[interface.id] = interface
            end
        end
    end
    if found.input == nil and found.input == nil then
        return nil
    end
    found.input_by_circuit = inputs_by_circuit
    found.output_by_circuit = outputs_by_circuit
    return found
end

---@param obj FluidCircuitConsumer|ReactorFluidInterface
---@param flasher "fluid"|"unlinked"|"cold"
---@return boolean
function rods.is_flashing(obj, flasher)
    if not obj.special_flasher or not obj.special_flasher.valid then
        return false
    end
    local sprite = obj.special_flasher.sprite
    return ((sprite == "utility/fluid_icon") and (flasher == "fluid")) or
        ((sprite == "utility/cargo_bay_not_connected_icon") and (flasher == "unlinked")) or
        ((sprite == "utility/frozen_icon") and (flasher == "cold"))
end

---@param obj FluidCircuitConsumer|ReactorFluidInterface
---@param flasher "fluid"|"unlinked"|"cold"
---@param mode "on"|"off"
function rods.set_flasher(obj, flasher, mode)
    if obj.special_flasher then
        obj.special_flasher.destroy()
        obj.special_flasher = nil
    end
    if mode ~= "on" then
        return
    end
    if not obj.entity.valid then
        return
    end
    local sprite
    if flasher == "fluid" then
        sprite = "utility/fluid_icon"
    elseif flasher == "unlinked" then
        sprite = "utility/cargo_bay_not_connected_icon"
    elseif flasher == "cold" then
        sprite = "utility/frozen_icon"
    else
        sprite = "utility/danger_icon"
    end
    obj.special_flasher = rendering.draw_sprite{
        x_scale = 0.3,
        y_scale = 0.3,
        sprite = sprite,
        surface = obj.entity.surface,
        target = obj.entity.position,
        blink_interval = 45,
        render_layer = "entity-info-icon-above",
        only_in_alt_mode = true
    }
end

---@param channel FluidCircuitConsumer
---@param label string?
function rods.set_fluid_circuit_label(channel, label)
    if channel.circuit_label then
        channel.circuit_label.destroy()
        channel.circuit_label = nil
    end
    if not label or not channel.entity.valid then
        return
    end
    channel.circuit_label = rendering.draw_text{
        target = TOMP(VEC2ADD(channel.position, {-0.25, -0.4})),
        scale = 0.75,
        text = label,
        color = SteamChannelGUI.circuit_to_color(label) or {1, 1, 1},
        surface = channel.entity.surface,
        only_in_alt_mode = false,
        draw_on_ground = true,
    }
end

---@param obj FluidCircuitConsumer
---@param mode "a"|"b"
---@return int
local function get_in_fluidbox(obj, mode)
    if obj.type == "steam_channel" then
        ---@cast obj SteamChannel
        if mode == "a" then
            return obj.prototype.input_fluidbox_a
        elseif mode == "b" then
            return obj.prototype.input_fluidbox_b
        else
            error("Expected mode to be a or b in get_in_fluidbox, got "..tostring(mode))
        end
    elseif obj.type == "fuel" then
        ---@cast obj FuelRod
        if not obj.prototype.fluid_data then
            error("Expected fuel rod to have fluid_data")
        end
        if mode == "a" then
            return obj.prototype.fluid_data.fluidbox_a
        elseif mode == "b" then
            return obj.prototype.fluid_data.fluidbox_b
        else
            error("Expected mode to be a or b in get_in_fluidbox, got "..tostring(mode))
        end
    else
        error("Expected obj type to be steam_channel or fuel in get_in_fluidbox, got "..tostring(obj.type))
    end
end

---@param obj FluidCircuitConsumer
---@return LuaEntity
function rods.get_circuit_fluidbox_entity(obj)
    if obj.fluidbox then
        return obj.fluidbox
    end
    return obj.entity
end

---@class (exact) UsedCircuitInterfaces
---@field input ReactorFluidInterface?
---@field output ReactorFluidInterface?

---@param reactor Reactor
---@return boolean, "multiple-input"|"multiple-output"|"fluid_mixing"|"none", {mixed_circuit: string}?
function rods.connect_fluid_circuits(reactor)
    ---@return table<string, (FuelRod|SteamChannel)[]>
    local function clear_all_settings()
        for _, interface in pairs(reactor.fluid_interfaces) do
            rods.set_flasher(interface, "fluid", "off")
            interface.linked_channels = {}
            interface.linked_channel_count = 0
            interface.entity.remove_fluid_box_linked_connection(1)
        end
        ---@type table<string, (FuelRod|SteamChannel)[]>    
        local channels_by_circuit = {}
        for _, channel in pairs(reactor.steam_channels) do
            if not rods.is_flashing(channel, "cold") then
                rods.set_flasher(channel, "unlinked", "on")
            end
            if not channel.fluid_circuit_id then
                goto continue
            end
            channels_by_circuit[channel.fluid_circuit_id] = channels_by_circuit[channel.fluid_circuit_id] or {}
            table.insert(channels_by_circuit[channel.fluid_circuit_id], channel)
            channel.entity.remove_fluid_box_linked_connection(channel.prototype.input_fluidbox_a)
            channel.entity.remove_fluid_box_linked_connection(channel.prototype.input_fluidbox_b)
            channel.entity.remove_fluid_box_linked_connection(channel.prototype.output_fluidbox_a)
            channel.entity.remove_fluid_box_linked_connection(channel.prototype.output_fluidbox_b)
            channel.input_parent = nil
            channel.output_parent = nil
            ::continue::
        end
        for _, fuel_rod in pairs(reactor.fuel_rods) do
            if fuel_rod.fuel_type ~= "fluid" then
                goto continue
            end
            rods.set_flasher(fuel_rod, "unlinked", "on")
            if not fuel_rod.fluid_circuit_id or not fuel_rod.fluidbox or not fuel_rod.fluidbox.valid or not fuel_rod.prototype.fluid_data then
                goto continue
            end
            local id = fuel_rod.fluid_circuit_id
            channels_by_circuit[id] = channels_by_circuit[id] or {}
            table.insert(channels_by_circuit[id], fuel_rod)
            fuel_rod.fluidbox.remove_fluid_box_linked_connection(fuel_rod.prototype.fluid_data.fluidbox_a)
            fuel_rod.fluidbox.remove_fluid_box_linked_connection(fuel_rod.prototype.fluid_data.fluidbox_b)
            fuel_rod.input_parent = nil
            ::continue::
        end
        return channels_by_circuit
    end
    local channels_by_circuit = clear_all_settings()
    ---@type table<string, UsedCircuitInterfaces>
    local used_circuits = {}
    for id, interface in pairs(reactor.fluid_interfaces) do
        local used = used_circuits[interface.fluid_circuit_id or tostring(id)]
        if used then
            if used.input and interface.mode == "input" then
                rods.set_flasher(used.input, "fluid", "on")
                rods.set_flasher(interface, "fluid", "on")
                return false, "multiple-input"
            elseif used.output and interface.mode == "output" then
                rods.set_flasher(used.output, "fluid", "on")
                rods.set_flasher(interface, "fluid", "on")
                return false, "multiple-output"
            end
            if interface.mode == "input" or interface.mode == "output" then
                used[interface.mode] = interface
            end
        elseif interface.mode == "input" or interface.mode == "output" then
            used = {}
            used[interface.mode] = interface
            used_circuits[interface.fluid_circuit_id or tostring(id)] = used
        end
    end
    ---@param channels (FluidCircuitConsumer)[]
    ---@param direction "input"|"output"
    ---@param to ReactorFluidInterface
    ---@return (FluidCircuitConsumer)?
    local function link_chain(channels, direction, to)
        ---@type (FluidCircuitConsumer)?
        local last_channel = nil
        local saw_steam_channel = false
        for _, channel in pairs(channels) do
            saw_steam_channel = saw_steam_channel or channel.type == "steam_channel"
            if direction == "input" then
                channel.input_parent = to
                to.circuit_volume = to.circuit_volume + (channel.prototype.input_volume or channel.prototype.fluid_data--[[@as FuelRodPrototype.fluid_data]].volume)
            elseif direction == "output" then
                ---@cast channel SteamChannel
                channel.output_parent = to
                to.circuit_volume = to.circuit_volume + channel.prototype.output_volume
            else
                error("Unknown direction for link_chain: "..tostring(direction)..", expect input or output")
            end
            if rods.is_flashing(channel, "unlinked") then
                rods.set_flasher(channel, "unlinked", "off")
            end
            to.linked_channels[channel.id] = channel
            ---@type string?
            local filter_to_only = (to.entity.get_fluid(1) or {}).name
            if last_channel == nil then
                last_channel = channel
            else
                local this_entity = rods.get_circuit_fluidbox_entity(channel)
                local last_entity = rods.get_circuit_fluidbox_entity(last_channel)
                ---@type int
                local link_index_a
                ---@type int
                local link_index_b
                if direction == "input" then
                    link_index_a = get_in_fluidbox(last_channel, "a")
                    link_index_b = get_in_fluidbox(channel, "b")
                elseif direction == "output" then
                    ---@cast channel SteamChannel
                    ---@cast last_channel SteamChannel
                    link_index_a = last_channel.prototype.output_fluidbox_a --[[@as int]]
                    link_index_b = channel.prototype.output_fluidbox_b --[[@as int]]
                else
                    error("Unknown direction for link_chain: "..tostring(direction)..", expect input or output")
                end
                local fluid_index = (direction == "input" and 1) or 2
                local b_filter = ((this_entity.get_fluid_box_prototype(fluid_index) or {}).filter or {}).name
                local a_filter = ((last_entity.get_fluid_box_prototype(fluid_index) or {}).filter or {}).name
                local b_fluid = (this_entity.get_fluid(fluid_index) or {}).name
                local a_fluid = (last_entity.get_fluid(fluid_index) or {}).name
                if filter_to_only then
                    if (a_filter and a_filter ~= filter_to_only) or (a_fluid and a_fluid ~= filter_to_only) or (b_filter and b_filter ~= filter_to_only) or (b_fluid and b_fluid ~= filter_to_only) then
                        return nil
                    end
                else
                    filter_to_only = a_filter or b_filter or a_fluid or b_fluid
                    if a_filter and b_filter and a_filter ~= b_filter then
                        return nil
                    end
                    if a_fluid and b_fluid and a_fluid ~= b_fluid then
                        return nil
                    end
                    if a_filter and b_fluid and a_filter ~= b_fluid then
                        return nil
                    end
                    if b_filter and a_fluid and b_filter ~= a_fluid then
                        return nil
                    end
                end
                last_entity.add_fluid_box_linked_connection(
                    link_index_a,
                    this_entity,
                    link_index_b
                )
                last_channel = channel
            end
        end
        if direction == "output" and not saw_steam_channel then
            error("While linking fluid circuits, didn't see any steam channels while linking output.")
        end
        return last_channel
    end
    local function link_failed()
        clear_all_settings()
    end
    for name, interfaces in pairs(used_circuits) do
        local channels = channels_by_circuit[name]
        ---@type SteamChannel[]
        local steam_channels = {}
        if not channels or not next(channels) then
            goto continue
        end
        for _, channel in pairs(channels) do
            if channel.type == "steam_channel" then
                table.insert(steam_channels, channel)
            end
        end
        if interfaces.output and not TABLE_EMPTY(steam_channels) then
            local interface = interfaces.output
            interface.circuit_volume = interface.volume
            local final = link_chain(steam_channels, "output", interface)
            ---@cast final SteamChannel?
            -- output linking only links steam channels.
            if not final then
                link_failed()
                return false, "fluid_mixing", {mixed_circuit=name}
            end
            rods.get_circuit_fluidbox_entity(final).add_fluid_box_linked_connection(final.prototype.output_fluidbox_a, interface.entity, 1)
            interface.linked_channel_count = table_size(interface.linked_channels)
        end
        if interfaces.input then
            local interface = interfaces.input
            interface.circuit_volume = interface.volume
            local final = link_chain(channels, "input", interface)
            if not final then
                link_failed()
                return false, "fluid_mixing", {mixed_circuit=name}
            end
            rods.get_circuit_fluidbox_entity(final).add_fluid_box_linked_connection(get_in_fluidbox(final, "a"), interface.entity, 1)
            interface.linked_channel_count = table_size(interface.linked_channels)
        end
        ::continue::
    end
    return true, "none"
end

rods.maximum_reactor_creation_iterations = 10

---@param reactor Reactor
---@param success boolean
---@param reason string
---@param extra_reason {mixed_circuit: string}?
function rods.check_and_print_circuit_linking(reactor, success, reason, extra_reason)
    if success then
        return
    end    
    local conflicting = rods.find_conflicting_fluid_circuits(reactor.fluid_interfaces)
    ---@param version "input"|"output"
    local function do_print(version)
        for name, collected in pairs(conflicting[version.."_by_circuit"]) do ---@diagnostic disable-line
            ---@cast name string
            ---@cast collected ReactorFluidInterface[]
            ---@type string[]
            local positions = {}
            for _, interface in pairs(collected) do
                table.insert(positions, "[gps="..interface.position.x..","..interface.position.y.."]")
            end
            game.print({"nuclearcraft.found-conflicting-fluid-"..version, name, table.concat(positions, ", ")}, {skip = defines.print_skip.never})
        end
    end
    if conflicting and conflicting.input_by_circuit then
        do_print("input")
    end
    if conflicting and conflicting.output_by_circuit then
        do_print("output")
    end
    if reason == "fluid_mixing" and extra_reason then
        game.print({"nuclearcraft.found-fluid-mixing", extra_reason.mixed_circuit})
    end
end

---@param source Interface
---@param iteration number?
---@return boolean
---@nodiscard
---The source interface must be valid when this function is called.
function rods.create_reactor(source, iteration)
    if (iteration or 0) > rods.maximum_reactor_creation_iterations then
        return false
    end
    if source.reactor then
        rods.destroy_reactor(source.reactor)
    end
    if source.reactor then
        error("Removing reactor from source failed.")
    end
    local neighbors = {[source.entity.unit_number] = source.connector}
    ---@type table<int, LuaEntity>
    local working = {source.entity}
    local as = 0
    while first(working) do
        as = as + 1
        local k, v = next(working)
        ---@cast k int
        ---@cast v LuaEntity
        working[k] = nil
        local found_neighbors = rods.get_neighbors(v)
        for _, neighbor in pairs(found_neighbors) do
            if not neighbors[neighbor.unit_number] then
                table.insert(working, neighbor)
                neighbors[neighbor.unit_number] = neighbor
            end
        end
    end
    -- neighbors should now include every connected reactor connector
    local reactor = {
        id = rods.new_reactor_id(),
        last_tick = game.tick,
        next_hid = 1,
        fuel_rods = {},
        control_rods = {},
        enabled = false,
        outputs = {},
        inputs = {},
        sources = {},
        reflectors = {},
        moderators = {},
        steam_channels = {},
        fluid_interfaces = {},
        have_spent = {},
        fuels = {},
        need_fuel = 0,
        need_waste = 0,
        dumps = {},
        controllers = {},
        group_controllers = false,
        insertions = {},
        interfaces = {},
        score = 0,
        add_score = 0,
        cscore = 0,
        add_cscore = 0,
        iscore = 0,
        add_iscore = 0,
        queued_spawns = {},
        surface = source.entity.surface,
        connectors = {},
        position = TOVEC2(source.entity.position),
        valid = true,
        update_rate = rods.deafult_update_rate,
        force = source.entity.force --[[@as LuaForce]]
    } --[[@as Reactor]]
    rods.add_connector_to_reactor[source.type](storage.connectors[source.connector.unit_number --[[@as int]]], reactor)
    local is_valid_reactor = true
    for _, neighbor in pairs(neighbors) do
        ---@type Connector
        local connector = storage.connectors[neighbor.unit_number --[[@as int]]]
        if not connector then
            is_valid_reactor = false
            neighbor.destroy()
        end
        if not connector.owner then
            goto continue
        end
        if connector.owner.reactor and connector.owner.reactor.id ~= reactor.id then
            rods.destroy_reactor(connector.owner.reactor)
        end
        if not connector.owner.entity.valid then
            is_valid_reactor = false
            neighbor.destroy()
        end
        if (connector.owner.heat_pipe and (not connector.owner.heat_pipe.valid)) or (connector.owner.interface and (not connector.owner.interface.valid)) then
            is_valid_reactor = false
            neighbor.destroy() 
        end
        if not is_valid_reactor then
            goto continue
        end
        rods.add_connector_to_reactor[connector.owner.type](connector, reactor)
        ::continue::
    end
    local fluid_circuits_success, reason, extra_reason = rods.connect_fluid_circuits(reactor)
    if not fluid_circuits_success then
        rods.check_and_print_circuit_linking(reactor, fluid_circuits_success, reason, extra_reason)
    end
    if not is_valid_reactor then
        return rods.create_reactor(source, (iteration or 0) + 1)
    end
    if source.update_rate then
        reactor.update_rate = source.update_rate 
    else
        for _, interface in pairs(reactor.interfaces) do
            if interface.update_rate then
                reactor.update_rate = interface.update_rate
                game.print({"nuclearcraft.multiple-update-rates-chose", tostring(reactor.update_rate), TOGPSTAG(reactor.position), TOGPSTAG(interface.position)})
                break
            end
        end
    end
    rods.create_affectors(reactor)
    for _, steam_channel in pairs(reactor.steam_channels) do
        local in_range = false
        for _, fuel_rod in pairs(reactor.fuel_rods) do
            if VEC2DISTANCE(fuel_rod.position, steam_channel.position) <= steam_channel.prototype.range then
                in_range = true
                break
            end
        end
        if in_range then
            steam_channel.entity.disabled_by_script = false
        else
            rods.set_flasher(steam_channel, "cold", "on")
        end
    end
    storage.reactors[reactor.id] = reactor
    rods.set_reactor_update_rate(reactor, reactor.update_rate --[[@as integer]])
    if reactor.opening_state then
        for _, rod in pairs(reactor.fuel_rods) do
            if not rod.opening_state then
                rod.opening_state = math.random(-7, 0)
            end
        end
    end
    return true
end

rods.minimum_update_rate = 1
rods.maximum_update_rate = 30

---@param rate number?
---@return boolean
function rods.verify_update_rate(rate)
    if not rate then
        return false
    end
    if math.floor(rate) ~= math.ceil(rate) then
        return false
    end
    if rate < rods.minimum_update_rate then
        return false
    end
    if rate > rods.maximum_update_rate then
        return false
    end
    return true
end

rods.deafult_update_rate = 5

---@param reactor Reactor
---@param rate int
function rods.set_reactor_update_rate(reactor, rate)
    if not rods.verify_update_rate(rate) then
        error("Attemtped to call rods.set_reactor_update_rate with a bad update rate")
    end
    local fuel_rods = table_size(reactor.fuel_rods)
    reactor.update_rate = rate
    reactor.add_score = max(fuel_rods, 1) / (60 / rate)

    for _, interface in pairs(reactor.interfaces) do
        if interface.update_rate then
            interface.update_rate = rate
            InterfaceGUI.on_update_rate_changed(reactor, interface, rate)
        end
    end

    -- UNUSED
    local control_rods = table_size(reactor.control_rods)
    reactor.add_cscore = max(control_rods, 1) / 15
    reactor.add_iscore = max(table_size(reactor.controllers), 1) / 15
end

---@param entity LuaEntity
---@return Reflector?
function rods.owns_reflector(entity)
    local con = storage.connectors[entity.unit_number --[[@as int]]]
    if con and con.owner and con.owner.type == "reflector" then
        return con.owner
    end
end

---@param a number
---@param b number
---@return bool
local function fuzzy_equals(a, b)
    return math.abs(a - b) < 0.1
end

---@param config table
---@return table<integer, Connector>
function rods.find_in_line(config)
    local source = config.source --[[@as LuaEntity]]
    local surface = source.surface
    local pos = TOVEC2(source.position)
    local angle = config.angle --[[@as number]]
    local dx = math.sin(angle)
    local dy = math.cos(angle)
    local x = pos.x
    local y = pos.y
    local found = {}
    local bounces = 0
    for i = 1, config.length --[[@as integer]] do
        x = x + dx
        y = y + dy
        local position = {x,y}
        local entities = surface.find_entities_filtered{position=position, name=rods.connector_name}
        local entity = entities[1]
        if entity then
            if config.condition and config.condition(entity) then
                break
            end
            local reflector = rods.owns_reflector(entity)
            if reflector then
                if bounces >= reflector.bounce_limit then
                    break
                end
                if reflector.angle and reflector.entity.valid then
                    if reflector.entity.direction == defines.direction.north or reflector.entity.direction == defines.direction.south then
                        if fuzzy_equals(angle, DEGTORAD(0)) or fuzzy_equals(angle, DEGTORAD(360)) then
                            angle = DEGTORAD(270) 
                        elseif fuzzy_equals(angle, DEGTORAD(90)) then
                            angle = DEGTORAD(180)
                        elseif fuzzy_equals(angle, DEGTORAD(180)) then
                            angle = DEGTORAD(90)
                        elseif fuzzy_equals(angle, DEGTORAD(270)) then
                            angle = DEGTORAD(0)
                        else
                            error("Unexpected direction: "..tostring(RADTODEG(angle)).." degrees ("..tostring(angle).." radians)")
                        end
                    elseif reflector.entity.direction == defines.direction.east or reflector.entity.direction == defines.direction.west then
                        if fuzzy_equals(angle, DEGTORAD(0)) or fuzzy_equals(angle, DEGTORAD(360)) then
                            angle = DEGTORAD(90)
                        elseif fuzzy_equals(angle, DEGTORAD(90)) then
                            angle = DEGTORAD(0)
                        elseif fuzzy_equals(angle, DEGTORAD(180)) then
                            angle = DEGTORAD(270)
                        elseif fuzzy_equals(angle, DEGTORAD(270)) then
                            angle = DEGTORAD(180)
                        else
                            error("Unexpected direction: "..tostring(RADTODEG(angle)).." degrees ("..tostring(angle).." radians)")
                        end
                    else
                        error("Unexpected direction: "..tostring(reflector.entity.direction))
                    end
                else
                    if not reflector.entity.valid then
                        log("rods.find_in_line called and ran into a reflector with an invalid entity: "..Serialize(reflector))
                    end 
                    angle = angle + math.pi
                end
                angle = angle % (math.pi * 2)
                dx = math.sin(angle)
                dy = math.cos(angle)
                config.length = min(config.length, reflector.reflection_distance + i)
                bounces = bounces + 1
            end
            local connector = storage.connectors[entity.unit_number --[[@as int]]]
            found[i] = connector
        else
            break
        end
    end
    return found
end

function rods.shallow_copy(tabl)
    local out = {}
    for k, v in pairs(tabl) do
        out[k] = v
    end
    return out
end

---@param moderators ModeratorLike[]|table<int,VariableConverter>
---@return number
function rods.get_moderation_from_moderators(moderators)
    local value = 1.0
    for _, mod in pairs(moderators) do
        value = value * (1-mod.conversion)
    end
    return (1 - value)
end

---@param p1 Vec2
---@param p2 Vec2
---@return number
local function distance_sqr(p1, p2)
    return (p1.x - p2.x)^2+(p1.y - p2.y)^2
end

---@param p1 Vec2
---@param p2 Vec2
---@return number
local function distance(p1,p2)
    return math.sqrt((p1.x - p2.x)^2+(p1.y - p2.y)^2)
end

---@param channel SteamChannel
function rods.update_steam_channel(channel)
    if not channel.entity.valid then
        return 
    end
    local input_amount = min((channel.entity.get_fluid(1) or {amount=0}).amount / channel.prototype.input_volume, 1)
    local output_amount = min((channel.entity.get_fluid(2) or {amount=0}).amount / channel.prototype.output_volume, 1)
    local total = input_amount + output_amount
    if total == 0 then
        channel.conversion = 0
    else
        channel.conversion = (channel.max_conversion + (channel.min_conversion - channel.max_conversion) * (output_amount / total)) * input_amount
    end
end

---@param rod FuelRod
local function remove_opened_sprite(rod)
    if rod.opened_sprite then
        rod.opened_sprite.destroy()
    end
    rod.opened_sprite = nil
end

---@param reactor Reactor
function rods.update_reactor_pause_animation(reactor)
    if not reactor.opening_state then
        WARN("Reactor had no opening_state while attempting to update pause animation, unpausing reactor and continuing.")
        reactor.fission_paused = false
        for _, rod in pairs(reactor.fuel_rods) do
            remove_opened_sprite(rod) 
        end
        reactor.opening_state = nil
        return
    end
    for _, player in pairs(game.connected_players) do
        InterfaceGUI.update(player)
    end
    local action = reactor.opening_state.attempting_action
    local max_state = nil
    local min_state = nil
    for _, rod in pairs(reactor.fuel_rods) do
        rod.updated_at = game.tick
        local state = rod.opening_state
        if not state then
            rod.opening_state = 0
            state = 0
        end
        remove_opened_sprite(rod)
        if state >= 1 then
            rod.opened_sprite = rendering.draw_sprite{
                sprite="cyr-deactivated-fuel-rod-"..(30-math.floor(state)),
                surface = rod.surface,
                target = TOMP(VEC2ADD(rod.position, {0, -(15/64)})),
                x_scale = 0.5,
                y_scale = 0.5,
                render_layer = "object"
            }
        end
        if action == "close" then
            if rod.opening_pause and rod.opening_pause > 0 then
                rod.opening_pause = rod.opening_pause - 1
            else
                rod.opening_pause = nil
                local speed = 0.25 + 1.25 * (state / 29)
                rod.opening_state = max(state - speed, -3)
            end
        else
            local speed = 0.25 + 1.25 * ((29 - state) / 29)
            rod.opening_state = min(state + speed, 29)
        end
        if rod.opening_state > 2 and state < 2 then
            reactor.surface.play_sound{path="cyr-fuel-rod-open", position=TOMP(rod.position)}
        end
        max_state = MAXornil(state, max_state)
        min_state = MINornil(state, min_state)
    end
    reactor.opening_state.min_extraction_percentage = min_state or 1
    reactor.opening_state.max_extraction_percetange = (max_state and (max_state / 29)) or 1
    if action == "close" and math.floor(min_state or 0) <= 0 and math.floor(max_state or 0) <= 0 then
        reactor.surface.play_sound{path="cyr-fuel-rod-close", position=TOMP(reactor.position)}
        reactor.fission_paused = false
        for _, rod in pairs(reactor.fuel_rods) do
            remove_opened_sprite(rod)
            rod.opening_state = nil
            rod.opening_pause = nil
        end
        reactor.opening_state = nil
        return
    end
end

---@param reactor Reactor
function rods.pause_reactor_fission(reactor)
    if reactor.opening_state then
        for _, rod in pairs(reactor.fuel_rods) do
            rod.opening_pause = nil
        end
        reactor.opening_state.attempting_action = "open"
        return 
    end
    for _, rod in pairs(reactor.fuel_rods) do
        remove_opened_sprite(rod)
        rod.opening_state = math.random(-7, 1)
        pause_rod(rod)
        rod.cslow = 0
        rod.cfast = 0
        rod.fast_flux = 0
        rod.slow_flux = 0
        rod.in_fast_flux = 0
        rod.in_slow_flux = 0
    end
    reactor.fission_paused = true
    reactor.opening_state = {attempting_action = "open", min_extraction_percentage=0, max_extraction_percetange=0}
end

---@param reactor Reactor
function rods.resume_reactor_fission(reactor)
    if reactor.opening_state then
        for _, rod in pairs(reactor.fuel_rods) do
            rod.opening_pause = math.random(0, 7)
        end
        reactor.opening_state.attempting_action = "close"
        return 
    end
    for _, rod in pairs(reactor.fuel_rods) do
        remove_opened_sprite(rod)
    end
    reactor.fission_paused = false
end

---@param reactor Reactor
function rods.create_affectors(reactor)
    local function matches_reactor_filter(entity)
        local owner_reactor = storage.connectors[entity.unit_number] --[[@as Connector]].owner.reactor
        if not owner_reactor or owner_reactor ~= reactor then
            return true
        end
    end
    for _, rod in pairs(reactor.fuel_rods) do
        rod.base_fast_flux = 0
        rod.base_slow_flux = 0
        rod.base_efficiency = 1
        rod.affects = {}
        for i = 1, 4 do
            ---@type NeutronPath
            local path = {nodes={}}
            rod.neutron_paths[i] = path
            rod.affects[i] = {}
            ---@type ControlRod[]
            local visited_control_rods = {}
            ---@type ModeratorLike[]
            local visited_moderators = {}
            ---@type VariableConverter[]
            local visited_converters = {}
            local affects = rod.affects[i]
            local connectors = rods.find_in_line{source=rod.entity, angle=i * math.pi / 2, length=rod.affectable_distance, condition=matches_reactor_filter}
            for _, connector in pairs(connectors) do
                local owner = connector.owner
                if not owner.reactor or owner.reactor ~= reactor then
                    goto continue
                end
                if owner.type == "interface" then
                    goto continue
                end
                if owner.type == "fuel" then
                    table.insert(path.nodes, {type="fuel", rod=owner})
                    ---@cast owner FuelRod
                    if distance(owner.entity.position --[[@as Vec2]], rod.entity.position --[[@as Vec2]]) <= owner.affectable_distance then
                        table.insert(affects, {
                            affects=owner,
                            control_rods=visited_control_rods,
                            variable_converters = visited_converters,
                            conversion=rods.get_moderation_from_moderators(visited_moderators),
                            }--[[@as Affects]])
                        visited_control_rods = {}
                        visited_moderators = {}
                        visited_converters = {}
                    end
                elseif owner.type == "control" then
                    table.insert(path.nodes, {type="control", rod=owner})
                    ---@cast owner ControlRod
                    table.insert(visited_control_rods, owner)
                    if (owner.moderation or 0) > 0 then
                        table.insert(visited_moderators, {conversion=owner.moderation})
                    end
                elseif owner.type == "mod" then
                    table.insert(path.nodes, {type="moderator", rod=owner})
                    ---@cast owner Moderator
                    table.insert(visited_moderators, owner)
                elseif owner.type == "steam_channel" then
                    table.insert(path.nodes, {type="channel", rod=owner})
                    ---@cast owner SteamChannel
                    table.insert(visited_converters, owner)
                elseif owner.type == "source" then
                    ---@cast owner Source
                    if distance_sqr(owner.entity.position --[[@as Vec2]], rod.entity.position --[[@as Vec2]]) <= 1 then
                        rod.base_slow_flux = rod.base_slow_flux + owner.slow_flux
                        rod.base_fast_flux = rod.base_fast_flux + owner.fast_flux
                    end
                elseif owner.type == "reflector" then
                    table.insert(path.nodes, {type="reflector", rod=owner})
                end
                ::continue::
            end
        end
    end
end

---@param rod FuelRod
function rods.deactivate_fuel_rod(rod)
    rod.paused = true
    rod.hid = -1
    rod.power = 0
    rod.efficiency = 1
    rod.base_efficiency = 1
    if rod.interface and rod.interface.valid then
        rod.interface.set_heat_setting{mode="add",temperature=0}
    end
    rod.extra_ff = 0
    rod.extra_sf = 0
    rod.slow_flux = 0
    rod.fast_flux = 0
    rod.cslow = 0
    rod.cfast = 0
    rod.in_slow_flux = 0
    rod.in_fast_flux = 0
    if rod.requested then
        rod.requested = false
        if rod.reactor then
            rod.reactor.need_fuel = rod.reactor.need_fuel - 1
        end
    end
    if rod.requested_waste then
        rod.requested_waste = false
        if rod.reactor then
            rod.reactor.need_waste = rod.reactor.need_waste - 1
        end
    end
    rods.clear_circuits(rod)
end

---@param id int
---@return ReactorOwnedObject?
function rods.get_any_ReactorOwnedObject(id)
    local keys = {"rods", "interfaces", "moderators", "reflectors", "connector_rods", "steam_channels", "fluid_interfaces"}
    for _, k in pairs(keys) do
        if storage[k][id] then
            return storage[k][id]
        end
    end
    return nil
end

---@param obj ReactorOwnedObject
function rods.disable_flasher(obj)
    obj.disable_flasher = true
    if obj.flasher then
        obj.flasher.destroy()
        obj.flasher = nil
    end
end

---@param obj ReactorOwnedObject
---@param reactor Reactor?
function rods.set_reactor(obj, reactor)
    if obj.flasher then
        obj.flasher.destroy()
    end
    obj.flasher = nil
    if reactor then
        obj.reactor = reactor
    else
        obj.reactor = nil
        if not obj.entity.valid then
            return
        end
        if obj.disable_flasher then
            return
        end
        obj.flasher = rendering.draw_sprite{
            x_scale = 0.3,
            y_scale = 0.3,
            sprite = "cyr-alert-no-reactor",
            surface = obj.entity.surface,
            target = obj.entity.position,
            blink_interval = 45,
            render_layer = "entity-info-icon-above",
            only_in_alt_mode = true
        }
    end
end

---@param obj ReactorOwnedObject
function rods.on_obj_destroyed(obj)
    if obj.flasher then
        obj.flasher.destroy()
    end
    obj.flasher = nil
    obj.valid = false
end

---@param reactor Reactor
function rods.destroy_reactor(reactor)
    reactor.valid = false
    storage.reactors[reactor.id] = nil
    local function clear_reactor_from(rod)
        if rod.reactor and rod.reactor.valid then
            if rod.reactor.id ~= reactor.id then
                -- this should never happen. it has happened on this save. ???
                WAINFO("Destroying rod has revealed duplicate reactor fields. (rod.reactor.id is "..tostring(rod.reactor.id)..", reactor.id is "..tostring(reactor.id)..") Rod reactor is located at "..TOGPSTAG(rod.reactor.position).." and owning reactor is located at "..TOGPSTAG(reactor.position))
                rods.on_configuration_changed("called")
                if rod.reactor then
                    rods.destroy_reactor(rod.reactor)
                end
            end
        end
        rods.set_reactor(rod, nil)
    end
    for _, steam_channel in pairs(reactor.steam_channels or {}) do
        clear_reactor_from(steam_channel)
        if steam_channel.entity.valid then
            steam_channel.entity.remove_fluid_box_linked_connection(steam_channel.prototype.input_fluidbox_a)
            steam_channel.entity.remove_fluid_box_linked_connection(steam_channel.prototype.input_fluidbox_b)
            steam_channel.entity.remove_fluid_box_linked_connection(steam_channel.prototype.output_fluidbox_a)
            steam_channel.entity.remove_fluid_box_linked_connection(steam_channel.prototype.output_fluidbox_b)
            steam_channel.entity.disabled_by_script = true
        end
        steam_channel.conversion = 0
        steam_channel.input_parent = nil
        steam_channel.output_parent = nil
        rods.set_flasher(steam_channel, "cold", "off")
    end
    for _, fluid_interface in pairs(reactor.fluid_interfaces or {}) do
        clear_reactor_from(fluid_interface)
        fluid_interface.circuit_volume = fluid_interface.volume
        fluid_interface.linked_channels = {}
        fluid_interface.linked_channel_count = 0
        rods.set_flasher(fluid_interface, "fluid", "off")
    end
    for _, rod in pairs(reactor.fuel_rods) do
        if rod.fluidbox and rod.fluidbox.valid and rod.prototype.fluid_data then
            rod.fluidbox.remove_fluid_box_linked_connection(rod.prototype.fluid_data.fluidbox_a)
            rod.fluidbox.remove_fluid_box_linked_connection(rod.prototype.fluid_data.fluidbox_b)
        end
        rod.input_parent = nil
        rods.set_flasher(rod, "unlinked", "off")
        clear_reactor_from(rod)
        rods.deactivate_fuel_rod(rod)
    end
    for _, rod in pairs(reactor.control_rods) do
        clear_reactor_from(rod)
    end
    for _, source in pairs(reactor.sources) do
        clear_reactor_from(source)
    end
    for _, moderator in pairs(reactor.moderators) do
        clear_reactor_from(moderator)
    end
    for _, reflector in pairs(reactor.reflectors) do
        clear_reactor_from(reflector)
    end
    for _, interface in pairs(reactor.interfaces) do
        clear_reactor_from(interface)
    end
    for _, controller in pairs(reactor.controllers) do
        clear_reactor_from(controller)
    end
    for _, connector in pairs(reactor.connectors) do
        if connector.owner.reactor then
            log("While destroying a reactor, a connector had an owner that did not clear it's reactor field by itself. Connector owner type is "..tostring(connector.owner.type))
            clear_reactor_from(connector.owner)
        end
    end
    reactor.fuel_rods = {}
    reactor.control_rods = {}
    reactor.inputs = {}
    reactor.outputs = {}
    reactor.interfaces = {}
    reactor.controllers = {}
    reactor.group_controllers = false
end

---@type {[1]: string, [2]: string}[]
local _required_nonnil_fields = {
    {"hid", "number"},
    {"interpolated", "table"},
    {"idle_sound", "table"},
    {"has_minable", "boolean"},
    {"force", "userdata"},
    {"surface", "userdata"},
    {"wants_min", "number"},
    {"wants_max", "number"},
    {"type", "string"},
    {"visualization_mode", "string"},
    {"affects", "table"},
    {"neutron_paths", "table"},
    {"power", "number"},
    {"fast_coeff", "number"},
    {"slow_coeff", "number"},
    {"cslow", "number"},
    {"in_slow_flux", "number"},
    {"in_fast_flux", "number"},
    {"temperature", "number"},
    {"base_efficiency", "number"},
    {"affectable_distance", "number"},
    {"delta_flux", "number"},
    {"position", "table"},
    {"prototype", "table"},
    {"fuel_type", "string"}
}

---@type table<string, number|string>
local _required_default_values = {
    wants_min = 0,
    wants_max = 0,
    power = 0,
    temperature = 0,
    base_efficiency = 0,
    fuel_type = "item",
}

---@class (exact) HasRequiredFieldsResult
---@field valid boolean
---@field recreate boolean?
---@field refresh boolean?
---@field reason LocalisedString?

---@param rod FuelRod
---@return HasRequiredFieldsResult
function rods.has_required_fields_and_fix(rod)
    log("Checking for required fields for fuel rod "..tostring(rod.id))
    if isnil(rod.updated_at) then
        log("  setting rod.updated_at to current tick")
        rod.updated_at = game.tick
    end
    if not VALID_ENTITY(rod.entity) then
        log("--> rod.entity was invalid!")
        return {valid=false, recreate=true, reason={"nuclearcraft.migration-missing-entity"}}
    end
    if not VALID_ENTITY(rod.connector) then
        log("--> rod.connector was invalid!")
        return {valid=false, recreate=true, reason={"nuclearcraft.migration-missing-connector"}}
    end
    if not VALID_ENTITY(rod.interface) then
        log("--> rod.interface was invalid!")
        return {valid=false, recreate=true, reason={"nuclearcraft.migration-missing-interface"}}
    end
    if isnil(rod.type) then
        log("  adding rod.type = \"fuel\"")
        rod.type = "fuel"
    end
    for _, required in pairs(_required_nonnil_fields) do
        local name = required[1]
        local typ = required[2]
        if (typ == "any" and rod[name] == nil) or (typ ~= "any" and type(rod[name]) ~= typ) then
            if _required_default_values[name] then
                rod[name] = _required_default_values[name]
                log("  Adding field "..tostring(name).." with value "..tostring(rod[name]))
            else
                log("--> rod.\""..tostring(name).."\" was not of type "..tostring(typ)..", instead was "..type(rod[name])..", setting as invalid")
                return {valid=false, refresh=true, reason={"nuclearcraft.migration-missing-field", name, typ}}
            end
        end
    end
    log("--> was valid.")
    return {valid=true}
end

---@type {[1]: string, [2]: string}[]
local _required_nonnil_values_control = {
    {"beep_noise", "any"},
    {"insertion", "number"},
    {"useg", "boolean"},
    {"flat_absorption", "number"},
    {"relative_absorption", "number"},
    {"moderation", "number"},
    {"position", "table"},
    {"surface", "userdata"},
    {"prototype", "table"}
}

---@param rod ControlRod
---@return HasRequiredFieldsResult
function rods.has_required_fields_and_fix_control_rod(rod)
    log("Checking for required fields for control rod "..tostring(rod.id))
    if not VALID_ENTITY(rod.entity) then
        log("--> rod.entity was invalid!")
        return {valid=false, recreate=true, reason={"nuclearcraft.migration-missing-entity"}}
    end
    if not VALID_ENTITY(rod.connector) then
        log("--> rod.connector was invalid!")
        return {valid=false, recreate=true, reason={"nuclearcraft.migration-missing-connector"}}
    end
    if not VALID_ENTITY(rod.heat_pipe) then
        log("--> rod.heat_pipe was invalid!")
        return {valid=false, recreate=true, reason={"nuclearcraft.migration-missing-interface"}}
    end
    for _, required in pairs(_required_nonnil_values_control) do
        local name = required[1]
        local typ = required[2]
        if (typ == "any" and rod[name] == nil) or (typ ~= "any" and type(rod[name]) ~= typ) then
            log("--> rod.\""..tostring(name).."\" was not of type "..tostring(typ)..", instead was "..type(rod[name])..", setting as invalid")
            return {valid=false, refresh=true, reason={"nuclearcraft.migration-missing-field", name, typ}}
        end
    end
    log("--> was valid.")
    return {valid=true}
end

---@type {[1]: string, [2]: string}[]
local _required_nonnil_values_interface = {
    {"position", "table"},
    {"surface", "userdata"}
}
---@param interface Interface
---@return HasRequiredFieldsResult
function rods.has_required_fields_and_fix_interface(interface)
    log("Checking for required fields for interface "..tostring(interface.id))
    if not VALID_ENTITY(interface.entity) then
        log("--> interface.entity was invalid!")
        return {valid=false, recreate=true, reason={"nuclearcraft.migration-missing-entity"}}
    end
    if not VALID_ENTITY(interface.connector) then
        log("--> interface.connector was invalid!")
        return {valid=false, recreate=true, reason={"nuclearcraft.migration-missing-connector"}}
    end
    for _, required in pairs(_required_nonnil_values_interface) do
        local name = required[1]
        local typ = required[2]
        if (typ == "any" and interface[name] == nil) or (typ ~= "any" and type(interface[name]) ~= typ) then
            log("--> interface.\""..tostring(name).."\" was not of type "..tostring(typ)..", instead was "..type(interface[name])..", setting as invalid")
            return {valid=false, refresh=true, reason={"nuclearcraft.migration-missing-field", name, typ}}
        end
    end
    log("--> was valid.")
    return {valid=true}
end

---@param reactor Reactor
---@return Interface?
local function find_recreation_source(reactor)
    log("Attempting to find recreation source for reactor: "..Serialize(reactor))
    for _, interface in pairs(reactor.interfaces) do
        local problems = rods.has_required_fields_and_fix_interface(interface)
        if problems.valid or problems.refresh then
            log("  -> found recreation source, had problems: "..Serialize(problems, {name="problems"}))
            return interface
        end
    end
    log("  -> found no recreation source.")
    return nil
end

---@param entity LuaEntity
local function remove_parent_killing_obligation(entity)
    local id = script.register_on_object_destroyed(entity)
    storage.parents_to_kill[id] = nil
end

---@param obj any
local function remove_all_renderobjects(obj)
    if type(obj) ~= "table" then
        return
    end
    ---@param tbl table
    ---@param visited table<table, true>
    local function worker(tbl, visited)
        visited[tbl] = true
        for k, v in pairs(tbl) do
            if type(v) == "userdata" then
                pcall(function()
                    if v.type == "text" or v.type == "line" or v.type == "circle" or v.type == "rectangle" or v.type == "arc" or v.type == "polygon" or v.type == "sprite" or v.type == "light" or v.type == "animation" or v.type == "bitmap" then
                        v.destroy()
                    end
                end)
            end
            if type(v) == "table" and not visited[tbl] then
                worker(v, visited)
            end
        end
    end
    worker(obj, {})
end

---@class Migration.TakenItems
---@field input {name: string, amount: number}?
---@field output {name: string, amount: number}?

---@param rod ReactorOwnedObject
---@return Migration.TakenItems?
local function _take_items_from_imminent_destruction(rod)
    log("Attempting to take items to save them from destruction.")
    if not rod or rod.type ~= "fuel" then
        log("-> Couldn't save them, rod="..tostring(rod)..", rod.type="..tostring((rod or {}).type))
        return
    end
    ---@cast rod FuelRod
    local fuel = rod.fuel
    if not fuel then
        return
    end
    log("Taking items from fuel rod to save them from destruction...")
    local res = {}
    if prototypes.item[fuel.item] then
        if fuel.buffered > 0 then
            res.input = {name=fuel.item, amount=fuel.buffered}
        else
            log("  couldn't take input because there was none")
        end
    else
        log("  couldn't take input because it is not a prototype")
    end
    if prototypes.item[fuel.burnt_item] then
        if fuel.buffered_out > 0 then
            res.output = {name=fuel.burnt_item, amount=fuel.buffered_out}
        else
            log("  couldn't take output because there was none")
        end
    else
        log("  couldn't take output because it is not a prototype")
    end
    return res
end

---@param rod ReactorOwnedObject
---@param taken Migration.TakenItems?
local function _give_back_items_from(rod, taken)
    if not rod or rod.type ~= "fuel" or not taken then
        return
    end
    ---@cast rod FuelRod
    log("Attempting to give back taken items: "..Serialize(taken))
    if not rod.entity.valid then
        log("-> rod.entity was invalid, quitting")
        return
    end
    local input = taken.input
    local output = taken.output
    if not input and not output then
        log("-> nothing was defined in taken")
        return 
    end
    ---@param val {name: string, amount: number}?
    local function spill(val)
        if not val then
            log("-> called spill with nil")
            return
        end
        log("-> spilling x"..tostring(val.amount).." of "..tostring(val.name))
        rod.entity.surface.spill_item_stack{stack={name=val.name, count=val.amount} --[[@as ItemStackDefinition]], position=rod.entity.position, allow_belts = false, force=rod.entity.force}
    end
    if input then
        log("  has input, trying to give it back")
        if not Formula.fuels[input.name] then
            log("  migration removed the fuel character for "..tostring(input.name))
            INFO({"nuclearcraft.migration-removed-fuel-character", input.name, TOVEC2(rod.entity.position).x, TOVEC2(rod.entity.position).y, rod.entity.surface.name})
            spill(input)
            spill(output)
            return
        end
        log("  created fuel from memo "..tostring(input.name))
        rods.create_fuel_from_memo(rod, input.name, input.amount, (output or {amount=0}).amount)
    elseif output then
        log("  no input given, but had an output. spilling it...")
        INFO({"nuclearcraft.migration-spilled-fuel-contents", output.name, TOVEC2(rod.entity.position).x, TOVEC2(rod.entity.position).y, rod.entity.surface.name})
        spill(output)
    end
end

---@param version string?
function rods.on_configuration_changed(version)
    version = tostring(version)
    local text = "migration"
    if version == "called" then
        text = "called"
    end
    rods.setup()
    ---@type table<Reactor, {recreation_source: Interface?, position: Vec2, surface: LuaSurface}>
    local reactors_to_destroy = {}
    ---@type ({rod: FuelRod|ControlRod, entity_name: string?, taken: Migration.TakenItems?})[]
    local objects_to_recreate = {}
    ---@type ({rod: FuelRod|ControlRod, taken: Migration.TakenItems?})[]
    local objects_to_refresh = {}
    ---@type (LumpStoredRod|Interface)[]
    local lumped = {}
    for _, val in pairs(storage.rods) do
        table.insert(lumped, val)
    end
    for _, val in pairs(storage.interfaces) do
        table.insert(lumped, val)
    end
    log("on_configuration_changed: checking individual rods...")
    for _, rod in pairs(lumped) do
        local res
        if rod.type == "fuel" then
            res = rods.has_required_fields_and_fix(rod)
        elseif rod.type == "control" then
            res = rods.has_required_fields_and_fix_control_rod(rod)
        elseif rod.type == "source" then
            -- TODO
        elseif rod.type == "interface" then
            res = rods.has_required_fields_and_fix_interface(rod)
        end
        if res and not res.valid then
            log("Attempted to fix an object, got the result: "..Serialize(res)..", object was "..Serialize(rod))
            if rod.reactor then
                log("  object had a reactor, so adding it to reactors_to_destroy")
                reactors_to_destroy[rod.reactor] = {
                    recreation_source=find_recreation_source(rod.reactor),
                    position=rod.reactor.position or rod.position,
                    surface = (rod.entity.valid and rod.entity.surface) or rod.surface or game.get_surface("nauvis") --[[@as LuaSurface]]
                }
            end
            if res.recreate then
                log("  Should recreate this object.")
                table.insert(objects_to_recreate, {
                    rod=rod,
                    entity_name=(rod.entity and rod.entity.valid and rod.entity.name) or ((rod.type == "fuel" and "cyr-fuel-rod") or (rod.type == "control" and "cyr-control-rod")) or nil,
                    taken=_take_items_from_imminent_destruction(rod)
                })
            elseif res.refresh then
                log("  Should refresh this object.")
                table.insert(objects_to_refresh, {
                    rod=rod,
                    taken=_take_items_from_imminent_destruction(rod)
                })
            else
                log("  No action should be done for this object.")
            end
        end
    end
    log("on_configuration_changed: finished checking individual rods, destroying reactors")
    for reactor, _ in pairs(reactors_to_destroy) do
        log("  destroyed reactor "..Serialize(reactor))
        rods.destroy_reactor(reactor)
    end
    log("on_configuration_changed: finished destroyed reactors, recreating objects")
    for _, obj in pairs(objects_to_recreate) do
        local rod = obj.rod
        local surface = rod.surface
        local position = rod.position
        local force = rod.force
        if rod.entity and rod.entity.valid then
            surface = rod.entity.surface
            position = TOVEC2(rod.entity.position)
            force = rod.entity.force --[[@as LuaForce]]
            rod.entity.destroy()
        end
        if rod.surface and rod.surface.valid then
            surface = rod.surface
        end
        rod.affects = {}
        remove_all_renderobjects(rod)
        rods.on_destroyed({name = defines.events.on_object_destroyed, registration_number = rod.id, tick=game.tick, type=defines.target_type.entity, useful_id=0})
        if obj.entity_name and surface and position and prototypes.entity[obj.entity_name] and force then
            log("  Recreating entity after marked as invalid: "..(obj.entity_name).." "..Serialize(obj))
            local entity = surface.create_entity{position=TOMP(position), name=obj.entity_name, force=force}
            if entity then
                local id = script.register_on_object_destroyed(entity)
                local new_rod = storage.rods[id]
                if new_rod and new_rod.type == "fuel" then
                    _give_back_items_from(new_rod)
                end
            end
        else
            log("  Couldn't recreate! Missing one of obj.entity_name "..tostring(obj.entity_name).." surface "..tostring(surface).." position "..tostring(position).." entity "..tostring(prototypes.entity[obj.entity_name]).." force "..tostring(force))
        end
    end
    log("on_configuration_changed: finished recreating objects, refreshing objects")
    for _, obj in pairs(objects_to_refresh) do
        local rod = obj.rod
        log("  refreshing "..Serialize(rod))
        if rod.connector and rod.connector.valid then
            log("  removing connector entity")
            remove_parent_killing_obligation(rod.connector)
        end
        if rod.interface and rod.interface.valid then
            log("  removing interface entity")
            remove_parent_killing_obligation(rod.interface)
        end
        if rod.heat_pipe and rod.heat_pipe.valid then
            log("  removing heat_pipe entity")
            remove_parent_killing_obligation(rod.heat_pipe)
        end
        if rod.fluidbox and rod.fluidbox.valid then
            log("  removing fluidbox entity")
            remove_parent_killing_obligation(rod.fluidbox)
        end
        rod.affects = {}
        rod.neutron_paths = {}
        remove_all_renderobjects(rod)
        rods.on_destroyed({
            registration_number = rod.id,
            useful_id = 0,
            type = defines.target_type.entity,
            name = defines.events.on_object_destroyed,
            tick = game.tick
        })
        log("Refreshing an entity after marked as invalid: "..(rod.type).." "..Serialize(rod))
        rods.on_built(rod.entity, rods.add_setting_tags(rod, {}))
        _give_back_items_from(storage.rods[rod.id], obj.taken)
    end
    log("on_configuration_changed: finished refreshing objects, recreating reactors")
    for _, source in pairs(reactors_to_destroy) do
        log("  checking for recreation source to recreate reactor...")
        if source.recreation_source then
            log("  found a source, recreating")
            if not source.recreation_source.valid then
                log("  the recreation source was invalid, so checking again for refreshed source")
                source.recreation_source = storage.interfaces[source.recreation_source.id]
            end
            if source.recreation_source then
                --[[ local success = rods.create_reactor(source.recreation_source)
                if not success then
                    log("  couldn't recreate")
                    WARN({"nuclearcraft.migration-attempted-recreation-with-position", TOVEC2(source.position).x, TOVEC2(source.position).y, source.surface.name})
                end]]
                -- perhaps its best we don't recreate reactors instantly.
                INFO({"nuclearcraft.migration-recreation-available", TOVEC2(source.position).x, TOVEC2(source.position).y, source.surface.name})
            else
                log("  couldn't find a fixed source")
                INFO({"nuclearcraft.migration-destroyed-reactor-with-position", TOVEC2(source.position).x, TOVEC2(source.position).y, source.surface.name})
            end
        else
            log("  no source found.")
            INFO({"nuclearcraft.migration-destroyed-reactor-with-position", TOVEC2(source.position).x, TOVEC2(source.position).y, source.surface.name})
        end
    end
    log("on_configuration_changed: finished.")
end

---@param from FluidCircuitConsumer|ReactorFluidInterface
---@param to FluidCircuitConsumer|ReactorFluidInterface
local function after_paste_fluid_circuit(from, to)
    if to.type ~= "fluid_interface" then
        rods.set_fluid_circuit_label(to, to.fluid_circuit_id)
    end
    if to.reactor then
        rods.check_and_print_circuit_linking(to.reactor, rods.connect_fluid_circuits(to.reactor))
    end
    if from.reactor and from.reactor ~= to.reactor then
        rods.check_and_print_circuit_linking(from.reactor, rods.connect_fluid_circuits(from.reactor))
    end
end

---@param from FuelRod
---@param to Interface
---@return boolean?
function rods.on_paste_from_rod_to_interface(from, to)
    if not to.output then
        return
    end
    if not from.fuel then
        return
    end
    local was_output_item = to.output_item
    to.output_item = from.fuel.burnt_item
    return was_output_item ~= to.output_item
end

---@param from ReactorFluidInterface
---@param to SteamChannel
---@return boolean?
function rods.on_paste_from_fluid_interface_to_channel(from, to)
    local was = to.fluid_circuit_id
    to.fluid_circuit_id = from.fluid_circuit_id
    rods.set_fluid_circuit_label(to, to.fluid_circuit_id)
    after_paste_fluid_circuit(from, to)
    return to.fluid_circuit_id ~= was
end

---@param from SteamChannel
---@param to ReactorFluidInterface
---@param player LuaPlayer
---@return boolean?
function rods.on_paste_from_channel_to_fluid_interface(from, to, player)
    local should_change = to.fluid_circuit_id ~= from.fluid_circuit_id
    to.fluid_circuit_id = from.fluid_circuit_id
    if to.mode == "none" then
        if from.input_parent and not from.output_parent then
            to.mode = "output"
            FluidPortGUI.redraw_fluid_icon(to)
            player.create_local_flying_text{create_at_cursor=true, text={"nuclearcraft.copy-set-fluid-interface-mode-output"}}
            should_change = true
        elseif from.output_parent and not from.input_parent then
            to.mode = "input"
            FluidPortGUI.redraw_fluid_icon(to)
            player.create_local_flying_text{create_at_cursor=true, text={"nuclearcraft.copy-set-fluid-interface-mode-input"}}
            should_change = true
        elseif not from.input_parent and not from.output_parent then
            to.mode = "input"
            FluidPortGUI.redraw_fluid_icon(to)
            player.create_local_flying_text{create_at_cursor=true, text={"nuclearcraft.copy-set-fluid-interface-mode-input"}}
            should_change = true
        end
    end
    after_paste_fluid_circuit(from, to)
    return should_change
end

---@param from SteamChannel
---@param to SteamChannel
---@return boolean?
function rods.on_paste_from_channel_to_channel(from, to)
    local was = to.fluid_circuit_id
    to.fluid_circuit_id = from.fluid_circuit_id
    after_paste_fluid_circuit(from, to)
    return was ~= to.fluid_circuit_id
end

---@param from Interface
---@param to Interface
---@return boolean?
function rods.on_paste_interface(from, to)
    local should_change = false
    if from.output then
        should_change = should_change or (not to.output)
        if to.reactor then
            to.reactor.inputs[to.id] = nil
            to.reactor.outputs[to.id] = to
        end
        to.input = false
        to.output = true
    elseif from.input then
        should_change = should_change or (not to.input)
        if to.reactor then
            to.reactor.outputs[to.id] = nil
            to.reactor.inputs[to.id] = to
        end
        to.input = true
        to.output = false
    else
        should_change = should_change or (to.output or to.input)
        to.input = false
        to.output = false
        if to.reactor then
            to.reactor.outputs[to.id] = nil
            to.reactor.inputs[to.id] = nil
        end
    end
    if from.autoassemble and not to.autoassemble then
        should_change = true
        if to.entity.valid then
            local _ = Rods.create_reactor(to) 
        end
    end
    should_change = should_change or (to.autoassemble ~= from.autoassemble) or (to.connector ~= from.controller) or (to.group ~= from.group) or (from.update_rate ~= to.update_rate)
    to.autoassemble = from.autoassemble
    to.controller = from.controller
    to.group = from.group
    if from.update_rate then
        to.update_rate = from.update_rate
        if to.reactor and to.reactor ~= from.reactor then
            rods.set_reactor_update_rate(to.reactor, from.update_rate)
        else
            InterfaceGUI.on_update_rate_changed(to.reactor, to, from.update_rate)
        end
    end
    return should_change
end

---@param from Interface
---@param to ControlRod
---@return boolean?
function rods.on_paste_from_interface_to_control_rod(from, to)
    local should_change = from.group and (from.group ~= to.group or (not to.useg))
    if from.group then
        to.useg = true
        to.group = from.group
    end
    return should_change
end

---@param from SteamChannel
---@param to FuelRod
---@return boolean?
function rods.on_paste_from_channel_to_fuel(from, to)
    if to.fuel_type ~= "fluid" or to.fluid_circuit_id == from.fluid_circuit_id then
        return false
    end
    to.fluid_circuit_id = from.fluid_circuit_id
    after_paste_fluid_circuit(from, to)
    return true
end

---@param from FuelRod
---@param to SteamChannel
---@return boolean?
function rods.on_paste_from_fuel_to_channel(from, to)
    if from.fuel_type ~= "fluid" or to.fluid_circuit_id == from.fluid_circuit_id then
        return false
    end
    to.fluid_circuit_id = from.fluid_circuit_id
    after_paste_fluid_circuit(from, to)
    return true
end

---@param from ReactorFluidInterface
---@param to FuelRod
---@return boolean?
function rods.on_paste_from_fluid_interface_to_fuel(from, to)
    if to.type ~= "fluid" or to.fluid_circuit_id == from.fluid_circuit_id then
        return false
    end
    to.fluid_circuit_id = from.fluid_circuit_id
    after_paste_fluid_circuit(from, to)
    return true
end

---@param from FuelRod
---@param to ReactorFluidInterface
---@param player LuaPlayer
---@return boolean?
function rods.on_paste_from_fuel_to_fluid_interface(from, to, player)
    if from.fuel_type ~= "fluid" or (to.fluid_circuit_id == from.fluid_circuit_id and to.mode == "input") then
        return false
    end
    to.fluid_circuit_id = from.fluid_circuit_id
    if to.mode == "none" then
        to.mode = "input"
        FluidPortGUI.redraw_fluid_icon(to)
        player.create_local_flying_text{create_at_cursor=true, text={"nuclearcraft.copy-set-fluid-interface-mode-input"}}
    end
    after_paste_fluid_circuit(from, to)
    return true
end

---@param from FuelRod
---@param to FuelRod
---@return boolean?
function rods.on_paste_rod(from, to)
    local should_change = to.networked ~= from.networked
    if from.fuel_type == "item" and to.fuel_type == "item" then
        should_change = should_change or to.wants_fuel ~= from.wants_fuel or to.wants_min ~= from.wants_min or to.wants_max ~= from.wants_max
        to.wants_fuel = from.wants_fuel
        to.wants_min = from.wants_min
        to.wants_max = from.wants_max
    elseif from.fuel_type == "fluid" and to.fuel_type == "fluid" then
        should_change = should_change or to.fluid_circuit_id ~= from.fluid_circuit_id
        to.fluid_circuit_id = from.fluid_circuit_id
        after_paste_fluid_circuit(from, to)
    end
    local behaviour = to.entity.get_control_behavior() --[[@as LuaConstantCombinatorControlBehavior]]
    while behaviour.sections_count > 0 do
        behaviour.remove_section(1)
    end
    behaviour.add_section()
    local choose_signal_buttons = RodGUI.choose_signal_buttons
    local choose_signal_button_count = RodGUI.signal_button_count
    for i = 1, choose_signal_button_count do
        to[choose_signal_buttons[i][3]] = from[choose_signal_buttons[i][3]]
    end
    to.networked = from.networked
    return should_change
end

---@param from ControlRod
---@param to ControlRod
---@return boolean?
function rods.on_paste_control_rod(from, to)
    local should_change = to.useg ~= from.useg or to.group ~= from.group
    to.useg = from.useg
    to.group = from.group
    return should_change
end

---@param player LuaPlayer
function rods.on_paste_entity_settings(player)
    if not player.entity_copy_source then
        return
    end
    local selected = player.selected
    if not selected then
        return
    end
    local source = player.entity_copy_source
    if (rods.interface_name == source.name and rods.control_rods[selected.name]) or
        (rods.fuel_rods[source.name] and rods.interface_name == selected.name) or
        ("cyr-reactor-fluid-interface" == source.name and rods.steam_channels[selected.name]) or
        (rods.steam_channels[source.name] and "cyr-reactor-fluid-interface" == selected.name) or
        (rods.fuel_rods[source.name] and rods.steam_channels[selected.name]) or
        (rods.steam_channels[source.name] and rods.fuel_rods[selected.name]) or
        ("cyr-reactor-fluid-interface" == source.name and rods.fuel_rods[selected.name]) or
        (rods.fuel_rods[source.name] and "cyr-reactor-fluid-interface" == selected.name)
            then
        rods.on_paste(source, selected, player)
    end
end

---@param player LuaPlayer
function rods.on_copy_entity_settings(player)
end

---@param from_ent LuaEntity
---@param to_ent LuaEntity
---@param player LuaPlayer
function rods.on_paste(from_ent, to_ent, player)
    -- TODO: FIX THIS
    local from_id = script.register_on_object_destroyed(from_ent)
    local to_id = script.register_on_object_destroyed(to_ent)
    ---@type LumpStoredRod|Interface|ReactorFluidInterface|SteamChannel
    local from = storage.rods[from_id] or storage.interfaces[from_id] or storage.fluid_interfaces[from_id] or storage.steam_channels[from_id]
    ---@type LumpStoredRod|Interface|ReactorFluidInterface|SteamChannel
    local to = storage.rods[to_id] or storage.interfaces[to_id] or storage.fluid_interfaces[to_id] or storage.steam_channels[to_id]
    if not from or not to then
        return
    end
    local play_sound = nil
    if from.type == "fuel" and to.type == "interface" then
        play_sound = rods.on_paste_from_rod_to_interface(from --[[@as FuelRod]], to --[[@as Interface]])
    elseif from.type == "interface" and to.type == "control" then
        play_sound = rods.on_paste_from_interface_to_control_rod(from --[[@as Interface]], to --[[@as ControlRod]])
    elseif from.type == "interface" and to.type == "interface" then
        play_sound = rods.on_paste_interface(from --[[@as Interface]], to --[[@as Interface]])
    elseif from.type == "control" and to.type == "control" then
        play_sound = rods.on_paste_control_rod(from --[[@as ControlRod]], to --[[@as ControlRod]])
    elseif from.type == "fuel" and to.type == "fuel" then
        play_sound = rods.on_paste_rod(from --[[@as FuelRod]], to --[[@as FuelRod]])
    elseif from.type == "steam_channel" and to.type == "steam_channel" then
        play_sound = rods.on_paste_from_channel_to_channel(from, to)
    elseif from.type == "fluid_interface" and to.type == "steam_channel" then
        play_sound = rods.on_paste_from_fluid_interface_to_channel(from, to)
    elseif from.type == "steam_channel" and to.type == "fluid_interface" then
        play_sound = rods.on_paste_from_channel_to_fluid_interface(from, to, player)
    elseif from.type == "steam_channel" and to.type == "fuel" then
        play_sound = rods.on_paste_from_channel_to_fuel(from, to --[[@as FuelRod]])
    elseif from.type == "fuel" and to.type == "steam_channel" then
        play_sound = rods.on_paste_from_fuel_to_channel(from --[[@as FuelRod]], to)
    elseif from.type == "fluid_interface" and to.type == "fuel" then
        play_sound = rods.on_paste_from_fluid_interface_to_fuel(from, to --[[@as FuelRod]])
    elseif from.type == "fuel" and to.type == "fluid_interface" then
        play_sound = rods.on_paste_from_fuel_to_fluid_interface(from --[[@as FuelRod]], to, player)
    end
    if play_sound then
        player.play_sound{path="utility/entity_settings_pasted"} 
    end
end

return rods