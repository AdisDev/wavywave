local function getSprite(path, width, height)
    local image = love.graphics.newImage(path)
    local quads = {}

    for y = 0, image:getHeight() - height, height do
        for x = 0, image:getWidth() - width, width do
            table.insert(quads, love.graphics.newQuad(x, y, width, height,  image:getDimensions()))
        end
    end

    return{
        x = pos_x or 0,
        y = pos_y or 0,
        width = width,
        height = height,
        quads = quads,
        sprite_sheet = image
    }
end

return { getSprite = getSprite }