----------------------------------------------------------------
-- Class
----------------------------------------------------------------
local SpriteHandler, objset = {}, {}
SpriteHandler.__index = SpriteHandler


----------------------------------------------------------------
function SpriteHandler.new(filename, frame_width, frame_height)

    local self = setmetatable({}, SpriteHandler)

    self.image = love.graphics.newImage(filename)
    self.quads = {}

    self.loop  = false
    self.speed = 0.0
    self.time  = 0.0

    self.column_start = 1
    self.column_end   = 1
    self.column_row   = 1

    -- Iterate each rows
    for j = 0, self.image:getHeight() - frame_height, frame_height do
        table.insert(self.quads, {})

        -- Iterate each columns and turn into quads
        for i = 0, self.image:getWidth() - frame_width, frame_width do
            table.insert(self.quads[#self.quads], love.graphics.newQuad(
                i,
                j,
                frame_width,
                frame_height,
                self.image
            ))
        end
    end

    return self

end


----------------------------------------------------------------
function SpriteHandler.update(deltaTime)

    for obj in pairs(objset) do
        if obj.loop then
            obj.time = (obj.time + deltaTime * obj.speed) % 1
        else
            obj.time = obj.time + deltaTime * obj.speed

            -- Expiration
            if obj.time > 1 then
                obj.time = 1
                objset[obj] = nil
            end
        end
    end

end


----------------------------------------------------------------
function SpriteHandler:play(starting_column, ending_column, duration, looping)
    
    self.loop = looping ~= false
    self.speed = 1 / duration
    self.time = 0

    -- Add +1 to see the final frame when using lerp (0.99 is used to avoid array out of bounds)
    self.column_start = starting_column + (starting_column > ending_column and 0.99 or 0)
    self.column_end = ending_column + (starting_column < ending_column and 0.99 or 0)

    -- Add in the object set to update it overtime
    print(self.column_start, self.column_end)
    objset[self] = true

end


----------------------------------------------------------------
function SpriteHandler:row(index)

    self.column_row = index

end


----------------------------------------------------------------
function SpriteHandler:stop()

    self.loop = false
    self.time = 0

    self.column_start = 1

end


----------------------------------------------------------------
function SpriteHandler:draw()

    -- Calculate the column index by time with lerp function
    local column = math.floor(self.column_start + (self.column_end - self.column_start) * self.time)
    -- WHY FLOOR? it only removes decimal, but lua can handle decimal arays

    love.graphics.draw(self.image, self.quads[self.column_row][column])

end


return SpriteHandler
