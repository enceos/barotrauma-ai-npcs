--[[
	Conversations - Manages the conversation history of NPCs.
--]]

AI_NPC.Conversations = AI_NPC.Conversations or {}

-- Lets this run if on the server-side, if it's multiplayer, doesn't let it run on the client, and if it's singleplayer, lets it run on the client.
if CLIENT and Game.IsMultiplayer then return end

local SaveData = AI_NPC.SaveData

-- Read the NPC's conversation file and pull the last lineCount lines from it.
function AI_NPC.Conversations.ReadConversationHistory(character, lineCount)

	local lastLines = {}

	if lineCount == 0 then
		return lastLines
	end

	local character_directory = SaveData.GetCharacterSaveDirectory(character)
	if not character_directory then return lastLines end
	
	local filename = character_directory .. "/conversations.txt"
	if File.Exists(filename) then
		local fileContent = File.Read(filename)
		local messages = {}
		
		-- Split the file content into lines
		for line in fileContent:gmatch("[^\r\n]+") do
            -- Exclude the level information from the message.
			local remove_level = line:gsub("^%d+|", "")
			table.insert(messages, remove_level)
		end

		-- Only get the number of lines we need, from the bottom of the file for the most recent information.
		for i = math.max(1, #messages - lineCount + 1), #messages do
			table.insert(lastLines, messages[i])
		end
	end
	
	return lastLines
end

-- Save data to an NPC's conversation history file.
-- source = Who spoke to the NPC to trigger the reply, if any.
-- target = The NPC saying the reply.
-- message = The message text.
--[[function AI_NPC.Conversations.AddToConversationHistory(source, target, message)
	local character_directory = SaveData.GetCharacterSaveDirectory(target)
	if not character_directory then return end

	local filename = character_directory .. "/conversations.txt"

	if not File.DirectoryExists(character_directory) then
		File.CreateDirectory(character_directory)
	end
	
	local current_level = Game.GameSession and Game.GameSession.Campaign and Game.GameSession.Campaign.TotalPassedLevels or "0"
	local messageline = ""
	
	if source then
		messageline = current_level .. "|" .. source.Name .. ": \"" .. message .. "\""
	else
		-- Use "You" instead of the NPC's name for better output.
		messageline = current_level .. "|You: \"" .. message .. "\""
	end

	if File.Exists(filename) then
		-- Append to existing file.
		local existing = File.Read(filename)
		if existing:match("%S") then
			-- If the file exists, but is not empty, prefix new data with a line break.
			File.Write(filename, existing .. "\r" .. messageline)
		else
			File.Write(filename, messageline)
		end
	else
		File.Write(filename, messageline)
	end
end]]--

-- Save data to an NPC's conversation history file.
-- speaker = Who spoke to the NPC to trigger the reply, if any.
-- listener = The NPC saying the reply.
-- message = The message text.
function AI_NPC.Conversations.AddToConversationHistoryNew(speaker, listener, message)
	local current_level = Game.GameSession and Game.GameSession.Campaign and Game.GameSession.Campaign.TotalPassedLevels or "0"

	if not message or #message == 0 then return end

	if speaker and speaker.IsBot then
        local character_directory = SaveData.GetCharacterSaveDirectory(speaker)
        if not character_directory then return end

        local filename = character_directory .. "/conversations.txt"

        if not File.DirectoryExists(character_directory) then
            File.CreateDirectory(character_directory)
        end

		-- Use "You" instead of the NPC's name for better output.
		local messageline = current_level .. "|You: \"" .. message .. "\""

        if File.Exists(filename) then
            -- Append to existing file.
            local existing = File.Read(filename)
            if existing:match("%S") then
                -- If the file exists, but is not empty, prefix new data with a line break.
                File.Write(filename, existing .. "\r" .. messageline)
            else
                File.Write(filename, messageline)
            end
        else
            File.Write(filename, messageline)
        end
	end

    if listener and listener.IsBot and listener ~= speaker then
        local character_directory = SaveData.GetCharacterSaveDirectory(listener)
        if not character_directory then return end

        local filename = character_directory .. "/conversations.txt"

        if not File.DirectoryExists(character_directory) then
            File.CreateDirectory(character_directory)
        end

        local messageline = current_level .. "|" .. speaker.Name .. ": \"" .. message .. "\""

        if File.Exists(filename) then
            -- Append to existing file.
            local existing = File.Read(filename)
            if existing:match("%S") then
                -- If the file exists, but is not empty, prefix new data with a line break.
                File.Write(filename, existing .. "\r" .. messageline)
            else
                File.Write(filename, messageline)
            end
        else
            File.Write(filename, messageline)
        end
	end
end

-- Removes any conversation lines from an NPC's conversation file that are associated with the given level.
function AI_NPC.Conversations.RemoveConversationLinesForLevel(character, level)
	local character_directory = SaveData.GetCharacterSaveDirectory(character)
	if not character_directory then return end

	local filename = character_directory .. "/conversations.txt"

	if not File.Exists(filename) then return end

	local linesToKeep = {}
	local fileContent = File.Read(filename)

	for line in fileContent:gmatch("[^\r\n]+") do
        -- Extract the level information.
		local levelData = line:match("^(%d+)|")
		if tonumber(levelData) ~= level then
            -- Only keep the line if it's not for the given level.
			table.insert(linesToKeep, line)
		end
	end
	
	-- Overwrite the file with only the kept lines.
	File.Write(filename, table.concat(linesToKeep, "\r\n"))
end

-- Makes an NPC face a friendly character that's in the same room, if it's idle or waiting.
function AI_NPC.Conversations.MakeCharacterFaceOther(character, target)
	if character and character.IsBot and character ~= target and not character.SelectedSecondaryItem and character.IsOnFriendlyTeam(target) and character.IsInSameRoomAs(target)
	and character.AIController and LuaUserData.IsTargetType(character.AIController, "Barotrauma.HumanAIController") 
	and (LuaUserData.IsTargetType(character.AIController.ObjectiveManager.CurrentObjective, "Barotrauma.AIObjectiveIdle") or 
	(LuaUserData.IsTargetType(character.AIController.ObjectiveManager.CurrentObjective, "Barotrauma.AIObjectiveGoTo") and character.AIController.ObjectiveManager.CurrentObjective.IsWaitOrder))
	and character.AnimController and character.AnimController.TargetMovement and character.AnimController.TargetMovement.LengthSquared() == 0 then
		character.AIController:FaceTarget(target)
	end
end