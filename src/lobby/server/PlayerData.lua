-- Die Spielerdaten liegen jetzt in Shared/PlayerData.lua (Lobby UND Spiel lesen dieselben Daten).
return require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("PlayerData"))
