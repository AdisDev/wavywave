local gameMap = require("map")
local gameEntitySpawner = require("entityspawner")
local gameWave = require("wave")
local gameUi = require("ui")
local gameOver = require("gameover")
local gameMainMenu = require("mainmenu")
local gameTutorial = require("tutorial")
local gameSettings = require("settings")

local gameCanvas
local scale = 1
local offsetX = 0
local offsetY = 0
local tileSize = 32
local width
local height
local canvasWidth = 512
local canvasHeight = 512

local map
local wave = {}
local entitySpawner
local entities = {}

local dead = false
local buildmode = true
local wavecount = 0
local previousWavecount = 0
local score = 0
local shells = 500

local gameoverf
local mainmenu
local gamemode = 1

local tutorial
local startTutorial = true

local clickAudio
local waveAudio

local doublespeed = false
local wavespeed = 100

local backgroundmusic

local transition = {
    active = false,
    alpha = 0,
    speed = 1.2,
    mode = "out",
    onFinish = nil
}

local settings
local openSettings = false

function love.load()
    gameCanvas = love.graphics.newCanvas(canvasWidth, canvasHeight)
    gameCanvas:setFilter("nearest", "nearest")
    love.graphics.setDefaultFilter("nearest", "nearest")

    map = gameMap.createMap(canvasWidth, canvasHeight, tileSize)
    entitySpawner = gameEntitySpawner.entitySpawner(tileSize, entities, wave, canvasWidth, canvasHeight)
    uimap = gameUi.selectMenu(canvasWidth, canvasHeight, tileSize)

    gameoverf = gameOver.gameOverScreen(canvasWidth, canvasHeight)
    mainmenu = gameMainMenu.mainmenu(canvasWidth, canvasHeight, tileSize)
    tutorial = gameTutorial.drawTutorial(canvasWidth, canvasHeight, tileSize)
    settings = gameSettings.drawSettings(canvasWidth, canvasHeight, tileSize)

    clickAudio = love.audio.newSource("audio/click4.ogg", "static")
    waveAudio = love.audio.newSource("audio/wave.mp3", "static")
    
    backgroundmusic = love.audio.newSource("audio/backgroundmusic.mp3", "stream")
    backgroundmusic:setLooping(true)
    backgroundmusic:play()

    map:load()
    entitySpawner:load()
    entitySpawner:setShells(shells)

    width = love.graphics.getWidth()
    height = love.graphics.getHeight()
end

function love.draw()
    love.graphics.setCanvas(gameCanvas)
    love.graphics.clear(0, 0, 0, 1)
    if gamemode == 1 then
        mainmenu:draw()
    else

        map:draw()
        
        for j, k in ipairs(wave) do
            k:draw()
        end

        for i, v in ipairs(entities) do
            v:draw(score)
        end

        gameUi.selectMenu(canvasWidth, canvasHeight, tileSize)

        entitySpawner:draw(mouseY)

        uimap:draw()

        gameUi.drawText(tostring(shells), canvasWidth - 62, 12, 2)
        gameUi.drawText(tostring(score), canvasWidth - 62, 34, 2)

        if dead then
            gameoverf:draw()
        end

        if startTutorial then
            tutorial:draw()
        end
    end

    love.graphics.setCanvas()

    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(gameCanvas, offsetX, offsetY, 0, scale, scale)

    if transition.active then
        love.graphics.setColor(0, 0, 0, transition.alpha)
        love.graphics.rectangle("fill", 0, 0, width, height)
        love.graphics.setColor(1, 1, 1)
    end
end

local firstwave = true
local mousePressed = false
local mx = 0
local my = 0

function love.update(dt)
    local mouseX, mouseY = love.mouse.getPosition()

    local mx = (mouseX - offsetX) / scale
    local my = (mouseY - offsetY) / scale

    if transition.active then
        if transition.mode == "out" then
            transition.alpha = transition.alpha + dt * transition.speed
            if transition.alpha >= 1 then
                transition.alpha = 1
                if transition.onFinish then transition.onFinish() end
                transition.mode = "in"
            end
        else
            transition.alpha = transition.alpha - dt * transition.speed
            if transition.alpha <= 0 then
                transition.alpha = 0
                transition.active = false
            end
        end
    end

    if gamemode == 1 then
        mainmenu:update(dt, mx, my)

        if love.mouse.isDown(1) then
            if mousePressed == false then
                if mainmenu.playBtn.selected then
                    love.audio.play(clickAudio)

                    transition.active = true
                    transition.mode = "out"
                    transition.alpha = 0

                    transition.onFinish = function()
                        wave = {}
                        buildmode = true
                        firstwave = true
                        wavecount = 0
                        previousWavecount = 0
                        score = 0
                        shells = entitySpawner:setShells(500)

                        for i = 0, canvasWidth / tileSize do
                            for j = 0, canvasHeight / tileSize do
                                map.wet[i][j] = false
                            end
                        end

                        dead = false
                        doublespeed = false

                        gamemode = 2
                        mousePressed = true
                    end
                end
            end
        else
            mousePressed = false
        end
    else
        map:update(wave)
        if not startTutorial then
            uimap:update(mx, my)
        end
        entitySpawner:update(dt, mx, my, uimap, buildmode, score)
        shells = entitySpawner:getShells()

        if dead then
            gameoverf:update(mx, my)
        end

        if startTutorial then
            tutorial:update(mx, my)
        end

        if doublespeed then
            wavespeed = 200
        else
            wavespeed = 100
        end
        
        if love.mouse.isDown(1) then
            if mousePressed == false then
                if uimap.startBtn.selected and buildmode then
                    love.audio.play(clickAudio)

                    score = score + 1
                    wavecount = previousWavecount + 1
                    previousWavecount = wavecount
                    firstwave = true
                    buildmode = false
                    mousePressed = true
                end

                if uimap.doublespeedBtn.selected then
                    if doublespeed then
                        doublespeed = false
                        mousePressed = true
                    else
                        doublespeed = true
                        mousePressed = true
                    end
                end

                if startTutorial then
                    if tutorial.continueBtn.selected then
                        love.audio.play(clickAudio)
                        startTutorial = false
                        mousePressed = true
                    end
                end

                if dead then
                    if gameoverf.homeBtn.selected then
                        love.audio.play(clickAudio)

                        transition.active = true
                        transition.mode = "out"
                        transition.alpha = 0

                        transition.onFinish = function()
                            gamemode = 1
                            mousePressed = true
                        end
                    elseif gameoverf.restartBtn.selected then
                        love.audio.play(clickAudio)

                        transition.active = true
                        transition.mode = "out"
                        transition.alpha = 0

                        transition.onFinish = function()
                            wave = {}
                            buildmode = true
                            firstwave = true
                            wavecount = 0
                            previousWavecount = 0
                            score = 0
                            doublespeed = false
                            shells = entitySpawner:setShells(500)

                            for i = 0, canvasWidth / tileSize do
                                for j = 0, canvasHeight / tileSize do
                                    map.wet[i][j] = false
                                end
                            end

                            dead = false
                        end
                        mousePressed = true
                    end
                end
            end
        else
            mousePressed = false
        end
        
        if not buildmode and firstwave then
            if score < 5 then
                love.audio.play(waveAudio)

                table.insert(wave, gameWave.createWave(0, 0, canvasWidth, canvasHeight, tileSize, 0, entities))
            else
                love.audio.play(waveAudio)

                table.insert(wave, gameWave.createWave(0, 0, canvasWidth, canvasHeight, tileSize, math.floor(math.random(0, 1)), entities))
            end
            firstwave = false
        end 

        for j = #wave, 1, -1 do
            local w = wave[j]

            if w.remove then
                table.remove(wave, j)
                shells = entitySpawner:setShells(shells + 50)
                if wavecount > 0 then
                    buildmode = false
                    if score < 5 then
                        love.audio.play(waveAudio)

                        table.insert(wave, gameWave.createWave(0, 0, canvasWidth, canvasHeight, tileSize, 0, entities))
                    else
                        love.audio.play(waveAudio)
                        
                        table.insert(wave, gameWave.createWave(0, 0, canvasWidth, canvasHeight, tileSize, math.floor(math.random(0, 1)), entities))
                    end
                    wavecount = wavecount - 1
                else
                    buildmode = true
                end
            else
                w:update(dt, wavespeed)
            end

            if w.y >= canvasHeight then
                dead = true
            end
        end
        
        for k = #entities, 1, -1 do
            local e = entities[k]

            if e.remove then
                table.remove(entities, k)
            else
                e:update(score)
            end
        end
    end
end

function love.resize(w, h)
    scale = math.min(w / canvasWidth, h / canvasHeight)

    width = w
    height = h

    offsetX = (w - canvasWidth * scale) / 2
    offsetY = (h - canvasHeight * scale) / 2
end