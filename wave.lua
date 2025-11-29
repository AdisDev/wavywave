local gamespriteloader = require("spriteloader")
local gameOver = require("gameover")
local spriteloader = gamespriteloader.getSprite("sprites/spriteatlas.png", 32, 32)

local function createWave(x, y, canvasWidth, canvasHeight, tileSize, type, entities)
    local wave = {
        x = x or 0,
        y = y or 0,
        vel = 100,
        type = type or 0,
        height = 0,
        reverse = false,
        remove = false
    }

    function wave:draw()
        love.graphics.setColor(1, 1, 1, 1)
        for i = 0, canvasWidth / tileSize do
            for j = 0, canvasHeight / tileSize do
                if self.type == 0 then
                    if j == 0 then
                        love.graphics.draw(spriteloader.sprite_sheet, spriteloader.quads[13], i * tileSize, self.y - j * tileSize - tileSize)
                    else
                        love.graphics.draw(spriteloader.sprite_sheet, spriteloader.quads[9], i * tileSize, self.y - j * tileSize - tileSize)
                    end
                else
                    if j == 0 then
                        love.graphics.draw(spriteloader.sprite_sheet, spriteloader.quads[12], i * tileSize, self.y - j * tileSize - tileSize)
                    else
                        love.graphics.draw(spriteloader.sprite_sheet, spriteloader.quads[8], i * tileSize, self.y - j * tileSize - tileSize)
                    end
                end
            end
        end
    end

    function wave:update(dt, speed)
        local time = love.timer.getTime()

        if self.type == 1 then
            self.height = 2
        else
            self.height = 1
        end

        self.y = self.y + self.vel * dt
        
        self.vel = self.reverse and -speed or speed

        for i, v in ipairs(entities) do
            if not self.reverse and self.y >= v.y then
                if self.height <= v.height then
                    if v.type == 2 then
                        if v.soaked == false then
                            v.soaked = true
                            self.reverse = true
                        else
                            self.reverse = false
                        end
                    else
                        v.health = v.health - 1
                        self.reverse = true
                    end
                else
                    self.type = 0

                    if v.type == 3 then
                        v.health = v.health - 1
                        self.reverse = true
                    else
                        v.health = 0
                    end
                    self.reverse = true
                end
            end
        end

        if self.y <= 0 then
            self.remove = true
        end
    end

    return wave
end

return {createWave = createWave}