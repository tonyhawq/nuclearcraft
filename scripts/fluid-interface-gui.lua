local fluid_port_gui = {}

fluid_port_gui.root = "nc-fluid-interface-frame"
---@type LocalisedString[]
fluid_port_gui.circuit_options = {
    {"nuclearcraft.choose-no-fluid-circuit"},
    {"nuclearcraft.labelled-fluid-circuit", "A"},
    {"nuclearcraft.labelled-fluid-circuit", "B"},
    {"nuclearcraft.labelled-fluid-circuit", "C"},
    {"nuclearcraft.labelled-fluid-circuit", "D"},
    {"nuclearcraft.labelled-fluid-circuit", "E"},
    {"nuclearcraft.labelled-fluid-circuit", "F"},
}
---@param val string?
---@return int?
function fluid_port_gui.fluid_circuit_id_to_choice_index(val)
    if not val then return nil end
    if val == "A" then
        return 2
    end
    if val == "B" then
        return 3
    end
    if val == "C" then
        return 4
    end
    if val == "D" then
        return 5
    end
    if val == "E" then
        return 6
    end
    if val == "F" then
        return 7
    end
    return nil
end
---@param port ReactorFluidInterface
function fluid_port_gui.on_object_destroyed(port)
    for _, player in pairs(game.connected_players) do
        local gui = player.gui.screen[fluid_port_gui.root]
        if not gui then
            goto continue
        end
        if not gui.tags.id then
            goto continue 
        end
        if storage.fluid_interfaces[gui.tags.id] == port then
            fluid_port_gui.close(player) 
        end
        ::continue::
    end
end

---@param event EventData.on_gui_closed
---@param player LuaPlayer
function fluid_port_gui.on_close(event, player)
    if event.entity then
        return
    end
    if not event.element or not event.element.valid or event.element.name ~= fluid_port_gui.root then
        return
    end
    fluid_port_gui.close(player)
end

---@param player LuaPlayer
---@param playsound boolean?
---@return boolean?
function fluid_port_gui.close(player, playsound)
    local gui = player.gui.screen[fluid_port_gui.root]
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
function fluid_port_gui.open(player, entity)
    if not entity or entity.name ~= "cyr-reactor-fluid-interface" then
        return
    end
    if not fluid_port_gui.close(player, false) then
        player.play_sound{path="entity-open/cyr-fuel-rod"}
    end
    local gui = player.gui.screen
    local interface = storage.fluid_interfaces[script.register_on_object_destroyed(entity)]
    if not interface then
        return 
    end
    local container = gui.add{
        type = "frame",
        name=fluid_port_gui.root,
        direction = "vertical",
        tags = {id = interface.id},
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
        name = "fluid-interface-gui-label",
        type = "label",
        style = "frame_title",
        caption = {"nuclearcraft.fluid-interface-gui-label"}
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
        name = "fluid_interface_gui_close",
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
    inside_frame.add{
        type = "label",
        name = "mode-switch-label",
        caption = {"nuclearcraft.fluid-interface-switch-label"},
        style = "semibold_label"
    } --[[@as LuaGuiElement.add_param.base]]
    local switch_flow = inside_frame.add{
        type = "flow",
        direction = "horizontal",
        name = "switch_flow",
    } --[[@as LuaGuiElement.add_param.base]]
    switch_flow.add{
        type = "switch",
        name = "fluid_interface_mode",
        allow_none_state = true,
        left_label_caption = {"nuclearcraft.fluid-input-switch-state"},
        left_label_tooltip = {"nuclearcraft.fluid-input-switch-state-tooltip"},
        right_label_caption = {"nuclearcraft.fluid-output-switch-state"},
        right_label_tooltip = {"nuclearcraft.fluid-output-switch-state-tooltip"},
    } --[[@as LuaGuiElement.add_param.base]]
    inside_frame.add{
        type = "line",
        style = "line",
    } --[[@as LuaGuiElement.add_param.base]]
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
        items = {{"nuclearcraft.fluid-circuit-no-state-set"}},
        selected_index = 1,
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
    local this_volume_flow = inside_frame.add{
        type = "flow",
        direction = "horizontal",
        name = "this_volume_flow"
    }
    local this_volume = this_volume_flow.add{
        type = "progressbar",
        style = "production_progressbar",
        name = "this_volume",
        caption = {"nuclearcraft.this-volume-caption"},
    } --[[@as LuaGuiElement.add_param.base]]
    this_volume.style.horizontally_stretchable = true
    this_volume.style.color = {1, 0.1, 0.1}
    this_volume_flow.add{
        type = "sprite-button",
        style = "tool_button_flush_fluid",
        name = "fluid_interface_flush_this_volume",
        sprite = "cyr-trash-sprite"
    }
    local circuit_volume_flow = inside_frame.add{
        type = "flow",
        direction = "horizontal",
        name = "circuit_volume_flow"
    }
    local circuit_volume = circuit_volume_flow.add{
        type = "progressbar",
        style = "production_progressbar",
        name = "circuit_volume",
        caption = {"nuclearcraft.circuit-volume-caption"},
    }
    circuit_volume.style.horizontally_stretchable = true
    circuit_volume.style.color = {1, 0.1, 0.1}
    circuit_volume_flow.add{
        type = "sprite-button",
        style = "tool_button_flush_fluid",
        name = "fluid_interface_flush_circuit_volume",
        sprite = "cyr-trash-sprite"
    }
    inside_frame.add{
        type = "empty-widget"
    }.style.vertically_stretchable = true
    player.opened = container
    if interface.mode == "none" then
        dropdown.items = {{"nuclearcraft.fluid-circuit-no-state-set"}}
        dropdown.selected_index = 1
    else
        dropdown.items = fluid_port_gui.circuit_options
        dropdown.selected_index = fluid_port_gui.fluid_circuit_id_to_choice_index(interface.fluid_circuit_id) or 1
    end
    fluid_port_gui.update(player)
end

---@param c Color
function fluid_port_gui.is_color_dark(c)
    local r, g, b = c.r or c[1] or 0, c.g or c[2] or 0, c.b or c[3] or 0
    if r > 1 or g > 1 or b > 1 then r, g, b = r / 255, g / 255, b / 255 end
    -- perceived luminance (Rec. 709)
    return (0.2126 * r + 0.7152 * g + 0.0722 * b) < 0.5
end

---@param bar LuaGuiElement
---@param fluid LuaFluidPrototype?
---@param amount number
---@param max_amount number
function fluid_port_gui.set_fluid_progressbar(bar, fluid, amount, max_amount)
    if not fluid or max_amount <= 0 then
        bar.value = 0
        bar.tooltip = {"nuclearcraft.fluid-empty"}
        return 
    end
    if fluid_port_gui.is_color_dark(fluid.base_color) then
        bar.style = "cyr_volume_progressbar_light_text"
    else
        bar.style = "cyr_volume_progressbar_dark_text"
    end
    ---@cast bar.style LuaStyle ---@diagnostic disable-line
    bar.style.horizontally_stretchable = true
    bar.style.color = fluid.base_color
    bar.value = amount / max_amount
    bar.tooltip = {"", "[fluid="..fluid.name.."] ", string.format("%.0f/%.0f", amount, max_amount)}
end

---@param channel FluidCircuitConsumer
---@param interface ReactorFluidInterface
---@return Fluid?
function fluid_port_gui.get_channel_fluid(channel, interface)
    if channel.type == "fuel" then
        if interface.mode == "output" then
            error("Attempted to get the fluid of a channel belonging to an interface that was output")
        end
        return channel.fluidbox.get_fluid(1) ---@diagnostic disable-line
    end
    ---@cast channel SteamChannel
    if not channel.entity.valid then
        return
    end
    if interface.mode == "input" then
        return channel.entity.get_fluid(1)
    end
    if interface.mode == "output" then
        return channel.entity.get_fluid(2)
    end
end

---@param player LuaPlayer
function fluid_port_gui.update(player)
    local root = player.gui.screen[fluid_port_gui.root]
    if not root then
        return
    end
    ---@cast root LuaGuiElement
    if not root or not root.tags or not root.tags.id or not storage.fluid_interfaces[root.tags.id] then
        fluid_port_gui.close(player)
        return
    end
    local interface = storage.fluid_interfaces[root.tags.id --[[@as int]]]
    if not interface.entity.valid then
        return
    end
    if interface.fluid_circuit_id and (interface.mode == "input" or interface.mode == "output") then
        root["label-flow"]["fluid-interface-gui-label"].caption = {"nuclearcraft.fluid-interface-gui-label-"..interface.mode, interface.fluid_circuit_id}
    else
        root["label-flow"]["fluid-interface-gui-label"].caption = {"entity-name."..interface.entity.name}
    end
    local status = root.flow.frame.status_flow
    if interface.reactor then
        if interface.fluid_circuit_id then
            if interface.special_flasher then
                status.status_led.sprite = "utility.status_yellow"
                status.status_label.caption = {"nuclearcraft.status-conflicting-fluid-circuit"}
                status.status_label.tooltip = {"nuclearcraft.tooltip-conflicting-fluid-circuit"}
            elseif interface.linked_channel_count > 0 then
                status.status_led.sprite = "utility.status_working"
                status.status_label.caption = {"nuclearcraft.working"}
                status.status_label.tooltip = {"nuclearcraft.tooltip-x-linked-channels", interface.linked_channel_count}
            else
                status.status_led.sprite = "utility.status_yellow"
                status.status_label.caption = {"nuclearcraft.status-no-linked-channels"}
                status.status_label.tooltip = {"nuclearcraft.tooltip-no-linked-channels"}
            end
        else
            status.status_led.sprite = "utility.status_yellow"
            status.status_label.caption = {"nuclearcraft.status-no-fluid-circuit"}
            status.status_label.tooltip = {"nuclearcraft.tooltip-no-linked-circuit-id"}
        end
    else
        status.status_led.sprite = "utility.status_inactive"
        status.status_label.caption = {"nuclearcraft.no-reactor"}
        status.status_label.tooltip = {"nuclearcraft.no-reactor-solution"}
    end
    local dropdown_status = root.flow.frame.dropdown_flow.dropdown_status
    if interface.reactor then
        if interface.fluid_circuit_id then
            if interface.special_flasher then
                dropdown_status.sprite = "utility/rail_path_not_possible"
                dropdown_status.tooltip = {"nuclearcraft.tooltip-conflicting-fluid-circuit"}
            elseif TABLE_EMPTY(interface.linked_channels) then
                dropdown_status.sprite = "utility/rail_path_not_possible"
                dropdown_status.tooltip = {"nuclearcraft.tooltip-no-linked-channels"}
            else
                dropdown_status.sprite = "utility/check_mark_green"
                dropdown_status.tooltip = {"nuclearcraft.tooltip-x-linked-channels", interface.linked_channel_count}
            end
        else
            dropdown_status.sprite = "utility/warning_icon"
            dropdown_status.tooltip = {"nuclearcraft.tooltip-no-linked-circuit-id"}
        end
    else
        if interface.fluid_circuit_id then
            dropdown_status.sprite = "utility/rail_path_not_possible"
            dropdown_status.tooltip = {"nuclearcraft.tooltip-no-linked-channels-reactor"}
        else
            dropdown_status.sprite = "utility/warning_icon"
            dropdown_status.tooltip = {"nuclearcraft.no-linked-circuit-id"}
        end
    end
    root.flow.frame.switch_flow.fluid_interface_mode.switch_state = (interface.mode == "input" and "left") or (interface.mode == "output" and "right") or "none"
    local fluid = interface.entity.get_fluid(1)
    local segment_fluid = interface.entity.get_fluid_segment_fluid(1)
    local segment_capacity = interface.entity.get_fluid_segment_capacity(1)
    if fluid then
        local fluid_prototype = prototypes.fluid[fluid.name]
        fluid_port_gui.set_fluid_progressbar(root.flow.frame.this_volume_flow.this_volume, fluid_prototype, fluid.amount, interface.volume)
        root.flow.frame.this_volume_flow.fluid_interface_flush_this_volume.enabled = true
        if TABLE_EMPTY(interface.linked_channels) or not segment_fluid then
            fluid_port_gui.set_fluid_progressbar(root.flow.frame.circuit_volume_flow.circuit_volume, nil, 0,0)
            root.flow.frame.circuit_volume_flow.fluid_interface_flush_circuit_volume.enabled = false
        else
            root.flow.frame.circuit_volume_flow.fluid_interface_flush_circuit_volume.enabled = true
            fluid_port_gui.set_fluid_progressbar(root.flow.frame.circuit_volume_flow.circuit_volume, fluid_prototype, segment_fluid.amount, segment_capacity)
        end
    else
        root.flow.frame.this_volume_flow.fluid_interface_flush_this_volume.enabled = false
        root.flow.frame.circuit_volume_flow.fluid_interface_flush_circuit_volume.enabled = false
        fluid_port_gui.set_fluid_progressbar(root.flow.frame.this_volume_flow.this_volume, nil, 0, 0)
        fluid_port_gui.set_fluid_progressbar(root.flow.frame.circuit_volume_flow.circuit_volume, nil, 0, 0)
    end
end

---@param event EventData.on_gui_click
---@param player LuaPlayer
function fluid_port_gui.player_clicked_gui(event, player)
    local root = player.gui.screen[fluid_port_gui.root]
    if not root or not root.tags or not root.tags.id then
        return
    end
    if event.element.name == "fluid_interface_gui_close" then
        fluid_port_gui.close(player)
        return
    end
    local interface = storage.fluid_interfaces[root.tags.id]
    if not interface then
        return
    end
    if event.element.name == "fluid_interface_flush_this_volume" then
        if not interface.entity.valid then
            return
        end
        interface.entity.remove_fluid(1, interface.volume)
        FluidPortGUI.update(player)
    elseif event.element.name == "fluid_interface_flush_circuit_volume" then
        if not interface.entity.valid then
            return
        end
        if TABLE_EMPTY(interface.linked_channels) then
            return
        end
        interface.entity.remove_fluid_segment_fluid(1, interface.circuit_volume + interface.volume)
        FluidPortGUI.update(player)
    end
end

---@param event EventData.on_gui_switch_state_changed
---@param player any
function fluid_port_gui.on_gui_switch_state_changed(event, player)
    local root = player.gui.screen[fluid_port_gui.root]
    if not root or not root.tags or not root.tags.id then
        return
    end
    local interface = storage.fluid_interfaces[root.tags.id]
    if not interface then
        return
    end
    if event.element.name == "fluid_interface_mode" then
        local switch_state = event.element.switch_state
        interface.mode = (switch_state == "left" and "input") or (switch_state == "right" and "output") or "none"
        FluidPortGUI.redraw_fluid_icon(interface)
        if interface.mode == "none" then
            interface.fluid_circuit_id = nil
        end
        if interface.reactor and interface.fluid_circuit_id then
            local success, reason, extra_reason = Rods.connect_fluid_circuits(interface.reactor)
            if (not success) and (reason == "multiple-input" and interface.mode == "input") or (reason == "multiple-output" and interface.mode == "output") then
                player.play_sound{path="utility/cannot_build"}
                player.create_local_flying_text{text={"nuclearcraft.connecting-circuits-failed-"..reason, interface.fluid_circuit_id}, create_at_cursor=true}
            end
            if not success and reason == "fluid_mixing" and extra_reason then
                player.play_sound{path="utility/cannot_build"}
                player.create_local_flying_text{text={"nuclearcraft.found-fluid-mixing", extra_reason.mixed_circuit}, create_at_cursor=true}
                game.print({"nuclearcraft.found-fluid-mixing", extra_reason.mixed_circuit})
            end
        end
        local dropdown = root.flow.frame.dropdown_flow.set_fluid_circuit_button    
        if interface.mode == "none" then
            dropdown.items = {{"nuclearcraft.fluid-circuit-no-state-set"}}
            dropdown.selected_index = 1
        else
            dropdown.items = fluid_port_gui.circuit_options
            dropdown.selected_index = fluid_port_gui.fluid_circuit_id_to_choice_index(interface.fluid_circuit_id) or 1
        end
        fluid_port_gui.update(player)
    end
end

---@param event EventData.on_gui_selection_state_changed
---@param player LuaPlayer
function fluid_port_gui.on_gui_selection_state_changed(event, player)
    local root = player.gui.screen[fluid_port_gui.root]
    if not root or not root.tags or not root.tags.id then
        return
    end
    local interface = storage.fluid_interfaces[root.tags.id]
    if not interface then
        return
    end
    ---@cast interface ReactorFluidInterface
    if event.element.name == "set_fluid_circuit_button" then
        if interface.mode == "none" then
            return
        end
        if event.element.selected_index <= 1 then
            interface.fluid_circuit_id = nil
            if interface.reactor then
                Rods.connect_fluid_circuits(interface.reactor)
            end
            fluid_port_gui.update(player)
            return
        end
        local value = fluid_port_gui.circuit_options[event.element.selected_index]
        if not value or not value[2] then
            event.element.selected_index = 1
            if interface.reactor then
                Rods.connect_fluid_circuits(interface.reactor)
            end
            fluid_port_gui.update(player)
            return
        end
        interface.fluid_circuit_id = tostring(value[2])
        if not interface.reactor then
            fluid_port_gui.update(player)
            return 
        end
        local success, reason, extra_reason = Rods.connect_fluid_circuits(interface.reactor)
        if (not success) and (reason == "multiple-input" and interface.mode == "input") or (reason == "multiple-output" and interface.mode == "output") then
            player.play_sound{path="utility/cannot_build"}
            player.create_local_flying_text{text={"nuclearcraft.connecting-circuits-failed-"..reason, interface.fluid_circuit_id}, create_at_cursor=true}
        end
        if not success and reason == "fluid_mixing" and extra_reason then
            player.play_sound{path="utility/cannot_build"}
            player.create_local_flying_text{text={"nuclearcraft.found-fluid-mixing", extra_reason.mixed_circuit}, create_at_cursor=true}
            game.print({"nuclearcraft.found-fluid-mixing", extra_reason.mixed_circuit})
        end
        fluid_port_gui.update(player)
    end
end

---@param interface ReactorFluidInterface
function fluid_port_gui.remove_fluid_icon(interface)
    if not interface.fluid_arrow then
        return 
    end
    interface.fluid_arrow.destroy()
    interface.fluid_arrow = nil
end

---@param interface ReactorFluidInterface
function fluid_port_gui.redraw_fluid_icon(interface)
    fluid_port_gui.remove_fluid_icon(interface)
    if not interface.entity.valid then
        return
    end
    if interface.mode == "input" or interface.mode == "output" then
        local pos = Hover.get_fluid_interface_arrow_position(interface.entity, interface.mode)
        interface.fluid_arrow = rendering.draw_sprite{
            sprite = "utility/fluid_indication_arrow",
            surface = interface.entity.surface,
            orientation = pos.orientation,
            only_in_alt_mode = true,
            target = pos.pos,
        }
    end
end

return fluid_port_gui