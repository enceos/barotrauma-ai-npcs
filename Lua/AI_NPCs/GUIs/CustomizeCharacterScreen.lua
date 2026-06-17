--[[
    CustomizeCharacterScreen - Screen for customizing a character's profile and TTS voice.
--]]

AI_NPC.CustomizeCharacterScreen = AI_NPC.CustomizeCharacterScreen or {}

local Profiles = AI_NPC.Profiles
local AI_Providers = AI_NPC.AI_Providers
local Utils = AI_NPC.Utils

-- For closing the debug console after typing the command.
local DebugConsole = LuaUserData.CreateStatic('Barotrauma.DebugConsole')

local MSG_OPEN        = "AI_NPC.OpenCustomizeCharacterScreen"
local MSG_APPLY       = "AI_NPC.ApplyCustomizeCharacterScreen"

local function roundToStep(value, step)
    local inv = 1.0 / step
    return math.floor(value * inv + 0.5) / inv
end

-- GUI code only runs client-side.
if CLIENT then
    function AI_NPC.CustomizeCharacterScreen.GenerateRandomDescription(character)
        local role, use_skill = Utils.GetRole(character)
        local personality = string.lower(character.Info.PersonalityTrait.DisplayName.Value)
        local description, style = Profiles.GetRandomProfile(personality, role, character.IsOnPlayerTeam, true)
        return description, style
    end

    local dialogRoot = nil
    local selectedVoiceId = nil
    local selectedDescText = nil

    Hook.Patch("Barotrauma.GameScreen", "AddToGUIUpdateList", function()
        if dialogRoot and dialogRoot.Visible then
            dialogRoot.AddToGUIUpdateList()
        end
    end)
 
    local function closeDialog()
        if dialogRoot ~= nil then
            if dialogRoot.RemoveFromGUIUpdateList then
                dialogRoot:RemoveFromGUIUpdateList(true)
            else
                dialogRoot.Visible = false
            end
            dialogRoot = nil
        end
    end

    local function openDialog(
        character,
        providedVoices,
        voiceSpeedRange,
        currentVoiceId,
        currentDescription,
        currentStyle,
        currentSpeed,
        currentInstructions
    )
        if DebugConsole and DebugConsole.IsOpen then
            DebugConsole.Toggle()
        end

        closeDialog()

        -- Normalise current values / defaults.
        currentVoiceId      = tostring(currentVoiceId or "")
        currentDescription  = currentDescription  or ""
        currentStyle        = currentStyle        or ""
        currentSpeed        = tonumber(currentSpeed) or 1.0
        currentInstructions = currentInstructions or ""

        if currentSpeed < voiceSpeedRange.min then currentSpeed = voiceSpeedRange.min end
        if currentSpeed > voiceSpeedRange.max then currentSpeed = voiceSpeedRange.max end

        local voices = {}

        selectedVoiceId  = currentVoiceId
        selectedDescText = ""

        dialogRoot = GUI.Frame(GUI.RectTransform(Vector2(1, 1)), nil)
        dialogRoot.CanBeFocused = false

        -- Slightly taller window to accommodate the extra fields.
        local window = GUI.Frame(
            GUI.RectTransform(Vector2(0.40, 0.75), dialogRoot.RectTransform, GUI.Anchor.Center),
            "GUIFrame"
        )

        local vLayout = GUI.LayoutGroup(
            GUI.RectTransform(Vector2(0.95, 0.95), window.RectTransform, GUI.Anchor.Center),
            nil
        )
        vLayout.isHorizontal = false
        vLayout.AbsoluteSpacing = 4

        local title = GUI.TextBlock(
            GUI.RectTransform(Vector2(1.0, 0.06), vLayout.RectTransform),
            "Customize NPC: " .. tostring(character.Name),
            nil, nil,
            GUI.Alignment.Center
        )
        title.CanBeFocused = false

        -- Character Description
        local charDescHeader = GUI.LayoutGroup(
            GUI.RectTransform(Vector2(1.0, 0.06), vLayout.RectTransform),
            nil
        )
        charDescHeader.isHorizontal    = true
        charDescHeader.AbsoluteSpacing = 4

        local charDescLabel = GUI.TextBlock(
            GUI.RectTransform(Vector2(0.20, 1.0), charDescHeader.RectTransform),
            "Character Description",
            nil, nil,
            GUI.Alignment.CenterRight
        )
        charDescLabel.CanBeFocused = false

        -- Square dice button to randomize description and style.
        local diceRT = GUI.RectTransform(
            Point(48, 48),
            charDescHeader.RectTransform,
            GUI.Anchor.CenterRight
        )

        local randomDescButton = GUI.Button(
            diceRT,
            "",
            GUI.Alignment.Center,
            "RandomizeButton"
        )
        randomDescButton.ToolTip = "Randomize Description/Style"

        local charDescBox = AI_NPC.MultiLineTextBox(vLayout.RectTransform, tostring(currentDescription), 0.2)

        -- Speaking Style
        local styleLabel = GUI.TextBlock(
            GUI.RectTransform(Vector2(1.0, 0.06), vLayout.RectTransform),
            "Speaking Style",
            nil, nil,
            GUI.Alignment.CenterLeft
        )
        styleLabel.CanBeFocused = false

        local styleBox = GUI.TextBox(
            GUI.RectTransform(Vector2(1.0, 0.10), vLayout.RectTransform),
            tostring(currentStyle)
        )

        -- Wire up the randomize button now that we have both description and style controls.
        if randomDescButton ~= nil then
            randomDescButton.OnClicked = function()
                local newDesc, newStyle = AI_NPC.CustomizeCharacterScreen.GenerateRandomDescription(character)

                if newDesc ~= nil then
                    charDescBox.Text = tostring(newDesc)
                end
                if newStyle ~= nil then
                    styleBox.Text = tostring(newStyle)
                end

                return true
            end
        end

        -- Voice Dropdown
        local voiceLabel = GUI.TextBlock(
            GUI.RectTransform(Vector2(1.0, 0.06), vLayout.RectTransform),
            "Voice",
            nil, nil,
            GUI.Alignment.CenterLeft
        )
        voiceLabel.CanBeFocused = false

        local dd = GUI.DropDown(
            GUI.RectTransform(Vector2(1.0, 0.06), vLayout.RectTransform),
            "Choose voice...",
            6,
            nil,
            false
        )
        dd.MustSelectAtLeastOne = true

        -- Voice Description
        local desc = GUI.TextBlock(
            GUI.RectTransform(Vector2(1.0, 0.10), vLayout.RectTransform),
            "Loading voices...",
            nil, nil,
            GUI.Alignment.TopLeft
        )
        desc.CanBeFocused       = false
        desc.Wrap               = true
        desc.AutoScaleHorizontal = false
        desc.AutoScaleVertical   = false

        -- Voice Speed Slider
        local speedLabel = GUI.TextBlock(
            GUI.RectTransform(Vector2(1.0, 0.06), vLayout.RectTransform),
            string.format("Base Voice Speed (%.2f - %.2f)", voiceSpeedRange.min, voiceSpeedRange.max),
            nil, nil,
            GUI.Alignment.CenterLeft
        )
        speedLabel.CanBeFocused = false

        local speedSlider = GUI.ScrollBar(
            GUI.RectTransform(Vector2(0.5, 1.0), vLayout.RectTransform),
            0.1,       -- barSize
            nil,       -- color
            "GUISlider",        -- style (default frame/handle styling)
            true       -- isHorizontal
        )

        -- Configure slider numeric range and step.
        speedSlider.Range     = Vector2(voiceSpeedRange.min, voiceSpeedRange.max)
        speedSlider.StepValue = 0.05
        speedSlider.BarScrollValue = currentSpeed
        speedSlider.ToolTip = string.format("x%.2f", speedSlider.BarScrollValue)

        -- Functions for updating tooltip as you move the slider.
        speedSlider.OnMoved = function(scrollBar, _)
            speedSlider.ToolTip = string.format("x%.2f", scrollBar.BarScrollValue)
            return true
        end
        speedSlider.OnReleased = function(scrollBar, _)
            speedSlider.ToolTip = string.format("x%.2f", scrollBar.BarScrollValue)
            return true
        end

        -- Voice Instructions
        local instrLabel = GUI.TextBlock(
            GUI.RectTransform(Vector2(1.0, 0.06), vLayout.RectTransform),
            "Base Voice Instructions - Only supported with some models/providers.",
            nil, nil,
            GUI.Alignment.CenterLeft
        )
        instrLabel.CanBeFocused = false

        local instrBox = GUI.TextBox(
            GUI.RectTransform(Vector2(1.0, 0.10), vLayout.RectTransform),
            tostring(currentInstructions)
        )
        instrBox.Wrap = true

        -- Apply and Cancel Buttons
        local btnRow = GUI.LayoutGroup(
            GUI.RectTransform(Vector2(1.0, 0.10), vLayout.RectTransform),
            nil
        )
        btnRow.isHorizontal   = true
        btnRow.AbsoluteSpacing = 6

        local applyBtn = GUI.Button(
            GUI.RectTransform(Vector2(0.5, 1.0), btnRow.RectTransform),
            "Apply",
            GUI.Alignment.Center,
            "GUIButton"
        )

        local cancelBtn = GUI.Button(
            GUI.RectTransform(Vector2(0.5, 1.0), btnRow.RectTransform),
            "Cancel",
            GUI.Alignment.Center,
            "GUIButton"
        )

        -- Apply Button Clicked
        applyBtn.OnClicked = function()
            if not selectedVoiceId or selectedVoiceId == "" then
                closeDialog()
                return true
            end

            -- Read values from UI.
            local newDescription  = charDescBox and charDescBox.Text or currentDescription
            local newStyle        = styleBox   and styleBox.Text   or currentStyle
            local newInstructions = instrBox   and instrBox.Text   or currentInstructions

            -- Read speed and make sure it's within valid range.
            local newSpeed = speedSlider.BarScrollValue or currentSpeed
            if newSpeed < voiceSpeedRange.min then newSpeed = voiceSpeedRange.min end
            if newSpeed > voiceSpeedRange.max then newSpeed = voiceSpeedRange.max end
            newSpeed = roundToStep(newSpeed, 0.05)

            if Game.IsSingleplayer then
                -- Apply directly in singleplayer.
                Profiles.SetProfile(
                    character,
                    newDescription,
                    newStyle,
                    selectedVoiceId,
                    newSpeed,
                    newInstructions
                )
            else
                -- In Multiplayer, send all data to server so that it can write it to character profile.
                local netMsg = Networking.Start(MSG_APPLY)
                netMsg.WriteUInt16(character.ID)
                netMsg.WriteString(newDescription or "")
                netMsg.WriteString(newStyle or "")
                netMsg.WriteString(selectedVoiceId or "")
                netMsg.WriteString(tostring(newSpeed))
                netMsg.WriteString(newInstructions or "")
                Networking.Send(netMsg)
            end

            closeDialog()
            return true
        end

        -- Cancel Button Clicked
        cancelBtn.OnClicked = function()
            closeDialog()
            return true
        end

        -- Set the voice description helper.
        local function setDescFor(id)
            selectedDescText = ""
            local sid = tostring(id or "")
            for _, v in ipairs(voices) do
                if tostring(v.Id or "") == sid then
                    selectedDescText = v.Description or ""
                    break
                end
            end
            desc.Text = selectedDescText
        end

        -- Populate dropdown after voices are loaded.
        local function onVoicesLoaded(v)
            local ok, err = pcall(function()
                voices = v or {}

                if #voices == 0 then
                    desc.Text = "No voices available."
                    return
                end

                for _, voice in ipairs(voices) do
                    dd.AddItem(voice.Name or tostring(voice.Id), voice.Id)
                end

                -- Clear the loading message.
                desc.Text = ""

                -- Auto-select current voice, or default to the first.
                if selectedVoiceId ~= nil and selectedVoiceId ~= "" then
                    pcall(function() dd.SelectItem(selectedVoiceId) end)
                else
                    selectedVoiceId = tostring(voices[1].Id or "")
                    pcall(function() dd.SelectItem(selectedVoiceId) end)
                end

                setDescFor(selectedVoiceId)
            end)

            if not ok then
                Utils.PrintErrorText("[CustomizeCharacterScreen] onVoicesLoaded error: " .. tostring(err))
                desc.Text = "Failed to load voices."
            end
        end

        -- Load the voices.
        -- If they were provided by the server, load them from that.
        if providedVoices ~= nil then
            local ok, err2 = pcall(function()
                onVoicesLoaded(providedVoices)
            end)
            if not ok then
                Utils.PrintErrorText("[CustomizeCharacterScreen] onVoicesLoaded (provided) error: " .. tostring(err2))
                desc.Text = "Failed to load voices."
            end
        else
            -- If they weren't provided by a server, that means we're in Singleplayer and can load them directly.
            local TTSProvider = AI_Providers.CreateForPurpose("tts")
            if TTSProvider then
                TTSProvider:LoadVoices(onVoicesLoaded)
            else
                desc.Text = "Failed to create TTS provider."
            end
        end

        -- When a voice is selected, set the description text.
        dd.OnSelected = function(_, userData)
            selectedVoiceId = userData or ""
            setDescFor(selectedVoiceId)
            return true
        end
    end

    -- Client function for receiving all the data from the server and opening the screen.
    Networking.Receive(MSG_OPEN, function(netMsg)
        local characterID         = netMsg.ReadUInt16()
        local currentVoiceId      = netMsg.ReadString()
        local currentDescription  = netMsg.ReadString()
        local currentStyle        = netMsg.ReadString()
        local currentSpeedStr     = netMsg.ReadString()
        local currentInstructions = netMsg.ReadString()
        local minSpeedStr         = netMsg.ReadString()
        local maxSpeedStr         = netMsg.ReadString()

        local count  = netMsg.ReadUInt16()
        local voices = {}
        for i = 1, count do
            local id    = netMsg.ReadString()
            local name  = netMsg.ReadString()
            local vdesc = netMsg.ReadString()
            table.insert(voices, { Id = id, Name = name, Description = vdesc })
        end

        local character = Entity.FindEntityByID(characterID)
        if character == nil then return end

        local currentSpeed = tonumber(currentSpeedStr) or 1.0
        local speedRange = { min = tonumber(minSpeedStr), max = tonumber(maxSpeedStr) }

        openDialog(
            character,
            voices,
            speedRange,
            currentVoiceId,
            currentDescription,
            currentStyle,
            currentSpeed,
            currentInstructions
        )
    end)

    -- Singleplayer function for getting the data and opening the screen.
    function AI_NPC.CustomizeCharacterScreen.OpenLocal(character)
        local currentVoiceId      = ""
        local currentDescription  = ""
        local currentStyle        = ""
        local currentSpeed        = 1.0
        local currentInstructions = ""

        local profile = Profiles.GetCharacterProfile(character)
        if not profile then
            profile = Profiles.AssignProfile(character, false)
        end

        if profile then
            currentVoiceId      = tostring(profile.Voice or "")
            currentDescription  = profile.Description       or ""
            currentStyle        = profile.Style             or ""
            currentSpeed        = tonumber(profile.VoiceSpeed) or 1.0
            currentInstructions = profile.VoiceInstructions or ""
        end

        local TTSProvider = AI_Providers.CreateForPurpose("tts")
        local speedMin, speedMax = TTSProvider:GetVoiceSpeedRange()

        openDialog(
            character,
            nil, -- openDialog will load the voices locally.
            { min = speedMin, max = speedMax },
            currentVoiceId,
            currentDescription,
            currentStyle,
            currentSpeed,
            currentInstructions
        )
    end
end

-- Server functions for multiplayer.
if SERVER then
    -- Server received client request to apply changes.
    -- Write all the data to the character's profile.
    Networking.Receive(MSG_APPLY, function(netMsg, client)
        -- Only server owner can apply the changes.
        local isOwner = client and (client.Connection == Game.Server.OwnerConnection)
        if not isOwner then return end

        local characterID  = netMsg.ReadUInt16()
        local description  = netMsg.ReadString()
        local style        = netMsg.ReadString()
        local voiceId      = netMsg.ReadString()
        local speedStr     = netMsg.ReadString()
        local instructions = netMsg.ReadString()

        local character = Entity.FindEntityByID(characterID)
        if character == nil then return end

        local TTSProvider = AI_Providers.CreateForPurpose("tts")
        local speedMin, speedMax = TTSProvider:GetVoiceSpeedRange()

        local speed = tonumber(speedStr) or 1.0
        if speed < speedMin then speed = speedMin end
        if speed > speedMax then speed = speedMax end
        speed = roundToStep(speed, 0.05)

        Profiles.SetProfile(
            character,
            description,
            style,
            voiceId,
            speed,
            instructions
        )
    end)

    -- Server received client request to open the screen.
    function AI_NPC.CustomizeCharacterScreen.RequestOpen(client, character)
        if client == nil or character == nil then return end
        if not client.Connection then return end

        -- Only server owner can open the dialog.
        local isOwner = client.Connection == Game.Server.OwnerConnection
        if not isOwner then return end

        -- Gather current profile data on the server.
        local currentVoiceId      = ""
        local currentDescription  = ""
        local currentStyle        = ""
        local currentSpeed        = 1.0
        local currentInstructions = ""

        local profile = Profiles.GetCharacterProfile(character)
        if not profile then profile = Profiles.AssignProfile(character, false) end
        if profile then
            currentVoiceId      = tostring(profile.Voice or "")
            currentDescription  = profile.Description       or ""
            currentStyle        = profile.Style             or ""
            currentSpeed        = tonumber(profile.VoiceSpeed) or 1.0
            currentInstructions = profile.VoiceInstructions or ""
        end

        local TTSProvider = AI_Providers.CreateForPurpose("tts")
        if TTSProvider == nil then
            return
        end

        local speedMin, speedMax = TTSProvider:GetVoiceSpeedRange()

        -- Wait for the server to pull the list of voices before sending everything to client.
        TTSProvider:LoadVoices(function(voices)
            voices = voices or {}

            local netMsg = Networking.Start(MSG_OPEN)
            netMsg.WriteUInt16(character.ID)
            netMsg.WriteString(currentVoiceId)
            netMsg.WriteString(currentDescription)
            netMsg.WriteString(currentStyle)
            netMsg.WriteString(tostring(currentSpeed))
            netMsg.WriteString(currentInstructions)
            netMsg.WriteString(tostring(speedMin))
            netMsg.WriteString(tostring(speedMax))

            netMsg.WriteUInt16(#voices)
            for _, v in ipairs(voices) do
                netMsg.WriteString(tostring(v.Id or ""))
                netMsg.WriteString(tostring(v.Name or ""))
                netMsg.WriteString(tostring(v.Description or ""))
            end

            Networking.Send(netMsg, client.Connection)
        end)
    end
end
