local SpriteHandler = require("sources/engine/spritehandler")
local TweenHandler = require("sources/engine/tweenhandler")

local box = {[false] = 0}
local sprite = SpriteHandler.new("assets/characters/yuyuko/textures/mouth.png", 256, 256)


----------------------------------------------------------------
function love.load()

    ------------------------------
    -- Initialization
    ------------------------------
    love.graphics.setBackgroundColor(255, 255, 255)
    love.graphics.setDefaultFilter("linear", "linear")

    ------------------------------
    -- Splashscreen 
    ------------------------------
    local splash_image = love.graphics.newImage("assets/textures/ui/startup.png")

    love.graphics.draw(
        splash_image,
        love.graphics.getWidth() / 2 - splash_image:getWidth() / 2,
        love.graphics.getHeight() / 2 - splash_image:getHeight() / 2
    )
    love.graphics.present()

    ------------------------------
    -- Game
    ------------------------------
    print("Welcome, Yuyuko!")

    TweenHandler.new(box):play({[false] = 256}, "quartInOut")
    sprite:play(2, 1, 0.25)
sprite:row(4)
    ------------------------------
    -- Cleanup
    ------------------------------
    love.timer.sleep(0.5 / 2)
    splash_image:release()
    collectgarbage("collect")

end


----------------------------------------------------------------
function love.update(dt)

    -- Engine Schedule
    SpriteHandler.update(dt)
    TweenHandler.update(dt)

end

    
----------------------------------------------------------------
function love.draw()
    
    love.graphics.setColor(0, 0, 0)

    love.graphics.circle("fill", box[false] + 32, 32, 32)
    
    love.graphics.setColor(1, 1, 1)
    sprite:draw()

end


--[[ TODO:

    - Diet Bar

--]]


----------------------------------------------------------------
-- Yuyuko Debug
----------------------------------------------------------------
--[[
local toggle_cry = false

    function love.keypressed(key, scancode, isrepeat)

    if scancode == 's' then
        Yuyuko:speak("The quick brown fox jumps over the lazy dog!")
     end

    if scancode == 'c' then
        Yuyuko:chew(1, "metal")
    end
    
    if scancode == "space" then
        Yuyuko.body:blink()
    end

    if scancode == "1" then
        Yuyuko:puke(1)
    end

    if scancode == "2" then
        toggle_cry = not toggle_cry
        
        Yuyuko:cry(toggle_cry)
    end

    if scancode == "5" then
        Yuyuko.body:emotion("sad")
    end

    if scancode == "6" then
        Yuyuko.body:emotion("angry")
    end

    if scancode == "7" then
        Yuyuko.base:emotion("happy")
    end

end
]]--


----------------------------------------------------------------
-- Unit Debug
----------------------------------------------------------------\
local average_times = {}
local previous_bytes = 0
local previous_time = 0


----------------------------------------------------------------
function dbytes(restart)

    local new_bytes = collectgarbage("count")

    if not restart then
        local difference = new_bytes - previous_bytes
        print(string.format("[DEBUG] %.1f Bytes (%.2fKB)", difference * 1024, difference))
    end

    previous_bytes = new_bytes

end


----------------------------------------------------------------
function dtime(restart)

    local new_time = love.timer.getTime()

    if not restart then
        local difference = new_time - previous_time
        print(string.format("[DEBUG] Time elapsed %.7fs", difference))
    end

    previous_time = new_time

end


----------------------------------------------------------------
function davg(restart)

    local current_time = love.timer.getTime()

    if restart then
        table.insert(average_times, current_time)
        
        if #average_times > 16 then
            table.remove(average_times, 1)
        end
    else
        average_times[#average_times] = current_time - average_times[#average_times]

        local sum = 0

        for i = 1, #average_times do
            sum = sum + average_times[i]
        end

        print(string.format("[DEBUG] Average time elapsed %.7fs", sum / #average_times))
    end

end
