-- Server Script. Big thanks to tjwy, the original version of this was mostly theirs.
-- Generates terrain in chunks around every player and clears it again behind them.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local terrain = workspace.Terrain

local CONFIG = {
	ChunkSize = 64,
	Radius = 3, -- chunks loaded around each player
	HeightScale = 60,
	WaterLevel = 10,
	NoiseScale = 0.004, -- lower is smoother
	Seed = math.random(1, 999999), -- set a number to get the same world every time
	Step = 4, -- terrain column size. bigger is faster but blockier
	ChunksPerFrame = 1, -- how many chunks to build per frame so the server never freezes
	Weather = true,
	WeatherEvery = 120,
}

-- checked bottom to top, the highest MinHeight that fits wins
local BIOMES = {
	{ MinHeight = -math.huge, Material = Enum.Material.Sand },
	{ MinHeight = CONFIG.WaterLevel - 2, Material = Enum.Material.Sand },
	{ MinHeight = CONFIG.WaterLevel + 2, Material = Enum.Material.Grass },
	{ MinHeight = CONFIG.WaterLevel + 10, Material = Enum.Material.LeafyGrass },
	{ MinHeight = CONFIG.WaterLevel + 25, Material = Enum.Material.Rock },
	{ MinHeight = CONFIG.WaterLevel + 40, Material = Enum.Material.Glacier },
}

local WEATHER = {
	Clear = { FogEnd = 100000, FogStart = 0, Brightness = 2, Ambient = Color3.fromRGB(100, 100, 100) },
	Overcast = { FogEnd = 2000, FogStart = 100, Brightness = 1, Ambient = Color3.fromRGB(80, 80, 90) },
	Foggy = { FogEnd = 300, FogStart = 10, Brightness = 0.6, Ambient = Color3.fromRGB(90, 90, 100) },
}

-- things to scatter on the ground. return a Model or Part from Spawn
local OBJECTS = {
	--[[
	{
		Chance = 0.02,
		MinHeight = CONFIG.WaterLevel + 2,
		Spawn = function(x, y, z)
			local tree = game.ServerStorage.Tree:Clone()
			tree:PivotTo(CFrame.new(x, y, z))
			return tree
		end,
	},
	]]
}

local loaded = {}
local queued = {}
local queue = {}
local folder = Instance.new("Folder")
folder.Name = "GeneratedChunks"
folder.Parent = workspace

local function biomeAt(h)
	local found = BIOMES[1]
	for _, b in BIOMES do
		if h >= b.MinHeight then found = b end
	end
	return found
end

local function heightAt(x, z)
	local nx = x * CONFIG.NoiseScale + CONFIG.Seed
	local nz = z * CONFIG.NoiseScale + CONFIG.Seed
	return (math.noise(nx, nz) + math.noise(nx * 3, nz * 3) * 0.3) * CONFIG.HeightScale
end

local function build(cx, cz)
	local key = cx .. "," .. cz
	local model = Instance.new("Model")
	model.Name = "Chunk_" .. key
	model.Parent = folder

	local step = CONFIG.Step
	for lx = 0, CONFIG.ChunkSize - 1, step do
		for lz = 0, CONFIG.ChunkSize - 1, step do
			local x = cx * CONFIG.ChunkSize + lx
			local z = cz * CONFIG.ChunkSize + lz
			local h = heightAt(x, z)
			local bottom = -CONFIG.HeightScale - 10

			terrain:FillBlock(CFrame.new(x, (h + bottom) / 2, z), Vector3.new(step, h - bottom, step), biomeAt(h).Material)
			if h < CONFIG.WaterLevel then
				terrain:FillBlock(CFrame.new(x, (h + CONFIG.WaterLevel) / 2, z), Vector3.new(step, CONFIG.WaterLevel - h, step), Enum.Material.Water)
			end
			for _, obj in OBJECTS do
				if h >= obj.MinHeight and math.random() < obj.Chance then
					local thing = obj.Spawn(x, h, z)
					if thing then thing.Parent = model end
					break
				end
			end
		end
	end
	loaded[key] = model
end

local function unload(key)
	local cx, cz = key:match("^(-?%d+),(-?%d+)$")
	cx, cz = tonumber(cx), tonumber(cz)
	local size = CONFIG.ChunkSize
	terrain:FillBlock(
		CFrame.new(cx * size + size / 2, 0, cz * size + size / 2),
		Vector3.new(size, CONFIG.HeightScale * 3, size),
		Enum.Material.Air
	)
	loaded[key]:Destroy()
	loaded[key] = nil
end

local function wanted()
	local want = {}
	for _, p in Players:GetPlayers() do
		local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if root then
			local px = math.floor(root.Position.X / CONFIG.ChunkSize)
			local pz = math.floor(root.Position.Z / CONFIG.ChunkSize)
			for dx = -CONFIG.Radius, CONFIG.Radius do
				for dz = -CONFIG.Radius, CONFIG.Radius do
					local key = (px + dx) .. "," .. (pz + dz)
					local dist = dx * dx + dz * dz
					if not want[key] or dist < want[key] then
						want[key] = dist
					end
				end
			end
		end
	end
	return want
end

-- planning twice a second is plenty, building happens a little every frame
task.spawn(function()
	while true do
		local want = wanted()
		for key in loaded do
			if not want[key] then unload(key) end
		end
		queue = {}
		for key, dist in want do
			if not loaded[key] then
				table.insert(queue, { key = key, dist = dist })
			end
		end
		-- closest chunks first, so the ground under you shows up before the horizon
		table.sort(queue, function(a, b) return a.dist < b.dist end)
		task.wait(0.5)
	end
end)

game:GetService("RunService").Heartbeat:Connect(function()
	for _ = 1, CONFIG.ChunksPerFrame do
		local job = table.remove(queue, 1)
		if not job then return end
		if not loaded[job.key] then
			local cx, cz = job.key:match("^(-?%d+),(-?%d+)$")
			build(tonumber(cx), tonumber(cz))
		end
	end
end)

if CONFIG.Weather then
	task.spawn(function()
		local names = {}
		for name in WEATHER do table.insert(names, name) end
		while true do
			local name = names[math.random(#names)]
			TweenService:Create(Lighting, TweenInfo.new(10), WEATHER[name]):Play()
			task.wait(CONFIG.WeatherEvery)
		end
	end)
end
