local ui = require("ui")
local gamespriteloader = require("spriteloader")
local spriteloader = gamespriteloader.getSprite("sprites/spriteatlas.png", 32, 32)
local btnspriteloader  = gamespriteloader.getSprite("sprites/buttonatlas.png", 288, 32)

local function drawWavyText(text, x, y, scale, time, amplitude, speed)
    for i = 1, #text do
        local char = text:sub(i, i)

        local offsetY = math.sin((time * speed) + i * 0.4) * amplitude

        ui.drawText(char, x + (i - 1) * (10 * scale), y + offsetY, scale)
    end
end

local function parallaxButton(x, y, width, height, spriteloader, index)
    local pbutton = {
        x = x or 0,
        y = y or 0,
        baseX = x or 0,
        baseY = y or 0,
        floatOffset = 0,
        floatSpeed = math.random(1, 2) * 0.4,
        floatAmp = 2,
        lean = 0,
        width = width or 0,
        height = height or 0,
        spriteloader = spriteloader or 0,
        index = index or 0,
        selected = false
    }

    function pbutton:update(mouseX, mouseY, dt)
        if mouseX >= self.x and mouseX <= self.x + self.width and
        mouseY >= self.y and mouseY <= self.y + self.height then
            self.selected = true
        else
            self.selected = false
        end

        self.floatOffset = math.sin(love.timer.getTime() * self.floatSpeed) * self.floatAmp

        if self.selected then
            local dx = (mouseX - (self.x + self.width/2)) * 0.002
            self.lean = dx
        else
            self.lean = self.lean * 0.9
        end
    end

    function pbutton:draw()
        love.graphics.push()
        
        love.graphics.translate(self.baseX + self.width/2, self.baseY + self.height/2 + self.floatOffset)
        love.graphics.rotate(self.lean)
        love.graphics.translate(-self.width/2, -self.height/2)

        love.graphics.setColor(1, 1, 1)
        love.graphics.draw(self.spriteloader.sprite_sheet, self.spriteloader.quads[self.index], 0, 0)

        love.graphics.pop()
    end

    return pbutton
end

local function mainmenu(canvasWidth, canvasHeight, tileSize)
    local sandtex

    local menu = {
        playBtn = parallaxButton(canvasWidth / 2 - 144, canvasHeight / 2 + 96, 288, 32, btnspriteloader, 1),
    }

    local scrollX = 0
    local t = 0

    function menu:draw()
        love.graphics.clear(100 / 255, 149 / 255, 237 / 255)

        local offset = scrollX % tileSize

        local tilesX = math.ceil(canvasWidth / tileSize) + 1
        local tilesY = math.ceil(canvasHeight / tileSize)

        for i = 0, tilesX do
            for j = 0, tilesY do
                love.graphics.draw(
                    spriteloader.sprite_sheet,
                    spriteloader.quads[8],
                    i * tileSize - offset,
                    j * tileSize
                )
            end
        end

        drawWavyText("wavy wave", canvasWidth / 2 - 216, canvasHeight / 2 - 128, 5, t, 6, 3)
        self.playBtn:draw()
        ui.drawText("play", canvasWidth / 2 - 32, canvasHeight / 2 + 104, 2)
    end

    function menu:update(dt, mouseX, mouseY)
        scrollX = scrollX - 20 * dt
        t = t + dt

        self.playBtn:update(mouseX, mouseY, dt)

        if self.playBtn.selected then
            self.playBtn.index = 2
        else
            self.playBtn.index = 1
        end
    end

    return menu
end

return { mainmenu = mainmenu }