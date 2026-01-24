local tagutil = {}

---@param self TagUtil.RWRecord
local function commit(self)
    self.entity.tags = self.cached_tags
end

---@param self TagUtil.RWRecord
---@param k any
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
local function remove(self, k)
    self.cached_tags[k] = nil
end

---@param self TagUtil.RRecord
---@return any
local function get(self, k)
    return self.cached_tags[k]
end

---@param entity LuaEntity|Tags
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

function tagutil.edit(tags)
    if type(tags) ~= "table" then
        error("Cannot edit tags with tags that are not a table.")
    end
    local mtags = {
        cached_tags = tags,
        get = get,
        set = set,
        remove = remove,
    } --[[@as TagUtil.RWUnassociated]]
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