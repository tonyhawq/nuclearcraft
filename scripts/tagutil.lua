local tagutil = {}

---@param self TagUtil.RWRecord
local function commit(self)
    self.entity.tags = self.cached_tags
end

---@param self TagUtil.RWRecord
---@param k string|number
---@param v any
local function set(self, k, v)
    if type(k) == "table" then
        if type(v) ~= "nil" then
            error("Expected nil as second argument to TagUtil.set(table)")
        end
        for kk, vv in pairs(k) do
            self:set(kk, vv)
        end
    else
        self.cached_tags[k] = v
    end
end

---@param self TagUtil.RWRecord
---@param k string|number
local function remove(self, k)
    self.cached_tags[k] = nil
end

---@param self TagUtil.RRecord
---@param k string|number
---@return any
local function get(self, k)
    return self.cached_tags[k]
end

---@param entity LuaEntity
---@return TagUtil.RWRecord
function tagutil.edit_entity(entity)
    if type(entity.tags) ~= "table" then
        error("Cannot edit tags of an entity with tags that are not a table.")
    end
    local tags = {
        entity = entity,
        cached_tags = entity.tags --[[@as table]] or {},
        get = get,
        commit = commit,
        set = set,
        remove = remove,
    } --[[@as TagUtil.RWRecord]]
    return tags
end

---@param self TagUtil.RWUnassociated
---@param k string|number
---@return any
local function get_unassociated(self, k)
    return self.cached_tags[k]
end

---@param self TagUtil.RWUnassociated
---@param k string|number
---@param v any
local function set_unassociated(self, k, v)
    if type(k) == "table" then
        if type(v) ~= "nil" then
            error("Expected nil as second argument to TagUtil.set(table)")
        end
        for kk, vv in pairs(k) do
            self:set(kk, vv)
        end
    else
        self.cached_tags[k] = v
    end
end

---@param self TagUtil.RWUnassociated
---@param k string|number
local function remove_unassociated(self, k)
    self.cached_tags[k] = nil
end

function tagutil.edit(tags)
    if type(tags) ~= "table" then
        error("Cannot edit tags with tags that are not a table. Type was "..tostring(type(tags)))
    end
    ---@type TagUtil.RWUnassociated
    local mtags = {
        cached_tags = tags,
        get = get_unassociated,
        set = set_unassociated,
        remove = remove_unassociated,
    }
    return mtags
end

---@param entity LuaEntity
---@return TagUtil.RRecord
function tagutil.load(entity)
    if type(entity.tags) ~= "table" then
        error("Cannot edit tags of an entity with tags that are not a table.")
    end
    local tags = {
        entity = entity,
        cached_tags = entity.tags or {},
        get = get
    } --[[@as TagUtil.RRecord]]
    return tags
end

return tagutil