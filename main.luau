local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")

local ProfileStore = require(ReplicatedStorage.Packages.ProfileStore)
local ReplicaService = require(game.ServerScriptService.ReplicaService)

local profileStruct = require(ReplicatedStorage.Shared.Utilities.PlayerProfileSystem.ProfileStruct)

-- The ProfileStruct table is what new replica "Replica.Data" will default to:

local PlayerProfile
local PlayerStore = ProfileStore.New("Studio_v.1.0.1", profileStruct)
local DataManager = require(game.ReplicatedStorage.Shared.Utilities.PlayerProfileSystem:WaitForChild("PlayerProfileContainer"))
local PlayerProfileClassToken = ReplicaService.NewClassToken("PlayerProfile")

-- Adds leaderstats and sync player data with other displays
local function Initialize(player: Player, playerReplica: typeof(ReplicaService.NewReplica()))
	print(playerReplica.Data)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player
end

local function PlayerAdded(player)
	-- Start a profile session for this player's data:
	local profile = PlayerStore:StartSessionAsync(`{player.UserId}`, {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})

	-- Handling new profile session or failure to start it:
	if profile ~= nil then
		profile:AddUserId(player.UserId) -- GDPR compliance
		profile:Reconcile() -- Fill in missing variables from PROFILE_TEMPLATE (optional)

		-- Handles session locking
		profile.OnSessionEnd:Connect(function()
			DataManager.PlayerProfiles[player].Replica:Destroy()
			DataManager.PlayerProfiles[player] = nil
			player:Kick(`Profile session end - Please rejoin`)
		end)

		if player.Parent == Players then
			local player_profile = {
				Profile = profile,
				Replica = ReplicaService.NewReplica({
					ClassToken = PlayerProfileClassToken,
					Tags = {Player = player},
					Data = profile.Data,
					Replication = "All",
				}),
				_player = player,
			}

			setmetatable(player_profile, PlayerProfile)
			DataManager.PlayerProfiles[player] = player_profile
			Initialize(player, player_profile.Replica)

			print(`Profile loaded for {player.DisplayName}!`)
		else
			profile:EndSession() -- The player has left before the profile session started
		end

	else
		player:Kick(`Profile load fail - Please rejoin`) -- This condition should only happen when the Roblox server is shutting down
	end
end


PlayerProfile = {
	--[[
		_player = player,
	--]]
}
PlayerProfile.__index = PlayerProfile


for _, player in Players:GetPlayers() do
	task.spawn(PlayerAdded, player)
end

Players.PlayerAdded:Connect(PlayerAdded)

Players.PlayerRemoving:Connect(function(player)
	local player_profile = DataManager.PlayerProfiles[player]
	if player_profile ~= nil then
		print("Leaving with:", player_profile.Profile)
		player_profile.Replica:Destroy()
		player_profile.Profile:EndSession()
	end
end)

return nil
