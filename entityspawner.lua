local entity = require("entity")
local gameWave = require("wave")
local gameSpriteloader = require("spriteloader")
local cursor = gameSpriteloader.getSprite("sprites/cursor.png", 32, 32)

local placeAudio
local denyAudio


local mousePressed = false
local spriteloader

local function entitySpawner(tileSize, entities, wave, canvasWidth, canvasHeight)
    local spawner = {
        purchased = {false, false, false, false},
        price = {200, 50, 100, 500},
        shells = 0
    }

    function spawner:setShells(value)
        self.shells = value
    end

    function spawner:getShells()
        return self.shells
    end

    function spawner:load()
        spriteloader = gameSpriteloader.getSprite("sprites/spriteatlas.png", tileSize, tileSize)
        placeAudio = love.audio.newSource("audio/switch27.ogg", "static")
        denyAudio = love.audio.newSource("audio/deny.mp3", "static")
    end

    local cursorY = 0
    local cursorIndex = 1
    local time = 0
    local nextAnim = 0
    local timeBtwAnim = 0.1

    local lapping = false

    function spawner:draw(mouseY)
        if self.purchased[1] or self.purchased[2] or self.purchased[3] or self.purchased[4] then
            if time > nextAnim then
                if cursorIndex >= 5 then
                    cursorIndex = 1
                else
                    cursorIndex = cursorIndex + 1
                end
                nextAnim = time + timeBtwAnim
            end
            if not lapping then
                love.graphics.setColor(1, 1, 1)
            else
                love.graphics.setColor(1, 0, 0)
            end
            love.graphics.draw(cursor.sprite_sheet, cursor.quads[cursorIndex], 0, cursorY)
            love.graphics.draw(cursor.sprite_sheet, cursor.quads[cursorIndex + 5], canvasWidth - 128, cursorY)
        end
    end

    function spawner:update(dt, mouseX, mouseY, menu, buildmode, wavecount)
        time = love.timer.getTime()

        local hovering = false

        for i = #entities, 1, -1 do
            local v = entities[i]

            if mouseY >= v.y and mouseY <= v.y + tileSize then
                hovering = true
                break
            end
        end
        lapping = hovering

        cursorY = mouseY
        if love.mouse.isDown(1) then
            if mousePressed == false then
                if buildmode == true then
                    local x = math.floor(mouseX / tileSize)
                    local y = math.floor(mouseY / tileSize)
                    local quadIndex = {}
                    for i = 1, canvasWidth / tileSize do
                        quadIndex[i] = math.floor(math.random(5, 7))
                    end
                    if self.purchased[1] == true and not lapping and not menu.cancelBtn.selected then
                        love.audio.play(placeAudio)

                        table.insert(entities, entity.createEntity(spriteloader, 0, y * tileSize, canvasWidth, tileSize, 0, quadIndex, wavecount))
                        self.purchased[1] = false
                        mousePressed = true
                    elseif self.purchased[2] == true and not lapping and not menu.cancelBtn.selected then
                        love.audio.play(placeAudio)

                        table.insert(entities, entity.createEntity(spriteloader, 0, y * tileSize, canvasWidth, tileSize, 1, quadIndex, wavecount))
                        self.purchased[2] = false
                        mousePressed = true
                    elseif self.purchased[3] == true and not lapping and not menu.cancelBtn.selected then
                        love.audio.play(placeAudio)

                        table.insert(entities, entity.createEntity(spriteloader, 0, y * tileSize, canvasWidth, tileSize, 2, quadIndex, wavecount))
                        self.purchased[3] = false
                        mousePressed = true
                    elseif self.purchased[4] == true and not lapping and not menu.cancelBtn.selected then
                        love.audio.play(placeAudio)
                        
                        table.insert(entities, entity.createEntity(spriteloader, 0, y * tileSize, canvasWidth, tileSize, 3, quadIndex, wavecount))
                        self.purchased[4] = false
                        mousePressed = true
                    elseif menu.sandBtn.selected == true and not self.purchased[1] and self.shells >= self.price[1] then
                        self.shells = self.shells - self.price[1]
                        self.purchased[1] = true
                        menu.sandBtn.selected = false
                        mousePressed = true
                    elseif menu.coralBtn.selected == true and not self.purchased[2] and self.shells >= self.price[2] then
                        self.shells = self.shells - self.price[2]
                        self.purchased[2] = true
                        menu.coralBtn.selected = false
                        mousePressed = true
                    elseif menu.spongeBtn.selected == true and not self.purchased[3] and self.shells >= self.price[3] then
                        self.shells = self.shells - self.price[3]
                        self.purchased[3] = true
                        menu.spongeBtn.selected = false
                        mousePressed = true
                    elseif menu.damBtn.selected == true and not self.purchased[4] and self.shells >= self.price[4] then
                        self.shells = self.shells - self.price[4]
                        self.purchased[4] = true
                        menu.damBtn.selected = false
                        mousePressed = true
                    elseif menu.cancelBtn.selected then
                        if self.purchased[1] then
                            self.shells = self.shells + self.price[1]
                            self.purchased[1] = false
                        elseif self.purchased[2] then
                            self.shells = self.shells + self.price[2]
                            self.purchased[2] = false
                        elseif self.purchased[3] then
                            self.shells = self.shells + self.price[3]
                            self.purchased[3] = false
                        elseif self.purchased[4] then
                            self.shells = self.shells + self.price[4]
                            self.purchased[4] = false
                        end
                        love.audio.play(denyAudio)
                        mousePressed = true
                    elseif lapping then
                        love.audio.play(denyAudio)
                        mousePressed = true
                    end
                end
                mousePressed = true
            end
        else
            mousePressed = false
        end
    end

    return spawner
end

return {entitySpawner = entitySpawner}