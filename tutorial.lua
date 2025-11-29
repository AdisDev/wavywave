local ui = require("ui")
local spriteloader = require("spriteloader")
local uisprites = spriteloader.getSprite("sprites/uiatlas.png", 32, 32)

local function drawTutorial(canvasWidth, canvasHeight, tileSize)
    local tutorial = {
        continueBtn = ui.button(canvasWidth - 102, canvasHeight - 102, tileSize, tileSize, uisprites, 22)
    }

    function tutorial:draw()
        love.graphics.setColor(0, 0, 0, 0.5)
        love.graphics.rectangle("fill", 0, 0, canvasWidth, canvasHeight)
        love.graphics.setColor(1, 1, 1, 1)
        for i = 0, canvasWidth / tileSize - 5 do
            for j = 0, canvasHeight / tileSize - 5 do
                if j == 0 then
                    if i == canvasWidth / tileSize - 5 then
                        love.graphics.draw(uisprites.sprite_sheet, uisprites.quads[3], (i + 2) * tileSize, (j + 2) * tileSize)
                    elseif i == 0 then
                        love.graphics.draw(uisprites.sprite_sheet, uisprites.quads[1], (i + 2) * tileSize, (j + 2) * tileSize)
                    else
                        love.graphics.draw(uisprites.sprite_sheet, uisprites.quads[2], (i + 2) * tileSize, (j + 2) * tileSize)
                    end
                elseif j == canvasHeight / tileSize - 5 then
                    if i == canvasWidth / tileSize - 5 then
                        love.graphics.draw(uisprites.sprite_sheet, uisprites.quads[9], (i + 2) * tileSize, (j + 2) * tileSize)
                    elseif i == 0 then
                        love.graphics.draw(uisprites.sprite_sheet, uisprites.quads[7], (i + 2) * tileSize, (j + 2) * tileSize)
                    else
                        love.graphics.draw(uisprites.sprite_sheet, uisprites.quads[8], (i + 2) * tileSize, (j + 2) * tileSize)
                    end
                else
                    if i == canvasWidth / tileSize - 5 then
                        love.graphics.draw(uisprites.sprite_sheet, uisprites.quads[6], (i + 2) * tileSize, (j + 2) * tileSize)
                    elseif i == 0 then
                        love.graphics.draw(uisprites.sprite_sheet, uisprites.quads[4], (i + 2) * tileSize, (j + 2) * tileSize)
                    else
                        love.graphics.draw(uisprites.sprite_sheet, uisprites.quads[5], (i + 2) * tileSize, (j + 2) * tileSize)
                    end
                end
            end
        end

        ui.drawText("tutorial", canvasWidth / 2 - 64, 70, 2)
        ui.drawText("a huge tsunami is coming, and you must defend", 70, 92, 1)
        ui.drawText("your island. choose obstacles from the menu", 70, 106, 1)
        ui.drawText("on the right and click on the map to place them.", 70, 120, 1)
        ui.drawText("when a wave ends, hit the green play button to", 70, 134, 1)
        ui.drawText("begin the next round." , 70, 148, 1)


        self.continueBtn:draw()
    end

    function tutorial:update(mouseX, mouseY)
        self.continueBtn:update(mouseX, mouseY)

        if self.continueBtn.selected then
            self.continueBtn.index = 23
        else
            self.continueBtn.index = 22
        end
    end

    return tutorial
end

return { drawTutorial  = drawTutorial }