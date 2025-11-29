local function createMap(canvasWidth, canvasHeight, tileSize)
    local sandtex = {}

    local map = {
        canvasWidth = canvasWidth or 0,
        canvasHeight = canvasHeight or 0,
        tileSize = tileSize or 0,
        wet = {}
    }

    function map:load()
        sandtex[1] = love.graphics.newImage("sprites/sand.png")
        sandtex[2] = love.graphics.newImage("sprites/wetsand.png")
        for i = 0, canvasWidth / tileSize do
            self.wet[i] = {}
            for j = 0, canvasHeight / tileSize do
                self.wet[i][j] = false
            end
        end
    end

    function map:draw()
        love.graphics.setColor(1, 1, 1)
        for i = 0, canvasWidth / tileSize do
            for j = 0, canvasHeight / tileSize do
                if not self.wet[i][j] then
                    love.graphics.draw(sandtex[1], i * tileSize, j * tileSize)
                else
                    love.graphics.draw(sandtex[2], i * tileSize, j * tileSize)
                end
            end
        end
    end

    function map:update(wave)
        for i, v in ipairs(wave) do
            for o = 0, canvasWidth / tileSize do
                for p = 0, canvasHeight / tileSize do
                    if not self.wet[o][p] and v.y >= p * tileSize + tileSize then
                        self.wet[o][p] = true
                    end
                end
            end
        end
    end

    return map
end

return { createMap = createMap }