local rod_gui = {}

rod_gui.root = "nc-fuel-rod-frame"
rod_gui.bar_width = 300
rod_gui.bar_min_legible_width = 50
rod_gui.bar_min_width = 20

---@type table<int, [string, LocalisedString, string]>
rod_gui.choose_signal_buttons = {
    {"choose_signal_temperature", {"nuclearcraft.tooltip-temperature"}, "tsig"},
    {"choose_signal_power", {"nuclearcraft.tooltip-power"}, "psig"},
    {"choose_signal_efficiency", {"nuclearcraft.tooltip-efficiency"}, "esig"},
    {"choose_signal_fuel", {"nuclearcraft.tooltip-fuel"}, "fsig"},
    {"choose_signal_slow_flux", {"nuclearcraft.tooltip-slow"}, "sfsig"},
    {"choose_signal_fast_flux", {"nuclearcraft.tooltip-fast"}, "ffsig"},
    {"choose_signal_delta_flux", {"nuclearcraft.tooltip-delta"}, "dfsig"},
}

---@param root LuaGuiElement
---@return int
local function root_tags_id(root)
    return root.tags.id --[[@as int]]
end

rod_gui.signal_button_count = #rod_gui.choose_signal_buttons

---@param a number
---@param b number
---@param t number
---@return number
local function lerp(a, b, t)
	return a + (b - a) * t
end

---@param rod FuelRod
---@param name string
---@param val number
local function fake_value_for(rod, name, val)
    local cache_time = storage.interpolation_tick
    local now = game.tick
    local interp = rod.interpolated[name]
    if not interp then
        interp = {old_val=val,new_val=val,old_tick=now,new_tick=now,cache_val=0,cache_time=cache_time-1 --[[@as int]]} --[[@as Interpolation]]
        rod.interpolated[name] = interp
    end
    if interp.cache_time == cache_time then
        return interp.cache_val
    end
    interp.cache_time = cache_time

    if rod.updated_at ~= interp.new_tick then
        interp.old_val = interp.new_val
        interp.old_tick = interp.new_tick
        interp.new_val = val
        interp.new_tick = rod.updated_at
    end
    local duration = interp.new_tick - interp.old_tick
    local progress = now - interp.new_tick
    local t = duration > 0 and math.min(progress / duration, 1) or 1
    interp.cache_val = lerp(interp.old_val, interp.new_val, t)
    return interp.cache_val
end

---@param rod LumpStoredRod
function rod_gui.on_object_destroyed(rod)
    for _, player in pairs(game.connected_players) do
        local gui = player.gui.screen[rod_gui.root]
        if not gui then
            goto continue
        end
        if not gui.tags.id then
            goto continue 
        end
        if storage.rods[gui.tags.id] == rod then
            rod_gui.close(player) 
        end
        ::continue::
    end
end

---@param event EventData.on_gui_closed
---@param player LuaPlayer
function rod_gui.on_close(event, player)
    if event.entity then
        return
    end
    if not event.element or not event.element.valid or event.element.name ~= rod_gui.root then
        return
    end
    rod_gui.close(player)
end

---@param player LuaPlayer
---@param playsound boolean?
---@return boolean?
function rod_gui.close(player, playsound)
    local gui = player.gui.screen[rod_gui.root]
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
function rod_gui.open(player, entity)
    if not entity or not Rods.fuel_rods[entity.name] then
        return
    end
    if not rod_gui.close(player, false) then
        player.play_sound{path="entity-open/cyr-fuel-rod"}
    end
    local gui = player.gui.screen
    local rod = storage.rods[script.register_on_object_destroyed(entity)]
    if rod.type ~= "fuel" then
        return
    end
    local container = gui.add{
        type = "frame",
        name=rod_gui.root,
        direction = "vertical",
        tags = {id = rod.id},
        style = "inset_frame_container_frame",
    } --[[@as LuaGuiElement.add_param.base]]
    container.auto_center = true
    local label_flow = container.add{
        name = "label-flow",
        type = "flow",
        direction = "horizontal",
    } --[[@as LuaGuiElement.add_param.base]]
    label_flow.style.bottom_padding = 1
    label_flow.style.horizontally_stretchable = true
    label_flow.style.horizontal_spacing = 8
    local label = label_flow.add{
        name = "fuel-rod-gui-label",
        type = "label",
        style = "frame_title",
        caption = {"nuclearcraft.fuel-rod-gui-label"}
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
        name = "fuel_rod_gui_close",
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
    local circuit_frame = inside_flow.add{
        type = "frame",
        name = "circuit_frame",
        style = "entity_frame",
        direction = "vertical",
    } --[[@as LuaGuiElement.add_param.base]]
    local circuit_status_flow = circuit_frame.add{
        type = "flow",
        direction = "horizontal",
        name = "status_flow",
    } --[[@as LuaGuiElement.add_param.base]]
    circuit_status_flow.add{
        type = "sprite",
        name = "status_led",
        sprite = "utility.status_inactive"
    } --[[@as LuaGuiElement.add_param.base]]
    circuit_status_flow.add{
        type = "label",
        name = "status_label",
        style = "label",
        caption = {"nuclearcraft.circuit-network-disabled"}
    } --[[@as LuaGuiElement.add_param.base]]
    circuit_frame.add{
        type = "label",
        name = "circuit_network_label",
        style = "subheader_caption_label",
        caption = {"nuclearcraft.enable-circuit-network"},
    } --[[@as LuaGuiElement.add_param.base]]
    circuit_frame.add{
        type = "switch",
        name = "rod_gui_circuit_network_switch",
        switch_state = "left",
        left_label_caption = {"gui.off"},
        right_label_caption = {"gui.on"},
    } --[[@as LuaGuiElement.add_param.base]]
    circuit_frame.add{
        type = "line",
        style = "line",
    } --[[@as LuaGuiElement.add_param.base]]
    circuit_frame.add{
        type = "label",
        style = "subheader_caption_label",
        caption = {"nuclearcraft.select-circuits"}
    } --[[@as LuaGuiElement.add_param.base]]
    local slot_frame = circuit_frame.add{
        type = "frame",
        name = "slot_frame",
        style = "subheader_frame",
        direction = "vertical"
    } --[[@as LuaGuiElement.add_param.base]]
    slot_frame.style.height = 90
    local slot_flow = slot_frame.add{
        type = "flow",
        name = "slot_flow",
        direction = "horizontal",
    } --[[@as LuaGuiElement.add_param.base]]
    slot_flow.style.horizontal_spacing = 1
    local spacer = slot_flow.add{
        type = "empty-widget",
    } --[[@as LuaGuiElement.add_param.base]]
    spacer.style.horizontally_stretchable = true
    spacer.style.natural_width = 0
    for i = 1, rod_gui.signal_button_count do
        local button = slot_flow.add{
            type = "choose-elem-button",
            style = "slot_button",
            elem_type = "signal",
            name = rod_gui.choose_signal_buttons[i][1],
            tooltip = rod_gui.choose_signal_buttons[i][2],
            
        } --[[@as LuaGuiElement.add_param.base]]
        button.elem_value = rod[rod_gui.choose_signal_buttons[i][3]] --[[@as SignalID]]
        local info = slot_flow.add{
            type = "sprite",
            sprite = "info",
            name = rod_gui.choose_signal_buttons[i][1].."-info",
            tooltip = rod_gui.choose_signal_buttons[i][2]
        } --[[@as LuaGuiElement.add_param.base]]
    end
    local spacer2 = slot_flow.add{
        type = "empty-widget",
    } --[[@as LuaGuiElement.add_param.base]]
    spacer2.style.horizontally_stretchable = true
    spacer2.style.natural_width = 0
    slot_frame.add{
        type = "line",
        style = "line"
    } --[[@as LuaGuiElement.add_param.base]]
    local circuit_confirm = slot_frame.add{
        type = "button",
        name = "reset_circuit_filters",
        style = "red_button",
        caption = {"nuclearcraft.reset-circuits"}
    } --[[@as LuaGuiElement.add_param.base]]
    circuit_confirm.style.horizontally_stretchable = true
    local status_flow = inside_frame.add{
        type = "flow",
        direction = "horizontal",
        name = "status_flow",
    } --[[@as LuaGuiElement.add_param.base]]
    status_flow.style.horizontally_stretchable = true
    status_flow.add{
        type = "sprite",
        name = "status_led",
        sprite = "utility.status_inactive"
    } --[[@as LuaGuiElement.add_param.base]]
    status_flow.add{
        type = "label",
        name = "status_label",
        style = "label",
        caption = {"nuclearcraft.no-reactor"},
        tooltip = {"nuclearcraft.no-reactor-solution"}
    } --[[@as LuaGuiElement.add_param.base]]
    if rod.fuel_type == "item" then
        local fuel_flow = inside_frame.add{
            type = "flow",
            direction = "horizontal",
            name = "fuel",
        } --[[@as LuaGuiElement.add_param.base]]
        local choose_button = fuel_flow.add{
            name = "fuel_selection",
            type = "choose-elem-button",
            style = "slot_button",
            elem_type = "item"
        } --[[@as LuaGuiElement.add_param.base]]
        local burning_fuel = fuel_flow.add{
            name = "burning_fuel",
            type = "sprite-button",
            sprite = "item.uranium-fuel-cell",
            style = "inventory_slot",
        } --[[@as LuaGuiElement.add_param.base]]
        burning_fuel.enabled = true
        burning_fuel.number = 0
        local fuel_remaining = fuel_flow.add{
            type = "progressbar",
            style = "production_progressbar",
            name = "fuel_remaining",
            caption = {"nuclearcraft.fuel-remaining"},
        } --[[@as LuaGuiElement.add_param.base]]
        fuel_remaining.style.horizontally_stretchable = true
        fuel_remaining.style.color = {1, 0.1, 0.1}
        local burnt_fuel = fuel_flow.add{
            name = "burnt_fuel",
            type = "sprite-button",
            sprite = "item.depleted-uranium-fuel-cell",
            style = "inventory_slot"
        } --[[@as LuaGuiElement.add_param.base]]
        burnt_fuel.number = 0
        burnt_fuel.enabled = true
        local min_slider_flow = inside_frame.add{
            type = "flow",
            direction = "horizontal",
            name = "minimum_slider_flow",
        } --[[@as LuaGuiElement.add_param.base]]
        local max_slider_flow = inside_frame.add{
            type = "flow",
            direction = "horizontal",
            name = "maximum_slider_flow",
        } --[[@as LuaGuiElement.add_param.base]]
        container.flow.frame["minimum_slider_flow"].tags = {value = storage.rods[container.tags.id --[[@as int]]].wants_min or 0}
        container.flow.frame["maximum_slider_flow"].tags = {value = storage.rods[container.tags.id --[[@as int]]].wants_max or 0}
        rod_gui.create_slider_flow("min", container, 0, 5, container.flow.frame.maximum_slider_flow.tags.value --[[@as number]])
        rod_gui.create_slider_flow("max", container, container.flow.frame.minimum_slider_flow.tags.value --[[@as number]], math.max(container.flow.frame.minimum_slider_flow.tags.value + 2 --[[@as number]], 5), container.flow.frame.minimum_slider_flow.tags.value --[[@as number]])
        rod_gui.update_slider_textboxes(container)
    elseif rod.fuel_type == "fluid" then
        local fluid_flow = inside_frame.add{
            type = "flow",
            direction = "vertical",
            name = "fluid_flow"
        }
        local dropdown_flow = fluid_flow.add{
            type = "flow",
            direction = "horizontal",
            name = "dropdown_flow"
        }
        local dropdown = dropdown_flow.add{
            type = "drop-down",
            name = "set_fluid_circuit_button",
            items = FluidPortGUI.circuit_options,
            selected_index = FluidPortGUI.fluid_circuit_id_to_choice_index(rod.fluid_circuit_id) or 1,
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
        local this_volume_flow = fluid_flow.add{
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
        local circuit_volume_flow = fluid_flow.add{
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
        local fuel_remaining = fluid_flow.add{
            type = "progressbar",
            style = "production_progressbar",
            name = "fuel_remaining",
            caption = {"nuclearcraft.fuel-remaining"},
        } --[[@as LuaGuiElement.add_param.base]]
        fuel_remaining.style.horizontally_stretchable = true
        fuel_remaining.style.color = {1, 0.1, 0.1}
    end
    inside_frame.add{
        type = "line",
        style = "line",
    } --[[@as LuaGuiElement.add_param.base]]
    local cross_section_header_flow = inside_frame.add{
        type = "flow",
        direction = "horizontal",
        name = "cross_section_header_flow"
    }
    cross_section_header_flow.add{
        type = "label",
        style = "subheader_caption_label",
        caption = {"nuclearcraft.cross-section-modifier-label"}
    }
    cross_section_header_flow.add{
        type = "empty-widget"
    }.style.horizontally_stretchable = true
    cross_section_header_flow.add{
        type = "label",
        name = "total_cross_section",
        tooltip = {"nuclearcraft.total-cross-section-tooltip"},
        caption = {"nuclearcraft.total-cross-section-values", string.format("%.0f", rod.fast_coeff * 100), string.format("%.0f", rod.slow_coeff)}
    }.style.horizontal_align = "right"
    if rod.fuel_type == "item" then
        local cross_section_modifier_flow = inside_frame.add{
            type = "flow",
            direction = "horizontal",
            name = "cross_section_modifier_flow"
        }
        cross_section_modifier_flow.style.vertical_align = "center"
        local csms = cross_section_modifier_flow.add{
            type = "slider",
            maximum_value = rod.prototype.maximum_cross_section_modifier,
            minimum_value = rod.prototype.minimum_cross_section_modifier,
            name = "cross_section_modifier_slider"
        }
        csms.style.horizontally_stretchable = true
        csms.slider_value = rod.flux_coeff_modifier
        local csmt = cross_section_modifier_flow.add{
            type = "textfield",
            style = "slider_value_textfield",
            name = "cross_section_modifier_textbox"
        }
        csmt.style.horizontal_align = "right"
        csmt.text = tostring(rod.flux_coeff_modifier)
    end
    inside_frame.add{
        type = "line",
        style = "line",
    } --[[@as LuaGuiElement.add_param.base]]
    local power = inside_frame.add{
        type = "progressbar",
        name = "power",
        style = "production_progressbar",
        caption = {"nuclearcraft.power-production"}
    } --[[@as LuaGuiElement.add_param.base]]
    local fuel_burnup = inside_frame.add{
        type = "progressbar",
        name = "burnup",
        style = "production_progressbar",
        caption = {"nuclearcraft.burnup-rate"}
    } --[[@as LuaGuiElement.add_param.base]]
    local temp = inside_frame.add{
        type = "progressbar",
        name = "temperature",
        style = "production_progressbar",
        caption = {"nuclearcraft.temperature"}
    } --[[@as LuaGuiElement.add_param.base]]
    temp.style.horizontally_stretchable = true
    power.style.horizontally_stretchable = true
    fuel_burnup.style.horizontally_stretchable = true
    inside_frame.add{
        type = "line",
        style = "line",
    } --[[@as LuaGuiElement.add_param.base]]
    local flux_output_label_flow = inside_frame.add{
        type = "flow",
        direction = "horizontal",
        name = "flux_output_label_flow"
    } --[[@as LuaGuiElement.add_param]]
    flux_output_label_flow.add{
        type = "label",
        name = "flux-output-label",
        style = "subheader_caption_label",
        caption = {"nuclearcraft.flux-output"},
    } --[[@as LuaGuiElement.add_param.base]]
    flux_output_label_flow.add{
        type = "empty-widget"
    } --[[@as LuaGuiElement.add_param]].style.horizontally_stretchable = true
    flux_output_label_flow.add{
        type = "label",
        name = "flux_wasteage_label",
        caption = {"nuclearcraft.flux-wasteage-label", "0"},
        tooltip = {"nuclearcraft.flux-wasteage-tooltip"}
    }
    local out_frame = inside_frame.add{
        type = "flow",
        direction = "vertical",
        name = "flux_output",
    } --[[@as LuaGuiElement.add_param.base]]
    out_frame.style.vertical_spacing = 0
    local out_total = out_frame.add{
        type = "progressbar",
        name = "total_flux",
        style = "production_progressbar",
        caption = {"nuclearcraft.number-unit", 0, "η"}
    } --[[@as LuaGuiElement.add_param.base]]
    out_total.style.width = rod_gui.bar_width
    local out_fast_slow_frame = out_frame.add{
        type = "flow",
        direction = "horizontal",
        name = "fast_slow",
    } --[[@as LuaGuiElement.add_param.base]]
    out_fast_slow_frame.style.horizontal_spacing = 0
    local fast_out = out_fast_slow_frame.add{
        name = "fast",
        type = "progressbar",
        style = "production_progressbar",
        caption = "0%",
    } --[[@as LuaGuiElement.add_param.base]]
    fast_out.style.font = "default-bold"
    fast_out.tooltip = {"nuclearcraft.fast-flux"}
    local slow_out = out_fast_slow_frame.add{
        name = "slow",
        type = "progressbar",
        style = "production_progressbar",
        caption = "0%",
    } --[[@as LuaGuiElement.add_param.base]]
    slow_out.style.font = "default-bold"
    slow_out.tooltip = {"nuclearcraft.slow-flux"}
    inside_frame.add{
        type = "line",
        style = "line",
    } --[[@as LuaGuiElement.add_param.base]]
    inside_frame.add{
        type = "label",
        name = "flux-input-label",
        style = "subheader_caption_label",
        caption = {"nuclearcraft.flux-input"},
    } --[[@as LuaGuiElement.add_param.base]]
    local in_frame = inside_frame.add{
        type = "flow",
        direction = "vertical",
        name = "flux_input",
    } --[[@as LuaGuiElement.add_param.base]]
    in_frame.style.vertical_spacing = 0
    local in_total = in_frame.add{
        type = "progressbar",
        name = "total_flux",
        style = "production_progressbar",
        caption = {"nuclearcraft.number-unit", 0, "η"}
    } --[[@as LuaGuiElement.add_param.base]]
    in_total.style.width = rod_gui.bar_width
    local in_fast_slow_frame = in_frame.add{
        type = "flow",
        direction = "horizontal",
        name = "fast_slow",
    } --[[@as LuaGuiElement.add_param.base]]
    in_fast_slow_frame.style.horizontal_spacing = 0
    local fast_in = in_fast_slow_frame.add{
        name = "fast",
        type = "progressbar",
        style = "production_progressbar",
        caption = "0%",
    } --[[@as LuaGuiElement.add_param.base]]
    fast_in.style.font = "default-bold"
    fast_in.tooltip = {"nuclearcraft.fast-flux"}
    local slow_in = in_fast_slow_frame.add{
        name = "slow",
        type = "progressbar",
        style = "production_progressbar",
        caption = "0%",
    } --[[@as LuaGuiElement.add_param.base]]
    slow_in.style.font = "default-bold"
    slow_in.tooltip = {"nuclearcraft.slow-flux"}
    inside_frame.add{
        type = "line",
        style = "line",
    } --[[@as LuaGuiElement.add_param.base]]
    inside_frame.add{
        type = "label",
        name = "efficiency-label",
        style = "subheader_caption_label",
        caption = {"nuclearcraft.efficiency"},
    } --[[@as LuaGuiElement.add_param.base]]
    local efficiency = inside_frame.add{
        name = "efficiency",
        type = "progressbar",
        style = "production_progressbar",
        caption = {"nuclearcraft.efficiency"},
    } --[[@as LuaGuiElement.add_param.base]]
    inside_frame.add{
        type = "label",
        name = "penalty-label",
        style = "subheader_caption_label",
        caption = {"nuclearcraft.efficiency-penalty"},
    } --[[@as LuaGuiElement.add_param.base]]
    local penalty = inside_frame.add{
        name = "efficiency_penalty",
        type = "progressbar",
        style = "production_progressbar",
        caption = {"nuclearcraft.efficiency-penalty"},
    } --[[@as LuaGuiElement.add_param.base]]
    efficiency.style.horizontally_stretchable = true
    penalty.style.horizontally_stretchable = true
    player.opened = container
    rod_gui.update(player)
end

---@param event EventData.on_gui_elem_changed
---@param player LuaPlayer
function rod_gui.player_changed_elem(event, player)
    local root = player.gui.screen[rod_gui.root]
    if not root or not root.tags or not root.tags.id then
        return
    end
    local names_to_values = {
        choose_signal_temperature = "tsig",
        choose_signal_power = "psig",
        choose_signal_efficiency = "esig",
        choose_signal_fuel = "fsig",
        choose_signal_fast_flux = "ffsig",
        choose_signal_slow_flux = "sfsig",
        choose_signal_delta_flux = "dfsig",
    }
    if event.element.name == "fuel_selection" then
        if not event.element.elem_value then
            Rods.set_fuel_request(storage.rods[root_tags_id(root)]--[[@as FuelRod]], nil)
            return
        end
        local item_name = event.element.elem_value --[[@as string]]
        if not Formula.fuels[item_name] then
            player.play_sound{path="utility/cannot_build"}
            player.create_local_flying_text{text={"nuclearcraft.not-a-fuel"}, create_at_cursor=true}
            event.element.elem_value = nil
            rod_gui.update(player)
            return
        end
        local rod = storage.rods[root_tags_id(root)]--[[@as FuelRod]]
        Rods.set_fuel_request(rod, item_name, 1, 1)
        root.flow.frame.maximum_slider_flow.tags = {value = 1}
        root.flow.frame.minimum_slider_flow.tags = {value = 1}
        root.flow.frame.minimum_slider_flow.minimum_fuel_request_slider.slider_value = 1
        rod_gui.update_minimum_slider(root)
        rod_gui.update_slider_textboxes(root)
        rod_gui.update(player)
    elseif names_to_values[event.element.name] then
        local rod = storage.rods[root_tags_id(root)]--[[@as FuelRod]]
        if event.element.elem_value == nil then
            if rod_gui.signal_present(rod, Rods.default_signal[names_to_values[event.element.name]]) then
                event.element.elem_value = rod[names_to_values[event.element.name]]
                player.play_sound{path="utility/cannot_build"}
                player.create_local_flying_text{text={"nuclearcraft.cannot-reset-signal-present"}, create_at_cursor=true}
                return
            end
            event.element.elem_value = Rods.default_signal[names_to_values[event.element.name]]
        end
        if rod_gui.signal_present(rod, event.element.elem_value --[[@as SignalID]]) then
            event.element.elem_value = rod[names_to_values[event.element.name]]
            player.play_sound{path="utility/cannot_build"}
            player.create_local_flying_text{text={"nuclearcraft.signal-present"}, create_at_cursor=true}
            return
        end
        Rods.set_signal(rod, names_to_values[event.element.name], event.element.elem_value--[[@as SignalID]])
        rod_gui.update(player)
    end
end

---@param As "min"|"max"
---@param root LuaGuiElement
---@param minimum number
---@param maximum number
---@param value number?
---@param step_size number?
function rod_gui.create_slider_flow(As, root, minimum, maximum, value, step_size)
    root.flow.frame[As.."imum_slider_flow"].add{
        type = "label",
        name = "slider-"..As.."-label",
        style = "subheader_caption_label",
        caption = {"nuclearcraft.fuel-request-slider-"..As},
        tooltip = {"nuclearcraft.fuel-request-slider-"..As.."-tooltip"}
    } --[[@as LuaGuiElement.add_param.base]]
    root.flow.frame[As.."imum_slider_flow"].add{
        type = "slider",
        name = As.."imum_fuel_request_slider",
        minimum_value = minimum,
        maximum_value = maximum,
        value = value,
        value_step = step_size,
    } --[[@as LuaGuiElement.add_param.base]]
    root.flow.frame[As.."imum_slider_flow"].add{
        type = "textfield",
        name = As.."imum_fuel_request_slider_textbox",
        style = "slider_value_textfield",
        lose_focus_on_confirm = true,
    } --[[@as LuaGuiElement.add_param.base]]
    if As == "max" then
        root.flow.frame[As.."imum_slider_flow"].add{            
            type = "button",
            name = "set_fuel_sliders_button",
            style = "green_button",
            caption = {"nuclearcraft.confirm"},
        } --[[@as LuaGuiElement.add_param.base]]
    else
        root.flow.frame[As.."imum_slider_flow"].add{
            type = "button",
            name = "reset_sliders_button",
            caption = {"nuclearcraft.reset-sliders"},
        } --[[@as LuaGuiElement.add_param.base]]
    end
end

function rod_gui.update_slider_textboxes(root)
    root.flow.frame.minimum_slider_flow.minimum_fuel_request_slider_textbox.text = tostring(root.flow.frame.minimum_slider_flow.tags.value)
    root.flow.frame.maximum_slider_flow.maximum_fuel_request_slider_textbox.text = tostring(root.flow.frame.maximum_slider_flow.tags.value)
end

function rod_gui.update_minimum_slider(root)
    local value = root.flow.frame.minimum_slider_flow.tags.value
    local max_slider = root.flow.frame.maximum_slider_flow.maximum_fuel_request_slider --[[@as LuaGuiElement]]
    if value >= max_slider.get_slider_minimum() then
        local max_value = max_slider.get_slider_maximum() --[[@as number]]
        if value >= (max_value - 1) then
            max_value = value + 2
        end
        local tag_value = root.flow.frame.maximum_slider_flow.tags.value
        if value > root.flow.frame.maximum_slider_flow.tags.value then
            tag_value = value
        end
        root.flow.frame.maximum_slider_flow.clear()
        rod_gui.create_slider_flow("max", root, value, max_value, tag_value)
        root.flow.frame.maximum_slider_flow.tags = {value=tag_value}
    elseif value < max_slider.get_slider_minimum() then
        if value > 0 then
            local max_slider_slider_value = root.flow.frame.maximum_slider_flow.tags.value
            local max_slider_slider_maximum = max_slider.get_slider_maximum()
            root.flow.frame.maximum_slider_flow.clear()
            rod_gui.create_slider_flow("max", root, value, max_slider_slider_maximum, max_slider_slider_value)
        end
    end
end

---@param elem LuaGuiElement
---@param player LuaPlayer
function rod_gui.gui_text_changed(elem, player)
    local root = player.gui.screen[rod_gui.root]
    if not root or not root.tags or not root.tags.id then
        return
    end
    if elem.name == "maximum_fuel_request_slider_textbox" then
        if not tonumber(elem.text) then
            return
        end
        local num = math.max(math.floor(tonumber(elem.text) --[[@as number]]), 0)
        local max_slider = root.flow.frame.maximum_slider_flow.maximum_fuel_request_slider --[[@as LuaGuiElement]]
        local max_slider_min = max_slider.get_slider_minimum()
        local max_slider_max = max_slider.get_slider_maximum()
        if num > max_slider.get_slider_maximum() then
            root.flow.frame.maximum_slider_flow.clear()
            root.flow.frame.maximum_slider_flow.tags = {value=num}
            rod_gui.create_slider_flow("max", root, max_slider_min, num, num)
            rod_gui.update_slider_textboxes(root)
        elseif num < max_slider.get_slider_minimum() then
            root.flow.frame.maximum_slider_flow.clear()
            root.flow.frame.maximum_slider_flow.tags = {value=max_slider_min}
            rod_gui.create_slider_flow("max", root, max_slider_min, max_slider_max, max_slider_min)
            rod_gui.update_slider_textboxes(root)
            root.flow.frame.maximum_slider_flow.maximum_fuel_request_slider_textbox.text = tostring(num)
        else
            root.flow.frame.maximum_slider_flow.clear()
            root.flow.frame.maximum_slider_flow.tags = {value=num}
            rod_gui.create_slider_flow("max", root, max_slider_min, max_slider_max, num)
            rod_gui.update_slider_textboxes(root)
        end
        root.flow.frame.maximum_slider_flow.maximum_fuel_request_slider_textbox.focus()
    elseif elem.name == "minimum_fuel_request_slider_textbox" then
        if not tonumber(elem.text) then
            return
        end
        local num = math.floor(tonumber(elem.text) --[[@as number]])
        local min_slider = root.flow.frame.minimum_slider_flow.minimum_fuel_request_slider --[[@as LuaGuiElement]]
        local min_slider_min = min_slider.get_slider_minimum()
        local min_slider_max = min_slider.get_slider_maximum()
        root.flow.frame.minimum_slider_flow.tags = {value=math.max(num, 0)}
        if num > min_slider.get_slider_maximum() then
            rod_gui.update_minimum_slider(root)
            root.flow.frame.minimum_slider_flow.clear()
            rod_gui.create_slider_flow("min", root, 0, min_slider_max, min_slider_max)
            rod_gui.update_slider_textboxes(root)
        elseif num < 0 then
            num = 0
            min_slider.slider_value = 0
            rod_gui.update_minimum_slider(root)
            root.flow.frame.minimum_slider_flow.clear()
            rod_gui.create_slider_flow("min", root, 0, 5, 0)
        else
            min_slider.slider_value = num
            local min_min = min_slider.get_slider_minimum()
            local min_max = min_slider.get_slider_maximum()
            rod_gui.update_minimum_slider(root)
            root.flow.frame.minimum_slider_flow.clear()
            rod_gui.create_slider_flow("min", root, min_min, min_max, num)
            rod_gui.update_slider_textboxes(root)
        end
        root.flow.frame.minimum_slider_flow.minimum_fuel_request_slider_textbox.focus()
    elseif elem.name == "cross_section_modifier_textbox" then
        local num = tonumber(elem.text)
        if not num then
            return
        end
        ---@cast num number
        local slider = root.flow.frame.cross_section_modifier_flow.cross_section_modifier_slider
        ---@cast slider LuaGuiElement
        local maximum = slider.get_slider_maximum()
        local minimum = slider.get_slider_minimum()
        num = math.max(math.min(num, maximum), minimum)
        slider.slider_value = num
        local rod = storage.rods[root.tags.id]
        if not rod or rod.type ~= "fuel" then
            return
        end
        ---@cast rod FuelRod
        rod.flux_coeff_modifier = num
        Rods.on_coeff_modifier_changed(rod)
        rod_gui.update(player)
    end
end

---@param event EventData.on_gui_value_changed
---@param player LuaPlayer
function rod_gui.value_changed(event, player)
    local root = player.gui.screen[rod_gui.root]
    if not root or not root.tags or not root.tags.id then
        return
    end
    if event.element.name == "minimum_fuel_request_slider" then
        root.flow.frame.minimum_slider_flow.tags = {value=event.element.slider_value}
        rod_gui.update_minimum_slider(root)
        rod_gui.update_slider_textboxes(root)
    elseif event.element.name == "maximum_fuel_request_slider" then
        root.flow.frame.maximum_slider_flow.tags = {value=event.element.slider_value}
        rod_gui.update_slider_textboxes(root)
    elseif event.element.name == "cross_section_modifier_slider" then
        local rod = storage.rods[root.tags.id]
        if not rod or rod.type ~= "fuel" then
            return
        end
        rod.flux_coeff_modifier = event.element.slider_value
        root.flow.frame.cross_section_modifier_flow.cross_section_modifier_textbox.text = string.format("%.2f", rod.flux_coeff_modifier)
        Rods.on_coeff_modifier_changed(rod)
        rod_gui.update(player)
    end
end

---@param event EventData.on_gui_confirmed
---@param player LuaPlayer
function rod_gui.on_gui_confirmed(event, player)
    local root = player.gui.screen[rod_gui.root]
    if not root or not root.tags or not root.tags.id then
        return
    end
    if event.element.name == "minimum_fuel_request_slider_textbox" then
        if not tonumber(event.element.text) then
            return
        end
        local num = math.floor(tonumber(event.element.text) --[[@as number]])
        local min_slider = root.flow.frame.minimum_slider_flow.minimum_fuel_request_slider --[[@as LuaGuiElement]]
        local min_slider_min = min_slider.get_slider_minimum()
        local min_slider_max = min_slider.get_slider_maximum()
        root.flow.frame.minimum_slider_flow.tags = {value=math.max(num, 0)}
        if num > min_slider.get_slider_maximum() then
            rod_gui.update_minimum_slider(root)
            root.flow.frame.minimum_slider_flow.clear()
            rod_gui.create_slider_flow("min", root, 0, min_slider_max, min_slider_max)
            rod_gui.update_slider_textboxes(root)
        elseif num < 0 then
            num = 0
            min_slider.slider_value = 0
            rod_gui.update_minimum_slider(root)
            root.flow.frame.minimum_slider_flow.clear()
            rod_gui.create_slider_flow("min", root, 0, 5, 0)
        else
            min_slider.slider_value = num
            local min_min = min_slider.get_slider_minimum()
            local min_max = min_slider.get_slider_maximum()
            rod_gui.update_minimum_slider(root)
            root.flow.frame.minimum_slider_flow.clear()
            rod_gui.create_slider_flow("min", root, min_min, min_max, num)
            rod_gui.update_slider_textboxes(root)
        end
    elseif event.element.name == "maximum_fuel_request_slider_textbox" then
        if not tonumber(event.element.text) then
            return
        end
        local num = math.max(math.floor(tonumber(event.element.text) --[[@as number]]), 0)
        local max_slider = root.flow.frame.maximum_slider_flow.maximum_fuel_request_slider --[[@as LuaGuiElement]]
        local max_slider_min = max_slider.get_slider_minimum()
        local max_slider_max = max_slider.get_slider_maximum()
        if num > max_slider.get_slider_maximum() then
            root.flow.frame.maximum_slider_flow.clear()
            root.flow.frame.maximum_slider_flow.tags = {value=num}
            rod_gui.create_slider_flow("max", root, max_slider_min, num, num)
            rod_gui.update_slider_textboxes(root)
        elseif num < max_slider.get_slider_minimum() then
            root.flow.frame.maximum_slider_flow.clear()
            root.flow.frame.maximum_slider_flow.tags = {value=max_slider_min}
            rod_gui.create_slider_flow("max", root, max_slider_min, max_slider_max, max_slider_min)
            rod_gui.update_slider_textboxes(root)
        else
            root.flow.frame.maximum_slider_flow.clear()
            root.flow.frame.maximum_slider_flow.tags = {value=num}
            rod_gui.create_slider_flow("max", root, max_slider_min, max_slider_max, num)
            rod_gui.update_slider_textboxes(root)
        end
    end
end

---@param player LuaPlayer
---@param a string
---@param b string
local function player_playsound_or_backup(player, a, b)
    if helpers.is_valid_sound_path(a) then
        player.play_sound{path=a}
    else
        player.play_sound{path=b}
    end
end

---@param event EventData.on_gui_click
---@param player LuaPlayer
function rod_gui.player_clicked_gui(event, player)
    local root = player.gui.screen[rod_gui.root]
    if not root or not root.tags or not root.tags.id then
        return
    end
    if event.element.name == "reset_circuit_filters" then
        local rod = storage.rods[root_tags_id(root)] --[[@as FuelRod]]
        local slot_flow = root.flow.circuit_frame.slot_frame.slot_flow
        for i = 1, rod_gui.signal_button_count do
            local name = rod_gui.choose_signal_buttons[i][1]
            slot_flow[name].elem_value = Rods.default_signal[rod_gui.choose_signal_buttons[i][3]]
            Rods.set_signal(rod, rod_gui.choose_signal_buttons[i][3], slot_flow[name].elem_value --[[@as SignalID]])
        end
    elseif event.element.name == "fluid_interface_flush_this_volume" then
        local rod = storage.rods[root_tags_id(root)] --[[@as FuelRod]]
        if not rod.fluidbox or not rod.fluidbox.valid then
            return
        end
        rod.fluidbox.clear_fluid(1)
    elseif event.element.name == "fluid_interface_flush_circuit_volume" then
        local rod = storage.rods[root_tags_id(root)] --[[@as FuelRod]]
        if not rod.fluidbox or not rod.fluidbox.valid then
            return
        end
        rod.fluidbox.clear_fluid_segment_fluid(1)
    elseif event.element.name == "set_fuel_sliders_button" then
        local rod = storage.rods[root_tags_id(root)] --[[@as FuelRod]]
        Rods.set_fuel_request(
            rod,
            rod.wants_fuel,
            root.flow.frame.minimum_slider_flow.tags.value --[[@as number?]],
            root.flow.frame.maximum_slider_flow.tags.value --[[@as number?]]
        )
        rod_gui.update(player)
    elseif event.element.name == "reset_sliders_button" then
        root.flow.frame.minimum_slider_flow.clear()
        root.flow.frame.maximum_slider_flow.clear()
        root.flow.frame.minimum_slider_flow.tags = {value=0}
        root.flow.frame.maximum_slider_flow.tags = {value=0}
        rod_gui.create_slider_flow("min", root, 0, 5, 0)
        rod_gui.create_slider_flow("max", root, 0, 5, 0)
        rod_gui.update_slider_textboxes(root)
        local rod = storage.rods[root_tags_id(root)] --[[@as FuelRod]]
        Rods.set_fuel_request(rod, rod.wants_fuel, 0, 0)
        rod_gui.update(player)
    elseif event.element.name == "burnt_fuel" then
        local rod = storage.rods[root_tags_id(root)] --[[@as FuelRod]]
        local fuel = rod.fuel
        if not fuel then
            return
        end
        if event.shift then
            local inv = player.get_inventory(defines.inventory.character_main)
            if not inv then return end
            if fuel.buffered_out > 0 then
                if not prototypes.item[fuel.burnt_item] then return end
                local inserted = inv.insert({name=fuel.burnt_item, count=fuel.buffered_out} --[[@as ItemStackDefinition]])
                fuel.buffered_out = fuel.buffered_out - inserted
                if inserted > 0 then
                    player.play_sound{path="utility/inventory_move"}
                else
                    player.play_sound{path="utility/cannot_build"} 
                end
            end
            return
        end
        if not player.is_cursor_empty() then
            local cursor_stack = player.cursor_stack
            if cursor_stack and cursor_stack.name and cursor_stack.name == fuel.burnt_item then
                local to_give = math.min(cursor_stack.prototype.stack_size - fuel.buffered_out, cursor_stack.count)
                if to_give > 0 then
                    fuel.buffered_out = fuel.buffered_out + to_give
                    if rod.reactor then
                        Rods.request_waste(rod)
                    end
                    local item_name = cursor_stack.name
                    player_playsound_or_backup(player, "item-drop/"..item_name, "utility/inventory_move")
                    if to_give >= cursor_stack.count then
                        cursor_stack.clear()
                    else
                        cursor_stack.count = cursor_stack.count - to_give 
                    end
                else
                    player.play_sound{path="utility/cannot_build"}
                end
            end
            rod_gui.update(player)
        else
            if fuel.buffered_out <= 0 then
                return
            end
            local item_prototype = prototypes.item[fuel.burnt_item]
            local to_remove = math.min(item_prototype.stack_size, fuel.buffered_out)
            if to_remove == 0 then
                return
            end
            if player.cursor_stack then    
                player.cursor_stack.set_stack{name=fuel.burnt_item, count=to_remove} --[[@as ItemStackDefinition]]
            end
            player_playsound_or_backup(player, fuel.burnt_item.."/item-pick", "utility/inventory_move")
            fuel.buffered_out = fuel.buffered_out - to_remove
            rod_gui.update(player)
        end
    elseif event.element.name == "burning_fuel" then
        local rod = storage.rods[root_tags_id(root)] --[[@as FuelRod]]
        local fuel = rod.fuel
        if event.shift then
            if not fuel then
                return
            end
            local inv = player.get_inventory(defines.inventory.character_main)
            if not inv then return end
            if fuel.buffered > 0 then
                if not prototypes.item[fuel.item] then return end
                local inserted = inv.insert({name=fuel.item, count=fuel.buffered} --[[@as ItemStackDefinition]])
                fuel.buffered = fuel.buffered - inserted
                if rod.fuel_icon then
                    if rod.fuel_icon.count_icon then
                        rod.fuel_icon.count_icon.destroy()
                    end
                    rod.fuel_icon.count_icon = Rods.create_count_text(rod, fuel.buffered + 1)
                end
                if inserted > 0 then
                    player.play_sound{path="utility/inventory_move"}
                else
                    player.play_sound{path="utility/cannot_build"} 
                end
            end
            return
        end
        if not fuel then
            if not player.is_cursor_empty() then
                local cursor_stack = player.cursor_stack
                if cursor_stack and cursor_stack.name and cursor_stack.name == rod.wants_fuel then
                    ---@cast rod.wants_fuel string
                    local memo = Formula.fuels[rod.wants_fuel]
                    if not memo then
                        return
                    end
                    rod.fuel = {
                        item = rod.wants_fuel,
                        burnt_item = memo.burnt_item,
                        character_name = memo.character_name,
                        fuel_remaining = memo.fuel_remaining,
                        total_fuel = memo.total_fuel,
                        spent_fuel = true,
                        buffered = cursor_stack.count - 1,
                        buffered_out = 0,
                    }
                    Rods.add_fuel_consumption_statistic(rod)
                    Rods.on_fuel_changed(rod)
                    cursor_stack.clear()
                    rod_gui.update(player)
                end
            end
            return
        end
        if not player.is_cursor_empty() then
            local cursor_stack = player.cursor_stack
            if cursor_stack and cursor_stack.name and cursor_stack.name == fuel.item then
                local to_give = math.min(cursor_stack.prototype.stack_size - fuel.buffered, cursor_stack.count)
                if to_give > 0 then
                    fuel.buffered = fuel.buffered + to_give
                    if rod.fuel_icon then
                        if rod.fuel_icon.count_icon then
                            rod.fuel_icon.count_icon.destroy()
                        end
                        rod.fuel_icon.count_icon = Rods.create_count_text(rod, fuel.buffered + 1)
                    end
                    local item_name = cursor_stack.name
                    if helpers.is_valid_sound_path("item-drop/"..item_name) then
                        player.play_sound{path="item-drop/"..item_name}
                    else
                        player.play_sound{path="utility/inventory_move"}
                    end
                    if to_give >= cursor_stack.count then
                        cursor_stack.clear()
                    else
                        cursor_stack.count = cursor_stack.count - to_give 
                    end
                else
                    player.play_sound{path="utility/cannot_build"}
                end
                rod_gui.update(player)
            end
            return
        end
        if fuel.buffered == 0 then
            return
        end
        local item_prototype = prototypes.item[fuel.item]
        local to_remove = math.min(item_prototype.stack_size, fuel.buffered)
        if to_remove == 0 then
            return
        end
        player_playsound_or_backup(player, fuel.item.."/item-pick", "utility/inventory_move")
        if player.cursor_stack then    
            player.cursor_stack.set_stack{name=fuel.item, count=to_remove} --[[@as ItemStackDefinition]]
        end
        fuel.buffered = fuel.buffered - to_remove
        if rod.fuel_icon then
            if rod.fuel_icon.count_icon then
                rod.fuel_icon.count_icon.destroy()
            end
            rod.fuel_icon.count_icon = Rods.create_count_text(rod, fuel.buffered + 1)
        end
        rod_gui.update(player)
    elseif event.element.name == "fuel_rod_gui_close" then
        rod_gui.close(player)
        return
    end
end

---@param value number
---@param postfix ("W"|"J"|"eη"|"η"|"L")?
---@return number, string
local function select_unit(value, postfix)
    if value > 1000000000 then
        return value / 1000000000, "G"..(postfix or "W")
    elseif value > 1000000 then
        return value / 1000000, "M"..(postfix or "W")
    elseif value > 1000 then
        return value / 1000, "k"..(postfix or "W")
    else
        return value, (postfix or "W")
    end
end

---@param rod FuelRod
---@return number
function rod_gui.rod_fuel_remaining(rod)
    return 0
end

---@param player LuaPlayer
function rod_gui.update(player)
    storage.interpolation_tick = (storage.interpolation_tick or 0) + 1
    local root = player.gui.screen[rod_gui.root] --[[@as LuaGuiElement]]
    if not root then
        return
    end
    if not root or not root.tags or not root.tags.id or not storage.rods[root.tags.id] then
        rod_gui.close(player)
        return
    end
    local rod = storage.rods[root_tags_id(root)] --[[@as FuelRod]]
    root.flow.frame.cross_section_header_flow.total_cross_section.caption = {"nuclearcraft.total-cross-section-values", string.format("%.0f", rod.fast_coeff * 100), string.format("%.0f", rod.slow_coeff * 100)}
    local efficiency = fake_value_for(rod, "eff", rod.efficiency)
    local temperature = fake_value_for(rod, "temp", rod.interface.temperature or 0.0)
    local power = fake_value_for(rod, "pow", rod.power)
    local status = root.flow.frame.status_flow
    local fuel = rod.fuel
    local circuit_frame = root.flow.circuit_frame
    local circuit_status_flow = circuit_frame.status_flow
    local slot_flow = circuit_frame.slot_frame.slot_flow
    if rod.reactor then
        root["label-flow"]["fuel-rod-gui-label"].caption = {"nuclearcraft.fuel-rod-gui-label-hid", tostring(rod.hid)} 
    else
        root["label-flow"]["fuel-rod-gui-label"].caption = {"nuclearcraft.fuel-rod-gui-label"} 
    end
    if rod.networked then
        circuit_frame.rod_gui_circuit_network_switch.switch_state = "right"
        if not slot_flow[rod_gui.choose_signal_buttons[1][1]].enabled then
            for i = 1, rod_gui.signal_button_count do
                slot_flow[rod_gui.choose_signal_buttons[i][1]].enabled = true
            end
        end
        if rod.reactor then
            circuit_status_flow.status_led.sprite = "utility.status_working"
            circuit_status_flow.status_label.caption = {"nuclearcraft.working"}
        else
            circuit_status_flow.status_led.sprite = "utility.status_yellow"
            circuit_status_flow.status_label.caption = {"nuclearcraft.no-reactor"}
        end
    else
        circuit_status_flow.status_led.sprite = "utility.status_inactive"
        circuit_status_flow.status_label.caption = {"nuclearcraft.circuit-network-disabled"}
        circuit_frame.rod_gui_circuit_network_switch.switch_state = "left"
        if slot_flow[rod_gui.choose_signal_buttons[1][1]].enabled then
            for i = 1, rod_gui.signal_button_count do
                slot_flow[rod_gui.choose_signal_buttons[i][1]].enabled = false
            end
        end
    end
    local fuel_flow = root.flow.frame.fuel
    local character
    local inside_frame = root.flow.frame
    local temperature_bar = root.flow.frame.temperature
    temperature_bar.value = temperature / Rods.meltdown_temperature
    temperature_bar.tooltip = {"nuclearcraft.number-unit", tostring(math.ceil(rod.interface.temperature or 0.0)), "c"}
    temperature_bar.caption = {"nuclearcraft.number-unit", tostring(math.ceil(temperature)),"c"}
    if fuel_flow then
        if fuel then
            ---@type "J"|"eη"
            local fuel_postfix = "J"
            if not Formula.characteristics[fuel.character_name].generates_power then
                fuel_postfix = "eη"
            end
            status.status_led.sprite = "utility.status_working"
            status.status_label.caption = {"nuclearcraft.working"}
            status.status_label.tooltip = nil
            local fuel_remaining = fake_value_for(rod, "furm", fuel.fuel_remaining)
            fuel_flow.fuel_remaining.value = fuel_remaining / fuel.total_fuel
            local fuel_number, fuel_unit = select_unit(fuel_remaining * 1000000, fuel_postfix)
            local raw_fuel_remaining, raw_fuel_unit = select_unit(fuel.fuel_remaining * 1000000, fuel_postfix)
            fuel_flow.fuel_remaining.caption = {"nuclearcraft.number-unit", string.format("%.1f", fuel_number), fuel_unit}
            fuel_flow.fuel_remaining.tooltip = {"nuclearcraft.number-unit", string.format("%.1f", raw_fuel_remaining), raw_fuel_unit}
            character = Formula.characteristics[fuel.character_name]
            fuel_flow.burning_fuel.sprite = "item."..fuel.item
            fuel_flow.burnt_fuel.sprite = "item."..fuel.burnt_item
            fuel_flow.burning_fuel.number = fuel.buffered
            fuel_flow.burnt_fuel.number = fuel.buffered_out
            inside_frame.efficiency.value = efficiency / character.max_efficiency
            inside_frame.efficiency_penalty.value = 1
            if not rod.wants_fuel then
                fuel_flow.fuel_selection.elem_value = nil
            else
                fuel_flow.fuel_selection.elem_value = rod.wants_fuel
            end
        else
            if rod.wants_fuel then
                inside_frame.efficiency.value = 0
                inside_frame.efficiency_penalty.value = 1 - rod.base_efficiency
                status.status_led.sprite = "utility.status_not_working"
                if rod.wants_min == 0 then
                    fuel_flow.fuel_remaining.tooltip = nil
                    fuel_flow.fuel_remaining.caption = {"nuclearcraft.no-fuel-requested"}
                    status.status_label.caption = {"nuclearcraft.no-fuel-requested"}
                    status.status_label.tooltip = {"nuclearcraft.no-fuel-requested-solution"}
                else
                    fuel_flow.fuel_remaining.tooltip = nil
                    fuel_flow.fuel_remaining.caption = {"nuclearcraft.no-fuel"}
                    status.status_label.caption = {"nuclearcraft.no-fuel"}
                    status.status_label.tooltip = nil
                end
                fuel_flow.burning_fuel.sprite = "item."..rod.wants_fuel
                fuel_flow.burnt_fuel.sprite = nil
                fuel_flow.fuel_selection.elem_value = rod.wants_fuel
                character = Formula.characteristics[Formula.fuels[rod.wants_fuel].character_name]
            else
                inside_frame.efficiency.value = 0
                inside_frame.efficiency_penalty.value = 1 - rod.base_efficiency
                status.status_led.sprite = "utility.status_not_working"
                status.status_label.caption = {"nuclearcraft.no-fuel-selected"}
                status.status_label.tooltip = {"nuclearcraft.no-fuel-selected-solution"}
                fuel_flow.burning_fuel.sprite = nil
                fuel_flow.burnt_fuel.sprite = nil
                fuel_flow.fuel_selection.elem_value = nil
            end
        end
    end
    local fluid_flow = inside_frame.fluid_flow
    local this_fluid
    local fluid
    local segment_capacity
    if rod.fluidbox and rod.fluidbox.valid then
        fluid = rod.fluidbox.get_fluid_segment_fluid(1)
        this_fluid = rod.fluidbox.get_fluid(1)
        segment_capacity = rod.fluidbox.get_fluid_segment_capacity(1)
    end
    if fluid_flow and this_fluid then
        local fluid_prototype = prototypes.fluid[this_fluid.name]
        FluidPortGUI.set_fluid_progressbar(
            fluid_flow.this_volume_flow.this_volume,
            fluid_prototype, this_fluid.amount,
            (rod.prototype.fluid_data --[[@as FuelRodPrototype.fluid_data]]).volume
        )
        fluid_flow.this_volume_flow.fluid_interface_flush_this_volume.enabled = true
    elseif fluid_flow then
        fluid_flow.this_volume_flow.fluid_interface_flush_this_volume.enabled = false
        FluidPortGUI.set_fluid_progressbar(fluid_flow.this_volume_flow.this_volume, nil, 0, 0)
    end
    if fluid_flow and fluid and segment_capacity then
        FluidPortGUI.set_fluid_progressbar(
            fluid_flow.circuit_volume_flow.circuit_volume,
            prototypes.fluid[fluid.name], fluid.amount,
            segment_capacity
        )
        fluid_flow.circuit_volume_flow.fluid_interface_flush_circuit_volume.enabled = true
    elseif fluid_flow then
        fluid_flow.circuit_volume_flow.fluid_interface_flush_circuit_volume.enabled = false
        FluidPortGUI.set_fluid_progressbar(fluid_flow.circuit_volume_flow.circuit_volume, nil, 0, 0)
    end
    if fluid_flow then
        local dropdown_status = fluid_flow.dropdown_flow.dropdown_status
        if rod.reactor then
            if rod.fluid_circuit_id then
                if rod.input_parent then
                    dropdown_status.sprite = "utility/check_mark_green"
                    dropdown_status.tooltip = {"nuclearcraft.linked"}
                else
                    dropdown_status.sprite = "utility/rail_path_not_possible"
                    dropdown_status.tooltip = {"nuclearcraft.tooltip-no-linked-fluid-interfaces"}
                end
            else
                dropdown_status.sprite = "utility/warning_icon"
                dropdown_status.tooltip = {"nuclearcraft.no-linked-circuit-id"}
            end
        else
            if rod.fluid_circuit_id then
                dropdown_status.sprite = "utility/rail_path_not_possible"
                dropdown_status.tooltip = {"nuclearcraft.tooltip-no-linked-channels-reactor"}
            else
                dropdown_status.sprite = "utility/warning_icon"
                dropdown_status.tooltip = {"nuclearcraft.no-linked-circuit-id"}
            end
        end
        fluid_flow.fuel_remaining.value = 0
        fluid_flow.fuel_remaining.tooltip = nil
        fluid_flow.fuel_remaining.caption = {"nuclearcraft.fuel-remaining"}
        if fluid then
            character = Formula.characteristics[fluid.name]
            if not character then
                status.status_led.sprite = "utility.status_not_working"
                status.status_label.caption = {"nuclearcraft.no-fuel-character-found"}
                status.status_label.tooltip = {"nuclearcraft.no-fuel-character-found-solution", tostring(fluid.name)}
                fluid_flow.fuel_remaining.tooltip = nil
                fluid_flow.fuel_remaining.caption = {"nuclearcraft.not-a-fuel"}
            elseif rod.reactor then
                if fluid.temperature >= (character.max_burnup_temp - 1) then
                    status.status_led.sprite = "utility.status_not_working"
                    status.status_label.caption = {"nuclearcraft.fuel-fluid-spent"}
                    status.status_label.tooltip = nil
                    fluid_flow.fuel_remaining.tooltip = nil
                    fluid_flow.fuel_remaining.caption = {"nuclearcraft.fuel-remaining"}
                else
                    status.status_led.sprite = "utility.status_working"
                    status.status_label.caption = {"nuclearcraft.working"}
                    status.status_label.tooltip = nil
                    fluid_flow.fuel_remaining.tooltip = nil
                    local percentage_depleted = 1 - (fluid.temperature --[[@as number]]/character.max_burnup_temp)
                    local fuel_remaining = character.mj_per_unit * fluid.amount * percentage_depleted
                    local fuel_number, fuel_unit = select_unit(fuel_remaining * 1000000, "J")
                    fluid_flow.fuel_remaining.caption = {"nuclearcraft.number-unit", string.format("%.1f", fuel_number), fuel_unit}
                    fluid_flow.fuel_remaining.value = fuel_remaining / (character.mj_per_unit * fluid.amount)
                    local fluid_amount_number, fluid_amount_unit = select_unit(fluid.amount, "L")
                    fluid_flow.fuel_remaining.tooltip = {
                        "nuclearcraft.salt-fuel-remaining-tooltip",
                        string.format("%.1f", ((1 - percentage_depleted) * 100)),
                        string.format("%.2f", ((rod.fluid_out_temp or 0) / character.max_burnup_temp - (rod.fluid_in_temp or 0) / character.max_burnup_temp) * (rod.reactor.update_rate) * 60 * 100)
                    }
                end
            end
        else
            if not rod.fluid_circuit_id then
                status.status_led.sprite = "utility.status_not_working"
                status.status_label.caption = {"nuclearcraft.no-fuel-circuit-found"}
                status.status_label.tooltip = {"nuclearcraft.no-fuel-circuit-found-solution"}
            else
                status.status_led.sprite = "utility.status_not_working"
                status.status_label.caption = {"nuclearcraft.no-fuel-fluid-found"}
                status.status_label.tooltip = {"nuclearcraft.no-fuel-fluid-found-solution"}
            end
        end
    end
    inside_frame.efficiency.caption = string.format("%.0f%%", efficiency * 100)
    inside_frame.efficiency_penalty.caption = string.format("%.0f%%", inside_frame.efficiency_penalty.value * 100)
    local flux_percentage_in = 1.0
    local flux_percentage_out = 1.0
    local in_slow_flux = fake_value_for(rod, "isf", rod.in_slow_flux)
    local in_fast_flux = fake_value_for(rod, "iff", rod.in_fast_flux)
    local slow_flux = fake_value_for(rod, "osf", rod.slow_flux)
    local fast_flux = fake_value_for(rod, "off", rod.fast_flux)
    if character then
        if character.target_fast_flux and character.target_slow_flux then
            local target_fast = character.target_fast_flux(in_slow_flux, in_fast_flux, temperature)
            local target_slow = character.target_slow_flux(in_slow_flux, in_fast_flux, temperature)
            flux_percentage_in = ((in_slow_flux + in_fast_flux) / math.max(target_fast + target_slow, 1))
            root.flow.frame.flux_input.total_flux.tooltip = {"nuclearcraft.number-unit-fraction", string.format("%.3f", in_slow_flux + in_fast_flux), "η", string.format("%.3f", target_fast + target_slow), "η"}
        else
            root.flow.frame.flux_input.total_flux.tooltip = {"nuclearcraft.number-unit", string.format("%.3f", in_slow_flux + in_fast_flux), "η"}
        end
        flux_percentage_out = (slow_flux + fast_flux) / (character.max_slow_flux + character.max_fast_flux)
    end
    rod_gui.update_flux_bars(root, rod, "in", flux_percentage_in)
    rod_gui.update_flux_bars(root, rod, "out", flux_percentage_out)
    if fuel_flow and fuel and rod.paused and fuel.fuel_remaining <= 0 then
        fuel_flow.fuel_remaining.tooltip = nil
        fuel_flow.fuel_remaining.caption = {"nuclearcraft.no-fuel"}
        status.status_label.caption = {"nuclearcraft.no-fuel"}
        status.status_label.tooltip = nil
    end
    if rod.opening_state then
        status.status_label.caption = {"nuclearcraft.rod-fission-paused"}
        status.status_label.tooltip = {"nuclearcraft.rod-fission-paused-solution"}
    end
    local wasted_ff = 1.0
    if rod.fast_flux > 0 then
        wasted_ff = (rod.extra_ff or 0) / rod.fast_flux
    end
    local wasted_sf = 1.0
    if rod.slow_flux > 0 then
        wasted_sf = (rod.extra_sf or 0) / rod.slow_flux
    end
    wasted_sf = wasted_sf * 100
    wasted_ff = wasted_ff * 100
    root.flow.frame.flux_output_label_flow.flux_wasteage_label.caption = {"nuclearcraft.flux-wasteage-label", string.format("%.0f", wasted_ff), string.format("%.0f", wasted_sf)}
    root.flow.frame.flux_output.total_flux.tooltip = {"nuclearcraft.number-unit", string.format("%.3f", slow_flux + fast_flux), "η"}
    if power > 0 then
        root.flow.frame.power.value = power / (character or {max_power = 40}).max_power
        root.flow.frame.burnup.value = power / efficiency / power
        local power_localised_string = "nuclearcraft.power-number"
        local burnup_localised_string = "nuclearcraft.burnup-number"
        local power_postfix
        local burnup_postfix
        if fuel and not Formula.characteristics[fuel.character_name].generates_power then
            power_postfix = "η"
            burnup_postfix = "η"
            power_localised_string = "nuclearcraft.power-number-flux"
            burnup_localised_string = "nuclearcraft.burnup-number-flux"
        end
        local power_val, power_unit = select_unit(power * 1000000, power_postfix)
        local raw_power_val, raw_power_unit = select_unit(rod.power * 1000000, power_postfix)
        local burnup, burnup_unit = select_unit(power / efficiency * 1000000, burnup_postfix)
        local raw_burnup, raw_burnup_unit = select_unit(raw_power_val / efficiency * 1000000, burnup_postfix)
        
        root.flow.frame.power.tooltip = {power_localised_string, string.format("%.1f",raw_power_val), raw_power_unit}
        root.flow.frame.burnup.tooltip = {burnup_localised_string, string.format("%.1f",raw_burnup), raw_burnup_unit}
        root.flow.frame.power.caption = {power_localised_string, string.format("%.1f", power_val), power_unit}
        root.flow.frame.burnup.caption = {burnup_localised_string, string.format("%.1f", burnup), burnup_unit}
    else
        root.flow.frame.power.value = 0
        root.flow.frame.power.caption = {"nuclearcraft.power-production"}
        root.flow.frame.burnup.value = 0
        root.flow.frame.burnup.tooltip = {"nuclearcraft.burnup-tooltip"}
        root.flow.frame.power.tooltip = {"nuclearcraft.power-tooltip"}
    end
    if not rod.reactor then
        status.status_led.sprite = "utility.status_inactive"
        status.status_label.caption = {"nuclearcraft.no-reactor"}
        status.status_label.tooltip = {"nuclearcraft.no-reactor-solution"}
    end
end

---@param root LuaGuiElement
---@param rod FuelRod
---@param mode "in"|"out"
---@param flux_percentage number
function rod_gui.update_flux_bars(root, rod, mode, flux_percentage)
    local minibar_width = rod_gui.bar_width --[[@as number]]
    local min_width = rod_gui.bar_min_width
    local flux_root
    if mode == "in" then
        flux_root = root.flow.frame.flux_input
    else
        flux_root = root.flow.frame.flux_output
    end
    local in_flux = flux_root.fast_slow
    local real_flux_percentage = 1.0
    local slow_flux
    local fast_flux
    if mode == "in" then
        slow_flux = rod.in_slow_flux
        fast_flux = rod.in_fast_flux
    else
        slow_flux = fake_value_for(rod, "osf", rod.slow_flux)
        fast_flux = fake_value_for(rod, "off", rod.fast_flux)
    end
    flux_root.total_flux.value = 0
    flux_root.total_flux.caption = {"nuclearcraft.number-unit", string.format("%.3f", fast_flux + slow_flux), "η"}
    if fast_flux + slow_flux > 0 then
        if flux_percentage then
            real_flux_percentage = flux_percentage
            minibar_width = math.max(math.min(rod_gui.bar_width * real_flux_percentage, rod_gui.bar_width), min_width)
        end
        flux_root.total_flux.value = real_flux_percentage
        flux_root.total_flux.caption = {"nuclearcraft.number-unit", string.format("%.3f", fast_flux + slow_flux), "η"}
        local total = fast_flux + slow_flux
        in_flux.fast.value = 1
        in_flux.slow.value = 1
        local fast_percent = (fast_flux / total)
        local slow_percent = (slow_flux / total)
        in_flux.fast.style.width = math.ceil(math.max(minibar_width * fast_percent, min_width))
        in_flux.slow.style.width = math.ceil(math.max(minibar_width * slow_percent, min_width))
        local slow_style = in_flux.slow.style
        local fast_style = in_flux.fast.style
        slow_style.color = {0, (math.min(slow_percent, 1) + 0.5) / 1.5, 0}
        fast_style.color = {0, (math.min(fast_percent, 1) + 0.5) / 1.5, 0}
        in_flux.fast.caption = string.format("%.2f%%",fast_percent * 100)
        in_flux.slow.caption = string.format("%.2f%%",slow_percent * 100)
        in_flux.fast.tooltip = {"nuclearcraft.twothings-parenthesis",
            {"nuclearcraft.number-unit", string.format("%.2f%%",fast_percent * 100), {"nuclearcraft.fast-flux"}},
            {"nuclearcraft.number-unit", string.format("%.3f", fast_flux), "η"}
        }
        in_flux.slow.tooltip = {"nuclearcraft.twothings-parenthesis",
            {"nuclearcraft.number-unit", string.format("%.2f%%",slow_percent * 100), {"nuclearcraft.slow-flux"}},
            {"nuclearcraft.number-unit", string.format("%.3f", slow_flux), "η"}
        }
        if minibar_width > min_width * 2 then
            if slow_style.minimal_width --[[@as number]] + fast_style.minimal_width --[[@as number]] > minibar_width then
                if fast_style.minimal_width == min_width then
                    slow_style.width = math.ceil(minibar_width - min_width)
                    in_flux.fast.caption = ""
                elseif slow_style.minimal_width == min_width then
                    fast_style.width = math.ceil(minibar_width - min_width)
                    in_flux.slow.caption = ""
                end
            end
        else
            slow_style.width = min_width
            fast_style.width = min_width
        end
        if slow_style.minimal_width < rod_gui.bar_min_legible_width then
            in_flux.slow.caption = ""
        end
        if fast_style.minimal_width < rod_gui.bar_min_legible_width then
            in_flux.fast.caption = ""
        end
    else
        if rod.fuel and mode == "in" then
            root.flow.frame.status_flow.status_led.sprite = "utility.status_yellow"
            root.flow.frame.status_flow.status_label.caption = {"nuclearcraft.no-flux-input"}
        end
        in_flux.fast.value = 0
        in_flux.slow.value = 0
        in_flux.fast.caption = "0%"
        in_flux.slow.caption = "0%"
        in_flux.fast.style.width = math.ceil(minibar_width / 2)
        in_flux.slow.style.width = math.ceil(minibar_width / 2)
    end
end

---@param event EventData.on_gui_switch_state_changed
---@param player any
function rod_gui.on_gui_switch_state_changed(event, player)
    local root = player.gui.screen[rod_gui.root]
    if not root or not root.tags or not root.tags.id then
        return
    end
    if event.element.name == "rod_gui_circuit_network_switch" then
        if event.element.switch_state == "left" then
            local slot_flow = root.flow.circuit_frame.slot_frame.slot_flow
            for i = 1, rod_gui.signal_button_count do
                local button = slot_flow[rod_gui.choose_signal_buttons[i][1]]
                button.enabled = false
            end
            storage.rods[root_tags_id(root)].networked = false
            rod_gui.update(player)
        else
            local slot_flow = root.flow.circuit_frame.slot_frame.slot_flow
            for i = 1, rod_gui.signal_button_count do
                local button = slot_flow[rod_gui.choose_signal_buttons[i][1]]
                button.enabled = true
            end
            storage.rods[root_tags_id(root)].networked = true
            rod_gui.update(player)
        end
    end
end

---@param event EventData.on_gui_selection_state_changed
---@param player LuaPlayer
function rod_gui.on_gui_selection_state_changed(event, player)
    local root = player.gui.screen[rod_gui.root]
    if not root or not root.tags or not root.tags.id then
        return
    end
    local rod = storage.rods[root.tags.id]
    if not rod then
        return
    end
    ---@cast rod FuelRod
    if event.element.name == "set_fluid_circuit_button" then
        if rod.fuel_type ~= "fluid" then
            return
        end
        if event.element.selected_index <= 1 then
            rod.fluid_circuit_id = nil
            Rods.set_fluid_circuit_label(rod, nil)
            if rod.reactor then
                Rods.connect_fluid_circuits(rod.reactor)
            end
            RodGUI.update(player)
            return
        end
        local value = FluidPortGUI.circuit_options[event.element.selected_index]
        if not value or not value[2] then
            event.element.selected_index = 1
            if rod.reactor then
                Rods.connect_fluid_circuits(rod.reactor)
            end
            rod_gui.update(player)
            return
        end
        rod.fluid_circuit_id = tostring(value[2])
        Rods.set_fluid_circuit_label(rod, rod.fluid_circuit_id)
        if not rod.reactor then
            rod_gui.update(player)
            return 
        end
        local success, reason, extra_reason = Rods.connect_fluid_circuits(rod.reactor)
        if not success and reason == "fluid_mixing" and extra_reason then
            player.play_sound{path="utility/cannot_build"}
            player.create_local_flying_text{text={"nuclearcraft.found-fluid-mixing", extra_reason.mixed_circuit}, create_at_cursor=true}
            game.print({"nuclearcraft.found-fluid-mixing", extra_reason.mixed_circuit})
        end
        rod_gui.update(player)
    end
end

---@param rod FuelRod
---@param value SignalID
function rod_gui.signal_present(rod, value)
    return rod.tsig.name == value.name or
    rod.psig.name == value.name or
    rod.esig.name == value.name or
    rod.fsig.name == value.name or
    rod.ffsig.name == value.name or
    rod.sfsig.name == value.name or
    rod.dfsig.name == value.name
end

return rod_gui