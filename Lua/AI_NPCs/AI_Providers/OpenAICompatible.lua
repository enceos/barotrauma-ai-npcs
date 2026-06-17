--[[
    OpenAICompatible - A customizable default provider that assumes OpenAI compatiblity to work.
--]]

local Base  = AI_NPC.AI_Providers.Base
local OpenAI = AI_NPC.AI_Providers.OpenAI

local P = setmetatable({}, { __index = OpenAI })
P.__index = P

P.Meta = {
  id = "OpenAICompatible",
  displayName = "Other (OpenAI Compatible)",
  endpoints = {},
  capabilities = {
    chat = true,
    orders = true,
    vision = false,
    embeddings = false,
    stt = false,
    tts = false,
    moderation = false,
  },
  returnsTTSDirectly = true,
  allowsCustomEndpoint = true,
  defaults = {
    moderation = false,
  }
}

-- ----------------------------
-- Construction
-- ----------------------------

function P.New(purpose)
  local o = setmetatable(Base.New(purpose), P)
  o:Init()
  return o
end

-- Endpoint can be custom, get it from config file.
function P:GetEndpoint()
  return self:GetEndpointFromConfig()
end

-- Header can be optional, don't include it if key is blank.
function P:GetAuthHeader(_params)
  local purpose = self.purpose
  local key = self.resolvedApiKey
  
  if not key or key == "" then return nil end
  return { ["Authorization"] = "Bearer " .. key }
end

-- ----------------------------
-- Validation
-- ----------------------------

function P:Validate(_params, endpoint, body, headers)
  local purpose = self.purpose

  if not AI_NPC.Config.EnableAPI then
    return false, AI_NPC.Utils.MakeErrorText("API calls are currently disabled.")
  end

  if not endpoint or endpoint == "" then
    local key = self.endpointConfigKey or ("<endpoint for " .. tostring(purpose) .. ">")
    return false, AI_NPC.Utils.MakeErrorText("No API Endpoint has been set (" .. tostring(key) .. "), call will not be executed.")
  end

  if (purpose == "chat" or purpose == "orders" or purpose == "vision" or purpose == "embeddings")
      and (not body or body == "") then
    return false, AI_NPC.Utils.MakeErrorText("Request body was empty; call will not be executed.")
  end

  return true, nil
end

AI_NPC.AI_Providers.OpenAICompatible = P
return P
