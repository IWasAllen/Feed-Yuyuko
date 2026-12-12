

----------------------------------------------------------------
local Body = {}
Body.__index = Body


----------------------------------------------------------------
function Body:new()

    local class = {}
    class.cache     = {}
    class.resources = {}
    class.settings  = {}

    setmetatable(class, self)
    return class

end


----------------------------------------------------------------
function Body:load()

end


----------------------------------------------------------------
function Body:update(deltaTime)

end


----------------------------------------------------------------
function Body:draw()    


end


return Body
