local interface_gui = {}

local function first(tabl)
    local _, v = next(tabl)
    return v
end

interface_gui.root = "nc-reactor-interface"

---@param interface Interface
function interface_gui.on_object_destroyed(interface)
    for _, player in pairs(game.connected_players) do
        local gui = player.gui.relative[interface_gui.root]
        if not gui then
            goto continue
        end
        if not gui.tags.id then
            goto continue 
        end
        if storage.interfaces[gui.tags.id] == interface then
            interface_gui.close(player) 
        end
        ::continue::
    end
end

---@param player LuaPlayer
function interface_gui.close(player)
    local gui = player.gui.relative[interface_gui.root]
    if gui then gui.destroy() end
end

---@param root LuaGuiElement
---@return int
local function root_tags_id(root)
    return root.tags.id --[[@as int]]
end

---@param player LuaPlayer
---@param entity LuaEntity
function interface_gui.open(player, entity)
    if not entity or entity.name ~= Rods.interface_name then
        return
    end
    interface_gui.close(player)
    local gui = player.gui.relative
    local anchor = {gui=defines.relative_gui_type.container_gui, position=defines.relative_gui_position.left}
    local container = gui.add{
        type = "frame",
        name=interface_gui.root,
        anchor = anchor,
        direction = "vertical",
        tags = {id = script.register_on_object_destroyed(entity)},
        style = "inset_frame_container_frame"
    } --[[@as LuaGuiElement.add_param.base]]
    local label_flow = container.add{
        name = "label-flow",
        type = "flow",
        direction = "horizontal",
    } --[[@as LuaGuiElement.add_param.base]]
    label_flow.style.bottom_padding = 4
    label_flow.style.horizontally_stretchable = true
    label_flow.style.horizontal_spacing = 8
    local label = label_flow.add{
        name = "interface-gui-label",
        type = "label",
        style = "frame_title",
        caption = {"nuclearcraft.interface-gui-label-noreactor"}
    } --[[@as LuaGuiElement.add_param.base]]
    label.style.top_margin = -3
    label.style.bottom_padding = 3
    local inside_frame = container.add{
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
        caption = {"nuclearcraft.interface-switch-label"},
        style = "semibold_label"
    } --[[@as LuaGuiElement.add_param.base]]
    local switch_flow = inside_frame.add{
        type = "flow",
        direction = "horizontal",
        name = "switch_flow",
    } --[[@as LuaGuiElement.add_param.base]]
    switch_flow.add{
        type = "switch",
        name = "interface_mode",
        allow_none_state = true,
        left_label_caption = {"nuclearcraft.input-switch-state"},
        left_label_tooltip = {"nuclearcraft.input-switch-state-tooltip"},
        right_label_caption = {"nuclearcraft.output-switch-state"},
        right_label_tooltip = {"nuclearcraft.output-switch-state-tooltip"},
    } --[[@as LuaGuiElement.add_param.base]]
    inside_frame.add{
        type = "line",
        style = "line",
    } --[[@as LuaGuiElement.add_param.base]]
    local waste_flow = inside_frame.add{
        type = "flow",
        direction = "vertical",
        name = "waste_flow",
    } --[[@as LuaGuiElement.add_param.base]]
    local circuit_flow = inside_frame.add{
        type = "flow",
        direction = "vertical",
        name = "circuit_flow"
    } --[[@as LuaGuiElement.add_param.base]]
    local update_rate_flow = inside_frame.add{
        type = "flow",
        direction = "vertical",
        name = "update_rate_flow"
    } --[[@as LuaGuiElement.add_param.base]]
    local button_flow = inside_frame.add{
        type = "flow",
        name = "button_flow",
        direction = "horizontal",
    } --[[@as LuaGuiElement.add_param.base]]
    button_flow.add{
        type = "button",
        name = "reactor-disassemble",
        style = "red_button",
        caption = {"nuclearcraft.reactor-disassemble"},
    } --[[@as LuaGuiElement.add_param.base]].style.horizontal_align = "left"
    button_flow.add{
        type = "empty-widget"
    } --[[@as LuaGuiElement.add_param]].style.horizontally_stretchable = true
    button_flow.add{
        type = "button",
        name = "reactor-pause-unpause",
        style = "red_button",
        caption = {"nuclearcraft.reactor-pause"},
        tooltip = {"nuclearcraft.reactor-pause-tooltip"}
    } --[[@as LuaGuiElement.add_param.base]].style.horizontal_align = "center"
    button_flow.add{
        type = "empty-widget"
    } --[[@as LuaGuiElement.add_param]].style.horizontally_stretchable = true
    button_flow.add{
        type = "button",
        name = "reactor-assemble",
        style = "green_button",
        caption = {"nuclearcraft.reactor-assemble"},
    } --[[@as LuaGuiElement.add_param.base]].style.horizontal_align = "right"
    local extrabutton_flow = inside_frame.add{
        type = "flow",
        name = "extrabutton_flow",
        direction = "horizontal"
    } --[[@as LuaGuiElement.add_param]]
    extrabutton_flow.add{
        type = "empty-widget"
    } --[[@as LuaGuiElement.add_param]].style.horizontally_stretchable = true
    extrabutton_flow.add{
        type = "label",
        caption = {"nuclearcraft.reactor-autoassemble"}
    }--[[@as LuaGuiElement.add_param]]
    extrabutton_flow.add{
        type = "checkbox",
        name = "reactor-autoassemble",
        tooltip = {"nuclearcraft.reactor-autoassemble-info"},
        state = false,
    } --[[@as LuaGuiElement.add_param]].style.horizontal_align = "right"
    extrabutton_flow.add{
        type = "sprite",
        sprite = "info",
        name = "reactor-autoassemble-info",
        tooltip = {"nuclearcraft.reactor-autoassemble-info"}
    } --[[@as LuaGuiElement.add_param.base]].style.horizontal_align = "right"
    switch_flow.add{
        type = "empty-widget",
        style = "draggable_space",
        name = "widget",
    } --[[@as LuaGuiElement.add_param.base]].style.horizontally_stretchable = true
    local checkbox_flow = switch_flow.add{
        type = "flow",
        direction = "vertical",
        name = "checkbox_flow"
    } --[[@as LuaGuiElement.add_param.base]]
    local group_controller_flow = checkbox_flow.add{
        type = "flow",
        direction = "horizontal",
        name = "group_controller_flow"
    } --[[@as LuaGuiElement.add_param.base]]
    group_controller_flow.style.horizontal_align = "right"
    group_controller_flow.add{
        type = "empty-widget"
    } --[[@as LuaGuiElement.add_param.base]].style.horizontally_stretchable = true
    group_controller_flow.add{
        type = "label",
        name = "label",
        caption = {"nuclearcraft.group-controller"}
    } --[[@as LuaGuiElement.add_param.base]].style.horizontal_align = "right"
    group_controller_flow.add{
        type = "checkbox",
        name = "is_group_controller",
        tooltip = {"nuclearcraft.group-controller-tooltip"},
        state = false,
    } --[[@as LuaGuiElement.add_param.base]].style.horizontal_align = "right"
    group_controller_flow.add{
        type = "sprite",
        sprite = "info",
        name = "group_controller_info",
        tooltip = {"nuclearcraft.group-controller-tooltip"}
    } --[[@as LuaGuiElement.add_param.base]].style.horizontal_align = "right"
    local update_cb_flow = checkbox_flow.add{
        type = "flow",
        direction = "horizontal",
        name = "update_cb_flow"
    } --[[@as LuaGuiElement.add_param.base]]
    update_cb_flow.style.horizontal_align = "right"
    update_cb_flow.add{
        type = "empty-widget"
    } --[[@as LuaGuiElement.add_param.base]].style.horizontally_stretchable = true
    update_cb_flow.add{
        type = "label",
        name = "label",
        caption = {"nuclearcraft.update-controller"}
    } --[[@as LuaGuiElement.add_param.base]].style.horizontal_align = "right"
    update_cb_flow.add{
        type = "checkbox",
        name = "is_update_controller",
        tooltip = {"nuclearcraft.update-controller-tooltip"},
        state = false,
    } --[[@as LuaGuiElement.add_param.base]].style.horizontal_align = "right"
    update_cb_flow.add{
        type = "sprite",
        sprite = "info",
        name = "update_controller_info",
        tooltip = {"nuclearcraft.update-controller-tooltip"}
    } --[[@as LuaGuiElement.add_param.base]].style.horizontal_align = "right"
    local stats_pane_cb_flow = checkbox_flow.add{
        type = "flow",
        direction = "horizontal",
        name = "stats_pane_checkbox_flow",
    } --[[@as LuaGuiElement.add_param.base]]
    stats_pane_cb_flow.add{
        type = "empty-widget"
    } --[[@as LuaGuiElement.add_param.base]].style.horizontally_stretchable = true
    stats_pane_cb_flow.add{
        type = "label",
        name = "label",
        caption = {"nuclearcraft.show-stats-pane"}
    } --[[@as LuaGuiElement.add_param.base]].style.horizontal_align = "right"
    local show_stats_pane = stats_pane_cb_flow.add{
        type = "checkbox",
        name = "show_stats_pane",
        tooltip = {"nuclearcraft.show-stats-pane-tooltip"},
        state = false,
    } --[[@as LuaGuiElement.add_param.base]]
    show_stats_pane.style.horizontal_align = "right"
    show_stats_pane.state = storage.interfaces[root_tags_id(container)].show_statistics_pane or false
    stats_pane_cb_flow.add{
        type = "sprite",
        sprite = "info",
        name = "update_controller_info",
        tooltip = {"nuclearcraft.show-stats-pane-tooltip"}
    } --[[@as LuaGuiElement.add_param.base]].style.horizontal_align = "right"
    if storage.debug then
        button_flow.add{
            type = "button",
            name = "cyr-debug-reactor-explode",
            style = "red_button",
            caption = "Explode"
        } --[[@as LuaGuiElement.add_param.base]]
    end
    inside_frame.add{
        type = "line",
        style = "line",
    } --[[@as LuaGuiElement.add_param.base]]
    interface_gui.update(player)
end

---@param root LuaGuiElement
function interface_gui.destroy_waste_flow(root)
    root.frame.waste_flow.clear()
    root.frame.waste_flow.tags = {exists = false}
end

---@param root LuaGuiElement
function interface_gui.create_waste_flow(root)
    root.frame.waste_flow.tags = {exists = true}
    local flow = root.frame.waste_flow
    flow.add{
        type = "label",
        style = "semibold_label",
        caption = {"nuclearcraft.waste-filter"}
    } --[[@as LuaGuiElement.add_param.base]]
    local waste_filter = flow.add{
        type = "choose-elem-button",
        name = "waste_filter_button",
        style = "slot_button",
        elem_type = "item",
    } --[[@as LuaGuiElement.add_param.base]]
    local interface = storage.interfaces[root_tags_id(root)]
    if interface.output_item then
        waste_filter.elem_value = interface.output_item
    end
end

---@param root LuaGuiElement
function interface_gui.create_update_rate_flow(root)
    if root.frame.update_rate_flow.tags.exists then
        return
    end
    root.frame.switch_flow.checkbox_flow.update_cb_flow.is_update_controller.state = true
    root.frame.update_rate_flow.tags = {exists = true}
    local flow = root.frame.update_rate_flow
    flow.add{
        type = "label",
        style = "semibold_label",
        caption = {"nuclearcraft.update-controller-label"}
    } --[[@as LuaGuiElement.add_param.base]]
    local horizontal = flow.add{
        type = "flow",
        direction = "horizontal",
        name = "buttons"
    } --[[@as LuaGuiElement.add_param.base]]
    local filler = horizontal.add{
        type = "empty-widget",
        style = "draggable_space",
    } --[[@as LuaGuiElement.add_param.base]]
    local label = horizontal.add{
        type = "label",
        style = "semibold_label",
        caption = {"nuclearcraft.specify-update-rate"}
    } --[[@as LuaGuiElement.add_param.base]]
    filler.style.horizontally_stretchable = true
    local textbox = horizontal.add{
        type = "textfield",
        name = "update_rate_textbox",
        style = "slider_value_textfield",
        lose_focus_on_confirm = true,
    } --[[@as LuaGuiElement.add_param.base]]
    textbox.style.horizontal_align = "right"
    local interface = storage.interfaces[root_tags_id(root)]
    textbox.text = interface_gui.rate_as_str(interface)
    local confirm = horizontal.add{
        type = "sprite-button",
        name = "rate_confirm",
        style = "item_and_count_select_confirm",
        sprite = "utility.check_mark_dark_green"
    } --[[@as LuaGuiElement.add_param.base]]
    confirm.style.horizontal_align = "right"
end

---@param root LuaGuiElement
function interface_gui.create_circuit_flow(root)
    if root.frame.circuit_flow.tags.exists then
        return
    end
    root.frame.circuit_flow.tags = {exists = true}
    local flow = root.frame.circuit_flow
    flow.add{
        type = "label",
        style = "semibold_label",
        caption = {"nuclearcraft.insertion-circuit"}
    } --[[@as LuaGuiElement.add_param.base]]
    local button_flow = flow.add{
        type = "flow",
        direction = "horizontal",
        name = "buttons",
    } --[[@as LuaGuiElement.add_param.base]]
    local circuit_filter = button_flow.add{
        type = "choose-elem-button",
        name = "circuit_filter_button",
        style = "slot_button",
        elem_type = "signal",
    } --[[@as LuaGuiElement.add_param.base]]
    button_flow.add{
        type = "sprite",
        sprite = "info",
        tooltip = {"nuclearcraft.insertion-circuit-tooltip"}
    } --[[@as LuaGuiElement.add_param.base]]
    local filler_group_widget = button_flow.add{
        type = "empty-widget",
        style = "draggable_space",
    } --[[@as LuaGuiElement.add_param.base]]
    local group_label = button_flow.add{
        type = "label",
        style = "semibold_label",
        caption = {"nuclearcraft.specify-group"}
    } --[[@as LuaGuiElement.add_param.base]]
    filler_group_widget.style.horizontally_stretchable = true
    local textbox = button_flow.add{
        type = "textfield",
        name = "group_selector_textbox",
        style = "slider_value_textfield",
        lose_focus_on_confirm = true,
    } --[[@as LuaGuiElement.add_param.base]]
    textbox.style.horizontal_align = "right"
    local confirm = button_flow.add{
        type = "sprite-button",
        name = "group_confirm",
        style = "item_and_count_select_confirm",
        sprite = "utility.check_mark_dark_green"
    } --[[@as LuaGuiElement.add_param.base]]
    confirm.style.horizontal_align = "right"
    local interface = storage.interfaces[root_tags_id(root)]
    textbox.text = interface_gui.group_as_str(interface)
    circuit_filter.elem_value = interface.gsig
    local collision_flow = flow.add{
        type = "flow",
        direction = "horizontal",
        name = "collision_flow",
    } --[[@as LuaGuiElement.add_param.base]]
    local insertion_flow = flow.add{
        type = "flow",
        direction = "horizontal",
        name = "insertion_flow",
    } --[[@as LuaGuiElement.add_param.base]]
    insertion_flow.add{
        type = "label",
        style = "semibold_label",
        caption = {"nuclearcraft.group-insertion"}
    } --[[@as LuaGuiElement.add_param.base]]
    local insertion = insertion_flow.add{
        type = "progressbar",
        style = "production_progressbar",
        name = "group_insertion_progressbar"
    } --[[@as LuaGuiElement.add_param.base]]
    insertion.style.horizontally_squashable = true
    insertion.style.horizontally_stretchable = true
end

function interface_gui.destroy_update_rate_flow(root)
    root.frame.update_rate_flow.tags = {exists=false}
    root.frame.update_rate_flow.clear()
    root.frame.switch_flow.checkbox_flow.update_cb_flow.is_update_controller.state = false
end

---@param root LuaGuiElement
function interface_gui.destroy_circuit_flow(root)
    root.frame.circuit_flow.tags = {exists=false}
    root.frame.circuit_flow.clear()
end

local mmin = math.min
local mmax = math.max

---@param ... number?
---@return number
local function min(...)
    local args = {...}
    ---@type number?
    local current_min = nil
    for _, arg in pairs(args) do
        if current_min == nil or arg < current_min then
            current_min = arg 
        end
    end
    if current_min == nil then
        error("Expected at least one number to be passed to min")
    end
    return current_min
end

---@param ... number?
---@return number
local function max(...)
    local args = {...}
    ---@type number?
    local current_max = nil
    for _, arg in pairs(args) do
        if current_max == nil or arg > current_max then
            current_max = arg
        end
    end
    if current_max == nil then
        error("Expected at least one number to be passed to max")
    end
    return current_max
end

---@param value number
---@param postfix "W"|"J"|"eη"|"η"?
---@return string, string
local function format_number_with_unit(value, postfix)
    if value > 1000000000 then
        return string.format("%.2f", value / 1000000000), "G"..(postfix or "W")
    elseif value > 1000000 then
        return string.format("%.2f", value / 1000000), "M"..(postfix or "W")
    elseif value > 1000 then
        return string.format("%.2f", value / 1000), "k"..(postfix or "W")
    else
        return string.format("%.2f", value), (postfix or "W")
    end
end

---@param val number
---@return string
local function dfselector(val)
    if val < 10 then
        return "%.2f" 
    end
    if val < 100 then
        return "%.1f"
    end
    return "%.0f"
end

---@param a number
---@param b number
---@param c number
---@param postfix "W"|"J"
---@param format_str_selector fun(val: number): string
---@return string, string, string, string
local function format_numbers_with_best_unit(a, b, c, postfix, format_str_selector)
    local _max = max(a, b, c)
    local _, unit = format_number_with_unit(_max)
    unit = unit:gsub("W", "")
    if unit:len() == 0 then
        return string.format(format_str_selector(a), a),
            string.format(format_str_selector(b), b),
            string.format(format_str_selector(c), c), postfix
    elseif unit == "k" then
        return string.format(format_str_selector(a / 1000), a / 1000),
            string.format(format_str_selector(b / 1000), b / 1000),
            string.format(format_str_selector(c / 1000), c / 1000), "k"..postfix
    elseif unit == "M" then
        return string.format(format_str_selector(a / 1000000), a / 1000000),
            string.format(format_str_selector(b / 1000000), b / 1000000),
            string.format(format_str_selector(c / 1000000), c / 1000000), "M"..postfix
    elseif unit == "G" then
        return string.format(format_str_selector(a / 1000000000), a / 1000000000),
            string.format(format_str_selector(b / 1000000000), b / 1000000000),
            string.format(format_str_selector(c / 1000000000), c / 1000000000), "G"..postfix
    end
    return string.format(format_str_selector(a), a),
        string.format(format_str_selector(b), b),
        string.format(format_str_selector(c), c), ""
end

---@param val number
---@param over number
---@return number
local function safeavg(val, over)
    if over <= 0 then
        return 0
    end
    return val / over
end

---@param root LuaGuiElement
local function make_statistics_pane(root)
    if root.frame.stats_flow then
        return
    end
    local stats_flow = root.frame.add{
        type = "frame",
        name = "stats_flow",
        style = "inside_deep_frame",
        direction = "vertical",
    } --[[@as LuaGuiElement.add_param]]
    stats_flow.style.minimal_width = 425
    local total_power_stats_flow = stats_flow.add{
        type = "frame",
        name = "total_power_stats_flow",
        direction = "horizontal",
    } --[[@as LuaGuiElement.add_param]]
    total_power_stats_flow.add{
        type = "label",
        style = "subheader_caption_label",
        caption = {"nuclearcraft.total-core-power-label"},
    } --[[@as LuaGuiElement.add_param]]
    ---@param parent LuaGuiElement
    local function make_readability_widget(parent)
        local widget = parent.add{
            type = "empty-widget",
        } --[[@as LuaGuiElement.add_param]]
        widget.style.height = 12
        widget.style.horizontally_stretchable = true
        widget.style.vertical_align = "center"
    end
    make_readability_widget(total_power_stats_flow)
    total_power_stats_flow.add{
        type = "label",
        name = "label",
        caption = {"nuclearcraft.not-applicable"}
    } --[[@as LuaGuiElement.add_param]].style.horizontal_align = "right"
    local power_stats_flow = stats_flow.add{
        type = "frame",
        name = "power_stats_flow",
        direction = "horizontal"
    } --[[@as LuaGuiElement.add_param]]
    power_stats_flow.add{
        type = "label",
        style = "subheader_caption_label",
        caption = {"nuclearcraft.min-avg-max-power-label"},
    } --[[@as LuaGuiElement.add_param]]
    make_readability_widget(power_stats_flow)
    power_stats_flow.add{
        type = "label",
        name = "label",
        caption = {"nuclearcraft.not-applicable"}
    } --[[@as LuaGuiElement.add_param]].style.horizontal_align = "right"
    
    local total_burnup_stats_flow = stats_flow.add{
        type = "frame",
        name = "total_burnup_stats_flow",
        direction = "horizontal"
    } --[[@as LuaGuiElement.add_param]]
    total_burnup_stats_flow.add{
        type = "label",
        style = "subheader_caption_label",
        caption = {"nuclearcraft.total-core-burnup-label"},
    } --[[@as LuaGuiElement.add_param]]
    make_readability_widget(total_burnup_stats_flow)
    total_burnup_stats_flow.add{
        type = "label",
        name = "label",
        caption = {"nuclearcraft.not-applicable"}
    } --[[@as LuaGuiElement.add_param]].style.horizontal_align = "right"

    local burnup_stats_flow = stats_flow.add{
        type = "frame",
        name = "burnup_stats_flow",
        direction = "horizontal"
    } --[[@as LuaGuiElement.add_param]]
    burnup_stats_flow.add{
        type = "label",
        style = "subheader_caption_label",
        caption = {"nuclearcraft.min-avg-max-burnup-label"},
    } --[[@as LuaGuiElement.add_param]]
    
    make_readability_widget(burnup_stats_flow)
    burnup_stats_flow.add{
        type = "label",
        name = "label",
        caption = {"nuclearcraft.not-applicable"}
    } --[[@as LuaGuiElement.add_param]].style.horizontal_align = "right"

    local temp_stats_flow = stats_flow.add{
        type = "frame",
        name = "temp_stats_flow",
        direction = "horizontal"
    } --[[@as LuaGuiElement.add_param]]
    temp_stats_flow.add{
        type = "label",
        style = "subheader_caption_label",
        caption = {"nuclearcraft.min-avg-max-temperature-label"},
    } --[[@as LuaGuiElement.add_param]]
    
    make_readability_widget(temp_stats_flow)
    temp_stats_flow.add{
        type = "label",
        name = "label",
        caption = {"nuclearcraft.not-applicable"}
    } --[[@as LuaGuiElement.add_param]].style.horizontal_align = "right"

    local efficiency_stats_flow = stats_flow.add{
        type = "frame",
        name = "efficiency_stats_flow",
        direction = "horizontal"
    } --[[@as LuaGuiElement.add_param]]
    efficiency_stats_flow.add{
        type = "label",
        style = "subheader_caption_label",
        caption = {"nuclearcraft.min-avg-max-efficiency-label"},
    } --[[@as LuaGuiElement.add_param]]
    make_readability_widget(efficiency_stats_flow)
    efficiency_stats_flow.add{
        type = "label",
        name = "label",
        caption = {"nuclearcraft.not-applicable"}
    } --[[@as LuaGuiElement.add_param]].style.horizontal_align = "right"
end

---@param root LuaGuiElement
local function destroy_statistics_pane(root)
    if not root.frame.stats_flow then
        return 
    end
    root.frame.stats_flow.destroy()
end

---@param player LuaPlayer
function interface_gui.update(player)
    local root = player.gui.relative[interface_gui.root] --[[@as LuaGuiElement]]
    if not root or not root.tags or not root.tags.id or not storage.interfaces[root.tags.id] then
        return
    end
    local waste_flow = root.frame.waste_flow
    local interface = storage.interfaces[root_tags_id(root)] --[[@as Interface]]
    if interface.autoassemble then
        root.frame.extrabutton_flow["reactor-autoassemble"].state = true     
    else
        root.frame.extrabutton_flow["reactor-autoassemble"].state = false
    end
    local reactor_id = nil
    local gui_caption = {}
    if interface.reactor then
        reactor_id = interface.reactor.id
    end
    if interface.input then
        root.frame.switch_flow.interface_mode.switch_state = "left"
        if interface.reactor then
            gui_caption = {"nuclearcraft.interface-gui-label-input"}
        else
            gui_caption = {"nuclearcraft.interface-gui-label-input-noreactor"}
        end
        if waste_flow.tags.exists then
            interface_gui.destroy_waste_flow(root)
        end
    elseif interface.output then
        if interface.reactor then
            gui_caption = {"nuclearcraft.interface-gui-label-output"}
        else
            gui_caption = {"nuclearcraft.interface-gui-label-output-noreactor"}
        end
        root.frame.switch_flow.interface_mode.switch_state = "right"
        if not waste_flow.tags.exists then
            interface_gui.create_waste_flow(root)
        end
    else
        if interface.reactor then
            gui_caption = {"nuclearcraft.interface-gui-label"}
        else
            gui_caption = {"nuclearcraft.interface-gui-label-noreactor"}
        end
        root.frame.switch_flow.interface_mode.switch_state = "none"
        if waste_flow.tags.exists then
            interface_gui.destroy_waste_flow(root)
        end
    end
    if interface.show_statistics_pane then
        make_statistics_pane(root)
    else
        destroy_statistics_pane(root)
    end
    if interface.show_statistics_pane and interface.reactor then
        local min_temperature = nil
        local max_temperature = 0.0
        local sum_temperature = 0.0
        local temperature_c = 0.0

        local fuel_rod_c = 0.0

        ---@type number?
        local min_power = nil
        local max_power = 0.0
        local sum_power = 0.0
        
        ---@type number?
        local min_burnup = nil
        local max_burnup = 0.0
        local sum_burnup = 0.0

        ---@type number?
        local min_efficiency = nil
        local max_efficiency = 0.0
        local sum_efficiency = 0.0
        for _, connector in pairs(interface.reactor.connectors) do
            local owner = connector.owner
            if not owner then
                goto continue 
            end
            if owner.type == "fuel" then
                ---@cast owner FuelRod
                fuel_rod_c = fuel_rod_c + 1
                local power = owner.power * 1000000
                min_power = min(min_power, power)
                max_power = max(max_power, power)
                sum_power = sum_power + power
                local efficiency = owner.efficiency
                min_efficiency = min(min_efficiency, efficiency)
                max_efficiency = max(max_efficiency, efficiency)
                sum_efficiency = sum_efficiency + efficiency
                local burnup = 0.0
                if efficiency > 0 then
                    burnup = power / efficiency
                end
                min_burnup = min(min_burnup, burnup)
                max_burnup = max(max_burnup, burnup)
                sum_burnup = sum_burnup + burnup
            end
            local pipe = Rods.get_connector_heat_pipe(connector)
            if not pipe then
                goto continue
            end
            local temperature = pipe.temperature
            if not temperature then
                goto continue
            end
            temperature_c = temperature_c + 1
            min_temperature = min(min_temperature, temperature)
            max_temperature = max(max_temperature, temperature)
            sum_temperature = sum_temperature + temperature
            ::continue::
        end
        local avg_power = safeavg(sum_power, fuel_rod_c)
        local avg_burnup = safeavg(sum_burnup, fuel_rod_c)
        local avg_efficiency = safeavg(sum_efficiency, fuel_rod_c)
        local avg_temperature = safeavg(sum_temperature, temperature_c)
        root.frame.stats_flow.total_power_stats_flow.label.caption = {"nuclearcraft.number-unit",
            format_number_with_unit(sum_power, "W")}
        root.frame.stats_flow.power_stats_flow.label.caption = {"nuclearcraft.min-avg-max-number-unit",
            format_numbers_with_best_unit(min_power or 0, avg_power, max_power, "W", dfselector)}
        root.frame.stats_flow.total_burnup_stats_flow.label.caption = {"nuclearcraft.number-unit",
            format_number_with_unit(sum_burnup, "W")}
        root.frame.stats_flow.burnup_stats_flow.label.caption = {"nuclearcraft.min-avg-max-number-unit",
            format_numbers_with_best_unit(min_burnup or 0, avg_burnup, max_burnup, "W", dfselector)}
        root.frame.stats_flow.temp_stats_flow.label.caption = {"nuclearcraft.min-avg-max-number-unit",
            string.format(dfselector(min_temperature or 0), min_temperature or 0),
            string.format(dfselector(avg_temperature), avg_temperature),
            string.format(dfselector(max_temperature), max_temperature), "°C"}
        root.frame.stats_flow.efficiency_stats_flow.label.caption = {"nuclearcraft.min-avg-max-number-unit",
            string.format("%.0f", (min_efficiency or 0) * 100),
            string.format("%.0f", avg_efficiency * 100),
            string.format("%.0f", max_efficiency * 100), "%"}
    elseif interface.show_statistics_pane then
        root.frame.stats_flow.total_power_stats_flow.label.caption = {"nuclearcraft.not-applicable"}
        root.frame.stats_flow.power_stats_flow.label.caption = {"nuclearcraft.not-applicable"}
        root.frame.stats_flow.total_burnup_stats_flow.label.caption = {"nuclearcraft.not-applicable"}
        root.frame.stats_flow.burnup_stats_flow.label.caption = {"nuclearcraft.not-applicable"}
        root.frame.stats_flow.temp_stats_flow.label.caption = {"nuclearcraft.not-applicable"}
        root.frame.stats_flow.efficiency_stats_flow.label.caption = {"nuclearcraft.not-applicable"}
    end
    root["label-flow"]["interface-gui-label"].caption = {gui_caption[1], tostring(reactor_id)}
    local status = root.frame.status_flow
    root.frame.switch_flow.checkbox_flow.group_controller_flow.is_group_controller.state = interface.controller
    local reactor = interface.reactor
    if not root.frame.update_rate_flow.tags.exists then
        if interface.update_rate then
            interface_gui.create_update_rate_flow(root)
        end
    end
    if reactor then
        if reactor.fission_paused and reactor.opening_state then
            if reactor.opening_state.max_extraction_percetange < 0.9 or reactor.opening_state.attempting_action == "close" then
                root.frame.button_flow["reactor-pause-unpause"].style = "button"
                root.frame.button_flow["reactor-pause-unpause"].caption = {"nuclearcraft.reactor-unpause-moving"}
            else
                root.frame.button_flow["reactor-pause-unpause"].style = "green_button"
                root.frame.button_flow["reactor-pause-unpause"].caption = {"nuclearcraft.reactor-unpause"}
            end
        else
            root.frame.button_flow["reactor-pause-unpause"].style = "red_button"
            root.frame.button_flow["reactor-pause-unpause"].caption = {"nuclearcraft.reactor-pause"}
        end
        if interface.input then
            if reactor.need_fuel > 0 then
                status.status_led.sprite = "utility.status_working"
                status.status_label.caption = {"", {"nuclearcraft.working"}, " ("..tostring(reactor.need_fuel)..")"}
                ---@type LocalisedString[]
                local created = {}
                local i = 0
                local needs_newline = false
                for _, fuel_rod in pairs(reactor.fuel_rods) do
                    if fuel_rod.wants_fuel and fuel_rod.requested then
                        i = i + 1
                        if i > 20 then
                            table.insert(created, "\n...")
                            break
                        end
                        if needs_newline then
                            table.insert(created, "\n") 
                        end
                        table.insert(created, {"nuclearcraft.fuel-rod-needs-fuel", tostring(fuel_rod.hid), {"item-name."..fuel_rod.wants_fuel}, fuel_rod.wants_max})
                        needs_newline = true
                    end
                end
                status.status_label.tooltip = CONCAT_LSTRING(created)
            else
                status.status_led.sprite = "utility.status_yellow"
                status.status_label.caption = {"nuclearcraft.waiting-for-fuel-request"}
                status.status_label.tooltip = nil
            end
        elseif interface.output then
            if reactor.need_waste > 0 then
                status.status_led.sprite = "utility.status_working"
                status.status_label.caption = {"", {"nuclearcraft.working"}, " ("..tostring(reactor.need_waste)..")"}
                ---@type LocalisedString[]
                local created = {}
                local i = 0
                local needs_newline = false
                for _, fuel_rod in pairs(reactor.fuel_rods) do
                    if fuel_rod.fuel and fuel_rod.requested_waste then
                        i = i + 1
                        if i > 20 then
                            table.insert(created, "\n...")
                            break
                        end
                        if needs_newline then
                            table.insert(created, "\n") 
                        end
                        table.insert(created, {"nuclearcraft.fuel-rod-needs-waste", tostring(fuel_rod.hid), {"item-name."..fuel_rod.fuel.burnt_item}, fuel_rod.fuel.buffered_out})
                        needs_newline = true
                    end
                end
                status.status_label.tooltip = CONCAT_LSTRING(created)
            else
                status.status_led.sprite = "utility.status_yellow"
                status.status_label.caption = {"nuclearcraft.waiting-for-waste-request"}
                status.status_label.tooltip = nil
            end
        else
            status.status_led.sprite = "utility.status_working"
            status.status_label.caption = {"nuclearcraft.working"}
            status.status_label.tooltip = nil
        end
    else
        root.frame.button_flow["reactor-pause-unpause"].style = "red_button"
        root.frame.button_flow["reactor-pause-unpause"].caption = {"nuclearcraft.reactor-pause"}
        status.status_led.sprite = "utility.status_inactive"
        status.status_label.caption = {"nuclearcraft.no-reactor"}
        status.status_label.tooltip = nil
    end
    if not root.frame.circuit_flow.tags.exists then
        if root.frame.switch_flow.checkbox_flow.group_controller_flow.is_group_controller.state then
            interface_gui.create_circuit_flow(root)
        end
    end
    if root.frame.circuit_flow.tags.exists then
        root.frame.circuit_flow.buttons.circuit_filter_button.elem_value = interface.gsig
        if interface.controller then
            local val = interface.insertion / 1000
            root.frame.circuit_flow.insertion_flow.group_insertion_progressbar.tooltip = {"nuclearcraft.number-unit", string.format("%.2f", val * 100), "%"}
            root.frame.circuit_flow.insertion_flow.group_insertion_progressbar.value = val
        else
            root.frame.circuit_flow.insertion_flow.group_insertion_progressbar.tooltip = {"nuclearcraft.number-unit", "0", "%"}
            root.frame.circuit_flow.insertion_flow.group_insertion_progressbar.value = 0
        end
        if interface.group then
            if not root.frame.circuit_flow.collision_flow.label then
                if Rods.group_id_in_use(interface, interface.group) then
                    root.frame.circuit_flow.collision_flow.add{
                        type = "label",
                        style = "bold_red_label",
                        name = "label",
                        caption = {"nuclearcraft.groupid-in-use"}
                    } --[[@as LuaGuiElement.add_param.base]]
                end
            else
                if not Rods.group_id_in_use(interface, interface.group) then
                    root.frame.circuit_flow.collision_flow.clear()
                end
            end
        end
    end
end

---@param event EventData.on_gui_switch_state_changed
---@param player any
function interface_gui.on_gui_switch_state_changed(event, player)
    local root = player.gui.relative[interface_gui.root]
    if not root or not root.tags or not root.tags.id then
        return
    end
    if event.element.name == "interface_mode" then
        local interface = storage.interfaces[root_tags_id(root)]
        if event.element.switch_state == "left" then
            interface.input = true
            interface.output = false
            if interface.reactor then
                interface.reactor.inputs[interface.id] = interface
                interface.reactor.outputs[interface.id] = nil
            end
            interface_gui.update(player)
        elseif event.element.switch_state == "right" then
            interface.input = false
            interface.output = true
            if interface.reactor then
                interface.reactor.inputs[interface.id] = nil
                interface.reactor.outputs[interface.id] = interface
            end
            interface_gui.update(player)
        elseif event.element.switch_state == "none" then
            interface.input = false
            interface.output = false
            if interface.reactor then
                interface.reactor.inputs[interface.id] = nil
                interface.reactor.outputs[interface.id] = nil
            end
            interface_gui.update(player)
        end
    end
end

---@param event EventData.on_gui_click
---@param player LuaPlayer
function interface_gui.player_clicked_gui(event, player)
    local root = player.gui.relative[interface_gui.root]
    if not root or not root.tags or not root.tags.id then
        return
    end
    local interface = storage.interfaces[root_tags_id(root)]
    if not interface then
        return
    end
    if event.element.name == "reactor-assemble" then
        local had_reactor = interface.reactor and true or false
        local result = Rods.create_reactor(interface)
        interface_gui.update(player)
        if result then
            if had_reactor then
                player.create_local_flying_text{text={"nuclearcraft.reactor-reassembly-succeded"}, create_at_cursor=true}
            else
                player.create_local_flying_text{text={"nuclearcraft.reactor-assembly-succeded"}, create_at_cursor=true}
            end
        else
            player.create_local_flying_text{text={"nuclearcraft.reactor-assembly-failed"}, create_at_cursor=true}
            player.play_sound{path="utility/cannot_build"}
        end
    elseif event.element.name == "reactor-disassemble" then
        local reactor = interface.reactor
        if reactor then
            Rods.destroy_reactor(reactor)
            player.create_local_flying_text{text={"nuclearcraft.reactor-disassembly-succeded"}, create_at_cursor=true}
        else
            player.play_sound{path="utility/cannot_build"}
            player.create_local_flying_text{text={"nuclearcraft.no-reactor"}, create_at_cursor=true}
        end
        interface_gui.update(player)
    elseif event.element.name == "reactor-pause-unpause" then
        local reactor = interface.reactor
        if reactor then
            if reactor.fission_paused then
                Rods.resume_reactor_fission(reactor)
                player.create_local_flying_text{text={"nuclearcraft.reactor-fission-resumed"}, create_at_cursor=true}
            else
                Rods.pause_reactor_fission(reactor)
                player.create_local_flying_text{text={"nuclearcraft.reactor-fission-paused"}, create_at_cursor=true}
            end
        else
            player.play_sound{path="utility/cannot_build"}
            player.create_local_flying_text{text={"nuclearcraft.no-reactor"}, create_at_cursor=true}
        end
        interface_gui.update(player)
    elseif event.element.name == "reactor-autoassemble" then
        interface.autoassemble = event.element.state
        if interface.autoassemble then
            local success = Rods.create_reactor(interface)
            if success then
                player.create_local_flying_text{text={"nuclearcraft.reactor-assembly-succeded"}, create_at_cursor=true}
            else
                player.create_local_flying_text{text={"nuclearcraft.reactor-assembly-failed"}, create_at_cursor=true}
                player.play_sound{path="utility/cannot_build"}
            end
        end
    elseif event.element.name == "is_group_controller" then
        if event.element.state then
            interface.controller = true
            interface_gui.create_circuit_flow(root)
            if interface.group then
                Rods.set_interface_group(interface, interface.group)
            end
        else
            interface_gui.destroy_circuit_flow(root)
            Rods.unset_interface_group(interface)
        end
    elseif event.element.name == "show_stats_pane" then
        interface.show_statistics_pane = event.element.state
        interface_gui.update(player)
    elseif event.element.name == "is_update_controller" then
        if event.element.state then
            if interface.reactor then
                interface.update_rate = interface.reactor.update_rate
            else
                interface.update_rate = Rods.deafult_update_rate
            end
            interface_gui.create_update_rate_flow(root)
        else
            interface.update_rate = nil
            interface_gui.destroy_update_rate_flow(root)
        end
    elseif event.element.name == "group_confirm" then
        local worked = interface_gui.confirm_text(root, root.frame.circuit_flow.buttons.group_selector_textbox, player)
        if not worked then
            return
        end
        if Rods.group_id_in_use(interface, root.frame.circuit_flow.tags.cached_groupid --[[@as integer]]) then
            player.create_local_flying_text{text={"nuclearcraft.groupid-in-use-ignored"}, create_at_cursor=true}
        end
        Rods.set_interface_group(interface, root.frame.circuit_flow.tags.cached_groupid --[[@as integer]])
    elseif event.element.name == "rate_confirm" then
        local worked, rate = interface_gui.confirm_rate(root, root.frame.update_rate_flow.buttons.update_rate_textbox, player)
        if not worked or not rate then
            return
        end
        interface.update_rate = rate
        if interface.reactor then
            Rods.set_reactor_update_rate(interface.reactor, rate)
            player.create_local_flying_text{text={"nuclearcraft.updated-reactor-rate"}, create_at_cursor=true}
        else
            player.create_local_flying_text{text={"nuclearcraft.updated-local-rate"}, create_at_cursor=true}
        end
    elseif event.element.name == "cyr-debug-reactor-explode" then
        if not interface.reactor then
            game.print("Not assembled.")
            return
        end
        Rods.meltdown(first(interface.reactor.fuel_rods))
    end
end

---@param event EventData.on_gui_elem_changed
---@param player LuaPlayer
function interface_gui.player_changed_elem(event, player)
    local root = player.gui.relative[interface_gui.root]
    if not root or not root.tags or not root.tags.id then
        return
    end
    if event.element.name == "waste_filter_button" then
        if not event.element.elem_value then
            storage.interfaces[root_tags_id(root)].output_item = nil
            interface_gui.update(player)
            return
        end
        local item_name = event.element.elem_value --[[@as string]]
        if not Formula.burnt_items[item_name] then
            player.play_sound{path="utility/cannot_build"}
            player.create_local_flying_text{text={"nuclearcraft.not-a-waste"}, create_at_cursor=true}
            event.element.elem_value = nil
            interface_gui.update(player)
            return
        end
        local interface = storage.interfaces[root_tags_id(root)]
        interface.output_item = event.element.elem_value --[[@as string]]
        interface_gui.update(player)
    elseif event.element.name == "circuit_filter_button" then
        local interface = storage.interfaces[root_tags_id(root)]
        if not event.element.elem_value then
            interface.gsig = Rods.default_signal.gsig
            interface_gui.update(player)
            return
        end
        interface.gsig = event.element.elem_value --[[@as SignalID]]
        interface_gui.update(player)
    end
end

---@param interface Interface
---@return string
function interface_gui.group_as_str(interface)
    if interface.group then
        return tostring(interface.group)
    else
        return ""
    end
end

---@param interface Interface
---@return string
function interface_gui.rate_as_str(interface)
    if interface.reactor then
        return tostring(interface.reactor.update_rate).." Hz"
    end
    if interface.update_rate then
        return tostring(interface.update_rate).." Hz"
    end
    return Rods.deafult_update_rate.." Hz"
end

---@param root LuaGuiElement
---@param element LuaGuiElement
---@param player LuaPlayer
---@return boolean
function interface_gui.confirm_text(root, element, player)
    local interface = storage.interfaces[root_tags_id(root)]
    local num = tonumber(element.text)
    if not num then
        player.play_sound{path="utility/cannot_build"}
        player.create_local_flying_text{text={"nuclearcraft.not-a-number"}, create_at_cursor=true}
        root.frame.circuit_flow.buttons.group_selector_textbox.text = interface_gui.group_as_str(interface)
        return false
    end
    if math.floor(num) ~= math.ceil(num) then
        player.play_sound{path="utility/cannot_build"}
        player.create_local_flying_text{text={"nuclearcraft.no-decimals"}, create_at_cursor=true}
        root.frame.circuit_flow.buttons.group_selector_textbox.text = interface_gui.group_as_str(interface)
        return false
    end
    root.frame.circuit_flow.tags = {cached_groupid = num, exists = root.frame.circuit_flow.tags.exists}
    return true
end

---@param reactor Reactor?
---@param interface Interface?
---@param new_rate int
function interface_gui.on_update_rate_changed(reactor, interface, new_rate)
    if not reactor and not interface then
        error("Called interface_gui.on_update_rate_changed with a nil reactor and a nil interface") 
    end
    for _, player in pairs(game.connected_players) do
        local root = player.gui.relative[interface_gui.root]
        if not root or not root.tags or not root.tags.id then
            goto continue
        end
        if not root.frame.update_rate_flow.tags.exists then
            goto continue
        end
        local this_interface = storage.interfaces[root_tags_id(root)]
        if interface then
            if this_interface == interface then
                root.frame.update_rate_flow.buttons.update_rate_textbox.text = interface_gui.rate_as_str(this_interface)
            end
        elseif reactor then
            if this_interface.reactor == reactor then
                root.frame.update_rate_flow.buttons.update_rate_textbox.text = interface_gui.rate_as_str(this_interface)
            end
        end
        ::continue::
    end
end

---@param root LuaGuiElement
---@param element LuaGuiElement
---@param player LuaPlayer
---@return boolean, int?
function interface_gui.confirm_rate(root, element, player)
    local interface = storage.interfaces[root_tags_id(root)]
    local stripped = element.text:lower():gsub("hz", ""):gsub(" ", "")
    local rate = tonumber(stripped)
    if not rate then
        player.play_sound{path="utility/cannot_build"}
        player.create_local_flying_text{text={"nuclearcraft.not-a-number"}, create_at_cursor=true}
        root.frame.update_rate_flow.buttons.update_rate_textbox.text = interface_gui.rate_as_str(interface)
        return false
    end
    if not Rods.verify_update_rate(rate) then
        player.play_sound{path="utility/cannot_build"}
        player.create_local_flying_text{text={"nuclearcraft.invalid-update-rate"}, create_at_cursor=true}
        root.frame.update_rate_flow.buttons.update_rate_textbox.text = interface_gui.rate_as_str(interface)
        return false
    end
    root.frame.update_rate_flow.buttons.update_rate_textbox.text = stripped.." Hz"
    return true, rate
end

---@param event EventData.on_gui_confirmed
---@param player LuaPlayer
function interface_gui.on_gui_confirmed(event, player)
    local root = player.gui.relative[interface_gui.root]
    if not root or not root.tags or not root.tags.id then
        return
    end
    if event.element.name == "group_selector_textbox" then
        interface_gui.confirm_text(root, event.element, player)
    elseif event.element.name == "update_rate_textbox" then
        interface_gui.confirm_rate(root, event.element, player)
    end
end

return interface_gui