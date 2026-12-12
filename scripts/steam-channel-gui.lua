local channel_gui = {}

channel_gui.root = "nc-steam-channel-frame"

---@param obj SteamChannel
function channel_gui.on_object_destroyed(obj)
    for _, player in pairs(game.connected_players) do
        local gui = player.gui.screen[channel_gui.root]
        if not gui then
            goto continue
        end
        if not gui.tags.id then
            goto continue 
        end
        if storage.steam_channels[gui.tags.id] == obj then
            channel_gui.close(player) 
        end
        ::continue::
    end
end

---@param event EventData.on_gui_closed
---@param player LuaPlayer
function channel_gui.on_close(event, player)
    if event.entity then
        return
    end
    if not event.element or not event.element.valid or event.element.name ~= channel_gui.root then
        return
    end
    channel_gui.close(player)
end

---@param player LuaPlayer
---@param playsound boolean?
---@return boolean?
function channel_gui.close(player, playsound)
    local gui = player.gui.screen[channel_gui.root]
    if gui then
        gui.destroy()
        if playsound or playsound == nil then
            player.play_sound{path="entity-close/cyr-fuel-rod"}
        end
        return true
    end
end

---@param player LuaPlayer
---@param entity LuaEntity
function channel_gui.open(player, entity)
    if not entity or not Rods.steam_channels[entity.name] then
        return
    end
    if not channel_gui.close(player, false) then
        player.play_sound{path="entity-open/cyr-fuel-rod"}
    end
    local gui = player.gui.screen
    local channel = storage.steam_channels[script.register_on_object_destroyed(entity)]
    if not channel then
        return 
    end
    local container = gui.add{
        type = "frame",
        name=channel_gui.root,
        direction = "vertical",
        tags = {id = channel.id},
        style = "inset_frame_container_frame",
    } --[[@as LuaGuiElement.add_param.base]]
    container.auto_center = true
    container.style.minimal_height = 400
    container.style.minimal_width = 400
    local label_flow = container.add{
        name = "label-flow",
        type = "flow",
        direction = "horizontal",
    } --[[@as LuaGuiElement.add_param.base]]
    label_flow.style.bottom_padding = 1
    label_flow.style.horizontally_stretchable = true
    label_flow.style.horizontal_spacing = 8
    local label = label_flow.add{
        name = "steam-channel-gui-label",
        type = "label",
        style = "frame_title",
        caption = {"entity-name."..channel.entity.name}
    } --[[@as LuaGuiElement.add_param.base]]
    label.style.top_margin = -3
    label.style.bottom_padding = 3
    local widget = label_flow.add{
        type = "empty-widget",
        style = "draggable_space",
    } --[[@as LuaGuiElement.add_param.base]]
    widget.drag_target = container
    widget.style.height = 24
    widget.style.horizontally_stretchable = true
    local close_button = label_flow.add{
        name = "steam_channel_gui_close",
        type = "sprite-button",
        style = "close_button",
    } --[[@as LuaGuiElement.add_param.base]]
    close_button.style.horizontal_align = "right"
    close_button.sprite = "utility.close"
    local inside_flow = container.add{
        type = "flow",
        direction = "horizontal",
        name = "flow",
    } --[[@as LuaGuiElement.add_param.base]]
    local inside_frame = inside_flow.add{
        type = "frame",
        name = "frame",
        style = "entity_frame",
        direction = "vertical"
    } --[[@as LuaGuiElement.add_param.base]]
    local status_flow = inside_frame.add{
        type = "flow",
        direction = "horizontal",
        name = "status_flow",
    } --[[@as LuaGuiElement.add_param.base]]
    status_flow.add{
        type = "sprite",
        name = "status_led",
        sprite = "utility.status_inactive"
    } --[[@as LuaGuiElement.add_param.base]]
    status_flow.add{
        type = "label",
        name = "status_label",
        style = "label",
        caption = {"nuclearcraft.no-reactor"}
    } --[[@as LuaGuiElement.add_param.base]]
    local preview = inside_frame.add{type="frame", style = "deep_frame_in_shallow_frame"}.add{
        type = "entity-preview",
        style = "wide_entity_button"
    }
    preview.entity = channel.entity
    local temperature_bar = inside_frame.add{
        type = "progressbar",
        name = "temperature_bar",
        style = "heat_progressbar"
    }
    temperature_bar.style.horizontally_stretchable = true
    temperature_bar.tooltip = {"", {"description.minimum-temperature"}, ": ", tostring(channel.prototype.min_temperature)}
    local input_volume_flow = inside_frame.add{
        type = "flow",
        direction = "horizontal",
        name = "input_volume_flow"
    }
    local input_volume = input_volume_flow.add{
        type = "progressbar",
        style = "production_progressbar",
        name = "input_volume",
        caption = {"nuclearcraft.input-volume-caption"},
    } --[[@as LuaGuiElement.add_param.base]]
    input_volume.style.horizontally_stretchable = true
    input_volume.style.color = {1, 0.1, 0.1}
    input_volume_flow.add{
        type = "sprite-button",
        style = "tool_button_flush_fluid",
        name = "steam_channel_flush_input_volume",
        sprite = "cyr-trash-sprite"
    }
    local output_volume_flow = inside_frame.add{
        type = "flow",
        direction = "horizontal",
        name = "output_volume_flow"
    }
    local output_volume = output_volume_flow.add{
        type = "progressbar",
        style = "production_progressbar",
        name = "output_volume",
        caption = {"nuclearcraft.output-volume-caption"},
    } --[[@as LuaGuiElement.add_param.base]]
    output_volume.style.horizontally_stretchable = true
    output_volume.style.color = {1, 0.1, 0.1}
    output_volume_flow.add{
        type = "sprite-button",
        style = "tool_button_flush_fluid",
        name = "steam_channel_flush_output_volume",
        sprite = "cyr-trash-sprite"
    }
    inside_frame.add{
        type = "line"
    }
    inside_frame.add{
        type = "label",
        name = "fluid-circuit-label",
        caption = {"nuclearcraft.fluid-circuit-label"},
        style = "semibold_label"
    } --[[@as LuaGuiElement.add_param.base]]
    local dropdown_flow = inside_frame.add{
        type = "flow",
        direction = "horizontal",
        name = "dropdown_flow"
    }
    local dropdown = dropdown_flow.add{
        type = "drop-down",
        name = "set_fluid_circuit_button",
        items = FluidPortGUI.circuit_options,
        selected_index = FluidPortGUI.fluid_circuit_id_to_choice_index(channel.fluid_circuit_id) or 1,
    }
    dropdown.style.horizontally_stretchable = true
    local checkmark = dropdown_flow.add{
        type = "sprite",
        name = "dropdown_status",
        sprite = "utility/check_mark_green",
        resize_to_sprite = false
    }
    checkmark.style.minimal_height = 27
    checkmark.style.minimal_width = 27
    local circuit_input_volume_flow = inside_frame.add{
        type = "flow",
        direction = "horizontal",
        name = "circuit_input_volume_flow"
    }
    local circuit_input_volume = circuit_input_volume_flow.add{
        type = "progressbar",
        style = "production_progressbar",
        name = "circuit_input_volume",
        caption = {"nuclearcraft.circuit-input-volume-caption"},
    } --[[@as LuaGuiElement.add_param.base]]
    circuit_input_volume.style.horizontally_stretchable = true
    circuit_input_volume.style.color = {1, 0.1, 0.1}
    circuit_input_volume_flow.add{
        type = "sprite-button",
        style = "tool_button_flush_fluid",
        name = "steam_channel_flush_circuit_input_volume",
        sprite = "cyr-trash-sprite"
    }
    local circuit_output_volume_flow = inside_frame.add{
        type = "flow",
        direction = "horizontal",
        name = "circuit_output_volume_flow"
    }
    local circuit_output_volume = circuit_output_volume_flow.add{
        type = "progressbar",
        style = "production_progressbar",
        name = "circuit_output_volume",
        caption = {"nuclearcraft.circuit-output-volume-caption"},
    } --[[@as LuaGuiElement.add_param.base]]
    circuit_output_volume.style.horizontally_stretchable = true
    circuit_output_volume.style.color = {1, 0.1, 0.1}
    circuit_output_volume_flow.add{
        type = "sprite-button",
        style = "tool_button_flush_fluid",
        name = "steam_channel_flush_circuit_output_volume",
        sprite = "cyr-trash-sprite"
    }
    inside_frame.add{
        type = "line"
    }
    inside_frame.add{
        type = "label",
        name = "moderation-label",
        caption = {"nuclearcraft.steam-channel-moderation-label"},
        style = "semibold_label"
    } --[[@as LuaGuiElement.add_param.base]]
    local conversion_bar = inside_frame.add{
        type = "progressbar",
        name = "conversion_bar",
        caption = {"nuclearcraft.steam-channel-conversion-bar"},
        style = "production_progressbar"
    }
    conversion_bar.style.horizontally_stretchable = true
    conversion_bar.style.color = {237, 119, 211}
    player.opened = container
    channel_gui.update(player)
end

---@param player LuaPlayer
function channel_gui.update(player)
    local root = player.gui.screen[channel_gui.root]
    if not root then
        return
    end
    ---@cast root LuaGuiElement
    if not root or not root.tags or not root.tags.id or not storage.steam_channels[root.tags.id] then
        channel_gui.close(player)
        return
    end
    local channel = storage.steam_channels[root.tags.id --[[@as int]]]
    if not channel.entity.valid then
        return
    end
    if channel.fluid_circuit_id then
        root["label-flow"]["steam-channel-gui-label"].caption = {"", {"entity-name."..channel.entity.name}, " (", channel.fluid_circuit_id, ")"} 
    else
        root["label-flow"]["steam-channel-gui-label"].caption = {"entity-name."..channel.entity.name}
    end
    local input_volume = channel.entity.get_fluid_box_prototype(1).get_volume() ---@diagnostic disable-line
    local output_volume = channel.entity.get_fluid_box_prototype(2).get_volume() ---@diagnostic disable-line
    local proto = prototypes.entity[channel.entity.name]
    local heat_buffer = proto.heat_buffer_prototype --[[@as LuaHeatBufferPrototype]]
    local temperature = channel.entity.temperature --[[@as number]]
    root.flow.frame.temperature_bar.value = (temperature - heat_buffer.default_temperature) / (heat_buffer.max_temperature - heat_buffer.default_temperature)
    root.flow.frame.temperature_bar.caption = {"", {"description.temperature"}, ": "..string.format("%.2f", channel.entity.temperature or 0), {"si-unit-degree-celsius"}}
    local input_fluid = channel.entity.get_fluid(1)
    local output_fluid = channel.entity.get_fluid(2)
    local input_segment_fluid = channel.entity.get_fluid_segment_fluid(1)
    local input_segment_capacity = channel.entity.get_fluid_segment_capacity(1)
    local output_segment_fluid = channel.entity.get_fluid_segment_fluid(2)
    local output_segment_capacity = channel.entity.get_fluid_segment_capacity(2)
    if input_fluid then
        local fluid_prototype = prototypes.fluid[input_fluid.name]
        FluidPortGUI.set_fluid_progressbar(root.flow.frame.input_volume_flow.input_volume, fluid_prototype, input_fluid.amount, input_volume)
        root.flow.frame.input_volume_flow.steam_channel_flush_input_volume.enabled = true
        if channel.input_parent and channel.input_parent.entity.valid and input_segment_fluid then
            FluidPortGUI.set_fluid_progressbar(root.flow.frame.circuit_input_volume_flow.circuit_input_volume, fluid_prototype, input_segment_fluid.amount, input_segment_capacity)
            root.flow.frame.circuit_input_volume_flow.steam_channel_flush_circuit_input_volume.enabled = true
        else
            FluidPortGUI.set_fluid_progressbar(root.flow.frame.circuit_input_volume_flow.circuit_input_volume, nil, 0 ,0)
            root.flow.frame.circuit_input_volume_flow.steam_channel_flush_circuit_input_volume.enabled = false
        end
    else
        FluidPortGUI.set_fluid_progressbar(root.flow.frame.input_volume_flow.input_volume, nil, 0, 0)
        root.flow.frame.input_volume_flow.steam_channel_flush_input_volume.enabled = false
        FluidPortGUI.set_fluid_progressbar(root.flow.frame.circuit_input_volume_flow.circuit_input_volume, nil, 0 ,0)
        root.flow.frame.circuit_input_volume_flow.steam_channel_flush_circuit_input_volume.enabled = false
    end
    if output_fluid then
        local fluid_prototype = prototypes.fluid[output_fluid.name]
        FluidPortGUI.set_fluid_progressbar(root.flow.frame.output_volume_flow.output_volume, fluid_prototype, output_fluid.amount, input_volume)
        root.flow.frame.output_volume_flow.steam_channel_flush_output_volume.enabled = true
        if channel.output_parent and channel.output_parent.entity.valid and output_segment_fluid then
            FluidPortGUI.set_fluid_progressbar(root.flow.frame.circuit_output_volume_flow.circuit_output_volume, fluid_prototype, output_segment_fluid.amount, output_segment_capacity)
            root.flow.frame.circuit_output_volume_flow.steam_channel_flush_circuit_output_volume.enabled = true
        else
            FluidPortGUI.set_fluid_progressbar(root.flow.frame.circuit_output_volume_flow.circuit_output_volume, nil, 0 ,0)
            root.flow.frame.circuit_output_volume_flow.steam_channel_flush_circuit_output_volume.enabled = false
        end
    else
        FluidPortGUI.set_fluid_progressbar(root.flow.frame.output_volume_flow.output_volume, nil, 0, 0)
        root.flow.frame.output_volume_flow.steam_channel_flush_output_volume.enabled = false
        FluidPortGUI.set_fluid_progressbar(root.flow.frame.circuit_output_volume_flow.circuit_output_volume, nil, 0 ,0)
        root.flow.frame.circuit_output_volume_flow.steam_channel_flush_circuit_output_volume.enabled = false
    end
    root.flow.frame.conversion_bar.value = channel.conversion / channel.max_conversion
    root.flow.frame.conversion_bar.caption = {"nuclearcraft.steam-channel-conversion-bar", string.format("%.2f", channel.conversion * 100)}
    local status = root.flow.frame.status_flow
    local dropdown_status = root.flow.frame.dropdown_flow.dropdown_status
    if channel.reactor then
        if channel.fluid_circuit_id then
            if channel.input_parent and channel.output_parent then
                dropdown_status.sprite = "utility/check_mark_green"
                dropdown_status.tooltip = {"nuclearcraft.linked"}
            elseif not channel.input_parent and not channel.output_parent then
                dropdown_status.sprite = "utility/rail_path_not_possible"
                dropdown_status.tooltip = {"nuclearcraft.tooltip-no-linked-fluid-interfaces"}
            else
                dropdown_status.sprite = "utility/warning_icon"
                dropdown_status.tooltip = {"nuclearcraft.tooltip-no-linked-fluid-interfaces-"..((channel.input_parent and "output") or (channel.output_parent and "input"))}
            end
        else
            dropdown_status.sprite = "utility/warning_icon"
            dropdown_status.tooltip = {"nuclearcraft.no-linked-circuit-id"}
        end
    else
        if channel.fluid_circuit_id then
            dropdown_status.sprite = "utility/rail_path_not_possible"
            dropdown_status.tooltip = {"nuclearcraft.tooltip-no-linked-channels-reactor"}
        else
            dropdown_status.sprite = "utility/warning_icon"
            dropdown_status.tooltip = {"nuclearcraft.no-linked-circuit-id"}
        end
    end
    if channel.reactor then
        if channel.fluid_circuit_id then
            if channel.input_parent and channel.output_parent then
                if temperature < (proto.heat_energy_source_prototype or {min_working_temperature=0}).min_working_temperature then
                    status.status_led.sprite = "utility.status_yellow"
                    status.status_label.caption = {"entity-status.low-temperature"}
                else
                    status.status_led.sprite = "utility.status_working"
                    status.status_label.caption = {"nuclearcraft.working"}
                    status.status_label.tooltip = nil
                end
            elseif not channel.input_parent and not channel.output_parent then
                status.status_led.sprite = "utility.status_yellow"
                status.status_label.caption = {"nuclearcraft.status-no-circuit-parents"}
                status.status_label.tooltip = nil
            else
                local missing_parent = ((not channel.input_parent) and "input") or ((not channel.output_parent) and "output") or "input"
                status.status_led.sprite = "utility.status_yellow"
                status.status_label.caption = {"nuclearcraft.status-channel-missing-"..missing_parent}
                status.status_label.tooltip = nil
            end
        else
            status.status_led.sprite = "utility.status_not_working"
            status.status_label.caption = {"nuclearcraft.status-no-fluid-circuit"}
            status.status_label.tooltip = {"nuclearcraft.no-linked-circuit-id"}
        end
        if channel.entity.valid and channel.entity.disabled_by_script then
            status.status_led.sprite = "utility.status_not_working"
            status.status_label.caption = {"nuclearcraft.status-steam-channel-range-exceeded"}
            status.status_label.tooltip = {"nuclearcraft.tooltip-steam-channel-range-exceeded", channel.prototype.range}
        end
    else
        status.status_led.sprite = "utility.status_inactive"
        status.status_label.caption = {"nuclearcraft.no-reactor"}
        status.status_label.tooltip = {"nuclearcraft.no-reactor-solution"}
    end
end

---@param event EventData.on_gui_click
---@param player LuaPlayer
function channel_gui.player_clicked_gui(event, player)
    local root = player.gui.screen[channel_gui.root]
    if not root or not root.tags or not root.tags.id then
        return
    end
    if event.element.name == "steam_channel_gui_close" then
        channel_gui.close(player)
        return
    end
    local channel = storage.steam_channels[root.tags.id]
    if not channel then
        return
    end
    if event.element.name == "steam_channel_flush_input_volume" then
        if not channel.entity.valid then
            return
        end
        channel.entity.remove_fluid(1, 999999)
        channel_gui.update(player)
    elseif event.element.name == "steam_channel_flush_circuit_input_volume" then
        if not channel.entity.valid then
            return
        end
        if not channel.input_parent then
            return
        end
        channel.entity.remove_fluid_segment_fluid(1, channel.input_parent.circuit_volume + channel.input_parent.volume)
        channel_gui.update(player)
    elseif event.element.name == "steam_channel_flush_output_volume" then
        if not channel.entity.valid then
            return
        end
        channel.entity.remove_fluid(2, 999999)
        channel_gui.update(player)
    elseif event.element.name == "steam_channel_flush_circuit_output_volume" then
        if not channel.entity.valid then
            return
        end
        if not channel.output_parent then
            return
        end
        channel.entity.remove_fluid_segment_fluid(2, channel.output_parent.circuit_volume + channel.output_parent.volume)
        channel_gui.update(player)
    end
end

---@param channel SteamChannel
---@param index 1|2
---@return LuaFluidBoxPrototype
local function get_fluidbox_indexed(channel, index)
    if not channel.entity.valid then
        error("entity was invalid")
    end
    local proto = channel.entity.get_fluid_box_prototype(index)
    if not proto then
        error("no fluidbox") 
    end
    if type(proto) == "table" then
        return ({next(proto)})[2] --[[@as LuaFluidBoxPrototype]]
    end
    return proto --[[@as LuaFluidBoxPrototype]]
end

---@param channel FluidCircuitConsumer
---@return LuaFluidBoxPrototype
function channel_gui.get_input_fluidbox(channel)
    if channel.type == "fuel" then
        ---@cast channel FuelRod
        if not channel.fluidbox or not channel.fluidbox.valid then
            error("entity was invalid")
        end
        local proto = channel.fluidbox.get_fluid_box_prototype(1)
        if not proto then
            error("no fluidbox") 
        end
        if type(proto) == "table" then
            return ({next(proto)})[2] --[[@as LuaFluidBoxPrototype]]
        end
        return proto --[[@as LuaFluidBoxPrototype]]
    end
    ---@cast channel SteamChannel
    return get_fluidbox_indexed(channel, 1)
end

---@param channel FluidCircuitConsumer
---@return LuaFluidBoxPrototype
function channel_gui.get_output_fluidbox(channel)
    if channel.type == "fuel" then
        error("Cannot get output fluidbox of fuel rod, fuel rods have no output fluidbox.")
    end
    ---@cast channel SteamChannel
    return get_fluidbox_indexed(channel, 2)
end

---@param player LuaPlayer
---@param success boolean
---@param reason string
---@param extra_reason {mixed_circuit: string}?
local function check_connect(player, success, reason, extra_reason)
    if not success and reason == "fluid_mixing" and extra_reason then
        player.play_sound{path="utility/cannot_build"}
        player.create_local_flying_text{text={"nuclearcraft.found-fluid-mixing", extra_reason.mixed_circuit}, create_at_cursor=true}
        game.print({"nuclearcraft.found-fluid-mixing", extra_reason.mixed_circuit})
    end
end

local circuit_to_color_table = {
    A = {245, 66, 66},
    B = {57, 234, 237},
    C = {63, 209, 85},
    D = {218, 165, 32},
    E = {162, 50, 166},
    F = {50, 135, 166}
}

---@param circuit string?
---@return Color?
function channel_gui.circuit_to_color(circuit)
    if not circuit then return nil end
    return circuit_to_color_table[circuit]
end

---@param event EventData.on_gui_selection_state_changed
---@param player LuaPlayer
function channel_gui.on_gui_selection_state_changed(event, player)
    local root = player.gui.screen[channel_gui.root]
    if not root or not root.tags or not root.tags.id then
        return
    end
    local channel = storage.steam_channels[root.tags.id]
    if not channel then
        return
    end
    if event.element.name == "set_fluid_circuit_button" then
        if event.element.selected_index <= 1 then
            channel.fluid_circuit_id = nil
            Rods.set_fluid_circuit_label(channel, nil)
            if channel.reactor then
                local success, reason, extra_reason = Rods.connect_fluid_circuits(channel.reactor)
                check_connect(player, success, reason, extra_reason)
            end
            channel_gui.update(player)
            return
        end
        local value = FluidPortGUI.circuit_options[event.element.selected_index]
        if not value or not value[2] then
            event.element.selected_index = 1
            if channel.reactor then
                local success, reason, extra_reason = Rods.connect_fluid_circuits(channel.reactor)
                check_connect(player, success, reason, extra_reason)
            end
            channel_gui.update(player)
            return
        end
        channel.fluid_circuit_id = tostring(value[2])
        Rods.set_fluid_circuit_label(channel, channel.fluid_circuit_id)
        if not channel.reactor then
            channel_gui.update(player)
            return 
        end
        local success, reason, extra_reason = Rods.connect_fluid_circuits(channel.reactor)
        check_connect(player, success, reason, extra_reason)
        channel_gui.update(player)
    end
end

return channel_gui