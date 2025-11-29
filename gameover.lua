local ui = require("ui")
local gamespriteloader = require("spriteloader")
local spriteloader = gamespriteloader.getSprite("sprites/uiatlas.png", 32, 32)


function gameOverScreen(canvasWidth, canvasHeight)
    local gameover = {
        restartBtn = ui.button(canvasWidth / 2 + 32, canvasHeight / 2 - 32, 32, 32, spriteloader, 16),
        homeBtn = ui.button(canvasWidth / 2 - 64, canvasHeight / 2 - 32, 32, 32, spriteloader, 17)
    }

    function gameover:draw()
        love.graphics.setColor(0, 0, 0, 0.5)
        love.graphics.rectangle("fill", 0, 0, canvasWidth, canvasHeight)

        love.graphics.setColor(1, 1, 1)
        ui.drawText("game over", canvasWidth / 2 - 108, canvasHeight / 2 - 80, 3)

        self.homeBtn:draw()
        self.restartBtn:draw()
    end

    function gameover:update(mouseX, mouseY)
        self.homeBtn:update(mouseX, mouseY)
        self.restartBtn:update(mouseX, mouseY)

        if self.homeBtn.selected then
            self.homeBtn.index = 19
        else
            self.homeBtn.index = 17
        end

        if self.restartBtn.selected then
            self.restartBtn.index = 18
        else
            self.restartBtn.index = 16
        end
    end

    return gameover
end

return {gameOverScreen = gameOverScreen}