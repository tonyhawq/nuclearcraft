local hover = {}

function hover.setup()
    storage.hovered_things = storage.hovered_things or {}
end

---@param hovered_thing RenderedHoveredThings
function hover.clear_hovered_thing(hovered_thing)
    for _, obj in pairs(hovered_thing.objects) do
        obj.destroy()
    end
end

---@param src Vec2
---@param dst Vec2
---@param surf LuaSurface
---@param color Color
---@param width number
---@param headlen number
---@return LuaRenderObject[]
function hover.draw_arrow(src, dst, surf, color, width, headlen)
    local dx = dst.x - src.x
    local dy = dst.y - src.y
    local length = math.sqrt(dx * dx + dy * dy)
    if length == 0 then
        return {}
    end
    local ux = dx / length
    local uy = dy / length
    local cosA = math.cos(DEGTORAD(45))
    local sinA = math.sin(DEGTORAD(45))
    local left = {
        x = dst.x - headlen * (ux * cosA - uy * sinA),
        y = dst.y - headlen * (ux * sinA + uy * cosA)
    }
    local right = {
        x = dst.x - headlen * (ux * cosA + uy * sinA),
        y = dst.y - headlen * (-ux * sinA + uy * cosA)
    }
    local drawn = {}
    table.insert(drawn, rendering.draw_line{color=color, from=TOMP(src), to=TOMP(dst), surface=surf, width=width, only_in_alt_mode=true})
    table.insert(drawn, rendering.draw_line{color=color, from=TOMP(dst), to=TOMP(left), surface=surf, width=width, only_in_alt_mode=true})
    table.insert(drawn, rendering.draw_line{color=color, from=TOMP(dst), to=TOMP(right), surface=surf, width=width, only_in_alt_mode=true})
    table.insert(drawn, rendering.draw_circle{color=color, target=TOMP(dst), surface=surf, filled=true, radius=width/64, only_in_alt_mode=true})
    return drawn
end

---@param player LuaPlayer
---@param rod FuelRod
---@param settings HoverSettings
local function complex_draw_fuel_rod(player, rod, settings)
    if not rod.reactor then
        return
    end
    local thing = storage.hovered_things[player.index]
    ---@param from Vec2
    ---@param to Vec2
    ---@return number, number
    local function dir(from, to)
        local dx = to.x - from.x
        local dy = to.y - from.y
        local length = math.sqrt(dx * dx + dy * dy)
        if length == 0 then
            return 0, 0
        end
        return dx / length, dy / length
    end
    local getout = false
    for _, path in pairs(rod.neutron_paths) do
        ---@type NeutronPathState
        local state = {
            fast_width = 2.5,
            slow_width = 2.5,
            slow_offset = {x=-0.1, y=-0.1},
            fast_offset = {x=0.1, y=0.1},
            from = TOVEC2(rod.position),
            fast_from = nil,
            slow_from = nil
        }
        local bounces = 0
        ---@param pos Vec2
        local function set_from(pos)
            state.from = pos
            state.fast_from = nil
            state.slow_from = nil
        end
        ---@param fromf Vec2
        ---@param froms Vec2
        local function set_fromfs(fromf, froms)
            state.fast_from = fromf
            state.slow_from = froms
        end
        ---@param tof Vec2
        ---@param tos Vec2
        local function draw_arrow_tofs(tof, tos)
            local drawn = hover.draw_arrow(state.slow_from or VEC2ADD(state.from, state.slow_offset), tos, rod.surface, {0, 255, 0}, state.slow_width, math.min(state.slow_width / 10, 0.5))
            for _, obj in pairs(drawn) do
                table.insert(thing.objects, obj)
            end
            drawn = hover.draw_arrow(state.fast_from or VEC2ADD(state.from, state.fast_offset), tof, rod.surface, {255, 128, 0}, state.fast_width, math.min(state.fast_width / 10, 0.5))
            for _, obj in pairs(drawn) do
                table.insert(thing.objects, obj)
            end
        end
        ---@param to SimplePos
        local function draw_arrow_to(to)
            draw_arrow_tofs(VEC2ADD(to, state.fast_offset), VEC2ADD(to, state.slow_offset))
        end
        ---@param at SimplePos
        ---@param radius number
        local function draw_circle(at, radius)
            table.insert(thing.objects, rendering.draw_circle{color={255, 0, 0}, radius=radius, width=2.5, surface=rod.surface, target=TOMP(at), only_in_alt_mode=true})
        end
        ---@param from SimplePos
        ---@param to SimplePos
        local function draw_line(from, to)
            table.insert(thing.objects, rendering.draw_line{color={255, 0, 0}, width=2.5, surface=rod.surface, from=TOMP(from), to=TOMP(to), only_in_alt_mode = true})
        end
        for _, node in pairs(path.nodes) do
            local pos = TOVEC2(node.rod.entity.position)
            if node.type == "fuel" then
                draw_arrow_to(pos)
                set_from(pos)
                state.slow_width = state.slow_width * math.sqrt(node.rod.slow_coeff or 1)
                state.fast_width = state.fast_width * math.sqrt(node.rod.fast_coeff or 1)
            elseif node.type == "control" then
                local radius = 0.35
                local dx, dy = dir(state.from, pos)
                draw_arrow_tofs({x=pos.x - dx * radius, y=pos.y - dy * radius}, {x=pos.x - dx * radius, y=pos.y - dy * radius})
                draw_circle(pos, radius)
                set_fromfs({x=pos.x + dx * radius, y=pos.y + dy * radius}, {x=pos.x + dx * radius, y=pos.y + dy * radius})
            elseif node.type == "reflector" then
                draw_arrow_to(pos)
                state.fast_offset = VEC2ADD(state.fast_offset, {0.25, 0.25})
                state.slow_offset = VEC2ADD(state.slow_offset, {-0.25, -0.25})
                set_from(pos)
                bounces = bounces + 1
                if bounces > settings.bounces then
                    break
                end
            elseif node.type == "moderator" then
                local radius = 0.2
                local dx, dy = dir(state.from, pos)
                local to = {x=pos.x - dx * radius, y=pos.y - dy * radius}
                draw_arrow_tofs(
                    VEC2ADD(to, {state.fast_offset.x * math.abs(dy), state.fast_offset.y * math.abs(dx)}),
                    VEC2ADD(to, {state.slow_offset.x * math.abs(dy), state.slow_offset.y * math.abs(dx)})
                )
                local px = -dy
                local py = dx
                local cx = pos.x - dx * (radius - 0.1)
                local cy = pos.y - dy * (radius - 0.1)
                local half = 0.5 / 2
                draw_line({
                    x = cx - px * half,
                    y = cy - py * half
                }, {
                    x = cx + px * half,
                    y = cy + py * half
                })
                cx = pos.x + dx * (radius - 0.1)
                cy = pos.y + dy * (radius - 0.1)
                half = 0.4 / 2
                draw_line({
                    x = cx - px * half,
                    y = cy - py * half
                }, {
                    x = cx + px * half,
                    y = cy + py * half
                })
                local from = {x=pos.x + dx * radius, y=pos.y + dy * radius}
                set_fromfs(
                    VEC2ADD(from, {state.fast_offset.x * math.abs(dy), state.fast_offset.y * math.abs(dx)}),
                    VEC2ADD(from, {state.slow_offset.x * math.abs(dy), state.slow_offset.y * math.abs(dx)})
                )
                state.slow_width = state.slow_width + (state.fast_width * (1 + (node.rod.conversion or 0))) * 0.5
                state.fast_width = state.fast_width - (state.fast_width * (node.rod.conversion or 0)) * 0.5
            end
        end
    end
end

---@alias draw_extents.dirs {dir: Vec2, end_pos: Vec2?}[]

---@param surface LuaSurface
---@param draw fun(obj: LuaRenderObject)
---@param pos Vec2
---@param dirs draw_extents.dirs
---@param distance number
local function draw_extents(surface, draw, pos, dirs, distance)
for i, dir in pairs(dirs) do
        local current_pos = {x=pos.x, y=pos.y}
        local orientation = 0.0
        if i == 2 or i == 4 then
            orientation = 0.25
        end
        while VEC2DISTANCE(current_pos, pos) < distance do
            if dir.end_pos and VEC2DISTANCE(dir.end_pos, current_pos) < 0.1 then
                break
            end
            current_pos = VEC2ADD(current_pos, dir.dir)
            draw(rendering.draw_sprite{
                sprite="cyr-yellow-line-32x16",
                orientation = orientation,
                x_scale = 0.25,
                y_scale = 0.25,
                surface=surface,
                target=TOMP(current_pos),
                only_in_alt_mode = true
            })
        end
    end
end

---@param rod FuelRod
---@param thing RenderedHoveredThings
local function simple_draw_fuel_rod(rod, thing)
    ---@param obj LuaRenderObject
    local function draw(obj)
        table.insert(thing.objects, obj)
    end
    if not rod.entity.valid then
        return
    end
    ---@type draw_extents.dirs
    local extent_dirs = {{dir=TOVEC2{1,0}}, {dir=TOVEC2{0,-1}}, {dir=TOVEC2{-1,0}}, {dir=TOVEC2{0,1}}}
    local affectable_distance = Rods.fuel_rods[rod.entity.name].affectable_distance
    if not rod.reactor then
        draw_extents(rod.entity.surface, draw, rod.position, extent_dirs, affectable_distance)
        return
    end
    ---@param where LuaEntity
    ---@param color Color|"red"|"yellow"|"blue"|"green"
    ---@param scale number
    local function draw_box(where, color, scale)
        if color == "red" then
            draw(hover.draw_red_box_at(where, nil, scale))
        elseif color == "yellow" then
            draw(hover.draw_yellow_box_at(where, nil, scale))
        elseif color == "blue" then
            draw(hover.draw_blue_box_at(where, nil, scale))
        elseif color == "green" then
            draw(hover.draw_green_box_at(where, nil, scale))
        else
            draw(rendering.draw_sprite{sprite="cyr-mono-selector-32x32", x_scale=0.5 * (scale), y_scale=0.5 * (scale), surface=where.surface, target=where.position, only_in_alt_mode=true})
        end
    end
    ---@type table<int, int>
    local touched_amounts = {[rod.id]=1}
    local total_out_fast = 0.0
    local total_out_slow = 0.0
    ---@type table<int, Vec2>
    local ending_positions = {}
    for dir, path in pairs(rod.neutron_paths) do
        local out_fast = 1.0
        local out_slow = 1.0
        for _, node in pairs(path.nodes) do
            touched_amounts[node.rod.id] = touched_amounts[node.rod.id] or 0
            touched_amounts[node.rod.id] = touched_amounts[node.rod.id] + 1
            local scale = 0.75 ^ (touched_amounts[node.rod.id] - 1)
            if node.type == "fuel" then
                draw_box(node.rod.entity, "blue", scale)
                out_slow = out_slow - out_slow * (node.rod.slow_coeff or 0)
                out_fast = out_fast - out_fast * (node.rod.fast_coeff or 0)
            elseif node.type == "control" then
                draw_box(node.rod.entity, "green", scale)
            elseif node.type == "moderator" or node.type == "channel" then
                draw_box(node.rod.entity, "blue", scale)
                out_slow = out_slow + out_fast * (node.rod.conversion or 0)
                out_fast = out_fast - out_fast * (node.rod.conversion or 0)
            elseif node.type == "reflector" then
                draw_box(node.rod.entity, "green", scale)
                if not ending_positions[dir] then
                    ending_positions[dir] = node.rod.position
                end
            end
        end
        total_out_fast = total_out_fast + out_fast * 0.25
        total_out_slow = total_out_slow + out_slow * 0.25
    end
    for dir, val in pairs(extent_dirs) do
        val.end_pos = ending_positions[dir]
    end
    draw_extents(rod.entity.surface, draw, rod.position, extent_dirs, affectable_distance)
    draw(rendering.draw_text{
        target=TOMP(VEC2ADD(rod.position, {0.5, -0.5})),
        color={255, 255, 255},
        surface=rod.surface,
        text={"nuclearcraft.debug-leakage-slow-percent", total_out_slow * 100},
        orientation = -0.0625,
        scale = 0.5
    })
    draw(rendering.draw_text{
        target=TOMP(VEC2ADD(rod.position, {0.5, -0.3})),
        color={255, 255, 255},
        surface=rod.surface,
        text={"nuclearcraft.debug-leakage-fast-percent", total_out_fast * 100},
        orientation = -0.0625,
        scale = 0.5
    })
end

---@param player LuaPlayer
---@param rod FuelRod
---@param settings HoverSettings
function hover.draw_fuel_rod(player, rod, settings)
    ---@type RenderedHoveredThings    
    local thing = {objects={}}
    storage.hovered_things[player.index] = thing
    if rod.visualization_mode == "none" then
        return
    elseif rod.visualization_mode == "simple" then
        simple_draw_fuel_rod(rod, thing)
    elseif rod.visualization_mode == "complex" then
        complex_draw_fuel_rod(player, rod, settings)
    end
end

---@param player LuaPlayer
---@return RenderedHoveredThings?
function hover.own_current_drawn_hover(player)
    if storage.hovered_things[player.index] then
        local obj = storage.hovered_things[player.index]
        storage.hovered_things[player.index] = nil
        return obj
    end
    return nil
end

---@param player LuaPlayer
---@param rod ControlRod
function hover.draw_control_rod(player, rod)
    ---@type RenderedHoveredThings    
    local thing = {objects={}}
    storage.hovered_things[player.index] = thing
    local reactor = rod.reactor    
    if not reactor then
        return 
    end
    if rod.useg and rod.group and reactor.insertions[rod.group] then
        local owners = reactor.insertions[rod.group].owners
        for id, _ in pairs(owners) do
            local interface = reactor.interfaces[id]
            if interface and interface.group and interface.group == rod.group then
                table.insert(thing.objects, hover.draw_blue_box_at(interface.entity))
            end
        end
        for _, other in pairs(reactor.control_rods) do
            if other ~= rod and other.useg and other.group == rod.group then
                table.insert(thing.objects, hover.draw_green_box_at(other.entity))
            end
        end
    end
end


---@param pos LuaEntity|SimplePos
---@param surf LuaSurface?
---@return MapPosition, LuaSurface
local function get_surf_and_pos(pos, surf)
    if not surf then
        return TOMP(pos.position), pos.surface --[[@as LuaSurface]]
    end
    return TOMP(pos), surf
end

---@param pos LuaEntity|SimplePos
---@param surf LuaSurface?
---@param scale number?
---@return LuaRenderObject
function hover.draw_yellow_box_at(pos, surf, scale)
    pos, surf = get_surf_and_pos(pos, surf)
    return rendering.draw_sprite{sprite="cyr-yellow-selector-32x32", x_scale=0.5 * (scale or 1), y_scale=0.5 * (scale or 1), surface=surf, target=pos, only_in_alt_mode=true}
end

---@param pos LuaEntity|SimplePos
---@param surf LuaSurface?
---@param scale number?
---@return LuaRenderObject
function hover.draw_blue_box_at(pos, surf, scale)
    pos, surf = get_surf_and_pos(pos, surf)
    return rendering.draw_sprite{sprite="cyr-blue-selector-32x32", x_scale=0.5 * (scale or 1), y_scale=0.5 * (scale or 1), surface=surf, target=pos, only_in_alt_mode=true}
end

---@param pos LuaEntity|SimplePos
---@param surf LuaSurface?
---@param scale number?
---@return LuaRenderObject
function hover.draw_red_box_at(pos, surf, scale)
    pos, surf = get_surf_and_pos(pos, surf)
    return rendering.draw_sprite{sprite="cyr-red-selector-32x32", x_scale=0.5 * (scale or 1), y_scale=0.5 * (scale or 1), surface=surf, target=pos, only_in_alt_mode=true}
end

---@param pos LuaEntity|SimplePos
---@param surf LuaSurface?
---@param scale number?
---@return LuaRenderObject
function hover.draw_green_box_at(pos, surf, scale)
    pos, surf = get_surf_and_pos(pos, surf)
    return rendering.draw_sprite{sprite="cyr-green-selector-32x32", x_scale=0.5 * (scale or 1), y_scale=0.5 * (scale or 1), surface=surf, target=pos, only_in_alt_mode=true}
end

---@param pos LuaEntity|SimplePos
---@param surf LuaSurface?
---@param tint Color?
---@param scale number?
---@return LuaRenderObject
function hover.draw_tinted_box_at(pos, surf, tint, scale)
    pos, surf = get_surf_and_pos(pos, surf)
    return rendering.draw_sprite{sprite="cyr-mono-selector-32x32", x_scale=0.5 * (scale or 1), y_scale=0.5 * (scale or 1), surface=surf, target=pos, tint=tint, only_in_alt_mode=true}
end

---@param entity LuaEntity
---@param mode "input"|"output"
---@return {pos:MapPosition, orientation:number}
function hover.get_fluid_interface_arrow_position(entity, mode)
    if mode == "input" then
        local shift = TOVEC2({0,0})
        local orientation = 0.0
        if entity.direction == defines.direction.north then
            orientation = 0.5
            shift.y = -0.5
        elseif entity.direction == defines.direction.east then
            orientation = 0.75
            shift.x = 0.5
        elseif entity.direction == defines.direction.south then
            orientation = 0.0
            shift.y = 0.5
        elseif entity.direction == defines.direction.west then
            orientation = 0.25
            shift.x = -0.5
        end
        return {pos=TOMP(VEC2ADD(entity.position, shift)), orientation=orientation}
    elseif mode == "output" then
        local shift = TOVEC2({0,0})
        if entity.direction == defines.direction.north then
            shift.y = -0.75
        elseif entity.direction == defines.direction.east then
            shift.x = 0.6
        elseif entity.direction == defines.direction.south then
            shift.y = 0.6
        elseif entity.direction == defines.direction.west then
            shift.x = -0.6
        end
        return {pos=TOMP(VEC2ADD(entity.position, shift)), orientation=entity.orientation}
    end
    error("Expected mode to be either input or output when calling get_fluid_interface_arrow_position, was "..tostring(mode))
end

---@param player LuaPlayer
---@param rod ReactorFluidInterface
---@param into RenderedHoveredThings?
function hover.draw_fluid_interface(player, rod, into)    
    ---@type RenderedHoveredThings
    local thing
    ---@type number
    local stage = 0.0
    if into then
        thing = into
        stage = (into.stage or 0) --[[@as number]] ---@diagnostic disable-line
        into.stage = stage + 1 ---@diagnostic disable-line
    else
        thing = {objects = {}} 
    end
    storage.hovered_things[player.index] = thing
    if rod.mode == "input" or rod.mode == "output" then
        local pos = hover.get_fluid_interface_arrow_position(rod.entity, rod.mode)
        table.insert(thing.objects, rendering.draw_sprite{
            sprite = "utility/fluid_indication_arrow",
            surface = rod.entity.surface,
            orientation = pos.orientation,
            target = pos.pos,
        })
    end
    local surface = rod.entity.surface
    local EPSILON = 1e-6
    local tint = SteamChannelGUI.circuit_to_color(rod.fluid_circuit_id) or {255, 255, 0}

    ---@param a number
    ---@param b number
    ---@param fn fun(k: integer)
    local function for_each_border_between(a, b, fn)
        if b > a then
            for k = math.floor(a + EPSILON) + 1, math.ceil(b - EPSILON) - 1 do
                fn(k)
            end
        elseif b < a then
            for k = math.ceil(a - EPSILON) - 1, math.floor(b + EPSILON) + 1, -1 do
                fn(k)
            end
        end
    end

    ---@param from Vec2
    ---@param to Vec2
    ---@param orientation number
    local function draw_dashed_segment(from, to, orientation)
        local function dash(x, y)
            table.insert(thing.objects, rendering.draw_sprite{
                sprite = "cyr-mono-line-32x16",
                orientation = orientation,
                x_scale = 0.3,
                y_scale = 0.3,
                surface = surface,
                tint = tint,
                target = TOMP({x = x, y = y}),
                only_in_alt_mode = true
            })
        end

        if math.abs(to.y - from.y) < EPSILON then
            for_each_border_between(from.x * 2, to.x * 2, function(x) dash(x / 2, from.y) end)
        else
            for_each_border_between(from.y * 2, to.y * 2, function(y) dash(from.x, y / 2) end)
        end
    end

    ---@param from Vec2
    ---@param to Vec2
    local function draw_l_path(from, to)
        local corner = {x = to.x, y = from.y}
        draw_dashed_segment(from, corner, 0.0)
        draw_dashed_segment(corner, to, 0.25)
        local has_horizontal = math.abs(corner.x - from.x) > EPSILON
        local has_vertical = math.abs(to.y - corner.y) > EPSILON
        if has_horizontal and has_vertical then
            local ELBOW_ORIENTATION = {
                [ 1] = { [-1] = 0.0,  [1] = 0.25 }, -- east+north, east+south
                [-1] = { [-1] = 0.75, [1] = 0.5  }, -- west+north, west+south
            } 
            local h = (from.x > corner.x) and 1 or -1 -- arm toward from
            local v = (to.y > corner.y) and 1 or -1 -- arm toward to
            table.insert(thing.objects, rendering.draw_sprite{
                sprite = "cyr-mono-elbow-32x32",
                orientation = ELBOW_ORIENTATION[h][v],
                x_scale = 0.3,
                y_scale = 0.3,
                surface = surface,
                tint = tint,
                target = TOMP(corner),
                only_in_alt_mode = true
            })
        end
    end

    -- Collect valid channels into an array
    ---@type FluidCircuitConsumer[]
    local remaining = {}
    for _, channel in pairs(rod.linked_channels) do
        if channel.entity and channel.entity.valid then
            table.insert(thing.objects, rendering.draw_sprite{
                sprite = "cyr-mono-selector-32x32",
                x_scale=0.5,
                y_scale=0.5,
                surface=channel.entity.surface,
                target=channel.entity.position,
                only_in_alt_mode=true,
                tint = tint
            })
            local filter
            if rod.mode == "input" then
                filter = SteamChannelGUI.get_input_fluidbox(channel).filter
            elseif rod.mode == "output" then
                ---@cast channel SteamChannel
                filter = SteamChannelGUI.get_output_fluidbox(channel).filter
            end
            if filter then
                table.insert(thing.objects, rendering.draw_sprite{
                    sprite = "cyr-mono-selector-32x32",
                    x_scale=0.4 - 0.1 * stage,
                    y_scale=0.4 - 0.1 * stage,
                    surface=channel.entity.surface,
                    target=channel.entity.position,
                    only_in_alt_mode=true,
                    tint = filter.visualization_color
                })
            end
            remaining[#remaining + 1] = channel
        end
    end
    local origin = {x=rod.position.x, y=rod.position.y}

    while #remaining > 0 do
        -- Find the closest remaining channel (Manhattan distance, since paths are axis-aligned)
        local best_index, best_dist = 1, math.huge
        for i, channel in ipairs(remaining) do
            local p = channel.position
            local dist = math.abs(p.x - origin.x) + math.abs(p.y - origin.y)
            if dist < best_dist then
                best_index, best_dist = i, dist
            end
        end

        local next_channel = table.remove(remaining, best_index)
        draw_l_path(origin, next_channel.position)
        origin = next_channel.position
    end
end

---@param player LuaPlayer
---@param rod SteamChannel
function hover.draw_steam_channel(player, rod)
    ---@type RenderedHoveredThings
    local thing = {objects={}, stage=0}
    storage.hovered_things[player.index] = thing
    if rod.input_parent then
        hover.draw_fluid_interface(player, rod.input_parent, thing)
    end
    if rod.output_parent then
        hover.draw_fluid_interface(player, rod.output_parent, thing)
    end
end

---@param player LuaPlayer
---@param rod Interface
function hover.draw_interface(player, rod)
    ---@type RenderedHoveredThings    
    local thing = {objects={}}
    storage.hovered_things[player.index] = thing
    local reactor = rod.reactor
    if not reactor then
        return
    end
    ---@type table<ReactorOwnedObject, bool>
    local already_rendered = {}
    already_rendered[rod] = true
    if rod.controller and rod.group then
        for _, control_rod in pairs(reactor.control_rods) do
            if control_rod.group == rod.group then
                table.insert(thing.objects, hover.draw_blue_box_at(control_rod.entity))
                already_rendered[control_rod] = true
            end
        end
    end
    for _, interface in pairs(reactor.interfaces) do
        if not already_rendered[interface] then
            table.insert(thing.objects, hover.draw_tinted_box_at(interface.entity, nil, {255, 255, 255, 64}))
        end
    end
    for _, fuel_rod in pairs(reactor.fuel_rods) do
        if rod.input and fuel_rod.wants_fuel then
            table.insert(thing.objects, hover.draw_green_box_at(fuel_rod.entity))
            already_rendered[fuel_rod] = true
        end
        if rod.output and rod.output_item then
            if (fuel_rod.fuel and fuel_rod.fuel.burnt_item == rod.output_item) or (fuel_rod.wants_fuel and Formula.fuels[fuel_rod.wants_fuel] and Formula.fuels[fuel_rod.wants_fuel].burnt_item == rod.output_item) then
                table.insert(thing.objects, hover.draw_red_box_at(fuel_rod.entity))
                already_rendered[fuel_rod] = true
            end
        end
    end
    for _, connector in pairs(reactor.connectors) do
        if not already_rendered[connector.owner] then
            table.insert(thing.objects, rendering.draw_sprite{
                sprite="cyr-mono-selector-32x32",
                x_scale=0.5,
                y_scale=0.5,
                surface=connector.entity.surface,
                target=connector.entity.position,
                only_in_alt_mode=true,
                tint = COLORS.with_transparency({128, 128, 128}, 128)
            })
        end
    end
end

---@param player LuaPlayer
---@param rod Reflector
function hover.draw_reflector(player, rod)
    ---@type RenderedHoveredThings    
    local thing = {objects={}}
    storage.hovered_things[player.index] = thing
    local pos = TOVEC2(rod.position)
    ---@param x_offset number
    ---@param y_offset number
    local function draw_rectangle(x_offset, y_offset)
        local lt = TOMP(VEC2ADD(pos, {x_offset - 0.5, y_offset - 0.5}))
        local rb = TOMP(VEC2ADD(pos, {x_offset + 0.5, y_offset + 0.5}))
        return rendering.draw_rectangle{
            color=COLORS.with_transparency({128, 255, 128}, 0.25),
            left_top=lt,
            right_bottom=rb,
            surface=rod.entity.surface,
            only_in_alt_mode = true,
            filled = true,
        }
    end
    table.insert(
        thing.objects,
        draw_rectangle(0,0)
    )
    for i = 1, math.ceil(rod.reflection_distance) do
        table.insert(
        thing.objects,
        draw_rectangle(i,0)
        )
        table.insert(
        thing.objects,
        draw_rectangle(-i,0)
        )
        table.insert(
        thing.objects,
        draw_rectangle(0,i)
        )
        table.insert(
        thing.objects,
        draw_rectangle(0,-i)
        )
    end
    local reactor = rod.reactor
    if not reactor then
        return
    end
    ---@type table<ReactorOwnedObject, bool>
    local already_rendered = {}
    already_rendered[rod] = true
    for _, connector in pairs(reactor.connectors) do
        if not already_rendered[connector.owner] then
            table.insert(thing.objects, rendering.draw_sprite{
                sprite="cyr-mono-selector-32x32",
                x_scale=0.5,
                y_scale=0.5,
                surface=connector.entity.surface,
                target=connector.entity.position,
                only_in_alt_mode=true,
                tint = COLORS.with_transparency({128, 128, 128}, 128)
            })
        end
    end
end

---@param player LuaPlayer
---@param rod Moderator
function hover.draw_moderator(player, rod)
    ---@type RenderedHoveredThings    
    local thing = {objects={}}
    storage.hovered_things[player.index] = thing
    local reactor = rod.reactor
    if not reactor then
        return
    end
    ---@type table<ReactorOwnedObject, bool>
    local already_rendered = {}
    already_rendered[rod] = true
    for _, connector in pairs(reactor.connectors) do
        if not already_rendered[connector.owner] then
            table.insert(thing.objects, rendering.draw_sprite{
                sprite="cyr-mono-selector-32x32",
                x_scale=0.5,
                y_scale=0.5,
                surface=connector.entity.surface,
                target=connector.entity.position,
                only_in_alt_mode=true,
                tint = COLORS.with_transparency({128, 128, 128}, 128)
            })
        end
    end
end

---@param player LuaPlayer
---@param rod ConnectorRod
function hover.draw_connector(player, rod)
    ---@type RenderedHoveredThings    
    local thing = {objects={}}
    storage.hovered_things[player.index] = thing
    local reactor = rod.reactor
    if not reactor then
        return
    end
    ---@type table<ReactorOwnedObject, bool>
    local already_rendered = {}
    already_rendered[rod] = true
    for _, connector in pairs(reactor.connectors) do
        if not already_rendered[connector.owner] then
            table.insert(thing.objects, rendering.draw_sprite{
                sprite="cyr-mono-selector-32x32",
                x_scale=0.5,
                y_scale=0.5,
                surface=connector.entity.surface,
                target=connector.entity.position,
                only_in_alt_mode=true,
                tint = COLORS.with_transparency({128, 128, 128}, 128)
            })
        end
    end
end

---@param event EventData.on_player_rotated_entity
function hover.on_rotated(event)
    local player = game.players[event.player_index]
    local selected = player.selected
    if not selected then
        return
    end
    local function clear()
        if storage.hovered_things[event.player_index] then
            hover.clear_hovered_thing(storage.hovered_things[event.player_index])
        end
    end
    if selected.name == "cyr-reactor-fluid-interface" then
        local interface = storage.fluid_interfaces[script.register_on_object_destroyed(selected)]
        if interface then
            FluidPortGUI.redraw_fluid_icon(interface)
            clear()
            hover.draw_fluid_interface(player, interface)
        end
    end
end

---@param event EventData.on_selected_entity_changed
function hover.on_selected_entity_changed(event)
    local player = game.players[event.player_index]
    if storage.hovered_things[event.player_index] then
        hover.clear_hovered_thing(storage.hovered_things[event.player_index])
    end
    storage.hovered_things[event.player_index] = nil
    local settings = {
        enable_controlrod = player.mod_settings["cyrvis-enable-controlrod"].value --[[@as bool]],
        enable_reflector = player.mod_settings["cyrvis-enable-reflector"].value --[[@as bool]],
        enable_interface = player.mod_settings["cyrvis-enable-interface"].value --[[@as bool]],
        enable_fuelrod = player.mod_settings["cyrvis-enable-fuelrod"].value --[[@as bool]],
        bounces = player.mod_settings["cyrvis-reflector-bounces"].value --[[@as int]]
    }
    if player.selected then
        local selected = player.selected
        if Rods.fuel_rods[selected.name] and settings.enable_fuelrod then
            local id = script.register_on_object_destroyed(selected)
            local rod = storage.rods[id]
            if rod and rod.type == "fuel" then
                hover.draw_fuel_rod(player, rod, settings)
            end
        elseif Rods.control_rods[selected.name] and settings.enable_controlrod then
            local id = script.register_on_object_destroyed(selected)
            local rod = storage.rods[id]
            if rod and rod.type == "control" then
                hover.draw_control_rod(player, rod)
            end
        elseif Rods.reflector_rods[selected.name] and settings.enable_reflector then
            local id = script.register_on_object_destroyed(selected)
            local rod = storage.reflectors[id]
            if rod then
                hover.draw_reflector(player, rod)
            end
        elseif Rods.interface_name == selected.name and settings.enable_interface then
            local id = script.register_on_object_destroyed(selected)
            local rod = storage.interfaces[id]
            if rod then
                hover.draw_interface(player, rod)
            end
        elseif Rods.moderator_rods[selected.name] then
            local id = script.register_on_object_destroyed(selected)
            local rod = storage.moderators[id]
            if rod then
                hover.draw_moderator(player, rod)
            end
        elseif Rods.connector_rod_name == selected.name then
            local id = script.register_on_object_destroyed(selected)
            local rod = storage.connector_rods[id]
            if rod then
                hover.draw_connector(player, rod)
            end
        elseif selected.name == "cyr-reactor-fluid-interface" then
            local id = script.register_on_object_destroyed(selected)
            local rod = storage.fluid_interfaces[id]
            if rod then
                hover.draw_fluid_interface(player, rod) 
            end
        elseif Rods.steam_channels[selected.name] then
            local id = script.register_on_object_destroyed(selected)
            local rod = storage.steam_channels[id]
            if rod then
                hover.draw_steam_channel(player, rod) 
            end
        end
    end
end

return hover