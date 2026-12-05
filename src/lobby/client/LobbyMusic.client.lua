-- Musik in der Lobby: zwei ruhige Stücke im Wechsel, mit sanftem Ein- und Ausblenden.
-- Beim Einsteigen ins Auto (Bildschirm wird schwarz) wird die Musik leiser.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local FADE = 3
local PAUSE = 4 -- Sekunden Stille zwischen den Stücken

local tracks = {}
for index, info in Config.LOBBY_MUSIC do
	local sound = Instance.new("Sound")
	sound.Name = "LobbyMusic" .. index
	sound.SoundId = info.id
	sound.Volume = 0
	sound.Looped = false
	sound.Parent = SoundService
	table.insert(tracks, sound)
end

local function fadeTo(sound, volume, seconds)
	local tween = TweenService:Create(sound, TweenInfo.new(seconds, Enum.EasingStyle.Sine), { Volume = volume })
	tween:Play()
	return tween
end

local target = Config.LOBBY_MUSIC_VOLUME
local current

-- im Auto (Abfahrt) leiser
local player = Players.LocalPlayer
local function watchCharacter(character)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if not humanoid then
		return
	end
	humanoid.Seated:Connect(function(active, seat)
		target = (active and seat and seat:GetAttribute("LobbyCar")) and Config.LOBBY_MUSIC_VOLUME * 0.4 or Config.LOBBY_MUSIC_VOLUME
		if current and current.IsPlaying then
			fadeTo(current, target, 1.5)
		end
	end)
end
if player.Character then
	task.spawn(watchCharacter, player.Character)
end
player.CharacterAdded:Connect(watchCharacter)

task.spawn(function()
	local index = math.random(1, #tracks)
	while true do
		local sound = tracks[index]
		current = sound
		if not sound.IsLoaded then
			sound.Loaded:Wait()
		end
		sound.TimePosition = 0
		sound.Volume = 0
		sound:Play()
		fadeTo(sound, target, FADE)
		-- kurz vor dem Ende ausblenden
		local length = math.max(sound.TimeLength, FADE * 2 + 1)
		task.wait(length - FADE)
		fadeTo(sound, 0, FADE).Completed:Wait()
		sound:Stop()
		task.wait(PAUSE)
		index = index % #tracks + 1
	end
end)
