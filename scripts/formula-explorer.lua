local explorer = {}

explorer.open_gui_button = "yantm-open-explorer"
explorer.root = "nc-formula-explorer"
explorer.natural_height = 900
explorer.camera_natural_height = 700
explorer.camera_minimal_height = 150

---@param ent LuaEntity?
local function disable_flash_on(ent)
    if not ent then
        return
    end
    local id = script.register_on_object_destroyed(ent)
    local obj = Rods.get_any_ReactorOwnedObject(id)
    if not obj then
        return
    end
    Rods.disable_flasher(obj)
end

---@type Structure
explorer.reflector_structure = {
    prefab_name = "ReflectorStructure",
    on_created = function (entities, helpers)
        ---@type LuaSurface
        local surface = ({next(entities)})[2].surface ---@diagnostic disable-line
        for _, entity in pairs(entities) do
            local id = script.register_on_object_destroyed(entity)
            local obj = Rods.get_any_ReactorOwnedObject(id)
            if obj then
                Rods.disable_flasher(obj)
            end
        end
        local head = helpers.to_relative_center{1, -3}
        rendering.draw_line{
            surface=surface,
            from=TOMP(VEC2ADD(helpers.to_relative_center{-1, -3}, {0, -0.25})),
            to=TOMP(head),
            width = 3,
            color = {64, 255, 64}
        }
        rendering.draw_line{
            surface = surface,
            from = TOMP(head),
            to = TOMP(VEC2ADD(head, {-0.25, -0.25})),
            width = 3,
            color = {64, 255, 64}
        }
        rendering.draw_line{
            surface = surface,
            from = TOMP(head),
            to = TOMP(VEC2ADD(head, {-0.25, 0.25})),
            width = 3,
            color = {64, 255, 64}
        }
        rendering.draw_circle{
            surface = surface,
            target = TOMP(head),
            filled = true,
            radius = 1.5 / 32,
            color = {64, 255, 64}
        }
        head = VEC2ADD(helpers.to_relative_center{-1, -3}, {0, 0.25}) 
        rendering.draw_line{
            surface=surface,
            from=TOMP(helpers.to_relative_center{1, -3}),
            to=TOMP(head),
            width = 3,
            color = {64, 255, 64}
        }
        rendering.draw_line{
            surface = surface,
            from = TOMP(head),
            to = TOMP(VEC2ADD(head, {0.25, -0.25})),
            width = 3,
            color = {64, 255, 64}
        }
        rendering.draw_line{
            surface = surface,
            from = TOMP(head),
            to = TOMP(VEC2ADD(head, {0.25, 0.25})),
            width = 3,
            color = {64, 255, 64}
        }
        rendering.draw_circle{
            surface = surface,
            target = TOMP(head),
            filled = true,
            radius = 1.5 / 32,
            color = {64, 255, 64}
        }
        head = helpers.to_relative_center{1, 3} 
        rendering.draw_line{
            surface=surface,
            from=TOMP(helpers.to_relative_center{-1, 3}),
            to=TOMP(head),
            width = 3,
            color = {64, 255, 64}
        }
        rendering.draw_line{
            surface = surface,
            from = TOMP(head),
            to = TOMP(VEC2ADD(head, {-0.25, -0.25})),
            width = 3,
            color = {64, 255, 64}
        }
        rendering.draw_line{
            surface = surface,
            from = TOMP(head),
            to = TOMP(VEC2ADD(head, {-0.25, 0.25})),
            width = 3,
            color = {64, 255, 64}
        }
        rendering.draw_circle{
            surface = surface,
            target = TOMP(head),
            filled = true,
            radius = 1.5 / 32,
            color = {64, 255, 64}
        }
        head = helpers.to_relative_center{1, 1} 
        rendering.draw_line{
            surface=surface,
            from=TOMP(helpers.to_relative_center{1, 3}),
            to=TOMP(head),
            width = 3,
            color = {64, 255, 64}
        }
        rendering.draw_line{
            surface = surface,
            from = TOMP(head),
            to = TOMP(VEC2ADD(head, {0.25, 0.25})),
            width = 3,
            color = {64, 255, 64}
        }
        rendering.draw_line{
            surface = surface,
            from = TOMP(head),
            to = TOMP(VEC2ADD(head, {-0.25, 0.25})),
            width = 3,
            color = {64, 255, 64}
        }
        rendering.draw_circle{
            surface = surface,
            target = TOMP(head),
            filled = true,
            radius = 1.5 / 32,
            color = {64, 255, 64}
        }
    end,
    entities = {
        {"cyr-fuel-rod", {-1, -3}},
        {"cyr-connector-rod", {0, -3}},
        {"cyr-reflector-rod", {1, -3}},

        {"cyr-fuel-rod", {-1, 3}},
        {"cyr-connector-rod", {0, 3}},
        {"cyr-directional-reflector-rod", {1, 3}},
        {"cyr-connector-rod", {1, 2}},
        {"cyr-fuel-rod", {1, 1}},
    }
}

---@type Structure
explorer.steam_channel_structure = {
    prefab_name = "SteamChannelStructure",
    on_created = function (entities, helpers)
        ---@type ReactorFluidInterface?
        local input = nil
        ---@type ReactorFluidInterface?
        local output = nil
        ---@type FuelRod?
        local fuel_rod = nil
        ---@type Interface?
        local interface = nil
        ---@type SteamChannel[]
        local channels = {}
        for _, entity in pairs(entities) do
            local id = script.register_on_object_destroyed(entity)
            local obj = Rods.get_any_ReactorOwnedObject(id)
            if obj then
                Rods.disable_flasher(obj)
                if obj.type == "steam_channel" then
                    ---@cast obj SteamChannel
                    table.insert(channels, obj)
                    rendering.draw_sprite{sprite="cyr-blue-selector-32x32", x_scale=0.5, y_scale=0.5, surface=entity.surface, target=entity.position, only_in_alt_mode=true}
                    if VEC2DISTANCE(obj.position, helpers.to_relative{-1, 1.5}) < 1 then
                        rendering.draw_text{text={"nuclearcraft.steam-channel-camera-steam-channel-text"}, surface=entity.surface, target=TOMP(VEC2ADD(entity.position, {-5, 0.35})), scale=0.6, color={1,1,1}} 
                    end
                elseif obj.type == "fluid_interface" then
                    ---@cast obj ReactorFluidInterface
                    if VEC2DISTANCE(obj.position, helpers.to_relative{0,-1}) < 1 then
                        input = obj
                    elseif VEC2DISTANCE(obj.position, helpers.to_relative{0,1}) < 1 then
                        output = obj
                    end
                elseif obj.type == "interface" then
                    ---@cast obj Interface
                    interface = obj
                elseif obj.type == "fuel" then
                    ---@cast obj FuelRod
                    fuel_rod = obj
                    rendering.draw_sprite{sprite="cyr-green-selector-32x32", x_scale=0.5, y_scale=0.5, surface=entity.surface, target=entity.position, only_in_alt_mode=true}
                    rendering.draw_text{text={"nuclearcraft.steam-channel-camera-fuel-rod-text"}, surface=entity.surface, target=TOMP(VEC2ADD(entity.position, {0.5, 0})), scale=0.75, color={1,1,1}}
                end
            end
            if entity.name == "infinity-pipe" then
                if VEC2DISTANCE(entity.position, helpers.to_relative{4,-1}) < 1 then
                    entity.set_infinity_pipe_filter({name="water", percentage=1})
                elseif VEC2DISTANCE(entity.position, helpers.to_relative{4, 1}) < 1 then
                    entity.set_infinity_pipe_filter({name="steam", percentage = 0.1, mode="exactly"})
                end
            end
        end
        if not input or not output or not fuel_rod or not interface then
            error("Expected input, ouput, fuel_rod, interface in SteamChannelStructure, input: "..tostring(input)..", output "..tostring(output)..", fuel_rod "..tostring(fuel_rod)..", interface "..tostring(interface))
        end
        input.mode = "input"
        output.mode = "output"
        input.fluid_circuit_id = "A"
        output.fluid_circuit_id = "A"
        FluidPortGUI.redraw_fluid_icon(input)
        FluidPortGUI.redraw_fluid_icon(output)
        for _, channel in pairs(channels) do
            channel.fluid_circuit_id = "A"
            Rods.set_fluid_circuit_label(channel, channel.fluid_circuit_id)
        end
        local success = Rods.create_reactor(interface)
        if not success or not interface.reactor then
            WARN("Couldn't create demo reactor in SteamChannelStructure!") 
        end
        -- oh god this is so bad but I don't know what else to do
        storage.reactors[interface.reactor.id] = nil ---@diagnostic disable-line
        fuel_rod.interface.set_heat_setting{mode="at-least", temperature=1000}
    end,
    entities = {
        {"cyr-fuel-rod", {0,0}},
        {"cyr-steam-channel", {-1,0}},
        {"cyr-steam-channel", {-1,-1}},
        {"cyr-steam-channel", {-1,1}},
        {"cyr-reactor-fluid-interface", {0,-1}, defines.direction.east},
        {"pipe", {1,-1}},
        {"pipe", {2,-1}},
        {"pipe", {3,-1}},
        {"infinity-pipe", {4,-1}},
        {"cyr-reactor-fluid-interface", {0,1}, defines.direction.east},
        {"pipe", {1,1}},
        {"pipe", {2,1}},
        {"pipe", {3,1}},
        {"infinity-pipe", {4,1}},
        {"cyr-reactor-interface", {-2, -1}},
        {"heat-pipe", {-2, 0}},
        {"heat-pipe", {-2, 1}},
        {"heat-pipe", {-3, 0}},
        {"heat-pipe", {-4, 0}},
        {"heat-pipe", {-5, 0}},
    }
}

---@type Structure
explorer.reactor_structure = {
    prefab_name = "ReactorStructure",
    on_created = function (entities, helpers)
        for _, entity in pairs(entities) do
            local id = script.register_on_object_destroyed(entity)
            local obj = Rods.get_any_ReactorOwnedObject(id)
            if obj then
                Rods.disable_flasher(obj) 
            end
        end
    end,
    entities = {
        {"cyr-moderator-rod", {-1, -3}},
        {"cyr-fuel-rod", {-2, -3}},
        {"cyr-moderator-rod", {1, -3}},
        {"cyr-control-rod", {0, -3}},
        {"cyr-fuel-rod", {0, -4}},
        {"cyr-fuel-rod", {2, -3}},
        {"cyr-moderator-rod", {-3, -1}},
        {"cyr-fuel-rod", {-3, -2}},
        {"cyr-control-rod", {-1, -2}},
        {"cyr-control-rod", {-2, -1}},
        {"cyr-fuel-rod", {-1, -1}},
        {"cyr-control-rod", {-2, -2}},
        {"cyr-control-rod", {1, -2}},
        {"cyr-fuel-rod", {1, -1}},
        {"cyr-moderator-rod", {0, -1}},
        {"cyr-fuel-rod", {0, -2}},
        {"cyr-control-rod", {2, -1}},
        {"cyr-moderator-rod", {3, -1}},
        {"cyr-control-rod", {2, -2}},
        {"cyr-fuel-rod", {3, -2}},
        {"cyr-moderator-rod", {-3, 1}},
        {"cyr-control-rod", {-3, 0}},
        {"cyr-fuel-rod", {-4, 0}},
        {"cyr-control-rod", {-2, 1}},
        {"cyr-fuel-rod", {-1, 1}},
        {"cyr-moderator-rod", {-1, 0}},
        {"cyr-fuel-rod", {-2, 0}},
        {"cyr-fuel-rod", {1, 1}},
        {"cyr-moderator-rod", {1, 0}},
        {"cyr-moderator-rod", {0, 1}},
        {"cyr-fuel-rod", {0, 0}},
        {"cyr-control-rod", {2, 1}},
        {"cyr-moderator-rod", {3, 1}},
        {"cyr-control-rod", {3, 0}},
        {"cyr-fuel-rod", {2, 0}},
        {"cyr-fuel-rod", {4, 0}},
        {"cyr-fuel-rod", {-3, 2}},
        {"cyr-control-rod", {-1, 2}},
        {"cyr-moderator-rod", {-1, 3}},
        {"cyr-control-rod", {-2, 2}},
        {"cyr-fuel-rod", {-2, 3}},
        {"cyr-control-rod", {1, 2}},
        {"cyr-moderator-rod", {1, 3}},
        {"cyr-control-rod", {0, 3}},
        {"cyr-fuel-rod", {0, 2}},
        {"cyr-control-rod", {2, 2}},
        {"cyr-fuel-rod", {3, 2}},
        {"cyr-fuel-rod", {2, 3}},
        {"cyr-fuel-rod", {0, 4}},
    }
}

---@param player LuaPlayer
function explorer.close(player)
    local gui = player.gui.screen[explorer.root]
    if gui then gui.destroy() end
    player.set_shortcut_toggled("control-your-rods-explorer", false)
end

---@param player LuaPlayer
function explorer.open(player)
    explorer.close(player)
    player.set_shortcut_toggled("control-your-rods-explorer", true)
    local gui = player.gui.screen
    local container = gui.add{
        type = "frame",
        name=explorer.root,
        direction = "vertical",
        style = "frame",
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
        caption = {"nuclearcraft.explorer-gui-label"}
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
        name = "explorer_gui_close_button",
        type = "sprite-button",
        style = "close_button",
    } --[[@as LuaGuiElement.add_param.base]]
    close_button.style.horizontal_align = "right"
    close_button.sprite = "utility.close"
    local inside_flow = container.add{
        type = "flow",
        direction = "horizontal",
        name = "flow",
        style = "inset_frame_container_horizontal_flow"
    } --[[@as LuaGuiElement.add_param.base]]
    local tab_frame = inside_flow.add{
        type = "frame",
        name = "tab_frame",
        style = "inside_shallow_frame",
    } --[[@as LuaGuiElement.add_param.base]]
    local tab_flow = tab_frame.add{
        type = "flow",
        direction = "vertical",
        name = "tab_flow",
    } --[[@as LuaGuiElement.add_param.base]]
    tab_flow.style.vertical_spacing = 0
    tab_flow.add{
        type = "button",
        style = "list_box_item",
        name = "explore-reactors",
        caption = {"nuclearcraft.explore-reactors"},
    } --[[@as LuaGuiElement.add_param.base]].style.horizontally_stretchable = true
    tab_flow.add{
        type = "button",
        style = "list_box_item",
        name = "explore-reactor-interface",
        caption = {"nuclearcraft.explore-reactor-interface"},
    } --[[@as LuaGuiElement.add_param.base]].style.horizontally_stretchable = true
    tab_flow.add{
        type = "button",
        style = "list_box_item",
        name = "explore-fuel-rods",
        caption = {"nuclearcraft.explore-fuel-rods"},
    } --[[@as LuaGuiElement.add_param.base]].style.horizontally_stretchable = true
    tab_flow.add{
        type = "button",
        style = "list_box_item",
        name = "explore-control-rods",
        caption = {"nuclearcraft.explore-control-rods"},
    } --[[@as LuaGuiElement.add_param.base]].style.horizontally_stretchable = true
    tab_flow.add{
        type = "button",
        style = "list_box_item",
        name = "explore-moderator-rods",
        caption = {"nuclearcraft.explore-moderator-rods"},
    } --[[@as LuaGuiElement.add_param.base]].style.horizontally_stretchable = true
    tab_flow.add{
        type = "button",
        style = "list_box_item",
        name = "explore-reflector-rods",
        caption = {"nuclearcraft.explore-reflector-rods"},
    } --[[@as LuaGuiElement.add_param.base]].style.horizontally_stretchable = true
    tab_flow.add{
        type = "button",
        style = "list_box_item",
        name = "explore-steam-channels",
        caption = {"nuclearcraft.explore-steam-channels"},
    } --[[@as LuaGuiElement.add_param.base]].style.horizontally_stretchable = true
    tab_flow.add{
        type = "button",
        style = "list_box_item",
        name = "explore-neutron-flux",
        caption = {"nuclearcraft.explore-neutron-flux"},
    } --[[@as LuaGuiElement.add_param.base]].style.horizontally_stretchable = true
    tab_flow.add{
        type = "button",
        style = "list_box_item",
        name = "explore-formula",
        caption = {"nuclearcraft.explore-formula"},
    } --[[@as LuaGuiElement.add_param.base]].style.horizontally_stretchable = true
    for _, character in ipairs(Formula.get_sorted_characteristics()) do
        tab_flow.add{
            type = "button",
            style = "list_box_item",
            name = "explore-certain-formula-"..character.name,
            caption = {"nuclearcraft.explore-formula-"..character.name},
        } --[[@as LuaGuiElement.add_param.base]].style.horizontally_stretchable = true
    end
    tab_flow.add{
        type = "empty-widget",
        style = "entity_frame_filler"
    } --[[@as LuaGuiElement.add_param.base]].style.vertically_stretchable = true
    local inside_frame = inside_flow.add{
        type = "scroll-pane",
        name = "inside_frame",
        style = "naked_scroll_pane",
        direction = "vertical",
    } --[[@as LuaGuiElement.add_param.base]]
    container.style.natural_height = explorer.natural_height
    inside_frame.style.width = 900
    inside_frame.style.maximal_height = explorer.natural_height
    inside_frame.style.natural_height = explorer.natural_height
    inside_frame.style.vertically_stretchable = true
    player.opened = container
    local welcome_frame = inside_frame.add{
        type = "frame",
        style = "inside_deep_frame",
    } --[[@as LuaGuiElement.add_param.base]]
    welcome_frame.style.vertically_stretchable = true
    welcome_frame.style.horizontally_stretchable = true
    local welcome_flow = welcome_frame.add{
        type = "flow",
        direction = "vertical",
    } --[[@as LuaGuiElement.add_param.base]]
    welcome_flow.style.horizontal_align = "center"
    welcome_flow.style.vertical_align = "center"
    welcome_flow.style.vertically_stretchable = true
    welcome_flow.style.horizontally_stretchable = true
    welcome_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-welcome"}
    } --[[@as LuaGuiElement.add_param.base]]
end

---@param event EventData.on_gui_click
---@param player LuaPlayer
function explorer.player_clicked_gui(event, player)
    local root = player.gui.screen[explorer.root]
    if not root then
        return
    end
    if not event.element.valid then
        return
    end
    local elem_name = event.element.name
    if elem_name == "explorer_gui_close_button" then
        explorer.close(player)
        return
    elseif elem_name == "explore-reactors" then
        explorer.reactor_tab(root)
    elseif elem_name == "explore-fuel-rods" then
        explorer.fuel_rod_tab(root)
    elseif elem_name == "explore-control-rods" then
        explorer.control_rod_tab(root)
    elseif elem_name == "explore-moderator-rods" then
        explorer.moderator_tab(root)
    elseif elem_name == "explore-reflector-rods" then
        explorer.reflector_tab(root)
    elseif elem_name == "explore-steam-channels" then
        explorer.steam_channel_tab(root)
    elseif elem_name == "explore-neutron-flux" then
        explorer.flux_tab(root)
    elseif elem_name == "explore-reactor-interface" then
        explorer.interface_tab(root)
    elseif elem_name == "explore-formula" then
        explorer.explore_formula(root)
    elseif elem_name:find("^explore%-certain%-formula%-") then
        explorer.explore_certain_formula(root, elem_name)
    elseif elem_name == "flux_cursor_up" then
        local graph = storage.graphs[event.element.parent.parent.parent.parent.tags.flux] ---@diagnostic disable-line -- TODO: reenable diagnostics 
        if not graph then
            WARN("Couldn't get graph \""..tostring(graph).."\"")
            return 
        end
        Cameras.next_selected_return(graph)
    end
end

local function lbfix(element, other)
    element.style.single_line = false
    element.style.left_padding = 10
    element.style.right_padding = 5
    if other then
        for k, v in pairs(other) do
            element.style[k] = v
        end
    end
    return element
end

---@param root LuaGuiElement
---@return LuaGuiElement
function explorer.create_footer_flow(root)
    local footer = root.flow.inside_frame.add{
        type = "frame",
        name = "footer_frame",
        style = "tips_and_tricks_subfooter",
        direction = "vertical",
    } --[[@as LuaGuiElement.add_param.base]]
    footer.style.vertically_stretchable = false
    local footer_inside_frame = footer.add{
        type = "frame",
        name = "footer_inside_frame",
        style = "inside_deep_frame",
        direction = "vertical",
    } --[[@as LuaGuiElement.add_param.base]]
    local stretchable_widget = footer.add{
        type = "empty-widget",
    } --[[@as LuaGuiElement.add_param.base]]
    stretchable_widget.style.vertically_stretchable = true
    return footer_inside_frame
end

---@param element LuaGuiElement
---@return LuaGuiElement
local function fix_camera(element)
    element.style.horizontally_stretchable = true
    element.style.vertically_stretchable = true
    element.style.natural_width = 150
    element.style.natural_height = 500
    return element
end

---@param root LuaGuiElement
function explorer.explore_formula(root)
    local inside_frame = root.flow.inside_frame
    explorer.reset_inside_frame(inside_frame)
    local footer_flow = explorer.create_footer_flow(root)

    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-formula-label"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    footer_flow.add{
        type = "line",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-formula-explanation"},
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-formula-graphs-header"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-formula-graphs-explanation"},
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-formula-graphs-but-how-do-they-work-header"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-formula-graphs-but-how-do-they-work-explanation"},
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-formula-graphs-power-header"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-formula-graphs-power-explanation"},
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-formula-graphs-flux-header"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-formula-graphs-flux-explanation"},
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-formula-graphs-efficiency-header"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-formula-graphs-efficiency-explanation"},
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-formula-graphs-example-header"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-formula-graphs-example-explanation"},
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-formula-common-formulas-header"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-formula-common-formulas-explanation"},
    } --[[@as LuaGuiElement.add_param.base]])
end

function explorer.reset_inside_frame(inside_frame)
    inside_frame.clear()
    inside_frame.tags = {}
end

---@alias IntegrationArgDropdownIndicies 1|2|3
local IntegrationArgDropdownIndicies_v = 3

---@class ExplorerFormulaSpec
---@field type "flux"|"power"|"efficiency"
---@field effective_flux_mode "input"|"output"
---@type table<IntegrationArgDropdownIndicies, ExplorerFormulaSpec>
explorer.formula_specifications = {
    {type="flux", effective_flux_mode="input"},
    {type="power", effective_flux_mode="input"},
    {type="efficiency", effective_flux_mode="input"},
}

---@param character FuelCharacteristic
---@param type Argname|Argnumber
---@return number, number
function explorer.expected_maximum_for(character, type)
    type = Formula.argnum_to_argname(type)
    local default = character.prototype.explorer_settings[type.."_default"]
    local maximum = character.prototype.explorer_settings[type.."_maximum"]
    local lut = {s=100, f=100, t=2500}
    return default or lut[type], maximum or lut[type]
end

---@param root LuaGuiElement
---@param elem_name string
function explorer.explore_certain_formula(root, elem_name)
    local name = elem_name:gsub("^explore%-certain%-formula%-", "")
    local character = Formula.characteristics[name]
    if not character then
        return
    end
    local inside_frame = root.flow.inside_frame
    explorer.reset_inside_frame(inside_frame)
    local subheader = inside_frame.add{
        type = "flow",
        name = "subheader-frame",
        direction = "horizontal",
    } --[[@as LuaGuiElement.add_param.flow]]
    subheader.add{
        type = "label",
        caption = {"nuclearcraft.character-"..character.name},
        style = "frame_title",
    } --[[@as LuaGuiElement.add_param.base]]

    local description_frame = inside_frame.add{
            type = "frame",
            name = "description_frame",
            direction = "vertical",
            style = "inside_shallow_frame"
    } --[[@as LuaGuiElement.add_param.base]]
    description_frame.add{type="empty-widget"} --[[@as LuaGuiElement.add_param]].style.height = 10
    local description_label = description_frame.add{
        type = "label",
        caption = character.prototype.description
    } --[[@as LuaGuiElement.add_param]]
    description_label.style.single_line = false
    description_label.style.left_padding = 10
    description_label.style.right_padding = 5
    description_frame.add{type="empty-widget"} --[[@as LuaGuiElement.add_param]].style.height = 10
    local tags = {}
    for _, formula in pairs(explorer.formula_specifications) do
        local using = formula.type
        local xmax_default, xmax_max = explorer.expected_maximum_for(character, character[using.."_significant_variable"])
        local frame = inside_frame.add{
            type = "frame",
            name = using.."_frame",
            direction = "horizontal",
            style = "inside_deep_frame"
        } --[[@as LuaGuiElement.add_param.base]]
        local significant_variable = Formula.argname_to_argnum(character[using.."_significant_variable"])
        local camera_cfg = Cameras.get_or_create_graph{
            name = "formula-explorer-"..using.."-"..character.name,
            func = character.prototype[using] --[[@as string]],
            argc = 3,
            integration_arg = significant_variable,
            force_regenerate = true,
            width = 500,
            height = 250,
            x_min = 0,
            x_max = xmax_default,
            return_labels = Formula.return_labels[using]
        } --[[@as GraphCreationConfig]]
        camera_cfg.tags = {input=formula.effective_flux_mode}
        Cameras.rename_graph_axis(camera_cfg, {
            x={"nuclearcraft.graph-label-"..camera_cfg.tags.input.."-"..explorer.reverse_val_to_arg_map[significant_variable]},
            y=camera_cfg.y_axis_name
        } --[[@as Graph.rename_graph_axis_cfg]])
        tags[using] = camera_cfg.name
        local camera_frame = frame.add{
            type = "frame",
            direction = "vertical",
            style = "inside_shallow_frame_with_padding",
        } --[[@as LuaGuiElement.add_param.base]]
        local label = camera_frame.add{
            type = "label",
            caption = {"", {"nuclearcraft."..using}},
            style = "subheader_caption_label",
        } --[[@as LuaGuiElement.add_param.base]]
        label.style.top_margin = 5
        label.style.left_margin = 10
        local widget = camera_frame.add{
            type = "empty-widget",
            style = "draggable_space"
        } --[[@as LuaGuiElement.add_param.base]]
        widget.style.vertically_stretchable = true
        local camera_camera_frame = camera_frame.add{
            type = "frame",
            direction = "vertical",
            style = "inside_deep_frame",
        } --[[@as LuaGuiElement.add_param.base]]
        local camera = camera_camera_frame.add{
            type = "camera",
            name = using.."-formula-camera",
            position = camera_cfg.position,
            surface_index = camera_cfg.surface.index,
            zoom = camera_cfg.zoom,
        } --[[@as LuaGuiElement.add_param.base]]
        camera.style.natural_width = math.ceil(camera_cfg.px_width)
        camera.style.natural_height = math.ceil(camera_cfg.px_height)
        local control_frame = frame.add{
            type = "frame",
            name = using.."_control_frame",
            style = "inside_shallow_frame_with_padding",
            direction = "vertical",
        } --[[@as LuaGuiElement.add_param.base]]
        control_frame.add{
            type = "label",
            caption = {"nuclearcraft.integration-arg"},
        } --[[@as LuaGuiElement.add_param.base]]
        local integration_arg_flow = control_frame.add{
            type = "flow",
            direction = "horizontal",
            name = using.."_integration_arg_flow",
        } --[[@as LuaGuiElement.add_param.base]]
        local items = {
                {"nuclearcraft.dropdown-slow-flux"},
                {"nuclearcraft.dropdown-fast-flux"},
                {"nuclearcraft.dropdown-temperature"},
            }
        local dropdown = integration_arg_flow.add{
            type = "drop-down",
            name = using.."_integration_arg",
            items = items,
            selected_index = Formula.argname_to_argnum(significant_variable),
        } --[[@as LuaGuiElement.add_param.base]]
        dropdown.tags = {character_name=character.name}
        if IntegrationArgDropdownIndicies_v ~= #items then
            error("The number of integration dropdowns in the typechecker doesn't match the actual number")
        end
        control_frame.add{
            type = "label",
            caption = {"nuclearcraft.x-max-slider"},
        } --[[@as LuaGuiElement.add_param.base]]
        local max_slider_flow = control_frame.add{
            type = "flow",
            direction = "horizontal",
            name = using.."_x_max_flow"
        } --[[@as LuaGuiElement.add_param.base]]
        max_slider_flow.add{
            type = "slider",
            name = using.."_x_max",
            minimum_value = 1,
            maximum_value = xmax_max,
            value = xmax_default,
        } --[[@as LuaGuiElement.add_param.base]]
        max_slider_flow.add{
            type = "textfield",
            name = using.."_x_max_textfield",
            numeric = true,
            allow_decimal = false,
            allow_negative = false,
            lose_focus_on_confirm = true,
            text = tostring(xmax_default),
            style = "slider_value_textfield",
        } --[[@as LuaGuiElement.add_param.base]]
        control_frame.add{
            type = "label",
            caption = {"nuclearcraft.cursor-position"},
        } --[[@as LuaGuiElement.add_param.base]]
        local cursor_pos_flow = control_frame.add{
            type = "flow",
            direction = "horizontal",
            name = using.."_cursor_flow"
        } --[[@as LuaGuiElement.add_param.base]]
        cursor_pos_flow.add{
            type = "slider",
            name = using.."_cursor_slider",
            minimum_value = 0,
            maximum_value = 1,
            discrete_values = false,
            value = 0,
        } --[[@as LuaGuiElement.add_param.base]]
        cursor_pos_flow.add{
            type = "textfield",
            name = using.."_cursor_textfield",
            numeric = true,
            allow_decimal = true,
            allow_negative = false,
            lose_focus_on_confirm = true,
            text = "0",
            style = "slider_value_textfield",
        } --[[@as LuaGuiElement.add_param.base]]
        cursor_pos_flow.add{
            type = "sprite-button",
            name = using.."_cursor_up",
            style = "button",
            caption = {"nuclearcraft.switch-line"}
        } --[[@as LuaGuiElement.add_param.base]]
        local function create_arg_modifier(modify, min, max)
            local enabled = true
            if explorer.val_to_arg_map[modify] == significant_variable then
                enabled = false
            end
            control_frame.add{
                type = "label",
                caption = {"nuclearcraft.arg-"..modify}
            } --[[@as LuaGuiElement.add_param.base]]
            local flow = control_frame.add{
                type = "flow",
                name = using.."_"..modify.."_flow",
                direction = "horizontal",
            } --[[@as LuaGuiElement.add_param.base]]
            local slider=flow.add{
                type = "slider",
                name = using.."_"..modify.."_autogenmodify_slider",
                minimum_value = min,
                maximum_value = max,
                value = min,
            } --[[@as LuaGuiElement.add_param.base]]
            local textfield=flow.add{
                type = "textfield",
                name = using.."_"..modify.."_autogenmodify_textfield",
                numeric = true,
                allow_decimal = false,
                allow_negative = false,
                lose_focus_on_confirm = true,
                text = tostring(min),
                style = "slider_value_textfield",
            } --[[@as LuaGuiElement.add_param.base]]
            slider.enabled = enabled
            textfield.enabled = enabled
        end
        create_arg_modifier("slow_flux", 0, character.prototype.explorer_settings.s_maximum or character.prototype.explorer_settings.s_default or 40)
        create_arg_modifier("fast_flux", 0, character.prototype.explorer_settings.f_maximum or character.prototype.explorer_settings.f_default or 40)
        create_arg_modifier("temperature", 0, character.prototype.explorer_settings.t_maximum or character.prototype.explorer_settings.t_default or 2500)
    end
    inside_frame.tags = tags
end

---@param elem LuaGuiElement
function explorer.on_gui_selection_state_changed(elem)
    if elem.name:find("_integration_arg$") then
        local elem_type = elem.name:gsub("_integration_arg$", "")
        local graph_name = elem.parent.parent.parent.parent.tags[elem_type] --[[@as string]] ---@diagnostic disable-line -- TODO: reenable diagnostics 
        local graph = storage.graphs[graph_name]
        if not graph then
            WARN("Couldn't get graph \""..tostring(graph_name).."\"")
            return
        end
        local character = Formula.characteristics[elem.tags.character_name or Formula.reserved_character_name]
        if not character then
            WARN("Couldn't get characteristic \""..tostring(elem.tags.character_name or Formula.reserved_character_name).."\"")
            return
        end
        for arg_name, arg in pairs(explorer.val_to_arg_map) do
            local enabled = true
            if arg == elem.selected_index then
                enabled = false
            end
            local control_flow = elem.parent.parent.parent.parent[elem_type.."_frame"][elem_type.."_control_frame"][elem_type.."_"..arg_name.."_flow"] --[[@as LuaGuiElement]] ---@diagnostic disable-line -- TODO: reenable diagnostics 
            control_flow[elem_type.."_"..arg_name.."_autogenmodify_slider"].enabled = enabled
            control_flow[elem_type.."_"..arg_name.."_autogenmodify_textfield"].enabled = enabled
        end
        Cameras.set_graph_integration_arg(graph, elem.selected_index)
        Cameras.rename_graph_axis(graph, {
            x={"nuclearcraft.graph-label-"..graph.tags.input.."-"..explorer.reverse_val_to_arg_map[elem.selected_index]},
            y=graph.y_axis_name
        } --[[@as Graph.rename_graph_axis_cfg]])
        local max_slider_flow = elem.parent.parent[elem_type.."_x_max_flow"] --[[@as LuaGuiElement]] ---@diagnostic disable-line -- TODO: reenable diagnostics 
        local slider = max_slider_flow[elem_type.."_x_max"] --[[@as LuaGuiElement]]
        local textfield = max_slider_flow[elem_type.."_x_max_textfield"] --[[@as LuaGuiElement]]
        local xmax_default, xmax_max = explorer.expected_maximum_for(character, elem.selected_index --[[@as IntegrationArgDropdownIndicies]])
        local slider_name = slider.name
        local textfield_name = textfield.name
        local slider_min = slider.get_slider_minimum()
        max_slider_flow.clear()
        max_slider_flow.add{
            type = "slider",
            name = slider_name,
            minimum_value = slider_min,
            maximum_value = xmax_max,
            value = xmax_default,
        } --[[@as LuaGuiElement.add_param.base]]
        max_slider_flow.add{
            type = "textfield",
            name = textfield_name,
            numeric = true,
            allow_decimal = false,
            allow_negative = false,
            lose_focus_on_confirm = true,
            text = tostring(xmax_default),
            style = "slider_value_textfield",
        } --[[@as LuaGuiElement.add_param.base]]
        Cameras.set_graph_x_range(graph, graph.x_min, xmax_default)
    end
end

explorer.val_to_arg_map = {
    ["slow_flux"] = 1,
    ["fast_flux"] = 2,
    ["temperature"] = 3,
}

explorer.reverse_val_to_arg_map = {}
for k, v in pairs(explorer.val_to_arg_map) do
    explorer.reverse_val_to_arg_map[v] = k
end

---@param elem LuaGuiElement
function explorer.on_value_changed(elem)
    if elem.name:find("_x_max$") then
        local elem_type = elem.name:gsub("_x_max$", "")
        local graph_name = elem.parent.parent.parent.parent.tags[elem_type] --[[@as string]] ---@diagnostic disable-line -- TODO: reenable diagnostics 
        local graph = storage.graphs[graph_name]
        if not graph then
            WARN("Couldn't get the graph \""..tostring(graph_name).."\"")
            return
        end
        elem.parent[elem_type.."_x_max_textfield"].text = tostring(elem.slider_value) ---@diagnostic disable-line -- TODO: reenable diagnostics 
        Cameras.set_graph_x_range(graph, graph.x_min, elem.slider_value)
    elseif elem.name:find("_cursor_slider$") then
        local elem_type = elem.name:gsub("_cursor_slider$", "")
        local graph_name = elem.parent.parent.parent.parent.tags[elem_type] --[[@as string]] ---@diagnostic disable-line -- TODO: reenable diagnostics 
        local graph = storage.graphs[graph_name]
        if not graph then
            WARN("Couldn't get the graph \""..tostring(graph_name).."\"")
            return
        end
        Cameras.move_graph_cursor(graph, elem.slider_value - (graph.cursor or 0))
        elem.parent[elem_type.."_cursor_textfield"].text = Cameras.format_number(Cameras.map_cursor_pos(graph, graph.cursor --[[@as number graph.cursor will never be nil because a call to move_graph_cursor sets it]])) ---@diagnostic disable-line -- TODO: reenable diagnostics 
    elseif elem.name:find("_autogenmodify_slider$") then
        local elem_type = elem.name:gsub("_.-_autogenmodify_slider$", "")
        local _, _, integration_arg = elem.name:find(elem_type.."_(.-)_autogenmodify_slider$")
        local graph_name = elem.parent.parent.parent.parent.tags[elem_type] --[[@as string]] ---@diagnostic disable-line -- TODO: reenable diagnostics 
        local graph = storage.graphs[graph_name]
        if not graph then
            WARN("Couldn't get the graph \""..tostring(graph_name).."\"")
            return
        end
        elem.parent[elem_type.."_"..integration_arg.."_autogenmodify_textfield"].text = tostring(elem.slider_value) ---@diagnostic disable-line -- TODO: reenable diagnostics 
        graph.args[explorer.val_to_arg_map[integration_arg]] = elem.slider_value
        Cameras.generate_graph(graph)
        if graph.cursor then
            Cameras.move_graph_cursor(graph, 0)
        end
    end
end

---@param elem LuaGuiElement
---@param text string
function explorer.gui_text_changed(elem, text)
    if elem.name:find("_cursor_textfield") then
        local elem_type = elem.name:gsub("_cursor_textfield", "")
        local numized = tonumber(text) --[[@as number?]]
        if numized then
            local graph_name = elem.parent.parent.parent.parent.tags[elem_type] --[[@as string]] ---@diagnostic disable-line -- TODO: reenable diagnostics
            local graph = storage.graphs[graph_name]
            if not graph then
                WARN("Couldn't get the graph \""..tostring(graph_name).."\"")
                return
            end
            numized = Cameras.unmap_cursor_pos(graph, numized)
            numized = math.min(math.max(numized, 0), 1)
            elem.parent[elem_type.."_cursor_slider"].slider_value = numized ---@diagnostic disable-line -- TODO: reenable diagnostics
            Cameras.move_graph_cursor(graph, numized - (graph.cursor or 0))
        end
    end
end

---@param root LuaGuiElement
function explorer.fuel_rod_tab(root)
    local inside_frame = root.flow.inside_frame
    explorer.reset_inside_frame(inside_frame)
    inside_frame.add{
        type = "label",
        name = "fuel-rod-label",
        caption = {"nuclearcraft.explorer-fuel-rod-label"},
        style = "frame_title"
    } --[[@as LuaGuiElement.add_param.base]]

    local camera_frame = inside_frame.add{
        type = "frame",
        name = "camera_frame",
        direction = "vertical",
        style = "inside_deep_frame"
    } --[[@as LuaGuiElement.add_param.base]]
    local camera = fix_camera(camera_frame.add{
        type = "camera",
        name = "fuel_rod_camera",
        surface_index = storage.camera_surface_index,
        position = Cameras.get_or_create("cyr-fuel-rod").position,
        zoom = Cameras.get_or_create("cyr-fuel-rod").zoom,
     --[[@as LuaGuiElement.add_param.base]]})
    disable_flash_on(Cameras.get_or_create("cyr-fuel-rod").entity)
    local footer_flow = explorer.create_footer_flow(root)

    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-fuel-rod-label"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    footer_flow.add{
        type = "line",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-fuel-rod-explanation"},
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-fuel-rod-stat-meltdown-header"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-fuel-rod-stat-meltdown"}
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-fuel-rod-stat-slow-cross-section-header"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-fuel-rod-stat-slow-cross-section"}
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-fuel-rod-stat-fast-cross-section-header"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-fuel-rod-stat-fast-cross-section"}
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "line",
    } --[[@as LuaGuiElement.add_param.base]]
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-fuel-rod-fuel-supply-header"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-fuel-rod-fuel-supply-explanation"},
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-fuel-rod-waste-removal-header"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-fuel-rod-waste-removal-explanation"},
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "line",
    } --[[@as LuaGuiElement.add_param.base]]
end

---@param root LuaGuiElement
function explorer.control_rod_tab(root)
    local inside_frame = root.flow.inside_frame
    explorer.reset_inside_frame(inside_frame)
    inside_frame.add{
        type = "label",
        name = "control-rod-label",
        caption = {"nuclearcraft.explorer-control-rod-label"},
        style = "frame_title"
    } --[[@as LuaGuiElement.add_param.base]]
    local camera_frame = inside_frame.add{
        type = "frame",
        name = "camera_frame",
        style = "inside_deep_frame",
    } --[[@as LuaGuiElement.add_param.base]]
    local camera = fix_camera(camera_frame.add{
        type = "camera",
        name = "control_rod_camera",
        surface_index = storage.camera_surface_index,
        position = Cameras.get_or_create("cyr-control-rod").position,
        zoom = Cameras.get_or_create("cyr-control-rod").zoom,
    } --[[@as LuaGuiElement.add_param.base]])
    disable_flash_on(Cameras.get_or_create("cyr-control-rod").entity)
    local footer_flow = explorer.create_footer_flow(root)
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-control-rod-label"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    footer_flow.add{
        type = "line",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-control-rod-explanation"}
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-control-rod-modes"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    footer_flow.add{
        type = "line",
    } --[[@as LuaGuiElement.add_param.base]]
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-control-rod-mode-normal"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-control-rod-mode-normal-explanation"}
    } --[[@as LuaGuiElement.add_param.base]], {left_padding=30})
    footer_flow.add{
        type = "line",
    } --[[@as LuaGuiElement.add_param.base]]
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-control-rod-mode-group"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-control-rod-mode-group-explanation"}
    } --[[@as LuaGuiElement.add_param.base]], {left_padding=30})
    footer_flow.add{
        type = "line",
    } --[[@as LuaGuiElement.add_param.base]]
end

---@param root LuaGuiElement
function explorer.moderator_tab(root)
    local inside_frame = root.flow.inside_frame
    explorer.reset_inside_frame(inside_frame)
    inside_frame.add{
        type = "label",
        name = "moderator-rod-label",
        caption = {"nuclearcraft.explorer-moderator-rod-label"},
        style = "frame_title"
    } --[[@as LuaGuiElement.add_param.base]]
    local camera_frame = inside_frame.add{
        type = "frame",
        name = "camera_frame",
        style = "inside_deep_frame",
    } --[[@as LuaGuiElement.add_param.base]]
    local camera = camera_frame.add{
        type = "camera",
        name = "moderator_rod_camera",
        surface_index = storage.camera_surface_index,
        position = Cameras.get_or_create("cyr-moderator-rod").position,
        zoom = Cameras.get_or_create("cyr-moderator-rod").zoom,
    } --[[@as LuaGuiElement.add_param.base]]
    disable_flash_on(Cameras.get_or_create("cyr-moderator-rod").entity)
    camera.style.horizontally_stretchable = true
    camera.style.vertically_stretchable = true
    camera.style.natural_height = explorer.camera_natural_height
    camera.style.minimal_height = explorer.camera_minimal_height
    local footer_flow = explorer.create_footer_flow(root)
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-moderator-rod-label"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    footer_flow.add{
        type = "line",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-moderator-rod-explanation"}
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "line",
    } --[[@as LuaGuiElement.add_param.base]]
end

---@param root LuaGuiElement
function explorer.reflector_tab(root)
    local inside_frame = root.flow.inside_frame
    explorer.reset_inside_frame(inside_frame)
    inside_frame.add{
        type = "label",
        name = "reflector-rod-label",
        caption = {"nuclearcraft.explorer-reflector-rod-label"},
        style = "frame_title"
    } --[[@as LuaGuiElement.add_param.base]]
    local camera_frame = inside_frame.add{
        type = "frame",
        name = "camera_frame",
        style = "inside_deep_frame",
    } --[[@as LuaGuiElement.add_param.base]]
    local structure = Cameras.get_or_create_structure(
        explorer.reflector_structure.prefab_name, 
        explorer.reflector_structure
        )
    local camera = camera_frame.add{
        type = "camera",
        name = "reflector_rod_camera",
        surface_index = storage.camera_surface_index,
        position = structure.position,
        zoom = 2,
    } --[[@as LuaGuiElement.add_param.base]]
    camera.style.horizontally_stretchable = true
    camera.style.vertically_stretchable = true
    camera.style.natural_height = explorer.camera_natural_height
    camera.style.minimal_height = explorer.camera_minimal_height
    local footer_flow = explorer.create_footer_flow(root)
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-reflector-rod-label"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    footer_flow.add{
        type = "line",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-reflector-rod-explanation"}
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-reflector-rod-bounce-distance"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-reflector-rod-bounce-distance-explanation"}
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-reflector-rod-bounce-limit"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-reflector-rod-bounce-limit-explanation"}
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "line",
    } --[[@as LuaGuiElement.add_param.base]]
end

---@param root LuaGuiElement
function explorer.steam_channel_tab(root)
    local inside_frame = root.flow.inside_frame
    explorer.reset_inside_frame(inside_frame)
    inside_frame.add{
        type = "label",
        name = "steam-channel-label",
        caption = {"nuclearcraft.explorer-steam-channel-label"},
        style = "frame_title"
    } --[[@as LuaGuiElement.add_param.base]]
    local camera_frame = inside_frame.add{
        type = "frame",
        name = "camera_frame",
        style = "inside_deep_frame",
    } --[[@as LuaGuiElement.add_param.base]]
    local structure = Cameras.get_or_create_structure(
        explorer.steam_channel_structure.prefab_name, 
        explorer.steam_channel_structure
        )
    local camera = camera_frame.add{
        type = "camera",
        name = "steam_channel_camera",
        surface_index = storage.camera_surface_index,
        position = structure.position,
        zoom = 2,
    } --[[@as LuaGuiElement.add_param.base]]
    camera.style.horizontally_stretchable = true
    camera.style.vertically_stretchable = true
    camera.style.natural_height = explorer.camera_natural_height
    camera.style.minimal_height = explorer.camera_minimal_height
    local footer_flow = explorer.create_footer_flow(root)
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-steam-channel-label"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    footer_flow.add{
        type = "line",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-steam-channel-explanation"}
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-steam-channel-moderation"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-steam-channel-moderation-explanation"}
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-steam-channel-cold"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-steam-channel-cold-explanation"}
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "line",
    } --[[@as LuaGuiElement.add_param.base]]
end

---@param root LuaGuiElement
function explorer.reactor_tab(root)
    local inside_frame = root.flow.inside_frame
    explorer.reset_inside_frame(inside_frame)
    inside_frame.add{
        type = "label",
        name = "reactor-label",
        caption = {"nuclearcraft.explorer-reactor-label"},
        style = "frame_title"
    } --[[@as LuaGuiElement.add_param.base]]
    local camera_frame = inside_frame.add{
        type = "frame",
        name = "camera_frame",
        style = "inside_deep_frame",
    } --[[@as LuaGuiElement.add_param.base]]
    local camera_spec = Cameras.get_or_create_structure("reactor", explorer.reactor_structure)
    local camera = camera_frame.add{
        type = "camera",
        name = "fuel_rod_camera",
        surface_index = storage.camera_surface_index,
        position = camera_spec.position,
        zoom = camera_spec.zoom,
    } --[[@as LuaGuiElement.add_param.base]]
    camera.style.horizontally_stretchable = true
    camera.style.vertically_stretchable = true
    camera.style.natural_height = explorer.camera_natural_height
    camera.style.minimal_height = explorer.camera_minimal_height
    local footer_flow = explorer.create_footer_flow(root)
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-reactor-label"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    footer_flow.add{
        type = "line",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-reactor-explanation"}
    } --[[@as LuaGuiElement.add_param.base]])
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-neutron-flux-label"}
    } --[[@as LuaGuiElement.add_param.base]], {left_padding=30,font = "default-semibold"})
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-fuel-rod-label"}
    } --[[@as LuaGuiElement.add_param.base]], {left_padding=30,font = "default-semibold"})
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-control-rod-label"}
    } --[[@as LuaGuiElement.add_param.base]], {left_padding=30,font = "default-semibold"})
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-moderator-rod-label"}
    } --[[@as LuaGuiElement.add_param.base]], {left_padding=30,font = "default-semibold"})
    footer_flow.add{
        type = "line",
    } --[[@as LuaGuiElement.add_param.base]]
end

---@param root LuaGuiElement
function explorer.flux_tab(root)
    local inside_frame = root.flow.inside_frame
    explorer.reset_inside_frame(inside_frame)
    inside_frame.add{
        type = "label",
        name = "neutron-flux-label",
        caption = {"nuclearcraft.explorer-neutron-flux-label"},
        style = "frame_title"
    } --[[@as LuaGuiElement.add_param.base]]
    local camera_frame = inside_frame.add{
        type = "frame",
        name = "camera_frame",
        style = "inside_deep_frame",
    } --[[@as LuaGuiElement.add_param.base]]
    local camera_spec = Cameras.get_or_create_structure("reactor", explorer.reactor_structure)
    local camera = camera_frame.add{
        type = "camera",
        name = "fuel_rod_camera",
        surface_index = storage.camera_surface_index,
        position = camera_spec.position,
        zoom = camera_spec.zoom,
    } --[[@as LuaGuiElement.add_param.base]]
    camera.style.horizontally_stretchable = true
    camera.style.vertically_stretchable = true
    camera.style.natural_height = explorer.camera_natural_height
    camera.style.minimal_height = explorer.camera_minimal_height
    local footer_flow = explorer.create_footer_flow(root)
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-neutron-flux-label"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    footer_flow.add{
        type = "line",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-neutron-flux-explanation"}
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-neutron-flux-where-does-it-come-from"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-neutron-flux-comes-from-fuel-rods"}
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-neutron-flux-where-does-it-go"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-neutron-flux-is-consumed"}
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-neutron-flux-what-is-slow-fast"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-neutron-flux-speed-explanation"}
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-neutron-flux-how-do-i-control-it"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-neutron-flux-control-rods"}
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "line",
    } --[[@as LuaGuiElement.add_param.base]]
end

---@param root LuaGuiElement
function explorer.interface_tab(root)
    local inside_frame = root.flow.inside_frame
    inside_frame.style.natural_width = 900
    inside_frame.style.horizontally_squashable = true
    inside_frame.clear()
    inside_frame.add{
        type = "label",
        name = "interface-label",
        caption = {"nuclearcraft.explorer-interface-label"},
        style = "frame_title"
    } --[[@as LuaGuiElement.add_param.base]]
    local camera_frame = inside_frame.add{
        type = "frame",
        name = "camera_frame",
        style = "inside_deep_frame",
    } --[[@as LuaGuiElement.add_param.base]]
    local camera = camera_frame.add{
        type = "camera",
        name = "interface_camera",
        surface_index = storage.camera_surface_index,
        position = Cameras.get_or_create("cyr-reactor-interface").position,
        zoom = Cameras.get_or_create("cyr-reactor-interface").zoom,
    } --[[@as LuaGuiElement.add_param.base]]
    disable_flash_on(Cameras.get_or_create("cyr-reactor-interface").entity)
    camera.style.horizontally_stretchable = true
    camera.style.vertically_stretchable = true
    camera.style.natural_height = explorer.camera_natural_height
    camera.style.minimal_height = explorer.camera_minimal_height
    local footer_flow = explorer.create_footer_flow(root)
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-interface-label"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    footer_flow.add{
        type = "line",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-interface-explanation"}
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-interface-mode-header"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    footer_flow.add{
        type = "line",
    } --[[@as LuaGuiElement.add_param.base]]
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-interface-mode-input-header"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-interface-mode-input-explanation"}
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-interface-mode-output-header"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-interface-mode-output-explanation"}
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-interface-mode-group-header"},
        style = "subheader_caption_label",
    } --[[@as LuaGuiElement.add_param.base]]
    lbfix(footer_flow.add{
        type = "label",
        caption = {"nuclearcraft.explorer-interface-mode-group-explanation"}
    } --[[@as LuaGuiElement.add_param.base]])
    footer_flow.add{
        type = "line",
    } --[[@as LuaGuiElement.add_param.base]]
end

explorer.pages = {
    ["fuel-rod"] = explorer.fuel_rod_tab,
    ["control-rod"] = explorer.control_rod_tab,
    ["moderator-rod"] = explorer.moderator_tab,
    ["reflector-rod"] = explorer.reflector_tab,
    ["reactor-interface"] = explorer.interface_tab,
}

function explorer.setup()
    explorer.on_load()    
end

function explorer.on_load()
    for name, _ in pairs(Formula.characteristics) do
        explorer.pages["formula-"..name] = function(root)
            explorer.explore_certain_formula(root, "explore-certain-formula-"..name)
        end
    end
end

---@param name string
---@return boolean
function explorer.has_page(name)
    if explorer.pages[name] then
        return true
    end
    return false
end

---@param name string
---@param player LuaPlayer
function explorer.open_page(name, player)
    if not explorer.has_page(name) then
        error("Cannot open page "..tostring(name))
    end
    explorer.open(player)
    local gui = player.gui.screen[explorer.root]
    if not gui then
        WARN("Expected player.gui.screen[explorer.root] to be non-nil")
        return
    end
    -- has_page above asserts that explorer.pages[name] is non-nil
    explorer.pages[name]--[[@as fun(root: LuaGuiElement)]](gui)
end

---@param event EventData.on_gui_closed
---@param player LuaPlayer
function explorer.on_close(event, player)
    if event.entity then
        return
    end
    if not event.element or not event.element.valid or event.element.name ~= explorer.root then
        return
    end
    explorer.close(player)
end

return explorer