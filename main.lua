-- main.lua
-- Full Pac-Man clone with ghosts

-- ===== CONFIG =====
function love.conf(t)
    t.window.width = 800
    t.window.height = 600
    t.window.title = "Pac-Man Clone"
end

-- ===== MAP =====
Map = {}
Map.tileSize = 32
Map.width = math.floor(800 / Map.tileSize)
Map.height = math.floor(600 / Map.tileSize)

-- Generate simple maze: 0 = empty, 1 = wall, 2 = pellet
Map.tiles = {}
for y=1,Map.height do
    Map.tiles[y] = {}
    for x=1,Map.width do
        if x==1 or y==1 or x==Map.width or y==Map.height or (x%4==0 and y%4==0) then
            Map.tiles[y][x] = 1
        else
            Map.tiles[y][x] = 2
        end
    end
end

function Map:draw()
    for y,row in ipairs(self.tiles) do
        for x,tile in ipairs(row) do
            if tile == 1 then
                love.graphics.setColor(0,0,1)
                love.graphics.rectangle("fill",(x-1)*self.tileSize,(y-1)*self.tileSize,self.tileSize,self.tileSize)
            elseif tile == 2 then
                love.graphics.setColor(1,1,0)
                love.graphics.circle("fill",(x-1)*self.tileSize+self.tileSize/2,(y-1)*self.tileSize+self.tileSize/2,5)
            end
        end
    end
    love.graphics.setColor(1,1,1)
end

function Map:isWall(x,y)
    return self.tiles[y] and self.tiles[y][x] == 1
end

function Map:eatPellet(x,y)
    if self.tiles[y] and self.tiles[y][x] == 2 then
        self.tiles[y][x] = 0
        return true
    end
    return false
end

-- ===== PLAYER =====
PacMan = {}
PacMan.__index = PacMan
function PacMan:new(x,y)
    local obj = {
        x=x, y=y, dirX=0, dirY=0, speed=5, score=0
    }
    setmetatable(obj,PacMan)
    return obj
end
function PacMan:update(dt)
    self.x = self.x + self.dirX*dt*self.speed
    self.y = self.y + self.dirY*dt*self.speed
    local tileX = math.floor(self.x+0.5)
    local tileY = math.floor(self.y+0.5)
    if Map:isWall(tileX,tileY) then
        self.x = self.x - self.dirX*dt*self.speed
        self.y = self.y - self.dirY*dt*self.speed
    else
        if Map:eatPellet(tileX,tileY) then
            self.score = self.score + 10
        end
    end
end
function PacMan:draw()
    love.graphics.setColor(1,1,0)
    love.graphics.circle("fill",(self.x-0.5)*Map.tileSize,(self.y-0.5)*Map.tileSize,Map.tileSize/2)
    love.graphics.setColor(1,1,1)
end

-- ===== GHOST =====
Ghost = {}
Ghost.__index = Ghost
function Ghost:new(x,y,color)
    local obj = {x=x,y=y,color=color,dirX=0,dirY=0,speed=3}
    setmetatable(obj,Ghost)
    return obj
end
function Ghost:update(dt)
    -- simple AI: random movement
    if math.random()<0.02 then
        local dirs={{1,0},{-1,0},{0,1},{0,-1}}
        local dir = dirs[math.random(1,#dirs)]
        self.dirX = dir[1]
        self.dirY = dir[2]
    end
    local nextX = self.x + self.dirX*dt*self.speed
    local nextY = self.y + self.dirY*dt*self.speed
    local tileX = math.floor(nextX+0.5)
    local tileY = math.floor(nextY+0.5)
    if not Map:isWall(tileX,tileY) then
        self.x = nextX
        self.y = nextY
    else
        self.dirX = 0
        self.dirY = 0
    end
end
function Ghost:draw()
    love.graphics.setColor(self.color)
    love.graphics.circle("fill",(self.x-0.5)*Map.tileSize,(self.y-0.5)*Map.tileSize,Map.tileSize/2)
    love.graphics.setColor(1,1,1)
end

-- ===== LOVE LOAD =====
function love.load()
    player = PacMan:new(2,2)
    ghosts = {
        Ghost:new(Map.width-2,2,{1,0,0}),  -- red
        Ghost:new(2,Map.height-2,{0,1,1}), -- cyan
        Ghost:new(Map.width-2,Map.height-2,{1,0,1}) -- magenta
    }
    gameState = "playing" -- "win", "lose"
end

-- ===== LOVE UPDATE =====
function love.update(dt)
    if gameState~="playing" then return end

    player:update(dt)
    for _,g in ipairs(ghosts) do g:update(dt) end

    -- Check collision with ghosts
    for _,g in ipairs(ghosts) do
        if math.abs(g.x-player.x)<0.5 and math.abs(g.y-player.y)<0.5 then
            gameState="lose"
        end
    end

    -- Check win
    local pelletsLeft = false
    for y,row in ipairs(Map.tiles) do
        for x,t in ipairs(row) do
            if t==2 then pelletsLeft=true end
        end
    end
    if not pelletsLeft then gameState="win" end
end

-- ===== LOVE DRAW =====
function love.draw()
    Map:draw()
    player:draw()
    for _,g in ipairs(ghosts) do g:draw() end

    love.graphics.print("Score: "..player.score,10,570)

    if gameState=="win" then
        love.graphics.print("YOU WIN!",350,300,0,2,2)
    elseif gameState=="lose" then
        love.graphics.print("GAME OVER!",330,300,0,2,2)
    end
end

-- ===== INPUT =====
function love.keypressed(key)
    if key=="up" then player.dirX=0; player.dirY=-1
    elseif key=="down" then player.dirX=0; player.dirY=1
    elseif key=="left" then player.dirX=-1; player.dirY=0
    elseif key=="right" then player.dirX=1; player.dirY=0
    end
end
