--[[
    Base - Template for other providers. Not usable directly.
--]]

local Utils = AI_NPC.Utils

local Base = {}
Base.__index = Base

Base.Meta = {
    id = "Base",
    displayName = "Base",
    endpoints = {},       -- purpose -> fixed endpoint string
    capabilities = {},    -- purpose -> bool
    defaults = {},        -- UI defaults
    allowsCustomEndpoint = false,
}

-- ----------------------------
-- Config key lookup tables
-- ----------------------------

AI_NPC.AI_Providers.PurposeToEndpointConfigKey = {
    chat       = "APIEndpoint",
    vision     = "APIEndpoint",
    orders     = "OrdersAPIEndpoint",
    embeddings = "MemoryAPIEndpoint",
    stt        = "SpeechToTextAPIEndpoint",
    tts        = "TextToSpeechAPIEndpoint"
}

AI_NPC.AI_Providers.PurposeToApiKeyConfigKey = {
    chat       = "APIKey",
    vision     = "APIKey",
    orders     = "OrdersAPIKey",
    embeddings = "MemoryAPIKey",
    stt        = "SpeechToTextAPIKey",
    tts        = "TextToSpeechAPIKey",
    moderation = "APIKey",
    images = "APIKey",
}

AI_NPC.AI_Providers.PurposeToModelConfigKey = {
    chat       = "Model",
    vision     = "Model",
    orders     = "OrdersModel",
    embeddings = "MemoryEmbeddingModel",
    stt        = "SpeechToTextModel",
    tts        = "TextToSpeechModel",
    moderation = nil,
}

function AI_NPC.AI_Providers.GetEndpointConfigKeyForPurpose(purpose)
    return AI_NPC.AI_Providers.PurposeToEndpointConfigKey[purpose]
end

function AI_NPC.AI_Providers.GetApiKeyConfigKeyForPurpose(purpose)
    return AI_NPC.AI_Providers.PurposeToApiKeyConfigKey[purpose]
end

function AI_NPC.AI_Providers.GetModelConfigKeyForPurpose(purpose)
    return AI_NPC.AI_Providers.PurposeToModelConfigKey[purpose]
end

-- ----------------------------
-- Construction
-- ----------------------------

function Base.New(purpose)
    return setmetatable({
        purpose = purpose,

        endpointConfigKey = AI_NPC.AI_Providers.GetEndpointConfigKeyForPurpose(purpose),
        apiKeyConfigKey   = AI_NPC.AI_Providers.GetApiKeyConfigKeyForPurpose(purpose),
        modelConfigKey    = AI_NPC.AI_Providers.GetModelConfigKeyForPurpose(purpose),

        resolvedEndpoint  = nil,
        resolvedApiKey    = nil,
        resolvedModel     = nil,
    }, Base)
end

function Base:Init()
    -- Resolve endpoint: fixed endpoint unless provider allows custom endpoints.
    local meta = self.Meta or {}
    local fixed = meta.endpoints and meta.endpoints[self.purpose] or nil
    if fixed and meta.allowsCustomEndpoint ~= true then
        self.resolvedEndpoint = fixed
    else
        self.resolvedEndpoint = self:GetEndpointFromConfig()
    end

    -- Resolve API key/model from config for this purpose.
    if self.apiKeyConfigKey then
        self.resolvedApiKey = AI_NPC.Config[self.apiKeyConfigKey]
    end
    if self.modelConfigKey then
        self.resolvedModel = AI_NPC.Config[self.modelConfigKey]
    end
end

function Base:NotImplemented(fnName)
    local pid = (self.Meta and self.Meta.id) or "?"
    Utils.PrintErrorText(string.format("[%s/%s] Not implemented: %s", pid, tostring(self.purpose), tostring(fnName)))
end

-- ----------------------------
-- Resolved getters
-- ----------------------------

function Base:GetEndpointFromConfig()
    local key = self.endpointConfigKey
    return key and AI_NPC.Config[key] or nil
end

function Base:GetEndpoint()
    self:NotImplemented("GetEndpoint")
    return nil
end

function Base:GetAuthHeader(_params)
    self:NotImplemented("GetAuthHeader")
    return nil
end

-- ----------------------------
-- Dispatchers
-- ----------------------------

function Base:BuildRequestJSON(params)
    local p = self.purpose
    if p == "chat" or p == "orders" or p == "vision" then
        return self:BuildChatRequestJSON(params)
    elseif p == "embeddings" then
        return self:BuildEmbeddingsRequestJSON(params)
    elseif p == "tts" then
        return self:BuildTTSRequestJSON(params)
    elseif p == "stt" then
        return self:BuildSTTRequestJSON(params)
    elseif p == "moderation" then
        return self:BuildModerationRequestJSON(params)
    elseif p == "soundfx" then
        return self:BuildSoundFXRequestJSON(params)
    elseif p == "images" then
        return self:BuildImageRequestJSON(params)
    end
    self:NotImplemented("BuildRequestJSON")
    return nil
end

function Base:ParseResponse(raw)
    local p = self.purpose
    if p == "chat" or p == "orders" or p == "vision" then
        return self:ParseChatResponse(raw)
    elseif p == "embeddings" then
        return self:ParseEmbeddingsResponse(raw)
    elseif p == "tts" then
        return self:ParseTTSResponse(raw)
    elseif p == "stt" then
        return self:ParseSTTResponse(raw)
    elseif p == "moderation" then
        return self:ParseModerationResponse(raw)
    elseif p == "soundfx" then
        return self:ParseSoundFXResponse(raw)
    end
    -- TODO: Parse Moderation Response?
    self:NotImplemented("ParseResponse")
    return nil, "not_implemented"
end

function Base:PrepareRequest(_params)
    self:NotImplemented("PrepareRequest")
    return nil, "not_implemented"
end

-- ----------------------------
-- Request builder stubs
-- ----------------------------

function Base:BuildChatRequestJSON(_params)        self:NotImplemented("BuildChatRequestJSON"); return nil end
function Base:BuildEmbeddingsRequestJSON(_params)  self:NotImplemented("BuildEmbeddingsRequestJSON"); return nil end
function Base:BuildTTSRequestJSON(_params)         self:NotImplemented("BuildTTSRequestJSON"); return nil end
function Base:BuildSTTRequestJSON(_params)         self:NotImplemented("BuildSTTRequestJSON"); return nil end
function Base:BuildModerationRequestJSON(_params)  self:NotImplemented("BuildModerationRequestJSON"); return nil end
function Base:BuildSoundFXRequestJSON(_params)     self:NotImplemented("BuildSoundFXRequestJSON"); return nil end
function Base:BuildImageRequestJSON(_params)     self:NotImplemented("BuildImageRequestJSON"); return nil end

function Base:LoadVoices(callback)
    self:NotImplemented("PrepareRequest")
    return nil, "not_implemented"
end

-- ----------------------------
-- Parser stubs
-- ----------------------------

function Base:ParseChatResponse(_raw)        self:NotImplemented("ParseChatResponse"); return nil, "not_implemented" end
function Base:ParseEmbeddingsResponse(_raw)  self:NotImplemented("ParseEmbeddingsResponse"); return nil, "not_implemented" end
function Base:ParseTTSResponse(_raw)         self:NotImplemented("ParseTTSResponse"); return nil, "not_implemented" end
function Base:ParseSTTResponse(_raw)         self:NotImplemented("ParseSTTResponse"); return nil, "not_implemented" end
function Base:ParseModerationResponse(_raw)  self:NotImplemented("ParseModerationResponse"); return nil, "not_implemented" end
function Base:ParseSoundFXResponse(_raw)     self:NotImplemented("ParseSoundFXResponse"); return nil, "not_implemented" end

-- ----------------------------
-- Validation stub
-- ----------------------------

function Base:Validate(_params, _endpoint, _body, _headers)
    self:NotImplemented("Validate")
    return false, "not_implemented"
end

-- ----------------------------
-- Provider selection
-- ----------------------------

function AI_NPC.AI_Providers.GetProviderIdForEndpoint(purpose, endpoint)
    for id, Provider in pairs(AI_NPC.AI_Providers) do
        if type(Provider) == "table" and Provider.Meta and Provider.Meta.endpoints then
            if Provider.Meta.endpoints[purpose] == endpoint then
                return id
            end
        end
    end
    return "OpenAICompatible" -- Default for unknown endpoints.
end

function AI_NPC.AI_Providers.CreateForPurpose(purpose)
    local key = AI_NPC.AI_Providers.GetEndpointConfigKeyForPurpose(purpose)
    local endpoint = key and AI_NPC.Config[key] or nil

    local providerId = AI_NPC.AI_Providers.GetProviderIdForEndpoint(purpose, endpoint)
    local Provider = AI_NPC.AI_Providers[providerId] or AI_NPC.AI_Providers.OpenAICompatible

    return Provider.New(purpose)
end

-- ----------------------------
-- TTS Utils
-- ----------------------------

-- Voice speed range helper.
function Base:GetVoiceSpeedRange()
    local meta     = self.Meta or {}
    local range = meta.voice_speed_range

    -- Defaults just incase something isn't setup.
    local minSpeed, maxSpeed = 0.5, 1.5

    if range then
        if range.min ~= nil then
            minSpeed = tonumber(range.min) or minSpeed
        end
        if range.max ~= nil then
            maxSpeed = tonumber(range.max) or maxSpeed
        end
    end

    return minSpeed, maxSpeed
end

-- Get current EventManager intensity.
function AI_NPC.AI_Providers.GetCurrentIntensity()
    if not Game or not Game.GameSession or not Game.GameSession.EventManager then
        return 0.0
    end

    if not AI_NPC.Config.EnableTTSIntensityModifiers then
        return 0.0
    end

    local ok, value = pcall(function()
        return Game.GameSession.EventManager.CurrentIntensity
    end)

    if not ok or type(value) ~= "number" then
        return 0.0
    end

    if value < 0 then
        return 0.0
    elseif value > 1 then
        return 1.0
    end

    return value
end

-- Apply intensity to voice speed and add TTS instructions.
function AI_NPC.AI_Providers.ApplyIntensityToVoice(baseSpeed, baseInstructions)
    local intensity = AI_NPC.AI_Providers.GetCurrentIntensity()
    Utils.PrintDebugInfo("Intensity: " .. tostring(intensity))
    
    local speedMult
    local extraInstr = nil

    if intensity >= 0.75 then
        speedMult = 1.15
        extraInstr = "The situation is extremely intense and dangerous. " ..
                     "Speak quickly, with urgency and stress in your voice."
    elseif intensity >= 0.4 then
        speedMult = 1.10
        extraInstr = "The situation is tense. Speak a bit faster and more urgent than normal."
    else
        speedMult = 1.0
    end

    local finalSpeed = (baseSpeed or 1.0) * speedMult

    local finalInstructions = baseInstructions
    if extraInstr then
        if finalInstructions and #finalInstructions > 0 then
            finalInstructions = finalInstructions .. " " .. extraInstr
        else
            finalInstructions = extraInstr
        end
    end

    return finalSpeed, finalInstructions
end

AI_NPC.AI_Providers.Base = Base
return Base