local ui = require("ui")
local gamespriteloader = require("spriteloader")
local spriteloader = gamespriteloader.getSprite("sprites/uiatlas.png", 32, 32)

local function drawSettings(canvasWidth, canvasHeight, tileSize)
    local settings = {
        musicBtn = ui.button(canvasWidth / 2 + 32, canvasHeight / 2 - 32, tileSize, tileSize, spriteloader, 16),
        homeBtn = ui.button(canvasWidth / 2 - 64, canvasHeight / 2 - 32, tileSize, tileSize, spriteloader, 17)
    }

    function settings:draw()
        love.graphics.setColor(0, 0, 0, 0.5)
        love.graphics.rectangle("fill", 0, 0, canvasWidth, canvasHeight)

        love.graphics.setColor(1, 1, 1)
        ui.drawText("settings", canvasWidth / 2 - 96, canvasHeight / 2 - 80, 3)

        self.homeBtn:draw()
        self.musicBtn:draw()
    end

    function settings:update(dt, mouseX, mouseY)
        self.homeBtn:update(mouseX, mouseY)
        self.musicBtn:update(mouseX, mouseY)

        if self.homeBtn.selected then
            self.homeBtn.index = 19
        else
            self.homeBtn.index = 17
        end

        if self.musicBtn.selected then
            self.musicBtn.index = 18
        else
            self.musicBtn.index = 16
        end
    end

    return settings
end

return {drawSettings = drawSettings}
