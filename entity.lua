local function createEntity(spriteloader, x, y, width, tileSize, type, quadIndex, spawnedWave)
    local entity = {
        x = x or 0,
        y = y or 0,
        type = type or 0,
        health = 1,
        height = 0,
        soaked = false,
        timebtwsoaked = 5,
        nextSoak = 0,
        spawnedWave = spawnedWave or 0,
        changeHealth = false,
        remove = false
    }

    function entity:draw(currentWave)
        love.graphics.setColor(1, 1, 1)
        for i = 0, width / tileSize do
            if self.type == 0 then
                if i == 0 then
                    love.graphics.draw(spriteloader.sprite_sheet, spriteloader.quads[3], i * tileSize, self.y)
                elseif i == (width / tileSize) - 1 then
                    love.graphics.draw(spriteloader.sprite_sheet, spriteloader.quads[2], i * tileSize, self.y)
                else
                    love.graphics.draw(spriteloader.sprite_sheet, spriteloader.quads[4], i * tileSize, self.y)
                end
            elseif self.type == 1 then
                for i = 0, (width / tileSize) - 1 do
                    local quad = quadIndex[i + 1]
                    love.graphics.draw(spriteloader.sprite_sheet, spriteloader.quads[quad], i * tileSize, self.y)
                end
            elseif self.type == 2 then
                love.graphics.draw(spriteloader.sprite_sheet, spriteloader.quads[10], i * tileSize, self.y)
            else
                if not self.spawnedWave == 0 then
                    if currentWave == self.spawnedWave then
                        love.graphics.draw(spriteloader.sprite_sheet, spriteloader.quads[14], i * tileSize, self.y)
                    elseif currentWave == self.spawnedWave + 1 then
                        love.graphics.draw(spriteloader.sprite_sheet, spriteloader.quads[15], i * tileSize, self.y)
                    else
                        love.graphics.draw(spriteloader.sprite_sheet, spriteloader.quads[11], i * tileSize, self.y)
                    end
                else
                    if currentWave == self.spawnedWave then
                        love.graphics.draw(spriteloader.sprite_sheet, spriteloader.quads[14], i * tileSize, self.y)
                    elseif currentWave == self.spawnedWave + 1 then
                        love.graphics.draw(spriteloader.sprite_sheet, spriteloader.quads[14], i * tileSize, self.y)
                    elseif currentWave == self.spawnedWave + 2 then
                        love.graphics.draw(spriteloader.sprite_sheet, spriteloader.quads[15], i * tileSize, self.y)
                    else
                        love.graphics.draw(spriteloader.sprite_sheet, spriteloader.quads[11], i * tileSize, self.y)
                    end
                end
            end
        end
    end

    function entity:update(currentWave)
        local time = love.timer.getTime()

        if self.health <= 0 then
            self.remove = true
        end

        if self.type == 3 then
            if not self.spawnedWave == 0 then
                if currentWave == self.spawnedWave + 2 and not self.changeHealth then
                    print("a")
                    self.health = 5
                    self.changeHealth = true
                end
            else
                if currentWave == self.spawnedWave + 3 and not self.changeHealth then
                    print("a")
                    self.health = 5
                    self.changeHealth = true
                end
            end
        end

        if self.soaked and self.nextSoak == 0 then
            self.nextSoak = time + self.timebtwsoaked
        end

        if self.soaked and time > self.nextSoak then
            self.soaked = false
        end
    end

    return entity
end

return {createEntity = createEntity}