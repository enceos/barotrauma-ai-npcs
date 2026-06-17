--[[
		Player2 - Special provider that routes through an app, so it doesn't require a key or model. Also recommends pinging the health endpoint every minute.
--]]

local AI_Providers = AI_NPC.AI_Providers
local Base  = AI_NPC.AI_Providers.Base
local OpenAI = AI_NPC.AI_Providers.OpenAI
local Utils = AI_NPC.Utils

local Player2 = setmetatable({}, { __index = OpenAI })
Player2.__index = Player2

Player2.Meta = {
  id = "Player2",
  displayName = "Player2",
  game_key = "019b815c-8eae-7e94-9f7c-f07769362ba2", -- Unique identifier for this mod.
  endpoints = {
    chat   = "http://127.0.0.1:4315/v1/chat/completions",
    orders = "http://127.0.0.1:4315/v1/chat/completions",
    health = "http://127.0.0.1:4315/v1/health",
    stt = "Player2", -- Just a placeholder to put in the Config file for saving/loading purposes.
    stt_start = "http://127.0.0.1:4315/v1/stt/start",
    stt_stop  = "http://127.0.0.1:4315/v1/stt/stop",
    tts = "http://127.0.0.1:4315/v1/tts/speak",
    voices = "http://localhost:4315/v1/tts/voices",
    debug = "http://localhost:4315/v1/logs/upload", -- Special API for uploading log files.
  },
  capabilities = {
    chat = true,
    orders = true,
    vision = true,
    embeddings = false,
    stt = true,
    tts = true,
    moderation = false,
  },
  allowsCustomEndpoint = false,
  returnsTTSDirectly = false, -- TTS is returned in JSON data.
  sttMode = "remote_start_stop", -- Special flag this unique type of STT mode.
  defaults = {
    useApiKey = false,
    useModel = false,
    moderation = false,
  },
  voice_speed_range = { min = 0.25, max = 4.0 }
}

-- ----------------------------
-- Construction
-- ----------------------------

function Player2.New(purpose)
  local o = setmetatable(Base.New(purpose), Player2)
  o:Init()
  return o
end

function Player2:GetEndpoint()
  return self.resolvedEndpoint
end

-- Player2 uses a custom header.
function Player2:GetAuthHeader(_params)
  return { ["player2-game-key"] = Player2.Meta.game_key }
end

-- ----------------------------
-- Builders
-- ----------------------------

-- Removed model requirement.
function Player2:BuildChatRequestJSON(params)
  params = params or {}
  local temperature = params.temperature or 0.7

  local userContent
  if params.png_b64 and params.png_b64 ~= "" then
    userContent = {
      { type = "text", text = params.text or "" },
      { type = "image_url", image_url = { url = "data:image/png;base64," .. params.png_b64, detail = "low" } }
    }
  else
    userContent = params.text or ""
  end

  local data = {
    messages = { { role = "user", content = userContent } },
    temperature = temperature,
  }

  return json.serialize(data)
end

function Player2:BuildTTSRequestJSON(params)
    params = params or {}

    local tts_request = {
        text = params.input,
        voice_ids = { params.voice },
        audio_format = "opus",
        play_in_app = false,
    }

    local speed = tonumber(params.speed) or 1.0
    local instructions = params.instructions or ""

    if AI_NPC.Config.EnableTTSIntensityModifiers then
        speed, instructions = AI_Providers.ApplyIntensityToVoice(speed, instructions)
    end

    -- Ensure speed is within supported range.
    local minSpeed, maxSpeed = self:GetVoiceSpeedRange()
    if speed < minSpeed then speed = minSpeed end
    if speed > maxSpeed then speed = maxSpeed end
    tts_request.speed = speed

    if #instructions > 0 then
        tts_request.instructions = instructions
    end

    return json.serialize(tts_request)
end

-- ----------------------------
-- Validation
-- ----------------------------

-- Removed model requirement.
function Player2:Validate(_params, endpoint, body, headers)
  local purpose = self.purpose

  if not AI_NPC.Config.EnableAPI then
    return false, AI_NPC.Utils.MakeErrorText("API calls are currently disabled.")
  end

  if not endpoint or endpoint == "" then
    local key = self.endpointConfigKey or ("<endpoint for " .. tostring(purpose) .. ">")
    return false, AI_NPC.Utils.MakeErrorText("No API Endpoint has been set (" .. tostring(key) .. "), call will not be executed.")
  end

  if not headers then
    return false, AI_NPC.Utils.MakeErrorText("Player2 auth header missing; call will not be executed.")
  end

  if (purpose == "chat" or purpose == "orders" or purpose == "vision")
      and (not body or body == "") then
    return false, AI_NPC.Utils.MakeErrorText("Request body was empty; call will not be executed.")
  end

  return true, nil
end

function Player2:STTStart(params)
  if Game.IsMultiplayer and SERVER then return end

  local start_endpoint = Player2.Meta.endpoints.stt_start
  local data = json.serialize({ timeout = 30 })
  local headers = self:GetAuthHeader(nil) or {}
  headers["Accept"] = "*/*" 

  --print(tostring(Timer.GetTime()) .. " start")
  local savePath = AI_NPC.Path .. "/Player2_Start_STT.txt"
  Networking.HttpPost(start_endpoint, function(res) print(res) end, data, "application/json", headers, savePath)
end

function Player2:STTStop(params)
  if Game.IsMultiplayer and SERVER then return end

  local outputPath = AI_NPC.Path .. "/Whisper/output.txt"
  local stop_endpoint = Player2.Meta.endpoints.stt_stop
  local headers = self:GetAuthHeader(nil) or {}
  headers["accept"] = "application/json"

  --print(tostring(Timer.GetTime()) .. " stop")
  local savePath = AI_NPC.Path .. "/Player2_Stop_STT.txt"
  Networking.HttpPost(stop_endpoint, function(res) 
    local ok, data = pcall(json.parse, res)
    if not ok then
      Utils.PrintErrorText("Error parsing JSON: " .. tostring(data))
      Utils.PrintErrorText("Raw: " .. tostring(res))
      return
    end

    if data and data.message then 
      Utils.PrintErrorText("API error: " .. tostring(data.message or "unknown_error"))
      return
    end

    if data.text then 
      File.Write(outputPath, data.text)
    end
  end, "", "application/json", headers, savePath)
end

function Player2:LoadVoices(callback)
    local voice_endpoint = Player2.Meta.endpoints.voices
    local savePath = AI_NPC.Path .. "/HTTP_Voices.txt"

    local function asTable(x)
        return (type(x) == "table") and x or nil
    end

    local function safeGet(obj, key)
        if obj == nil then return nil end
        if type(obj) == "table" then return obj[key] end
        local ok, v = pcall(function() return obj[key] end)
        if ok then return v end
        return nil
    end

    local function titleCaseWords(s)
        s = tostring(s or "")
        s = s:gsub("_", " ")
        return (s:gsub("(%a)([%w']*)", function(a, b)
            return string.upper(a) .. string.lower(b)
        end))
    end

    local function buildDescription(v)
        local gender = titleCaseWords(Utils.JsonStr(safeGet(v, "gender")))
        local lang   = titleCaseWords(Utils.JsonStr(safeGet(v, "language")))

        if gender ~= "" and lang ~= "" then
            return gender .. ", " .. lang .. "."
        elseif gender ~= "" then
            return gender .. "."
        elseif lang ~= "" then
            return lang .. "."
        end

        return "No description."
    end

    Networking.HttpGet(
        voice_endpoint,
        function(res)
            local voices = {
                { Id = "", Name = "None", Description = "No voice." }
            }

            local ok, data = pcall(function()
                return json.parse(res or "")
            end)

            if not ok or type(data) ~= "table" then
                print("[AI_NPC] Player2: Failed to parse voices JSON.")
                if callback then callback(voices) end
                return
            end

            local list = safeGet(data, "voices")
            if type(list) ~= "table" then
                if callback then callback(voices) end
                return
            end

            for _, v in ipairs(list) do
                local id = Utils.JsonStr(safeGet(v, "id"))
                if id ~= "" then
                    local name = Utils.JsonStr(safeGet(v, "name"))
                    if name == "" then name = id end

                    table.insert(voices, {
                        Id = id,
                        Name = name,
                        Description = buildDescription(v),
                    })
                end
            end

            -- Sort the dropdown with None first.
            table.sort(voices, function(a, b)
                if a.Id == "" then return true end
                if b.Id == "" then return false end
                return tostring(a.Name or ""):lower() < tostring(b.Name or ""):lower()
            end)

            if callback then callback(voices) end
        end,
        self:GetAuthHeader(nil),
        savePath
    )
end

function Player2:PingHealth()
  if not AI_NPC.Config.EnableAPI then return end

  local ChatProvider   = AI_NPC.AI_Providers.CreateForPurpose("chat")
  local OrdersProvider = AI_NPC.AI_Providers.CreateForPurpose("orders")
  local STTProvider    = AI_NPC.AI_Providers.CreateForPurpose("stt")
  local TTSProvider    = AI_NPC.AI_Providers.CreateForPurpose("tts")

  local function isPlayer2(p) return p and p.Meta and p.Meta.id == "Player2" end

  local using_chat_or_orders_or_tts =
      (AI_NPC.Config.EnableChat   and isPlayer2(ChatProvider)) or
      (AI_NPC.Config.EnableOrders and isPlayer2(OrdersProvider)) or
      (AI_NPC.Config.EnableTextToSpeech and isPlayer2(TTSProvider))

  local using_stt =
      (AI_NPC.Config.EnableSpeechToText and isPlayer2(STTProvider))

  -- Only meaningful on the client side; true when we're the host-client in a listen server
  local client_is_server = (not SERVER) and Game.IsMultiplayer and Game.Client and Game.Client.IsServerOwner

  local should_ping =
      -- Singleplayer: any local use means ping.
      (Game.IsSingleplayer and (using_chat_or_orders_or_tts or using_stt))

      -- Multiplayer server: ping only if server-scoped services are used (chat/orders).
      or (Game.IsMultiplayer and SERVER and using_chat_or_orders_or_tts)

      -- Multiplayer client: ping ONLY if client-scoped service is used (stt)
      -- but if we're the host-client AND chat/orders are active, let the server be the only pinger.
      or (Game.IsMultiplayer and (not SERVER) and using_stt and not (client_is_server and using_chat_or_orders_or_tts))

  if not should_ping then return end

  local health_endpoint = Player2.Meta.endpoints.health
  local savePath = AI_NPC.Path .. "/HTTP_Player2_HealthPing.txt"
  Networking.HttpGet(
    health_endpoint,
    function(_res) Timer.Wait(function() self:PingHealth() end, 60 * 1000) end,
    self:GetAuthHeader(nil),
    savePath
  )
end

AI_NPC.AI_Providers.Player2 = Player2
return Player2