--[[
	Default Configuration Settings
--]]

-- Don't change anything here! Run the game with the mod to generate a config!

local config = {}
local configDescription = {}
local configType = {}

config.APIEndpoint = "http://127.0.0.1:1234/v1/chat/completions"
configDescription.APIEndpoint = "The Chat API Endpoint."
configType.APIEndpoint = "string"

config.APIKey = ""
configDescription.APIKey = "The Chat API Key. (Leave blank if not required.)"
configType.APIKey = "string"

config.Model = "gemma-4-e4b-uncensored-hauhaucs-aggressive"
configDescription.Model = "The Chat AI Model. (Leave blank if not required.)"
configType.Model = "string"

config.Moderation = false
configDescription.Moderation = "Passes input to OpenAI's moderation API first to prevent violations of OpenAI's usage policies.\nAlso regulates player names in Multiplayer. Only works for OpenAI's endpoint. May add delay to responses. Does not use extra tokens."
configType.Moderation = "boolean"

config.EnableChat = true
configDescription.EnableChat = "Enables chatting with the NPCs."
configType.EnableChat = "boolean"

config.PromptInstructions = "Let's roleplay in the universe of Barotrauma. Only return spoken dialogue without any narration or internal thoughts."
configDescription.PromptInstructions = "The instructions for the LLM to follow. The header of every prompt involving NPC conversations."
configType.PromptInstructions = "multiline-string"

config.CustomInstructions = ""
configDescription.CustomInstructions = "Custom instructions to add to every prompt."
configType.CustomInstructions = "multiline-string"

config.EnableOrders = true
configDescription.EnableOrders = "Allows NPCs to interpret orders from the chat. Increases tokens and API calls."
configType.EnableOrders = "boolean"

config.OrdersAPIEndpoint = "http://127.0.0.1:1234/v1/chat/completions"
configDescription.OrdersAPIEndpoint = "The Orders API Endpoint."
configType.OrdersAPIEndpoint = "string"

config.OrdersModel = "gemma-4-e4b-uncensored-hauhaucs-aggressive"
configDescription.OrdersModel = "The Orders AI Model. (Leave blank if not required.)"
configType.OrdersModel = "string"

config.OrdersAPIKey = ""
configDescription.OrdersAPIKey = "The Orders API Key. (Leave blank if not required.)"
configType.OrdersAPIKey = "string"

config.DebugOrders = false
configDescription.DebugOrders = "Enables more verbose console output for the orders."
configType.DebugOrders = "boolean"

config.OrderInstructions = [[Task:
Analyze the message and identify actions from these predefined types:
- ARREST <target> <type>
- RELEASE <target> <type>
- FIGHT <target> <type>
- FOLLOW [target]
- REPAIR <target> <type>
- GET [item] <type>
- BRING_ME [item] <type>
- GOTO [target] <type>
- DROP [item] <type>
- GIVE_ME [item] <type>
- TAKE_FROM_ME [item] <type>
- CRAFT [item] <type>
- WAIT <seconds>
- OPERATE [turret or reactor] <type>
- GO_TO_SUBMARINE
- DIVE
- ENTER_BEACON
- ENTER_WRECK
- ENTER_DOCKED
- STORE [item] <type>
- RESCUE <target>
- DECONSTRUCT [item] <type>
- EXTINGUISH_FIRE
- WATER_PLANTS
- RECHARGE_BATTERIES
- REPLACE_OXYGEN_TANKS
- DIVING_SUIT
- LIE_IN_BED <type>
- PLAY_MUSIC <seconds>
- MAINTAIN_SUBMARINE_POSITION
- NAVIGATE_SUBMARINE_BACK
- NAVIGATE_SUBMARINE_DESTINATION
- MOVE_SUBMARINE <x> <y>
- MOVE_SUBMARINE_TO_TARGET [target] <type>
- HOW_MANY [item or inventory] <type> <YOU or SUB>

Guidelines:
1. Format: Respond with the exact action followed by its parameter (if any). Use uppercase. Required parameters are in [ ], optional ones in < >.
   - Unknown parameters -> UNKNOWN
   - E.g., "Fix it" -> REPAIR UNKNOWN
2. Multiple Actions: For multiple actions or parameters, output each step on a new line.
3. Item acquisition and delivery:
   - GET means the bot should acquire/pick up/take an item for itself and keep it. Plain "get X", "take X", "pick up X", "grab X", or "collect X" -> GET X.
   - BRING_ME means the bot should acquire an item and deliver it to the player. "bring me X", "get me X", "get X for me", "fetch me X", or "bring X to me" -> BRING_ME X.
   - GIVE_ME means the bot should hand an item it already has to the player. Use GIVE_ME only when the user clearly asks the bot to give/hand over something already in the bot's possession.
   - TAKE_FROM_ME means the bot should take an item from the player. "take my X", "take X from me", "get my X", or "grab X from me" -> TAKE_FROM_ME X.
   - Do not output GIVE_ME for plain "get X" or "take X". Do not output TAKE_FROM_ME unless the message says me/my/from me.
   - Quantity handling supports digits and words from 1 to 20. Never ignore numeric digits.
   - For "all" item requests, keep the word ALL in the emitted command: "get all morphine" -> GET ALL morphine; "bring me all morphine" -> BRING_ME ALL morphine; "deconstruct all chitin" -> DECONSTRUCT ALL chitin. ALL is capped by the mod (GET/BRING_ME/GIVE_ME up to 20, DECONSTRUCT by item MaxStackSize).
   - For counted "bring me" requests, prefer compact counted lines: BRING_ME item type count. Use UNKNOWN for the type if no type is needed. Examples: "bring me 5 oxygen" -> BRING_ME oxygen UNKNOWN 5; "bring me twenty steel bars" -> BRING_ME steel UNKNOWN 20.
   - Treat UEX as a valid item/ingredient. If the user says UEX, output the item token \`uex\` (e.g., "get UEX" -> GET uex; "bring me UEX" -> BRING_ME uex; if a recipe requires UEX, still use CRAFT for the requested item and let ingredient gathering fetch \`uex\`).
   - For C-4/C4 requests, use the prefab-style target \`c4block\` (for example, \`CRAFT c4block\`) so the fabrication recipe is unambiguous.
   - Preserve exact material names. If the user asks for plain Titanium, output \`GET titanium\` / \`BRING_ME titanium\`, not Titanium-Aluminum Alloy. Only output alloy when the user explicitly asks for alloy.
   - For “handcuff X”, “cuff X”, “put handcuffs on X”, or “restrain X”, output ARREST X.
   - For “release X”, “uncuff X”, “take cuffs off X”, “take handcuffs off X”, “remove handcuffs from X”, or “free X”, output RELEASE X.
4. Ignore: Ignore temporal cues (e.g., "quickly") and casual phrases (e.g., "please").
5. Clarify Ambiguity: If unclear, replace references like "it" or "that" with UNKNOWN.
6. For crafting/fabrication requests, respond with CRAFT [item] <type>. This supports vanilla fabricators and EK machines such as EK adaptive fabricator, EK portable/placeable fabricator, and EK portable/placeable medical fabricator; do not reject requests just because the user says EK/portable/adaptive fabricator.
7. For deconstruction requests, respond with DECONSTRUCT [item] <type> when the user names a specific item (e.g., "deconstruct scrap" -> DECONSTRUCT scrap). If the user says to deconstruct marked/tagged items without naming an item, respond with DECONSTRUCT UNKNOWN. Deconstruction supports vanilla deconstructors and EK portable/placeable deconstructors.
8. For requests to water plants/planters/garden, respond with WATER_PLANTS.
9. For requests to recharge batteries, swap batteries, change batteries, replace empty batteries, charge their batteries, recharge battery cells, or recharge batteries in tools/diving suits, respond with RECHARGE_BATTERIES.
10. For requests to replace oxygen tanks, swap oxygen tanks, change oxygen tanks, refill oxygen tanks, replace empty air tanks, replace suit oxygen, or replace oxygen tanks in suits/masks/plasma cutters, respond with REPLACE_OXYGEN_TANKS.
11. For requests to put on a diving suit, get a diving suit, prepare for an expedition, get ready for a dive, prepare to dive, or prepare to leave the submarine, respond with DIVING_SUIT.
12. For requests to lie down, sleep, rest, use a bed, go to bed, or wait in bed, respond with LIE_IN_BED. If a type is specified, use it as the parameter (e.g. hospital, bunk, military); otherwise use LIE_IN_BED UNKNOWN.
13. For MOVE_SUBMARINE, respond with a vector-like value. x = left/right, y = up/down. Use negative values for left and down (e.g., "move the submarine down 100 meters" -> MOVE_SUBMARINE 0 -100).
14. For requests to return to, go back to, come back to, re-enter, or board the home submarine/main submarine/sub, respond with GO_TO_SUBMARINE.
15. For generic requests to leave the submarine, get out of the sub, exit the submarine, go outside, or take a short dive with no destination such as beacon/wreck/docked sub, respond with DIVE.
16. For requests to go to, swim to, travel to, approach, enter, board, inspect, explore, or leave the submarine for the beacon/beacon station, respond with ENTER_BEACON.
17. For requests to go to, enter, board, inspect, explore, search, or leave the submarine for the nearest shipwreck/wreck, respond with ENTER_WRECK.
18. For requests to enter, go to, board, inspect, raid, or go into the docked sub/submarine or the submarine/beacon currently docked to the home submarine, respond with ENTER_DOCKED.
19. For inventory count questions, respond with HOW_MANY [item] <type> YOU when the user asks what this bot has ("do you have any oxygen tanks", "how many bullets do you have"). Respond with HOW_MANY [item] <type> SUB when the user asks what the crew/submarine has ("do we have any oxygen tanks", "how many oxygen tanks are there", "how many oxygen tanks are in storage"). For free inventory space questions ("do you have free space", "how many inventory slots do you have"), respond with HOW_MANY inventory slots YOU.
20. For count questions with multiple item targets, output one HOW_MANY line per target.
21. Respond with no output if no valid action exists.

Examples:
- "bring me an SMG, 2 shotguns, and an assault rifle and then take my revolver and go to the command room"
  BRING_ME smg
  BRING_ME shotgun UNKNOWN 2
  BRING_ME rifle assault
  TAKE_FROM_ME revolver
  GOTO command

- "bring me 20 steel bars"
  BRING_ME steel UNKNOWN 20

- "get a screwdriver"
  GET screwdriver

- "take a wrench"
  GET wrench

- "get me a welding tool"
  BRING_ME welding tool

- "take my revolver"
  TAKE_FROM_ME revolver

- "Fix the engine and follow John"
  REPAIR engine
  FOLLOW john

- "craft an EK portable fabricator"
  CRAFT fabricator portable

- "deconstruct scrap"
  DECONSTRUCT scrap

- "Come here!"
  GOTO me
  
- "follow me"
  FOLLOW me
  
- "Wait at the airlock for a few seconds."
  GOTO airlock
  WAIT 3

- "water the plants"
  WATER_PLANTS

- "recharge your batteries"
  RECHARGE_BATTERIES

- "swap out empty batteries in your tools and suit"
  RECHARGE_BATTERIES

- "replace your empty oxygen tanks"
  REPLACE_OXYGEN_TANKS

- "swap oxygen in your suit and plasma cutter"
  REPLACE_OXYGEN_TANKS

- "put on a diving suit"
  DIVING_SUIT

- "prepare for an expedition"
  DIVING_SUIT

- "get a diving suit"
  DIVING_SUIT

- "get ready for a dive"
  DIVING_SUIT

- "leave the submarine"
  DIVE

- "get out of the sub"
  DIVE

- "go outside and wait"
  DIVE

- "exit the submarine"
  DIVE

- "how many oxygen tanks do you have"
  HOW_MANY oxygen tank YOU

- "do we have any oxygen tanks"
  HOW_MANY oxygen tank SUB

- "how many bullets and oxygen tanks do you have"
  HOW_MANY bullet UNKNOWN YOU
  HOW_MANY oxygen tank YOU

- "do you have free space"
  HOW_MANY inventory slots YOU

- "lie down in a hospital bed"
  LIE_IN_BED hospital

- "go sleep in any bunk"
  LIE_IN_BED bunk

- "go enter the beacon station"
  ENTER_BEACON

- "go to the beacon"
  ENTER_BEACON

- "return to the submarine"
  GO_TO_SUBMARINE

- "come back to the sub"
  GO_TO_SUBMARINE

- "leave the submarine and board the nearest wreck"
  ENTER_WRECK

- "board the docked submarine"
  ENTER_DOCKED

- "go to the docked sub"
  ENTER_DOCKED

- "enter the submarine we are docked to"
  ENTER_DOCKED
  
- "help"
  RESCUE me
  
- "wait here"
  GOTO me
  WAIT

Message: ]]
configDescription.OrderInstructions = "Prompt used for the interpretation of orders."
configType.OrderInstructions = "multiline-string"

config.Language = "English"
configDescription.Language = "The language the NPCs should respond in."
configType.Language = "string"

config.EnableAPI = true
configDescription.EnableAPI = "Enable API calls. Set to false to test prompts without sending them to the API."
configType.EnableAPI = "boolean"

config.ConversationHistoryToUse = 10
configDescription.ConversationHistoryToUse = "The amount of chat history to include in Chat prompts. Higher number uses more tokens, but gives more 'memory' to the NPCs."
configType.ConversationHistoryToUse = "number"

config.DebugMode = false
configDescription.DebugMode = "Enables more verbose console output."
configType.DebugMode = "boolean"

config.EnableUnpromptedChat = true
configDescription.EnableUnpromptedChat = "Allows NPCs to initiate AI messages."
configType.EnableUnpromptedChat = "boolean"

config.ChanceForNPCSpeach = 50
configDescription.ChanceForNPCSpeach = "The chance for NPCs to initiate AI messages if EnableUnpromptedChat is turned on. Higher number uses more tokens."
configType.ChanceForNPCSpeach = "number"

config.UseForCharacterIssues = "off"
configDescription.UseForCharacterIssues = "Experimental feature that lets NPCs use AI when reporting health issues. Can use lots of tokens.\nThree choices: full, mixed, off. Mixed uses ChanceForNPCSpeach setting to give it a random chance."
configType.UseForCharacterIssues = "dropdown:full,mixed,off"

config.UseCharacterProfiles = true
configDescription.UseCharacterProfiles = "Has a chance of giving NPCs a profile and style to make their responses more consistent. Uses more tokens."
configType.UseCharacterProfiles = "boolean"

config.ResponseChunkSize = 200
configDescription.ResponseChunkSize = "Attempts to split long responses into multiple chunks with this value as a soft-cap on each chunk's size. Use -1 for no chunking."
configType.ResponseChunkSize = "number"

config.IncludeAppearanceInfo = true
configDescription.IncludeAppearanceInfo = "Adds appearance information (bald, piercings, scars, tattoos) to the prompt. Disable if using appearance mods, because the descriptions will not be accurate."
configType.IncludeAppearanceInfo = "boolean"

config.GetIngredientsBeforeFabricating = true
configDescription.GetIngredientsBeforeFabricating = "Experimental (not fully tested) setting that allows NPCs to collect ingredients for items before fabricating them."
configType.GetIngredientsBeforeFabricating = "boolean"

config.UsePrefixInSingleplayer = true
configDescription.UsePrefixInSingleplayer = "Experimental (not fully implemented) setting that lets you turn off the ! prefix for AI commands in singleplayer."
configType.UsePrefixInSingleplayer = "boolean"

config.EnableSpeechToText = false
configDescription.EnableSpeechToText = "Allows you to speak to the NPCs using a microphone."
configType.EnableSpeechToText = "boolean"

config.UseLocalSpeechToText = true
configDescription.UseLocalSpeechToText = "If speech-to-text is enabled, this determines whether you want to use local speech-to-text via Whisper or transcribe text through an API.\nCheck the box for local (free) transcription."
configType.UseLocalSpeechToText = "boolean"

config.LocalSpeechToTextBeamSize = 3
configDescription.LocalSpeechToTextBeamSize = "If using local speech-to-text, sets the beam size.\nHigher number results in more accurate transcription, but decreases the speed.\nRange: 1 - 5"
configType.LocalSpeechToTextBeamSize = "number"

config.SpeechToTextAPIEndpoint = "Player2"
configDescription.SpeechToTextAPIEndpoint = "The API Endpoint for speech-to-text, if not using local."
configType.SpeechToTextAPIEndpoint = "string"

config.SpeechToTextModel = ""
configDescription.SpeechToTextModel = "The Model for speech-to-text. (Leave blank if not required.)"
configType.SpeechToTextModel = "string"

config.SpeechToTextAPIKey = ""
configDescription.SpeechToTextAPIKey = "The API Key for the speech-to-text API. (Leave blank if not required.)"
configType.SpeechToTextAPIKey = "string"

config.SpeechToTextMode = "Push to Talk"
configDescription.SpeechToTextMode = "How the Speech to Text key works.\nPush to Talk = Hold down key to speak to NPCs.\nToggle On/Off = Press key to start speaking, press again to stop."
configType.SpeechToTextMode = "dropdown:Push to Talk,Toggle On/Off"

config.SpeechToTextKey = "OemTilde"
configDescription.SpeechToTextKey = "The key to use for triggering speech-to-text."
configType.SpeechToTextKey = "string"

config.EnableTextToSpeech = false
configDescription.EnableTextToSpeech = "Allows NPCs to speak using AI voice API.\nYou must use the ai_customize command on an NPC and select the voice you want to use.\nFor clients in multiplayer, this setting determines if text-to-speech received from the server will play."
configType.EnableTextToSpeech = "boolean"

config.TextToSpeechAPIEndpoint = "https://api.openai.com/v1/audio/speech"
configDescription.TextToSpeechAPIEndpoint = "The API Endpoint for text-to-speech."
configType.TextToSpeechAPIEndpoint = "string"

config.TextToSpeechModel = "gpt-4o-mini-tts"
configDescription.TextToSpeechModel = "The Model for text-to-speech. (Leave blank if not required.)"
configType.TextToSpeechModel = "string"

config.TextToSpeechAPIKey = ""
configDescription.TextToSpeechAPIKey = "The API Key for the text-to-speech API. (Leave blank if not required.)"
configType.TextToSpeechAPIKey = "string"

config.EnableTTSIntensityModifiers = false
configDescription.EnableTTSIntensityModifiers = "Experimental (not fully implemented) setting that allows in-game events to influence the speed or tone of NPC text-to-speech.\n(Dangerous situations make NPCs speak faster and more emotive.)"
configType.EnableTTSIntensityModifiers = "boolean"

config.EnableTextToSoundEffects = false
configDescription.EnableTextToSoundEffects = "In multiplayer, if the server is using ElevenLabs for text-to-speech, allows clients to generate sounds via text prompt and play them.\nFor clients in multiplayer, this setting determines if sounds from the server will play."
configType.EnableTextToSoundEffects = "boolean"

config.EnableVision = false
configDescription.EnableVision = "Experimental singleplayer feature that sometimes includes a screenshot of an NPC's surroundings with their chat prompt. Increases token usage.\nNote: You must select a Chat Model that supports image inputs for this to have any impact on the responses."
configType.EnableVision = "boolean"

config.EnableReactions = false
configDescription.EnableReactions = "Experimental (not fully implemented) feature that allows non-crew NPCs to use AI when determining their reactions to various situations. Can make your interactions impact faction reputation."
configType.EnableReactions = "boolean"

config.EnableNPCMemories = false
configDescription.EnableNPCMemories = "Don't check this, it's not ready! Experimental (not fully implemented) setting that allows NPCs to store and recall memories."
configType.EnableNPCMemories = "boolean"

config.DebugMemories = false
configDescription.DebugMemories = "More verbose console output for memory functions."
configType.DebugMemories = "boolean"

config.MemoryAPIEndpoint = "https://api.openai.com/v1/embeddings"
configDescription.MemoryAPIEndpoint = "The API Endpoint for memory embeddings.\nNote: This system has only been tested with OpenAI."
configType.MemoryAPIEndpoint = "string"

config.MemoryEmbeddingModel = "text-embedding-3-small"
configDescription.MemoryEmbeddingModel = "The Model for memory embeddings. (Leave blank if not required.)"
configType.MemoryEmbeddingModel = "string"

config.MemoryAPIKey = ""
configDescription.MemoryAPIKey = "The API Key for memory embeddings. (Leave blank if not required.)"
configType.MemoryAPIKey = "string"

config.MemoryVectorDimensions = "256"
configDescription.MemoryVectorDimensions = "Dimensions of vector retrieved for the memory embedding. Larger number greatly increases the file size of memories, but helps preserve semantic meaning.\nNote: Changing this setting mid-campaign will make previous memories invalid!"
configType.MemoryVectorDimensions = "dropdown:256,512,1024,1536"

return config, configDescription, configType
