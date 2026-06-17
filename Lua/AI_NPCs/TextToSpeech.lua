--[[
	TextToSpeech
--]]

AI_NPC.TextToSpeech = AI_NPC.TextToSpeech or {}

local Utils = AI_NPC.Utils
local SaveData = AI_NPC.SaveData

AI_NPC.TextToSpeech.SendOgg = nil
AI_NPC.TextToSpeech.TTSHelper = nil
AI_NPC.TextToSpeech.ReceiveOgg = nil

LuaUserData.RegisterType("AI_NPCs.Utils")
local CSUtils = LuaUserData.CreateStatic("AI_NPCs.Utils", true)

if SERVER then
    LuaUserData.RegisterType("AI_NPCs.SendOgg")
    AI_NPC.TextToSpeech.SendOgg = LuaUserData.CreateStatic("AI_NPCs.SendOgg", true)
else
    LuaUserData.RegisterType("AI_NPCs.TTSHelper")
    AI_NPC.TextToSpeech.TTSHelper = LuaUserData.CreateStatic("AI_NPCs.TTSHelper", true)

    LuaUserData.RegisterType("AI_NPCs.ReceiveOgg")
    AI_NPC.TextToSpeech.ReceiveOgg = LuaUserData.CreateStatic("AI_NPCs.ReceiveOgg", true)

    Networking.Receive("BotTTSOgg", function(msg, client)
        if AI_NPC.Config.EnableTextToSpeech then
            AI_NPC.TextToSpeech.ReceiveOgg.Handle(msg, AI_NPC.Config.DebugMode)
        end
    end)

    Networking.Receive("BotSoundEffectOgg", function(msg, client)
        if AI_NPC.Config.EnableTextToSoundEffects then
            AI_NPC.TextToSpeech.ReceiveOgg.Handle(msg, AI_NPC.Config.DebugMode)
        end
    end)
end

function AI_NPC.TextToSpeech.GenerateSpeechAndPlayAsync(text, character, voice, voice_speed, voice_instructions, radio)
    if CLIENT and Game.IsMultiplayer then return end
    if not AI_NPC.Config.EnableAPI or not AI_NPC.Config.EnableTextToSpeech then return end
    if not voice or voice == "" then return end

	local character_directory = SaveData.GetCharacterSaveDirectory(character)
	if not character_directory then return end
	local filename = character_directory .. "/LastMessage.opus"

    local TTSProvider = AI_NPC.AI_Providers.CreateForPurpose("tts")
    local vspeed = tonumber(voice_speed)
	local params = { input = text, voice = voice, speed = vspeed, instructions = voice_instructions }
	local req, err = TTSProvider:PrepareRequest(params)
	if not req then
		Utils.PrintErrorText(err or "Unable to prepare tts request.")
		return
	end

    -- Debug Code that let's you test the same sound over and over instead of making a new one each time.
    --AI_NPC.TextToSpeech.TTSHelper.PlayOggSpeech(character, character_directory .. "/LastMessage.ogg", radio, AI_NPC.Config.DebugMode, range)
    Networking.HttpPost(req.endpoint, function(response)

        -- TODO: Move this into individual provder file?
        if TTSProvider.Meta and not TTSProvider.Meta.returnsTTSDirectly then
            local ok, data = pcall(json.parse, response)
            if not ok then
                Utils.PrintErrorText("Error parsing TTS JSON: " .. tostring(data))
                Utils.PrintErrorText("Raw: " .. tostring(response))
                return
            end

            if data and data.error then
                Utils.PrintErrorText("TTS API error: " .. tostring(data.error.message or "unknown_error"))
                return
            end

            local b64 = nil
            if data and type(data.data) == "string" then
                b64 = data.data:match("base64,(.+)") or data.data
            elseif data and type(data.data) == "table" then
                local item = data.data[1]
                b64 = item and (item.base64 or item.b64)
            end

            if not b64 or b64 == "" then
                Utils.PrintErrorText("TTS API returned no base64.")
                return
            end

            local okWrite = CSUtils.TryWriteBytesFromBase64(b64, filename)
            if not okWrite then
                Utils.PrintErrorText("Failed to write Opus to: " .. filename)
                return
            end
        end

        if response and string.len(response) > 0 then
            if Game.IsSingleplayer and AI_NPC.TextToSpeech.TTSHelper then
                AI_NPC.TextToSpeech.TTSHelper.ConvertOpusToOggAndPlayAtCharacter(character, SaveData.CurrentSaveDirectory, radio, AI_NPC.Config.DebugMode, 3.0)
            elseif SERVER and AI_NPC.TextToSpeech.SendOgg then
                AI_NPC.TextToSpeech.SendOgg.ConvertOpusToOggAndSendToClients(character, SaveData.CurrentSaveDirectory, radio, AI_NPC.Config.DebugMode, true, 3.0)
            end
            --Timer.Wait(function () AI_NPC.TextToSpeech.TTSHelper.ConvertOpusToOggAndPlayAtCharacter(character, SaveData.CurrentSaveDirectory, radio, AI_NPC.Config.DebugMode, 3.0) end, 500)
        else
            Utils.PrintDebugInfo("TTS request failed or empty response.")
        end
    end, req.body, req.content_type, req.headers, (TTSProvider.Meta.returnsTTSDirectly and filename) or nil)
end

-- Generates a sound effect from a text prompt and duration, sends it to all clients, and plays it at a character.
-- Only works for MP and if elevenlabs endpoint.
function AI_NPC.TextToSpeech.GenerateSoundAndPlayAsync(text, character, duration)
    if not SERVER then return end
    if not AI_NPC.Config.EnableAPI or not AI_NPC.Config.EnableTextToSoundEffects then return end

	local character_directory = SaveData.GetCharacterSaveDirectory(character)
	if not character_directory then return end

	local filename = character_directory .. "/LastMessage.opus"
    local SFXProvider = AI_NPC.AI_Providers.CreateForPurpose("soundfx")
    local req, err = SFXProvider:PrepareRequest({ text=text, duration_seconds=duration })
    
	if not req then
		Utils.PrintErrorText(err or "Unable to prepare sfx request.")
		return
	end

    Networking.HttpPost(req.endpoint, function(response)
        if response and string.len(response) > 0 then
            --if Game.IsSingleplayer and AI_NPC.TextToSpeech.TTSHelper then
            --    AI_NPC.TextToSpeech.TTSHelper.ConvertOpusToOggAndPlayAtCharacter(character, SaveData.CurrentSaveDirectory, false, AI_NPC.Config.DebugMode, 3.0)
           if SERVER and AI_NPC.TextToSpeech.SendOgg then
                AI_NPC.TextToSpeech.SendOgg.ConvertOpusToOggAndSendToClients(character, SaveData.CurrentSaveDirectory, false, AI_NPC.Config.DebugMode, false, 3.0)
            end
        else
            Utils.PrintDebugInfo("Sound effect request failed or empty response.")
        end
    end, req.body, req.content_type, req.headers, filename)
end