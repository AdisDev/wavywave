local spriteloader = require("spriteloader")
local fontAtlas = spriteloader.getSprite("font/font.png", 8, 8)
local gamesprites = spriteloader.getSprite("sprites/spriteatlas.png", 32, 32)
local uisprites = spriteloader.getSprite("sprites/uiatlas.png", 32, 32)
local uisprites96 = spriteloader.getSprite("sprites/uiatlas96.png", 96, 32)
local icons = spriteloader.getSprite("sprites/icons.png", 16, 16)

local glyphs = {
    ["a"] = 1,
    ["b"] = 2,
    ["c"] = 3,
    ["d"] = 4,
    ["e"] = 5,
    ["f"] = 6,
    ["g"] = 7,
    ["h"] = 8,
    ["i"] = 9,
    ["j"] = 10,
    ["k"] = 11,
    ["l"] = 12,
    ["m"] = 13,
    ["n"] = 14,
    ["o"] = 15,
    ["p"] = 16,
    ["q"] = 17,
    ["r"] = 18,
    ["s"] = 19,
    ["t"] = 20,
    ["u"] = 21,
    ["v"] = 22,
    ["w"] = 23,
    ["x"] = 24,
    ["y"] = 25,
    ["z"] = 26,
    [" "] = 27,

    ["0"] = 33,
    ["1"] = 34,
    ["2"] = 35,
    ["3"] = 36,
    ["4"] = 37,
    ["5"] = 38,
    ["6"] = 39,
    ["7"] = 40,
    ["8"] = 41,
    ["9"] = 42,

    ["."] = 49,
    [":"] = 50,
    [","] = 51,
    [";"] = 52,
    ["'"] = 53,
    ["("] = 55,
    [")"] = 56,
    ["!"] = 57,
    ["?"] = 58,
    ["+"] = 59,
    ["-"] = 60,
    ["*"] = 61,
    ["/"] = 62,
    ["="] = 63,

}

local function button(x, y, width, height, spriteloader, index, name, health, price, tileHeight)
    local button = {
        x = x or 0, 
        y = y or 0,
        width = width or 0,
        height = height or 0,
        spriteloader = spriteloader or 0,
        index = index or 0,
        selected = false,
        name = name or nil,
        health = health or 0,
        price = price or 0,
        tileHeight = tileHeight or 0
    }

    function button:draw()
        love.graphics.setColor(1, 1, 1)
        love.graphics.draw(self.spriteloader.sprite_sheet, self.spriteloader.quads[self.index], self.x, self.y)
    end

    function button:update(mouseX, mouseY)
        if mouseX >= self.x and mouseX <= self.x + self.width and mouseY >= self.y and mouseY <= self.y + self.height then
            self.selected = true
        else
            self.selected = false
        end
    end

    return button
end

local function drawText(text, x, y, scale)
    fontAtlas.sprite_sheet:setFilter("nearest", "nearest")
    for i = 1, #text do
        local char = text:sub(i, i)
        local glyphIndex = glyphs[char]

        if glyphIndex then
            love.graphics.setColor(128 / 255, 128/ 255, 128 / 255)
            love.graphics.draw(fontAtlas.sprite_sheet, fontAtlas.quads[glyphIndex], x + (i - 1) * 8 * scale + 1 * scale, y + 1 * scale, 0, scale, scale)
            love.graphics.setColor(1, 1, 1)
            love.graphics.draw(fontAtlas.sprite_sheet, fontAtlas.quads[glyphIndex], x + (i - 1) * 8 * scale, y, 0, scale, scale)
        end
    end
end

local function popUp(x, y, width, height, spriteloader, index, name, health, price, height)
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(spriteloader.sprite_sheet, spriteloader.quads[index], x, y + 32)
    love.graphics.draw(spriteloader.sprite_sheet, spriteloader.quads[index + 1], x, y + 64)
    if index == 10 then
        drawText(name, x + (width / 2) - (string.len(name) * 8 / 2) , y + 38, 1)

        love.graphics.draw(icons.sprite_sheet, icons.quads[3], x + 8, y + 52)
        drawText(tostring(health), x + 30, y + 56, 1)

        love.graphics.draw(icons.sprite_sheet, icons.quads[1], x + 8, y + 74)
        drawText(tostring(price), x + 30, y + 78, 1)

        love.graphics.draw(icons.sprite_sheet, icons.quads[4], x + 52, y + 52)
        drawText(tostring(height), x + 70, y + 56, 1)
    end
end

local function selectMenu(canvasWidth, canvasHeight, tileSize)
    menu = {
        sandBtn = button(canvasWidth - 84, tileSize * 2 + 12, 32, 32, uisprites, 10, "castle", 1, 200, 2),
        coralBtn = button(canvasWidth - 44, tileSize * 2 + 12, 32, 32, uisprites, 11, "coral", 1, 50, 1),
        spongeBtn = button(canvasWidth - 84, tileSize * 2 + 52, 32, 32, uisprites, 12, "sponge", 1, 100, 1),
        damBtn = button(canvasWidth - 44, tileSize * 2 + 52, 32, 32, uisprites, 20, "log", 5, 500, 1),
        startBtn = button(canvasWidth - 96, canvasHeight - 64, 96, 32, uisprites96, 4),
        doublespeedBtn = button(canvasWidth - 96, canvasHeight - 98, 96, 32, uisprites96, 6),
        cancelBtn = button(canvasWidth - 96, canvasHeight - 132, 96, 32, uisprites96, 8),
        hoveredButton = nil,
        popupX = 0,
        popupY = 0
    }

    local nextPopUp = 0
    local time = 0
    local popUpTime = 0.5
    local hasTimeStarted = false
    local drawPopup = false

    function menu:draw()
        love.graphics.setColor(1, 1, 1)
        for i = 0, 3 do
            for j = 0, canvasHeight / tileSize do
                if j == 0 then
                    if i == 3 then
                        love.graphics.draw(uisprites.sprite_sheet, uisprites.quads[1], canvasWidth - i * tileSize, j * tileSize)
                    elseif i == 1 then
                        love.graphics.draw(uisprites.sprite_sheet, uisprites.quads[3], canvasWidth - i * tileSize, j * tileSize)
                    else
                        love.graphics.draw(uisprites.sprite_sheet, uisprites.quads[2], canvasWidth - i * tileSize, j * tileSize)
                    end
                elseif j == canvasHeight / tileSize - 1 then
                    if i == 3 then
                        love.graphics.draw(uisprites.sprite_sheet, uisprites.quads[7], canvasWidth - i * tileSize, j * tileSize)
                    elseif i == 1 then
                        love.graphics.draw(uisprites.sprite_sheet, uisprites.quads[9], canvasWidth - i * tileSize, j * tileSize)
                    else
                        love.graphics.draw(uisprites.sprite_sheet, uisprites.quads[8], canvasWidth - i * tileSize, j * tileSize)
                    end
                else
                    if i == 3 then
                        love.graphics.draw(uisprites.sprite_sheet, uisprites.quads[4], canvasWidth - i * tileSize, j * tileSize)
                    elseif i == 1 then
                        love.graphics.draw(uisprites.sprite_sheet, uisprites.quads[6], canvasWidth - i * tileSize, j * tileSize)
                    else
                        love.graphics.draw(uisprites.sprite_sheet, uisprites.quads[5], canvasWidth - i * tileSize, j * tileSize)
                    end
                end
            end
        end

        love.graphics.draw(uisprites96.sprite_sheet, uisprites96.quads[1], canvasWidth - 96, 0)
        love.graphics.draw(uisprites96.sprite_sheet, uisprites96.quads[3], canvasWidth - 96, tileSize)

        for i = 1, 3 do
            love.graphics.draw(uisprites96.sprite_sheet, uisprites96.quads[i], canvasWidth - 96, tileSize * (i + 1))
        end

        love.graphics.draw(icons.sprite_sheet, icons.quads[1], canvasWidth - 84, 12)
        love.graphics.draw(icons.sprite_sheet, icons.quads[2], canvasWidth - 84, 34)


        if self.sandBtn.selected then
            self.sandBtn.index = 13
        else
            self.sandBtn.index = 10
        end
        if self.coralBtn.selected then
            self.coralBtn.index = 14
        else
            self.coralBtn.index = 11
        end
        if self.spongeBtn.selected then
            self.spongeBtn.index = 15
        else
            self.spongeBtn.index = 12
        end
        if self.damBtn.selected then
            self.damBtn.index = 21
        else
            self.damBtn.index = 20
        end
        if self.startBtn.selected then
            self.startBtn.index = 5
        else
            self.startBtn.index = 4
        end
        if self.doublespeedBtn.selected then
            self.doublespeedBtn.index = 7
        else
            self.doublespeedBtn.index = 6
        end
        if self.cancelBtn.selected then
            self.cancelBtn.index = 9
        else
            self.cancelBtn.index = 8
        end

        self.sandBtn:draw()
        self.coralBtn:draw()
        self.spongeBtn:draw()
        self.damBtn:draw()
        self.startBtn:draw()
        self.doublespeedBtn:draw()
        self.cancelBtn:draw()

        if drawPopup then
            popUp(canvasWidth - 96, self.popupY, 96, 32, uisprites96, 10, self.hoveredButton.name, self.hoveredButton.health, self.hoveredButton.price, self.hoveredButton.tileHeight)
        end
    end

    function menu:update(mouseX, mouseY)
        time = love.timer.getTime()

        local buttons = {
            self.sandBtn,
            self.coralBtn,
            self.spongeBtn,
            self.damBtn
        }

        self.sandBtn:update(mouseX, mouseY)
        self.coralBtn:update(mouseX, mouseY)
        self.spongeBtn:update(mouseX, mouseY)
        self.damBtn:update(mouseX, mouseY)
        self.startBtn:update(mouseX, mouseY)
        self.doublespeedBtn:update(mouseX, mouseY)
        self.cancelBtn:update(mouseX, mouseY)

        self.hoveredButton = nil 

        for _, btn in ipairs(buttons) do
            if btn.selected then
                self.hoveredButton = btn
                break
            end
        end

        if self.hoveredButton then
            if not hasTimeStarted then
                nextPopUp = time + popUpTime
                hasTimeStarted = true
            end
        else
            hasTimeStarted = false
        end

        if hasTimeStarted and time > nextPopUp and self.hoveredButton then
            self.popupX = self.hoveredButton.x
            self.popupY = self.hoveredButton.y
            drawPopup = true
        else
            drawPopup = false
        end
    end

    return menu
end

return {
    drawText = drawText,
    button = button,
    popUp = popUp,
    selectMenu = selectMenu
}