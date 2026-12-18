local Lighting = game:GetService("Lighting")

local CONFIG = {
	DayLength = 240, -- real seconds for a full 24 hour day
	StartTime = 8,
	Step = 0.1, -- how often the clock moves. smaller is smoother but replicates more
}

Lighting.ClockTime = CONFIG.StartTime

while true do
	local dt = task.wait(CONFIG.Step)
	Lighting.ClockTime = (Lighting.ClockTime + dt * 24 / CONFIG.DayLength) % 24
end
