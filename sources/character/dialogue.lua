----------------------------------------------------------------
-- Private
----------------------------------------------------------------
local EnumPitches = {
    major   = {1.00, 1.12, 1.25, 1.33, 1.49, 1.68, 1.88, 2.00},
    minor   = {1.00, 1.12, 1.18, 1.33, 1.49, 1.58, 1.88, 2.00},
    whole   = {1.00, 1.12, 1.25, 1.41, 1.58, 1.78, 2.00},
    blues   = {1.00, 1.18, 1.33, 1.41, 1.49, 1.78, 2.00},
    klezmer = {1.00, 1.05, 1.25, 1.33, 1.49, 1.58, 1.78, 2.00}
}


----------------------------------------------------------------
-- Class
----------------------------------------------------------------
local Dialogue = {}
Dialogue.__index = Dialogue


----------------------------------------------------------------
function Dialogue.new()

    local self = setmetatable({}, Dialogue)



    return self

end


----------------------------------------------------------------
function Dialogue:load(font_filename, sound_filename, filter)

    self.font  = love.graphics.newFont(font_filename, 48)
    self.text  = love.graphics.newText(self.font)
    self.voice = love.audio.newSource(sound_filename, "static")

    self.font:setFilter(filter)

end


----------------------------------------------------------------
function Dialogue:done()

    return self.index >= #self.content

end


----------------------------------------------------------------
function Dialogue:play(text, charactersPerSecond)

    local _, wrappedText = self.font:getWrap(text, 640)
    wrappedText = table.concat(wrappedText, ' \n'):gsub("%\n", ' \n')

    self.content = wrappedText
    self.index   = 0
    self.speed   = charactersPerSecond or self.speed
    self.timer   = 0

    self.fadeOpacity = 4.0

end


----------------------------------------------------------------
function Dialogue:stop()

    if not self:done() then
        self.content = string.sub(self.content, 0, self.index) .. "~!"
    end

end


----------------------------------------------------------------
function Dialogue:setColor(red, green, blue, alpha)

    self.color = {red, green, blue, alpha}

end


----------------------------------------------------------------
function Dialogue:setMusicalScale(scale_name)

    self.pitches = Pitches[scale_name]

end


----------------------------------------------------------------
function Dialogue:update(deltaTime)

    if self:done() then
        self.fadeOpacity = math.max(0, self.fadeOpacity - deltaTime)
        return
    end

    -- Cooldown text character
    if self.timer > 0 then
        self.timer = self.timer - deltaTime * self.speed
        return
    end

    -- Increment text character
    self.index = math.floor(self.index + 1 - self.timer)
    self.text:set(self.content:sub(1, self.index))

    -- Pause on punctuations
    local sub_char = self.content:sub(self.index, self.index)

    if sub_char == '.' or sub_char == ',' or sub_char == '!' or sub_char == '?' then
        self.timer = 6.0 -- 6.0 seconds
    elseif sub_char == ' ' then
        self.timer = 2.5 -- 2.5 seconds
    else
        self.timer = 1.0 -- 1.0 seconds
    end

    -- Play sound per character
    local magnitude = #self.content - self.index

    if magnitude <= 3 then  -- play final note on scale
        local subtract = math.floor(magnitude ^ 1.33)
        print(#self.content, self.content, self.index, magnitude, subtract, deltaTime)
        self.voice:setPitch(self.pitches[#self.pitches - subtract])
    else
        local seed = (#self.content * string.byte(self.content))
        self.voice:setPitch(getNoisedPitch(self.pitches, self.index, seed))
    end

    self.voice:play()

end


----------------------------------------------------------------
function Dialogue:draw()

    local r, g, b, a = love.graphics.getColor()

    love.graphics.push()
        love.graphics.translate(-self.text:getWidth() / 2, -self.text:getHeight() / 2) -- centering text

        love.graphics.setColor(self.color[1], self.color[2], self.color[3], self.color[4] * self.fadeOpacity)
        love.graphics.draw(self.text)
    love.graphics.pop()

    love.graphics.setColor(r, g, b, a)

end


return Dialogue
