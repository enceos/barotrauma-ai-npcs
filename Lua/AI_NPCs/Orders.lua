



AI_NPC.Orders = AI_NPC.Orders or {}

local function UpdateOrderTooltip(order_identifier, character, newTooltip)
	
	if CLIENT then
		LuaUserData.MakeFieldAccessible(Descriptors["Barotrauma.CrewManager"], "crewList")
		LuaUserData.MakeMethodAccessible(Descriptors["Barotrauma.CrewManager"], "GetCurrentOrderIconList")

		local crewList = GameMain.GameSession.CrewManager.crewList
		
		for component in crewList.Content.Children do
			local component_character = component.UserData
			if component_character == character then
				local currentOrderIconList = Game.GameSession.CrewManager.GetCurrentOrderIconList(component);
				if currentOrderIconList == nil then return end
					
				for icon in currentOrderIconList.Content.Children do
					local iconOrder = icon.UserData
					if iconOrder ~= nil and iconOrder.Identifier == order_identifier then
						icon.ToolTip = newTooltip
						return
					end
				end
			end
		end
	
	else
		for client in Client.ClientList do
			local message = Networking.Start("updateordertooltip")
			message.WriteIdentifier(order_identifier)
			message.WriteUInt16(character.ID)
			message.WriteString(newTooltip)
			Networking.Send(message, client.Connection)
		end
	end
end




local function RemovePreviousChatCommandIcon(character)
	if CLIENT then
		pcall(function()
			LuaUserData.MakeFieldAccessible(Descriptors["Barotrauma.CrewManager"], "crewList")
			LuaUserData.MakeMethodAccessible(Descriptors["Barotrauma.CrewManager"], "GetPreviousOrderIconGroup")
		end)

		local crewManager = GameMain.GameSession and GameMain.GameSession.CrewManager
		local crewList = crewManager and crewManager.crewList
		if not crewManager or not crewList or not character then return end

		for component in crewList.Content.Children do
			if component.UserData == character then
				local previousOrderIconGroup = crewManager.GetPreviousOrderIconGroup(component)
				if previousOrderIconGroup == nil then return end

				local iconsToRemove = {}
				for icon in previousOrderIconGroup.Children do
					local iconOrder = icon.UserData
					if iconOrder ~= nil and iconOrder.Identifier == "chat_commands" then
						table.insert(iconsToRemove, icon)
					end
				end

				for _, icon in ipairs(iconsToRemove) do
					previousOrderIconGroup.RemoveChild(icon)
				end
				pcall(function() previousOrderIconGroup.Recalculate() end)
				return
			end
		end
	elseif SERVER and Game.IsMultiplayer then
		for client in Client.ClientList do
			local message = Networking.Start("removepreviouschatcommandicon")
			message.WriteUInt16(character.ID)
			Networking.Send(message, client.Connection)
		end
	end
end

if CLIENT and Game.IsMultiplayer then
	Networking.Receive("updateordertooltip", function(message)
		local identifier = message.ReadIdentifier()
		local characterID = message.ReadUInt16()
		local tooltip = message.ReadString()

		local character = Entity.FindEntityByID(characterID)
		if character == nil then return end

		
		Timer.Wait(function()
        	UpdateOrderTooltip(identifier, character, tooltip)
    	end, 100)
	end)

	Networking.Receive("removepreviouschatcommandicon", function(message)
		local characterID = message.ReadUInt16()
		local character = Entity.FindEntityByID(characterID)
		if character == nil then return end

		
		
		Timer.Wait(function()
			RemovePreviousChatCommandIcon(character)
		end, 100)
	end)
end


if CLIENT and Game.IsMultiplayer then return end

local Globals = AI_NPC.Globals
local Utils = AI_NPC.Utils
local EntityReservations = AI_NPC.EntityReservations




LuaUserData.MakeFieldAccessible(Descriptors["Barotrauma.Items.Components.Fabricator"], "fabricationRecipes")

LuaUserData.MakeMethodAccessible(Descriptors["Barotrauma.Items.Components.Fabricator"], "StartFabricating")

LuaUserData.MakeMethodAccessible(Descriptors["Barotrauma.Items.Components.Fabricator"], "CanBeFabricated")

LuaUserData.MakeFieldAccessible(Descriptors["Barotrauma.Items.Components.Fabricator"], "availableIngredients")
LuaUserData.RegisterType("System.Collections.Generic.Dictionary`2[[Barotrauma.Identifier,BarotraumaCore],[System.Collections.Generic.List`1[[Barotrauma.Item]]]]")

LuaUserData.MakeMethodAccessible(Descriptors["Barotrauma.Items.Components.Fabricator"], "RefreshAvailableIngredients")

LuaUserData.MakeMethodAccessible(Descriptors["Barotrauma.Items.Components.Fabricator"], "GetRequiredTime")

LuaUserData.MakeFieldAccessible(Descriptors["Barotrauma.Items.Components.Fabricator"], "user")




LuaUserData.RegisterType('System.Collections.Generic.IEnumerable`1[[Barotrauma.InvSlotType]]')

LuaUserData.RegisterType("Barotrauma.Networking.OrderChatMessage")
local OrderChatMessage = LuaUserData.CreateStatic("Barotrauma.Networking.OrderChatMessage", true)


LuaUserData.MakeMethodAccessible(Descriptors["Barotrauma.AIObjectiveManager"], "DismissSelf")


if CLIENT then
	LuaUserData.MakeMethodAccessible(Descriptors["Barotrauma.AICharacter"], "SetOrderProjSpecific")
end
LuaUserData.MakeMethodAccessible(Descriptors["Barotrauma.AIObjectiveManager"], "GetCurrentObjective")
pcall(function () LuaUserData.MakeFieldAccessible(Descriptors["Barotrauma.AIObjective"], "character") end)
pcall(function () LuaUserData.MakeFieldAccessible(Descriptors["Barotrauma.AIObjective"], "objectiveManager") end)
pcall(function () LuaUserData.MakeFieldAccessible(Descriptors["Barotrauma.AIObjectiveIdle"], "currentTarget") end)
pcall(function () LuaUserData.MakeFieldAccessible(Descriptors["Barotrauma.AIObjectiveGoTo"], "target") end)


LuaUserData.RegisterType("AI_NPCs.Shared.AI.Objectives.AIObjectiveChatCommands")
local AIObjectiveChatCommands = LuaUserData.CreateStatic("AI_NPCs.Shared.AI.Objectives.AIObjectiveChatCommands", true)


LuaUserData.MakeFieldAccessible(Descriptors["Barotrauma.HumanAIController"], "freezeAI")







LuaUserData.RegisterType("Barotrauma.AIObjectiveGetItems")
AIObjectiveGetItems = LuaUserData.CreateStatic("Barotrauma.AIObjectiveGetItems")





local function PrintOrdersDebugInfo(msg)
	if AI_NPC.Config.DebugOrders then
		print(msg)
	end
end



local function PrintOrdersFailInfo(msg)
	if AI_NPC.Config.DebugOrders then
		print("[AI_NPC Orders/FAIL] " .. tostring(msg))
	end
end

local function PrintOrdersStepInfo(msg)
	if AI_NPC.Config.DebugOrders then
		print("[AI_NPC Orders/STEP] " .. tostring(msg))
	end
end

local function OrdersSafeGet(entity, field)
	if not entity then return nil end
	local ok, value = pcall(function () return entity[field] end)
	if ok then return value end
	return nil
end

local function OrdersEntityName(entity)
	if not entity then return "nil" end

	local name = OrdersSafeGet(entity, "Name")
	if name then return tostring(name) end

	local info = OrdersSafeGet(entity, "Info")
	local infoName = OrdersSafeGet(info, "Name")
	if infoName then return tostring(infoName) end

	local prefab = OrdersSafeGet(entity, "Prefab")
	local prefabName = OrdersSafeGet(prefab, "Name")
	local prefabNameValue = OrdersSafeGet(prefabName, "Value")
	if prefabNameValue then return tostring(prefabNameValue) end
	if prefabName then return tostring(prefabName) end

	return tostring(entity)
end

local function OrdersVectorText(vec)
	if not vec then return "nil" end
	local x = tonumber(OrdersSafeGet(vec, "X")) or 0
	local y = tonumber(OrdersSafeGet(vec, "Y")) or 0
	return string.format("(%.1f, %.1f)", x, y)
end

local function OrdersIdentifierText(entity)
	if not entity then return "nil" end
	local identifier = OrdersSafeGet(entity, "Identifier") or OrdersSafeGet(entity, "identifier")
	local value = OrdersSafeGet(identifier, "Value")
	if value then return tostring(value) end
	if identifier then return tostring(identifier) end
	return "nil"
end

local function OrdersItemHasTagSafe(item, tag)
	if not item or not tag then return false end
	local ok, result = pcall(function () return item.HasTag(tag) end)
	if ok and result then return true end
	ok, result = pcall(function () return item:HasTag(tag) end)
	if ok and result then return true end
	local prefab = OrdersSafeGet(item, "Prefab")
	local tags = OrdersSafeGet(prefab, "Tags")
	if tags then
		local tagText = string.lower(tostring(tag))
		pcall(function ()
			for prefabTag in tags do
				local value = OrdersSafeGet(prefabTag, "Value") or prefabTag
				if string.lower(tostring(value)) == tagText then
					result = true
				end
			end
		end)
	end
	return result == true
end

local function OrdersItemIgnoredByAI(item)
	return OrdersItemHasTagSafe(item, "ignorebyai")
end

local function OrdersNumberText(value)
	local n = tonumber(value)
	if not n then return tostring(value) end
	if n == math.huge then return "inf" end
	if n == -math.huge then return "-inf" end
	return string.format("%.1f", n)
end

local function OrdersEnumerableCountText(value)
	if not value then return "nil" end
	local count = OrdersSafeGet(value, "Count")
	if count then return tostring(count) end
	local ok, result = pcall(function ()
		local c = 0
		for _ in value do
			c = c + 1
		end
		return c
	end)
	if ok then return tostring(result) end
	return "err"
end

local function OrdersObjectiveDiagText(objective)
	if not objective then return "nil" end
	local target = OrdersSafeGet(objective, "Target") or OrdersSafeGet(objective, "target") or OrdersSafeGet(objective, "TargetEntity") or OrdersSafeGet(objective, "targetEntity")
	local targetPos = OrdersSafeGet(target, "WorldPosition")
	local subObjectives = OrdersSafeGet(objective, "SubObjectives") or OrdersSafeGet(objective, "subObjectives")
	return "id=" .. OrdersIdentifierText(objective) .. " type=" .. tostring(objective) .. " priority=" .. tostring(OrdersSafeGet(objective, "Priority")) .. " completed=" .. tostring(OrdersSafeGet(objective, "IsCompleted")) .. " subCount=" .. OrdersEnumerableCountText(subObjectives) .. " target=" .. OrdersEntityName(target) .. " targetPos=" .. OrdersVectorText(targetPos)
end

local function OrdersCurrentOrdersDiagText(character)
	local currentOrders = OrdersSafeGet(character, "CurrentOrders")
	if not currentOrders then return "nil" end
	local parts = {}
	local ok, err = pcall(function ()
		for order in currentOrders do
			table.insert(parts, OrdersIdentifierText(order) .. "/cat=" .. tostring(OrdersSafeGet(order, "Category")) .. "/manual=" .. tostring(OrdersSafeGet(order, "ManualPriority")))
		end
	end)
	if not ok then return "err=" .. tostring(err) end
	if #parts == 0 then return "empty" end
	return table.concat(parts, ";")
end

local function OrdersActiveObjectiveDiagText(character)
	local ai = OrdersSafeGet(character, "AIController")
	local manager = OrdersSafeGet(ai, "ObjectiveManager")
	if not manager then return "nil" end
	local ok, active = pcall(function () return manager.GetCurrentObjective() end)
	if not ok then return "err=" .. tostring(active) end
	return OrdersObjectiveDiagText(active)
end

local function OrdersSelectedDiagText(character)
	local ai = OrdersSafeGet(character, "AIController")
	local selectedAiTarget = OrdersSafeGet(ai, "SelectedAiTarget") or OrdersSafeGet(ai, "selectedAiTarget") or OrdersSafeGet(ai, "SelectedTarget") or OrdersSafeGet(ai, "selectedTarget")
	local selectedAiEntity = OrdersSafeGet(selectedAiTarget, "Entity") or OrdersSafeGet(selectedAiTarget, "entity") or OrdersSafeGet(selectedAiTarget, "Item") or OrdersSafeGet(selectedAiTarget, "item") or OrdersSafeGet(selectedAiTarget, "Character") or OrdersSafeGet(selectedAiTarget, "character") or selectedAiTarget
	local selectedItem = OrdersSafeGet(character, "SelectedItem")
	local selectedSecondary = OrdersSafeGet(character, "SelectedSecondaryItem")
	local cursor = OrdersSafeGet(character, "CursorPosition")
	local velocity = OrdersSafeGet(OrdersSafeGet(OrdersSafeGet(character, "AnimController"), "Collider"), "LinearVelocity")
	return "selectedAi=" .. OrdersEntityName(selectedAiEntity) .. " selectedItem=" .. OrdersEntityName(selectedItem) .. " selectedSecondary=" .. OrdersEntityName(selectedSecondary) .. " cursor=" .. OrdersVectorText(cursor) .. " velocity=" .. OrdersVectorText(velocity)
end

local function OrdersCharacterDiagSnapshot(character)
	if not character then return "nil" end
	return "active={" .. OrdersActiveObjectiveDiagText(character) .. "} orders=[" .. OrdersCurrentOrdersDiagText(character) .. "] selected={" .. OrdersSelectedDiagText(character) .. "}"
end

local function EntryDiagMovementText(prevPos, pos, prevStageDistSq, stageDistSq, prevSourceDistSq, sourceDistSq)
	if not prevPos or not pos then return "first-sample" end
	local dx = (tonumber(OrdersSafeGet(pos, "X")) or 0) - (tonumber(OrdersSafeGet(prevPos, "X")) or 0)
	local dy = (tonumber(OrdersSafeGet(pos, "Y")) or 0) - (tonumber(OrdersSafeGet(prevPos, "Y")) or 0)
	local stageDelta = stageDistSq - (prevStageDistSq or stageDistSq)
	local sourceDelta = sourceDistSq - (prevSourceDistSq or sourceDistSq)
	return "delta=" .. string.format("(%.1f, %.1f)", dx, dy) .. " stageDeltaSq=" .. OrdersNumberText(stageDelta) .. " sourceDeltaSq=" .. OrdersNumberText(sourceDelta)
end


local function DebugOrdersSpeak(character, msg)
	if AI_NPC.Config.DebugOrders then
		
		local chatType = ChatMessageType.Default
		if character.Inventory.GetItemInLimbSlot(InvSlotType.Headset) then
			chatType = ChatMessageType.Radio
		end
		character.Speak(msg, chatType, 0, "ai_debugorder", 0)
	end
end

local function SetOrder(order, character, source, speak)
	character.SetOrder(order, true, speak or false, true)

	if SERVER then
		local msg = OrderChatMessage(order, speak and nil or "", character, source, true)
		Game.Server.SendOrderChatMessage(msg)
	end
end

local function GetVanillaManualOrderPriority(character, order)
	local maxPriority = tonumber(CharacterInfo.HighestManualOrderPriority) or 3
	local manualPriority = maxPriority
	if character and character.Info and order then
		local ok, value = pcall(function () return character.Info.GetManualOrderPriority(order) end)
		if ok and tonumber(value) then
			manualPriority = tonumber(value)
		end
	end
	manualPriority = math.floor(manualPriority)
	if manualPriority < 1 then manualPriority = 1 end
	if manualPriority > maxPriority then manualPriority = maxPriority end
	return manualPriority
end


local ChatMovementDismissIdentifiers = {
	wait = true,
	follow = true,
	["goto"] = true,
	go_to = true,
	["go to"] = true,
	["return"] = true,
	returntosub = true,
	["return to submarine"] = true
}

local InteriorTaskMovementDismissIdentifiers = {
	wait = true,
	["goto"] = true,
	go_to = true,
	["go to"] = true,
	["return"] = true,
	returntosub = true,
	["return to submarine"] = true
}

local function DismissOrdersByIdentifier(character, identifiers, reason)
	if not character or not character.AIController or not character.CurrentOrders then return end
	local manager = character.AIController.ObjectiveManager
	if not manager then return end

	for order in character.CurrentOrders do
		local id = tostring(order.identifier)
		if identifiers[id] then
			PrintOrdersDebugInfo("Dismissing " .. id .. ": " .. tostring(reason or "selective order cleanup"))
			manager.DismissSelf(order)
		end
	end
end

local function DismissChatMovementOrders(character, reason)
	DismissOrdersByIdentifier(character, ChatMovementDismissIdentifiers, reason)
end

local function DismissInteriorTaskMovementOrders(character, reason)
	DismissOrdersByIdentifier(character, InteriorTaskMovementDismissIdentifiers, reason)
end

local function DismissWaitOrderBeforeChatCommand(character, reason)
	DismissOrdersByIdentifier(character, { wait = true }, reason or "before planning chat command")
end


local function DismissSteerOrdersBeforeSubmarineMovement(character)
	if not character or not character.AIController or not character.CurrentOrders then return end
	local manager = character.AIController.ObjectiveManager
	if not manager then return end
	for order in character.CurrentOrders do
		if order.identifier == "steer" then
			PrintOrdersDebugInfo("Dismissing active Steer before submarine movement command.")
			manager.DismissSelf(order)
		end
	end
end


local function DismissCurrentChatCommandsOrder(character, reason)
	if not character or not character.AIController or not character.CurrentOrders then return false end
	local manager = character.AIController.ObjectiveManager
	if not manager then return false end
	for order in character.CurrentOrders do
		if order.identifier == "chat_commands" then
			PrintOrdersStepInfo(tostring(reason or "chat_commands") .. ": dismissing chat_commands order")
			manager.DismissSelf(order)
			RemovePreviousChatCommandIcon(character)
			return true
		end
	end
	return false
end


local function GetChatCommandsOrder(character)
	local manager = character.AIController.ObjectiveManager
	local ChatCommandsOrder = manager.GetOrder(AIObjectiveChatCommands)
	return ChatCommandsOrder
end

local function IsChatCommandsOrderStillActive(character, expectedOrder)
	if not character or not character.AIController then return false end
	if expectedOrder then
		if OrdersSafeGet(expectedOrder, "IsCompleted") then return false end
		if OrdersSafeGet(expectedOrder, "Abandon") then return false end
	end

	local manager = OrdersSafeGet(character.AIController, "ObjectiveManager")
	if manager then
		local ok, activeChatOrder = pcall(function () return manager.GetOrder(AIObjectiveChatCommands) end)
		if ok and activeChatOrder then
			return (not expectedOrder) or activeChatOrder == expectedOrder
		end
	end

	local currentOrders = OrdersSafeGet(character, "CurrentOrders")
	if not currentOrders then return false end
	local found = false
	pcall(function ()
		for order in currentOrders do
			local identifier = OrdersIdentifierText(order)
			if identifier == "chat_commands" or tostring(OrdersSafeGet(order, "identifier")) == "chat_commands" then
				if not expectedOrder or order == expectedOrder then
					found = true
					return
				end
			end
		end
	end)
	return found
end


local function GetOrCreateChatCommandsOrder(character, source)
	local manager = character.AIController.ObjectiveManager
	local ChatCommandsOrder = manager.GetOrder(AIObjectiveChatCommands)
	








	if not ChatCommandsOrder then
		local orderPrefab = OrderPrefab.Prefabs["chat_commands"]
		
		
		
		
		local order = Order(orderPrefab, Identifier.Empty, nil, source).WithManualPriority(CharacterInfo.HighestManualOrderPriority)
		SetOrder(order, character, source, false)
		
		
		
		
		ChatCommandsOrder = manager.GetOrder(AIObjectiveChatCommands)
		ChatCommandsOrder.Hurry = true

		
		
		
		
	end

	return ChatCommandsOrder
end

local function FindRepairable(character, target, target_type, broken)
	if not character.Submarine or not target then return nil end

	local best_match = nil
	local best_score = -1

	for repairable in Item.RepairableItems do
		if character.Submarine:IsEntityFoundOnThisSub(repairable, false) then
			if broken and repairable.ConditionPercentage >= 50.0 then goto continue end

			if not repairable.Prefab or not repairable.Prefab.Name then goto continue end

			local name = string.lower(repairable.Prefab.Name.Value)
			local score = -1

			local target_found = string.find(name, target)
			local type_found = target_type and string.find(name, target_type)

			if target_type then
				if target_found and type_found then
					score = 3
				elseif target_found or type_found then
					score = 1
				end
			else
				if name == target then
					score = 2
				elseif target_found then
					score = 1
				end
			end

			if score > best_score then
				best_score = score
				best_match = repairable
				if score == 3 then break end
			end
		end
		::continue::
	end

	return best_match
end

local function FindCharacter(character, target, target_type, check_titles, friendly_only)
	local best_match = nil

	for _, entity in pairs(Character.CharacterList) do
		if entity ~= character and (not friendly_only or Character.IsOnFriendlyTeam(character, entity)) and
			(character.Submarine and entity.Submarine and character.Submarine.IsConnectedTo(entity.Submarine)) then

			local name = string.lower(entity.Name)
			local match_target = target and string.find(name, target)
			local match_type = target_type and string.find(name, target_type)

			if match_target and match_type then
				return entity
			elseif match_target or match_type then
				return entity
			end

			if check_titles and entity.Info and entity.Info.Title then
				local title = string.lower(entity.Info.Title.Value)

				local match_target = target and string.find(title, "%f[%a]" .. target .. "%f[%A]")
				local match_type = target_type and string.find(title, "%f[%a]" .. target_type .. "%f[%A]")

				if match_target and match_type then
					return entity 
				elseif match_target or match_type then
					best_match = entity 
				end
			end
		end
	end

	return best_match
end


local function FindCharacterOutsideSubmarine(target, target_type, check_titles)
	local best_match = nil

	for _, entity in pairs(Character.CharacterList) do
		if not entity.Submarine and entity.IsHuman then
			local name = string.lower(entity.Name)
			local match_target = target and string.find(name, target)
			local match_type = target_type and string.find(name, target_type)

			if match_target and match_type then
				return entity
			elseif match_target or match_type then
				return entity
			end

			if check_titles and entity.Info and entity.Info.Title then
				local title = string.lower(entity.Info.Title.Value)

				local match_target = target and string.find(title, "%f[%a]" .. target .. "%f[%A]")
				local match_type = target_type and string.find(title, "%f[%a]" .. target_type .. "%f[%A]")

				if match_target and match_type then
					return entity 
				elseif match_target or match_type then
					best_match = entity 
				end
			end
		end
	end

	return best_match
end

local function FindItemInInventory(character, target, target_type, allowammo)
	local best_strict_item = nil
	local best_strict_priority = -1
	local best_broad_item = nil
	local best_broad_priority = -1
	local strict_search = target and target_type and target ~= "" and target_type ~= ""

	if not character or not target then return nil end

	for item in character.Inventory.AllItems do
		repeat
			if not item or OrdersItemIgnoredByAI(item) then break end
			if not item.HasAccess(character) then break end

			local projectile = item.GetComponent(Components.Projectile)
			if projectile and
				item.ParentInventory and
				LuaUserData.IsTargetType(item.ParentInventory, "Barotrauma.ItemInventory") and
				item.ParentInventory.Container and
				item.ParentInventory.Container.DrawInventory == false then
				break
			end

			local name = string.lower(item.Prefab.Name.Value)
			local id = string.lower(item.Prefab.Identifier.Value)
			local target_match = target and (string.find(name, target) or string.find(id, target) or OrdersItemHasTagSafe(item, target))
			local type_match = target_type and (string.find(name, target_type) or string.find(id, target_type) or OrdersItemHasTagSafe(item, target_type))

			if not allowammo and item.HasTag("handheldammo") then
				if not (target_match and type_match) then
					break
				end
			end

			local priority = -1

			if target and target_type and (name == (target .. target_type) or id == (target .. target_type)) then
				priority = 8
			elseif target and (name == target or id == target) then
				priority = 7
			elseif target_type and (name == target_type or id == target_type) then
				priority = 6.5
			elseif target and target_type and string.find(name, target .. target_type) then
				priority = 6
			elseif target and string.find(name, target) then
				priority = 5
			elseif target_type and string.find(name, target_type) then
				priority = 4
			elseif target and target_type and string.find(id, target .. target_type) then
				priority = 3
			elseif target and string.find(id, target) then
				priority = 2
			elseif target_type and string.find(id, target_type) then
				priority = 1
			elseif target and OrdersItemHasTagSafe(item, target) then
				priority = 0.5
			elseif target_type and OrdersItemHasTagSafe(item, target_type) then
				priority = 0.25
			end

			if item.HasTag("handheldammo") then
				priority = priority - 0.5
			end

			if priority > -1 then
				local strict_match = not strict_search or (target_match and type_match)
				if strict_match then
					if priority > best_strict_priority then
						best_strict_priority = priority
						best_strict_item = item
						if priority >= 8 then return best_strict_item end
					end
				elseif priority > best_broad_priority then
					best_broad_priority = priority
					best_broad_item = item
				end
			end
		until true
	end

	return best_strict_item or best_broad_item
end

local function MarkRepeatedOrderFound(current_order)
	local state = current_order and current_order.batch_state
	if not state then return end
	state.successes = (tonumber(state.successes) or 0) + 1
end

local function RepeatedOrderHasAnyFound(current_order)
	local state = current_order and current_order.batch_state
	return state and (tonumber(state.successes) or 0) > 0
end

local function IsLinkedBatchState(state, otherState)
	if not state or not otherState then return false end
	if state == otherState then return true end
	if (tonumber(state.successes) or 0) > 0 then return false end
	for _, linked in ipairs(state.cancel_on_zero_success or {}) do
		if linked == otherState then return true end
	end
	return false
end

local function CancelRemainingRepeatedBatch(remaining_orders, current_order)
	local state = current_order and current_order.batch_state
	if not state or not remaining_orders then return 0 end
	local removed = 0
	for index = #remaining_orders, 1, -1 do
		local entry = remaining_orders[index]
		if entry and IsLinkedBatchState(state, entry.batch_state) then
			table.remove(remaining_orders, index)
			removed = removed + 1
		end
	end
	if removed > 0 then
		PrintOrdersStepInfo("cancelled " .. tostring(removed) .. " remaining repeated order(s) after first miss for " .. tostring(current_order.order) .. " " .. tostring(current_order.target or ""))
	end
	return removed
end

local function ShouldSuppressRepeatedMiss(current_order)
	return RepeatedOrderHasAnyFound(current_order)
end

local function FindOperable(character, target, target_type, unused)
	local function IsAnyoneElseOperatingItem(character, item_component)
		for _, other in pairs(Character.CharacterList) do
			if other ~= character
				and other.TeamID == character.TeamID
				and not other.IsIncapacitated then

				
				if item_component.Item and EntityReservations.IsReserved(item_component.Item, "operate", character) then
					return true
				end

				
				local sel = other.SelectedItem
				if sel and sel.HasTag("periscope") then
					for turret_component in sel.GetConnectedComponents(Components.Turret) do
						if turret_component == item_component then
							return true
						end
					end
				end

				
				if other.IsBot and other.AIController and other.AIController.ObjectiveManager then
					local active = other.AIController.ObjectiveManager.GetActiveObjective()
					if active and LuaUserData.IsTargetType(active, "Barotrauma.AIObjectiveOperateItem") then
						
						local comp = active.Component or active.component
						local op   = active.OperateTarget or active.operateTarget

						if comp == item_component or op == item_component then
							return true
						end

						
						if comp and comp.Item and item_component.Item and comp.Item == item_component.Item then
							return true
						end
						if op and op.Item and item_component.Item and op.Item == item_component.Item then
							return true
						end
					end
				end
			end
		end
		return false
	end

	local best_item = nil
	local best_score = -1

	for _, item in pairs(Submarine.MainSub.GetItems(true)) do
		local name = string.lower(item.Prefab.Name.Value)
		local id = string.lower(item.Prefab.Identifier.Value)
		local score = -1
		local component = nil

		if not item.HasTag("turret") and not item.HasTag("reactor") then goto continue end
 		if id == "turrethardpoint" or id == "largeturrethardpoint" then goto continue end

		component = item.GetComponent(Components.Turret) or item.GetComponent(Components.Reactor)
		if not component then goto continue end

		if unused and EntityReservations.IsReserved(item, "operate", character) then goto continue end
		if unused and IsAnyoneElseOperatingItem(character, component) then goto continue end

		
		if target and target_type and string.find(name, target .. target_type) then
			score = 6
		elseif target and string.find(name, target) then
			score = 5
		elseif target_type and string.find(name, target_type) then
			score = 4
		elseif target and target_type and string.find(id, target .. target_type) then
			score = 3
		elseif target and string.find(id, target) then
			score = 2
		elseif target_type and string.find(id, target_type) then
			score = 1
		end

		if item.HasTag("turret") and (target == "turret") then
			score = score + 1
		end

		if score > best_score then
			best_score = score
			best_item = item
			if score >= 5 then break end
		end

		::continue::
	end

	return best_item
end




local function FindNavTerminal(character, unused)
	if not character or not character.Submarine then return nil end

	local currentSub = character.Submarine

	local function IsAnyoneElseOperatingNavTerminal(character, steering_component)
		for _, other in pairs(Character.CharacterList) do
			if other ~= character
				and other.TeamID == character.TeamID
				and not other.IsIncapacitated then

				
				if steering_component.Item and EntityReservations.IsReserved(steering_component.Item, "steer", character) then
					return true
				end

				
				local sel = other.SelectedItem
				if sel and steering_component.Item and sel == steering_component.Item then
					return true
				end

				
				if other.IsBot and other.AIController and other.AIController.ObjectiveManager then
					local active = other.AIController.ObjectiveManager.GetActiveObjective()
					if active and LuaUserData.IsTargetType(active, "Barotrauma.AIObjectiveOperateItem") then
						local comp = active.Component or active.component
						local op   = active.OperateTarget or active.operateTarget

						if comp == steering_component or op == steering_component then
							return true
						end

						if comp and comp.Item and steering_component.Item and comp.Item == steering_component.Item then
							return true
						end
						if op and op.Item and steering_component.Item and op.Item == steering_component.Item then
							return true
						end
					end
				end
			end
		end
		return false
	end

	local function LooksLikeNavTerminal(item)
		if not item or item.Removed or not item.Prefab then return false end

		local id = string.lower(item.Prefab.Identifier.Value)

		if id == "navterminal" or id == "shuttlenavterminal" then return true end
		if string.find(id, "navterminal", 1, true) ~= nil then return true end

		if item.HasTag("navterminal") or item.HasTag("secondarynavterminal") then return true end

		return false
	end

	local function IsValidNavTerminalForCurrentSub(character, item)
		if not LooksLikeNavTerminal(item) then return false end

		
		local steering_component = item.GetComponentString("Steering")
		if not steering_component then return false end

		
		if steering_component.ControlledSub ~= currentSub then return false end

		if unused and IsAnyoneElseOperatingNavTerminal(character, steering_component) then return false end
		

		return true, steering_component
	end

	
	for _, item in pairs(currentSub.GetItems(false)) do
		local ok = IsValidNavTerminalForCurrentSub(character, item)
		if ok then return item end
	end

	
	for _, item in pairs(currentSub.GetItems(true)) do
		local ok = IsValidNavTerminalForCurrentSub(character, item)
		if ok then return item end
	end

	return nil
end


local function GetOperatedNavTerminal(character)
	if not character or character.Removed or character.IsDead then return nil end

	
	local sel = character.SelectedItem
	if sel and sel.GetComponentString("Steering") then
		return sel
		
		
		
		
		
	end

	
	if character.IsBot and character.AIController and character.AIController.ObjectiveManager then
		local active = character.AIController.ObjectiveManager.GetActiveObjective()
		if active and LuaUserData.IsTargetType(active, "Barotrauma.AIObjectiveOperateItem") then
			local comp = active.Component or active.component
			if comp and comp.Item and comp.Item.GetComponentString("Steering") then
				return comp.Item
				
				
				
				
				
			end
		end
	end

	return nil
end



local function ApplyPriorityWaitOrder(source, character, priorityBase, reason)
	local orderPrefab = OrderPrefab.Prefabs["wait"]
	if not orderPrefab then return false end

	local priorityFloor = math.max(tonumber(priorityBase) or 0, tonumber(CharacterInfo.HighestManualOrderPriority) or 0)
	local waitPriority = priorityFloor + 10
	local waitOrder = Order(orderPrefab, Identifier.Empty, nil, nil).WithManualPriority(waitPriority)
	SetOrder(waitOrder, character, source, false)
	PrintOrdersDebugInfo(tostring(reason or "WAIT") .. " applied Wait order with manualPriority=" .. tostring(waitPriority) .. " priorityBase=" .. tostring(priorityBase) .. " priorityFloor=" .. tostring(priorityFloor))
	return true
end



local function Wait(source, character, target, remaining_orders, first_order)
	DismissOrdersByIdentifier(character, { wait = true }, "before WAIT")
	local chatorder = GetOrCreateChatCommandsOrder(character, source)
	ApplyPriorityWaitOrder(source, character, OrdersSafeGet(chatorder, "Priority") or 120, "WAIT")

	local wait_time = tonumber(target)
	if wait_time and wait_time > 0 then
		local OrderText = "Waiting for " .. tostring(wait_time) .. " seconds."
		DebugOrdersSpeak(character, OrderText)
		UpdateOrderTooltip(chatorder.identifier, character, OrderText)
		if next(remaining_orders) then
			Timer.Wait(function () AI_NPC.Orders.ProcessOrder(source, character, remaining_orders) end, wait_time * 1000)
		else
			Timer.Wait(function () 
				DismissWaitOrderBeforeChatCommand(character, "timed WAIT completed")
				AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			end, wait_time * 1000)
		end
	else
		local OrderText = "Waiting."
		DebugOrdersSpeak(character, OrderText)
		if next(remaining_orders) then
			local chatorder = GetOrCreateChatCommandsOrder(character, source)
			chatorder.WaitForCompletion = "wait"
			OrderText = "Waiting for Wait order to finish."
			PrintOrdersDebugInfo("Setting wait for completion to wait.")
			chatorder.WaitForCompletionAction = function()
				PrintOrdersDebugInfo("Done waiting for completion.")
				chatorder.WaitForCompletion = ""
				chatorder.WaitForCompletionAction = nil
				AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			end
		else
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		end
		UpdateOrderTooltip(chatorder.identifier, character, OrderText)
	end
end


local function Follow(source, character, target, remaining_orders, first_order)
	DismissChatMovementOrders(character, "before FOLLOW")
	local found_target = nil
	
	if target and target == "me" then
		found_target = source
	elseif target then
		
		found_target = FindCharacter(character, target, nil, false, true)
	end
	
	if found_target then
		PrintOrdersDebugInfo(found_target.Name)
		local OrderText = "Following " .. found_target.Name .. "."
		DebugOrdersSpeak(character, OrderText)
		local chatorder = GetOrCreateChatCommandsOrder(character, source)
		local orderPrefab = OrderPrefab.Prefabs["follow"]
		local order = Order(orderPrefab, found_target, nil, found_target)
		local manualPriority = GetVanillaManualOrderPriority(character, order)
		order = order.WithManualPriority(manualPriority)
		SetOrder(order, character, source, first_order and not AI_NPC.Config.EnableChat)
		PrintOrdersStepInfo("FOLLOW: issued vanilla follow order manualPriority=" .. tostring(manualPriority) .. " target=" .. OrdersEntityName(found_target))
		
		if next(remaining_orders) then
			chatorder.WaitForCompletion = "follow"
			PrintOrdersDebugInfo("Setting wait for completion to follow.")
			OrderText =  "Waiting for Follow order to finish."
			chatorder.WaitForCompletionAction = function()
				PrintOrdersDebugInfo("Done waiting for completion.")
				chatorder.WaitForCompletion = ""
				chatorder.WaitForCompletionAction = nil
				AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			end
		else
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		end

		UpdateOrderTooltip(chatorder.identifier, character, OrderText)
	else
		DebugOrdersSpeak(character, "Could not find " .. target .. " for follow command. Skipping.")
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
	end
end


local function GoTo(source, character, target, target_type, remaining_orders, first_order)
	DismissChatMovementOrders(character, "before GOTO")
	local found_target = nil
	
	
	local CloseEnoughMultiplier = 1
	
	if target and target == "me" or target == "here" then
		found_target = source
		
		CloseEnoughMultiplier = Utils.RandomDecimal(1, 2, 1)
	end
	
	if not found_target and target then
		
		if character.Submarine and not found_target then
			for hull in character.Submarine.GetHulls(false) do
				local name = string.lower(hull.DisplayName.Value)
				if target and target_type and string.find(name, "%f[%a]" .. target_type .. "%f[%A]") and string.find(name, "%f[%a]" .. target .. "%f[%A]") then
					found_target = hull
					break
				elseif (target and string.find(name, "%f[%a]" .. target .. "%f[%A]")) or (target_type and string.find(name, "%f[%a]" .. target_type .. "%f[%A]")) then
					found_target = hull
				elseif (target and string.find(name, target)) or (target_type and string.find(name, target_type)) then
					found_target = found_target or hull
				end
			end
		end

		if not found_target then
			found_target = FindRepairable(character, target, target_type, false)
		end

		if not found_target then
			found_target = FindCharacter(character, target, target_type, true, true)
			CloseEnoughMultiplier = Utils.RandomDecimal(1, 2, 1)
		end
	end

	if found_target then
		PrintOrdersDebugInfo(found_target)

		local OrderText = ""
		if LuaUserData.IsTargetType(found_target, "Barotrauma.Hull") then
			
			OrderText = "Going to " .. string.lower(tostring(found_target.DisplayName.Value)) .. "."
		elseif LuaUserData.IsTargetType(found_target, "Barotrauma.Item") then
			
			OrderText =  "Going to " .. string.lower(tostring(found_target.Prefab.Name.Value)) .. "."
		else
			OrderText =  "Going to " .. tostring(found_target.Name) .. "."
		end

		DebugOrdersSpeak(character, OrderText)

		if character.IsBot and character.IsHuman and character.AIController then
			local manager = character.AIController.ObjectiveManager
			local gotoObjective = AIObjectiveGoTo(found_target, character, manager)
			gotoObjective.BasePriority = 120
			gotoObjective.CloseEnough = math.random(80, 100)
			gotoObjective.CloseEnoughMultiplier = CloseEnoughMultiplier
			
			
            
			
			
			
			
			local chatorder = GetOrCreateChatCommandsOrder(character, source)
			local gotoWaitPriorityBase = 120
			pcall(function () chatorder.Hurry = true end)
			pcall(function () chatorder.Priority = gotoWaitPriorityBase end)

			gotoObjective.Completed.add(function ()
				if next(remaining_orders) then
					AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
				else
					ApplyPriorityWaitOrder(source, character, gotoWaitPriorityBase, "GOTO completed")
					DismissCurrentChatCommandsOrder(character, "GOTO completed")
				end
			end)
			
			gotoObjective.Abandoned.add(function ()
				AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			end)	
			
			chatorder.AddNewSubObjective(gotoObjective, true)
			UpdateOrderTooltip(chatorder.identifier, character, OrderText)
			
		
		













		else
			DebugOrdersSpeak(character, "Could not find " .. target .. " for go-to command. Skipping.")
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		end
	end
end

local function DistanceSquared(a, b)
	if not a or not b then return math.huge end
	local dx = (tonumber(OrdersSafeGet(a, "X")) or 0) - (tonumber(OrdersSafeGet(b, "X")) or 0)
	local dy = (tonumber(OrdersSafeGet(a, "Y")) or 0) - (tonumber(OrdersSafeGet(b, "Y")) or 0)
	return dx * dx + dy * dy
end

local function IsPathWaypoint(wp)
	if not wp then return false end
	if OrdersSafeGet(wp, "CurrentHull") == nil then return false end
	local spawnType = tostring(OrdersSafeGet(wp, "SpawnType") or "")
	return spawnType == "Path" or spawnType == "0"
end

local function IsSubmarineFlagSet(sub, flagName)
	local info = OrdersSafeGet(sub, "Info")
	local value = OrdersSafeGet(info, flagName)
	return value == true
end

local function FindNearestWreck(character)
	local bestWreck = nil
	local bestDist = math.huge
	local candidateCount = 0
	local characterPos = OrdersSafeGet(character, "WorldPosition")

	local function consider(sub, sourceName)
		local subPos = OrdersSafeGet(sub, "WorldPosition")
		if not sub or not subPos then return end
		candidateCount = candidateCount + 1
		local d = DistanceSquared(characterPos, subPos)
		PrintOrdersStepInfo("ENTER_WRECK: candidate[" .. tostring(candidateCount) .. "] source=" .. tostring(sourceName) .. " name=" .. OrdersEntityName(sub) .. " worldPos=" .. OrdersVectorText(subPos) .. " distSq=" .. tostring(d))
		if d < bestDist then
			bestDist = d
			bestWreck = sub
		end
	end

	local level = OrdersSafeGet(Level, "Loaded")	
	local wrecks = OrdersSafeGet(level, "Wrecks")
	if wrecks then
		for wreck in wrecks do
			consider(wreck, "Level.Loaded.Wrecks")
		end
	end

	if bestWreck then
		PrintOrdersStepInfo("ENTER_WRECK: selected wreck from explicit wreck list: " .. OrdersEntityName(bestWreck))
		return bestWreck
	end

	local loadedSubs = OrdersSafeGet(Submarine, "Loaded")
	if loadedSubs then
		for sub in loadedSubs do
			if IsSubmarineFlagSet(sub, "IsWreck") then
				consider(sub, "Submarine.Loaded IsWreck")
			end
		end
	end

	PrintOrdersStepInfo("ENTER_WRECK: total wreck candidates=" .. tostring(candidateCount) .. " selected=" .. OrdersEntityName(bestWreck))
	return bestWreck
end

local function FindBeaconStation(character)
	local level = OrdersSafeGet(Level, "Loaded")
	local beacon = OrdersSafeGet(level, "BeaconStation")
	if beacon then
		PrintOrdersStepInfo("ENTER_BEACON: using Level.Loaded.BeaconStation=" .. OrdersEntityName(beacon) .. " worldPos=" .. OrdersVectorText(OrdersSafeGet(beacon, "WorldPosition")))
		return beacon
	end

	local bestBeacon = nil
	local bestDist = math.huge
	local candidateCount = 0
	local characterPos = OrdersSafeGet(character, "WorldPosition")
	local loadedSubs = OrdersSafeGet(Submarine, "Loaded")
	if loadedSubs then
		for sub in loadedSubs do
			local subPos = OrdersSafeGet(sub, "WorldPosition")
			if IsSubmarineFlagSet(sub, "IsBeacon") and subPos then
				candidateCount = candidateCount + 1
				local d = DistanceSquared(characterPos, subPos)
				PrintOrdersStepInfo("ENTER_BEACON: fallback candidate[" .. tostring(candidateCount) .. "] name=" .. OrdersEntityName(sub) .. " worldPos=" .. OrdersVectorText(subPos) .. " distSq=" .. tostring(d))
				if d < bestDist then
					bestDist = d
					bestBeacon = sub
				end
			end
		end
	end
	PrintOrdersStepInfo("ENTER_BEACON: fallback candidates=" .. tostring(candidateCount) .. " selected=" .. OrdersEntityName(bestBeacon))
	return bestBeacon
end

local function FindBestInteriorWaypoint(character, targetSub, orderName)
	if not targetSub then return nil end
	local bestWp = nil
	local bestDist = math.huge
	local candidateCount = 0
	local sameSubCount = 0
	local interiorCount = 0
	local characterPos = OrdersSafeGet(character, "WorldPosition")

	local waypointList = OrdersSafeGet(WayPoint, "WayPointList")
	if not waypointList then
		PrintOrdersFailInfo(orderName .. ": WayPoint.WayPointList unavailable")
		return nil
	end

	for wp in waypointList do
		candidateCount = candidateCount + 1
		if wp and OrdersSafeGet(wp, "Submarine") == targetSub then
			sameSubCount = sameSubCount + 1
			if IsPathWaypoint(wp) then
				interiorCount = interiorCount + 1
				local wpPos = OrdersSafeGet(wp, "WorldPosition")
				local d = DistanceSquared(characterPos, wpPos)
				if d < bestDist then
					bestDist = d
					bestWp = wp
				end
			end
		end
	end

	PrintOrdersStepInfo(orderName .. ": waypoint scan total=" .. tostring(candidateCount) .. " sameSub=" .. tostring(sameSubCount) .. " interiorPath=" .. tostring(interiorCount) .. " selected=" .. OrdersEntityName(bestWp) .. " distSq=" .. tostring(bestDist))
	return bestWp
end

local function FindBestExteriorWaypoint(character, targetSub, interiorWp, orderName)
	if not targetSub then return nil end
	local bestWp = nil
	local bestDist = math.huge
	local outsideCount = 0
	local waypointList = OrdersSafeGet(WayPoint, "WayPointList")
	local referencePos = OrdersSafeGet(interiorWp, "WorldPosition") or OrdersSafeGet(character, "WorldPosition")

	if not waypointList then return nil end

	for wp in waypointList do
		if wp and OrdersSafeGet(wp, "Submarine") == targetSub and OrdersSafeGet(wp, "CurrentHull") == nil then
			local spawnType = tostring(OrdersSafeGet(wp, "SpawnType") or "")
			if spawnType == "Path" or spawnType == "0" then
				outsideCount = outsideCount + 1
				local wpPos = OrdersSafeGet(wp, "WorldPosition")
				local d = DistanceSquared(referencePos, wpPos)
				if d < bestDist then
					bestDist = d
					bestWp = wp
				end
			end
		end
	end

	PrintOrdersStepInfo(orderName .. ": exterior waypoint scan outsidePath=" .. tostring(outsideCount) .. " selected=" .. OrdersEntityName(bestWp) .. " worldPos=" .. OrdersVectorText(OrdersSafeGet(bestWp, "WorldPosition")) .. " distSq=" .. tostring(bestDist))
	return bestWp
end

local function HullLeadsOutside(hull, character)
	if not hull then return false end
	local ok, value = pcall(function () return hull.LeadsOutside(character) end)
	return ok and value == true
end

local function FindBestEntryHull(character, targetSub, orderName)
	if not targetSub then return nil end
	local bestHull = nil
	local bestDist = math.huge
	local bestRank = -1
	local hullCount = 0
	local airlockCount = 0
	local outsideCount = 0
	local bestIsAirlock = false
	local bestLeadsOutside = false
	local characterPos = OrdersSafeGet(character, "WorldPosition")

	local ok, hulls = pcall(function () return targetSub.GetHulls(false) end)
	if not ok or not hulls then
		PrintOrdersFailInfo(orderName .. ": targetSub.GetHulls(false) unavailable for " .. OrdersEntityName(targetSub))
		return nil
	end

	for hull in hulls do
		if hull then
			hullCount = hullCount + 1
			local hullIsAirlock = OrdersSafeGet(hull, "IsAirlock") == true
			local leadsOutside = HullLeadsOutside(hull, character)
			if hullIsAirlock then airlockCount = airlockCount + 1 end
			if leadsOutside then outsideCount = outsideCount + 1 end

			
			
			
			
			local rank = -1
			if hullIsAirlock and leadsOutside then
				rank = 3
			elseif leadsOutside then
				rank = 2
			elseif hullIsAirlock then
				rank = 1
			end

			if rank > 0 then
				local d = DistanceSquared(characterPos, OrdersSafeGet(hull, "WorldPosition"))
				if bestHull == nil or rank > bestRank or (rank == bestRank and d < bestDist) then
					bestHull = hull
					bestDist = d
					bestRank = rank
					bestIsAirlock = hullIsAirlock
					bestLeadsOutside = leadsOutside
				end
			end
		end
	end

	PrintOrdersStepInfo(orderName .. ": return-style entry hull scan total=" .. tostring(hullCount) .. " airlocks=" .. tostring(airlockCount) .. " leadsOutside=" .. tostring(outsideCount) .. " selected=" .. OrdersEntityName(bestHull) .. " rank=" .. tostring(bestRank) .. " isAirlock=" .. tostring(bestIsAirlock) .. " selectedLeadsOutside=" .. tostring(bestLeadsOutside) .. " pos=" .. OrdersVectorText(OrdersSafeGet(bestHull, "WorldPosition")) .. " distSq=" .. tostring(bestDist))
	return bestHull
end

local function FindEntryHullInteriorWaypoint(character, targetSub, orderName)
	local entryHull = FindBestEntryHull(character, targetSub, orderName .. " entry-reference")
	if not entryHull then
		return FindBestInteriorWaypoint(character, targetSub, orderName .. " entry-reference-fallback")
	end

	local waypointList = OrdersSafeGet(WayPoint, "WayPointList")
	if not waypointList then
		PrintOrdersStepInfo(orderName .. ": entry-hull reference using hull position because WayPoint.WayPointList is unavailable entryHull=" .. OrdersEntityName(entryHull) .. " pos=" .. OrdersVectorText(OrdersSafeGet(entryHull, "WorldPosition")))
		return entryHull
	end

	local entryPos = OrdersSafeGet(entryHull, "WorldPosition")
	local bestWp = nil
	local bestDist = math.huge
	local sameHullCount = 0
	for wp in waypointList do
		if wp and OrdersSafeGet(wp, "Submarine") == targetSub and OrdersSafeGet(wp, "CurrentHull") == entryHull and IsPathWaypoint(wp) then
			sameHullCount = sameHullCount + 1
			local d = DistanceSquared(entryPos, OrdersSafeGet(wp, "WorldPosition"))
			if d < bestDist then
				bestDist = d
				bestWp = wp
			end
		end
	end

	if not bestWp then
		PrintOrdersStepInfo(orderName .. ": entry-hull reference using hull position because no same-hull path waypoint was found entryHull=" .. OrdersEntityName(entryHull) .. " pos=" .. OrdersVectorText(OrdersSafeGet(entryHull, "WorldPosition")) .. " sameHullPath=" .. tostring(sameHullCount))
		return entryHull
	end
	PrintOrdersStepInfo(orderName .. ": entry-hull interior reference selected entryHull=" .. OrdersEntityName(entryHull) .. " waypoint=" .. OrdersEntityName(bestWp) .. " pos=" .. OrdersVectorText(OrdersSafeGet(bestWp, "WorldPosition")) .. " sameHullPath=" .. tostring(sameHullCount) .. " distSq=" .. tostring(bestDist))
	return bestWp
end

local function GetDoorComponent(item)
	if not item or not item.GetComponentString then return nil end
	local ok, door = pcall(function () return item.GetComponentString("Door") end)
	if ok then return door end
	return nil
end

local function GetDoorComponentForEntity(entity)
	if not entity then return nil end
	
	
	
	
	local component = GetDoorComponent(entity)
	if component then return component end
	if OrdersSafeGet(entity, "ShouldBeOpen") ~= nil or OrdersSafeGet(entity, "IsOpen") ~= nil then
		return entity
	end
	return nil
end

local function GapLinksToHull(gap, hull)
	if not gap or not hull then return false end
	if OrdersSafeGet(gap, "FlowTargetHull") == hull then return true end
	local ok, linkedTo = pcall(function () return gap.linkedTo end)
	if ok and linkedTo then
		for linked in linkedTo do
			if linked == hull then return true end
		end
	end
	return false
end

local function DoorIdentifier(item)
	local prefab = OrdersSafeGet(item, "Prefab")
	local identifier = OrdersSafeGet(prefab, "Identifier")
	local value = OrdersSafeGet(identifier, "Value") or identifier
	return string.lower(tostring(value or ""))
end

local function FindBestAirlockDoorRoute(character, targetSub, entryHull, exteriorWp, orderName)
	if not targetSub or not entryHull then return nil end
	local exteriorPos = OrdersSafeGet(exteriorWp, "WorldPosition") or OrdersSafeGet(character, "WorldPosition") or OrdersSafeGet(entryHull, "WorldPosition")
	local entryPos = OrdersSafeGet(entryHull, "WorldPosition")
	local totalDoors = 0
	local linkedDoors = 0
	local outsideDoor = nil
	local outsideScore = math.huge
	local innerDoor = nil
	local innerScore = math.huge
	local fallbackDoor = nil
	local fallbackScore = math.huge

	for item in Item.ItemList do
		if item and not OrdersSafeGet(item, "Removed") and OrdersSafeGet(item, "Submarine") == targetSub then
			local door = GetDoorComponent(item)
			if door then
				totalDoors = totalDoors + 1
				local gap = OrdersSafeGet(door, "LinkedGap")
				local linkedToEntry = GapLinksToHull(gap, entryHull)
				local itemPos = OrdersSafeGet(item, "WorldPosition")
				local exteriorDist = DistanceSquared(itemPos, exteriorPos)
				local entryDist = DistanceSquared(itemPos, entryPos)
				local roomToRoom = OrdersSafeGet(gap, "IsRoomToRoom") == true
				local id = DoorIdentifier(item)
				if linkedToEntry then
					linkedDoors = linkedDoors + 1
					local outsideCandidateScore = exteriorDist + (roomToRoom and 250000 or 0)
					if outsideCandidateScore < outsideScore then
						outsideDoor = item
						outsideScore = outsideCandidateScore
					end
					local innerCandidateScore = entryDist + (roomToRoom and 0 or 250000)
					if innerCandidateScore < innerScore and item ~= outsideDoor then
						innerDoor = item
						innerScore = innerCandidateScore
					end
					PrintOrdersStepInfo(orderName .. ": airlock door candidate item=" .. OrdersEntityName(item) .. " id=" .. id .. " pos=" .. OrdersVectorText(itemPos) .. " roomToRoom=" .. tostring(roomToRoom) .. " exteriorDistSq=" .. tostring(exteriorDist) .. " entryDistSq=" .. tostring(entryDist))
				end
				local fallbackCandidateScore = exteriorDist + entryDist
				if fallbackCandidateScore < fallbackScore then
					fallbackDoor = item
					fallbackScore = fallbackCandidateScore
				end
			end
		end
	end

	
	
	
	
	
	local guessedDoor = nil
	if not outsideDoor then guessedDoor = fallbackDoor; outsideScore = fallbackScore end
	if innerDoor == outsideDoor then innerDoor = nil end
	PrintOrdersStepInfo(orderName .. ": airlock door route scan totalDoors=" .. tostring(totalDoors) .. " linkedDoors=" .. tostring(linkedDoors) .. " outsideDoor=" .. OrdersEntityName(outsideDoor) .. " outsidePos=" .. OrdersVectorText(OrdersSafeGet(outsideDoor, "WorldPosition")) .. " guessedDoor=" .. OrdersEntityName(guessedDoor) .. " guessedPos=" .. OrdersVectorText(OrdersSafeGet(guessedDoor, "WorldPosition")) .. " innerDoor=" .. OrdersEntityName(innerDoor) .. " innerPos=" .. OrdersVectorText(OrdersSafeGet(innerDoor, "WorldPosition")))
	if outsideDoor and linkedDoors > 0 then
		return { outsideDoor = outsideDoor, innerDoor = innerDoor }
	end
	if guessedDoor then
		PrintOrdersFailInfo(orderName .. ": no confirmed linked airlock door; skipping guessed door route but keeping guessed door as manual tunnel target. guessedDoor=" .. OrdersEntityName(guessedDoor) .. " guessedPos=" .. OrdersVectorText(OrdersSafeGet(guessedDoor, "WorldPosition")))
		return { guessedDoor = guessedDoor }
	end
	return nil
end

local function FindBestEntryGap(character, targetSub, entryHull, exteriorWp, orderName)
	if not targetSub or not entryHull or not Gap or not Gap.GapList then return nil end
	local exteriorPos = OrdersSafeGet(exteriorWp, "WorldPosition") or OrdersSafeGet(character, "WorldPosition") or OrdersSafeGet(entryHull, "WorldPosition")
	local totalGaps = 0
	local candidateGaps = 0
	local bestGap = nil
	local bestScore = math.huge
	for gap in Gap.GapList do
		if gap and not OrdersSafeGet(gap, "Removed") and OrdersSafeGet(gap, "Submarine") == targetSub then
			totalGaps = totalGaps + 1
			local roomToRoom = OrdersSafeGet(gap, "IsRoomToRoom") == true
			if not roomToRoom and GapLinksToHull(gap, entryHull) then
				candidateGaps = candidateGaps + 1
				local gapPos = OrdersSafeGet(gap, "WorldPosition")
				local score = DistanceSquared(gapPos, exteriorPos)
				local connectedDoor = OrdersSafeGet(gap, "ConnectedDoor")
				if connectedDoor then score = score - 10000 end
				PrintOrdersStepInfo(orderName .. ": entry gap candidate gap=" .. OrdersEntityName(gap) .. " pos=" .. OrdersVectorText(gapPos) .. " flowHull=" .. OrdersEntityName(OrdersSafeGet(gap, "FlowTargetHull")) .. " connectedDoor=" .. OrdersEntityName(connectedDoor) .. " distSq=" .. tostring(score))
				if score < bestScore then
					bestGap = gap
					bestScore = score
				end
			end
		end
	end
	PrintOrdersStepInfo(orderName .. ": entry gap scan total=" .. tostring(totalGaps) .. " candidates=" .. tostring(candidateGaps) .. " selected=" .. OrdersEntityName(bestGap) .. " pos=" .. OrdersVectorText(OrdersSafeGet(bestGap, "WorldPosition")) .. " score=" .. tostring(bestScore))
	return bestGap
end

local function GetEntryGapDoorItem(gap)
	if not gap then return nil end
	local connectedDoor = OrdersSafeGet(gap, "ConnectedDoor")
	
	
	
	
	
	return OrdersSafeGet(connectedDoor, "Item") or OrdersSafeGet(connectedDoor, "item") or connectedDoor
end

local function RemoveTemporaryEntryWaypoint(waypoint, orderName)
	if not waypoint then return end
	pcall(function () waypoint.Remove() end)
	PrintOrdersStepInfo((orderName or "ENTER_BEACON") .. ": removed temporary entry icon waypoint=" .. OrdersEntityName(waypoint))
end

local function MakeWorldOrderTarget(worldPos, targetSub)
	if not worldPos then return nil end
	
	
	
	
	if targetSub then
		local okSub, subTarget = pcall(function () return OrderTarget(worldPos, targetSub) end)
		if okSub and subTarget then return subTarget end
		PrintOrdersFailInfo("ENTER: could not create sub-relative world OrderTarget: " .. tostring(subTarget))
	end
	local ok, target = pcall(function () return OrderTarget(worldPos, nil) end)
	if ok and target then return target end
	PrintOrdersFailInfo("ENTER: could not create world OrderTarget: " .. tostring(target))
	return nil
end

local function ConfigureEntryGoTo(objective)
	if not objective then return end
	objective.BasePriority = 100
	objective.CloseEnough = 90
	objective.CloseEnoughMultiplier = 1
	
	
	
	objective.AllowGoingOutside = true
	objective.AlwaysUseEuclideanDistance = true
	objective.ExtraDistanceOutsideSub = 60
	objective.ExtraDistanceWhileSwimming = 60
	objective.UseDistanceRelativeToAimSourcePos = true
	objective.ForceHighestPriority = true
	objective.SpeakIfFails = false
end

local function EntryItemHasTag(item, tag)
	if not item or not tag then return false end
	local ok, result = pcall(function () return item.HasTag(tag) end)
	return ok and result == true
end

local function EntryFindEquippedScooter(character)
	if not character then return nil end
	local selected = OrdersSafeGet(character, "SelectedItem")
	if EntryItemHasTag(selected, "scooter") then return selected end
	local selectedSecondary = OrdersSafeGet(character, "SelectedSecondaryItem")
	if EntryItemHasTag(selectedSecondary, "scooter") then return selectedSecondary end

	local inventory = OrdersSafeGet(character, "Inventory")
	if inventory then
		local okRight, rightHand = pcall(function () return inventory.GetItemInLimbSlot(InvSlotType.RightHand) end)
		if okRight and EntryItemHasTag(rightHand, "scooter") then return rightHand end
		local okLeft, leftHand = pcall(function () return inventory.GetItemInLimbSlot(InvSlotType.LeftHand) end)
		if okLeft and EntryItemHasTag(leftHand, "scooter") then return leftHand end
	end
	return nil
end

local function EntryCursorPositionForWorld(character, worldPos)
	if not worldPos then return nil end
	local sub = OrdersSafeGet(character, "Submarine")
	local subPos = OrdersSafeGet(sub, "Position")
	if subPos then
		return worldPos - subPos
	end
	return worldPos
end

local function AimEntryMovementAt(character, worldPos)
	if not character or not worldPos then return end
	local cursorPos = EntryCursorPositionForWorld(character, worldPos)
	if not cursorPos then return end
	pcall(function () character.CursorPosition = cursorPos end)

	
	
	
	local scooter = EntryFindEquippedScooter(character)
	if scooter then
		pcall(function () character.ReleaseSecondaryItem() end)
		pcall(function () character.SelectedItem = scooter end)
		pcall(function () character.SetInput(InputType.Aim, false, true) end)
		pcall(function () character.SetInput(InputType.Shoot, false, true) end)
	end
end

local function EntryVectorLengthSquared(v)
	if not v then return math.huge end
	local ok, value = pcall(function () return v.LengthSquared() end)
	if ok and value then
		value = tonumber(value)
		if value and value == value and value < math.huge then return value end
		return math.huge
	end
	local x = tonumber(OrdersSafeGet(v, "X")) or 0
	local y = tonumber(OrdersSafeGet(v, "Y")) or 0
	if x ~= x or y ~= y then return math.huge end
	return x * x + y * y
end

local function EntryNormalizeVector(v)
	local lengthSq = EntryVectorLengthSquared(v)
	if not v or lengthSq ~= lengthSq or lengthSq == math.huge or lengthSq < 0.001 then return nil end
	local ok, value = pcall(function () return Vector2.Normalize(v) end)
	if ok and value and EntryVectorLengthSquared(value) < math.huge then return value end
	local x = tonumber(OrdersSafeGet(v, "X")) or 0
	local y = tonumber(OrdersSafeGet(v, "Y")) or 0
	if x ~= x or y ~= y then return nil end
	local len = math.sqrt(x * x + y * y)
	if len < 0.001 then return nil end
	return Vector2(x / len, y / len)
end

local function EntryIsUsableVector(v)
	return v ~= nil and EntryVectorLengthSquared(v) < math.huge
end

local function FindInteriorCenterWaypoint(character, targetSub, orderName)
	if not targetSub then return nil end
	local center = nil
	local hullCount = 0
	local sumX = 0
	local sumY = 0
	local okHulls, hulls = pcall(function () return targetSub.GetHulls(false) end)
	if okHulls and hulls then
		for hull in hulls do
			local hullPos = OrdersSafeGet(hull, "WorldPosition")
			if EntryIsUsableVector(hullPos) then
				sumX = sumX + (tonumber(OrdersSafeGet(hullPos, "X")) or 0)
				sumY = sumY + (tonumber(OrdersSafeGet(hullPos, "Y")) or 0)
				hullCount = hullCount + 1
			end
		end
	end
	if hullCount > 0 then
		center = Vector2(sumX / hullCount, sumY / hullCount)
	else
		center = OrdersSafeGet(targetSub, "WorldPosition")
	end

	local waypointList = OrdersSafeGet(WayPoint, "WayPointList")
	if not waypointList then
		PrintOrdersFailInfo(orderName .. ": WayPoint.WayPointList unavailable while finding interior center")
		return FindBestInteriorWaypoint(character, targetSub, orderName)
	end

	local bestWp = nil
	local bestDist = math.huge
	local sameSubCount = 0
	local interiorCount = 0
	for wp in waypointList do
		if wp and OrdersSafeGet(wp, "Submarine") == targetSub then
			sameSubCount = sameSubCount + 1
			if IsPathWaypoint(wp) and OrdersSafeGet(wp, "CurrentHull") ~= nil then
				interiorCount = interiorCount + 1
				local wpPos = OrdersSafeGet(wp, "WorldPosition")
				local d = DistanceSquared(center, wpPos)
				if d < bestDist then
					bestDist = d
					bestWp = wp
				end
			end
		end
	end

	if not bestWp then
		bestWp = FindBestInteriorWaypoint(character, targetSub, orderName)
		bestDist = DistanceSquared(center, OrdersSafeGet(bestWp, "WorldPosition"))
	end
	PrintOrdersStepInfo(orderName .. ": interior center waypoint scan hulls=" .. tostring(hullCount) .. " center=" .. OrdersVectorText(center) .. " sameSub=" .. tostring(sameSubCount) .. " interiorPath=" .. tostring(interiorCount) .. " selected=" .. OrdersEntityName(bestWp) .. " pos=" .. OrdersVectorText(OrdersSafeGet(bestWp, "WorldPosition")) .. " distSq=" .. tostring(bestDist))
	return bestWp, center
end

local function ConfigureHighPriorityEntryGoTo(objective, closeEnough)
	if not objective then return end
	objective.BasePriority = 120
	objective.CloseEnough = closeEnough or 80
	objective.CloseEnoughMultiplier = 1
	objective.AllowGoingOutside = true
	objective.ForceHighestPriority = true
	objective.SpeakIfFails = false
end

local function EntryRotateVector90(v, sign)
	if not v then return nil end
	sign = sign or 1
	local x = tonumber(OrdersSafeGet(v, "X")) or 0
	local y = tonumber(OrdersSafeGet(v, "Y")) or 0
	return Vector2(-y * sign, x * sign)
end

local function EntryGetLastPickedFraction()
	local ok, value = pcall(function () return Submarine.LastPickedFraction end)
	if ok and value then
		return tonumber(value) or 1.0
	end
	return 1.0
end

local function EntryWorldToSim(worldPos)
	if not worldPos or not ConvertUnits then return nil end
	local ok, simPos = pcall(function () return ConvertUnits.ToSimUnits(worldPos) end)
	if ok then return simPos end
	return nil
end

local function EntryClamp(value, minValue, maxValue)
	value = tonumber(value) or 0
	if value < minValue then return minValue end
	if value > maxValue then return maxValue end
	return value
end

local function EntryGetColliderDisplaySize(character)
	local collider = OrdersSafeGet(OrdersSafeGet(character, "AnimController"), "Collider")
	if collider then
		local okSize, size = pcall(function () return collider.GetSize() end)
		if okSize and size then
			local displaySize = size
			if ConvertUnits then
				local okDisplay, converted = pcall(function () return ConvertUnits.ToDisplayUnits(size) end)
				if okDisplay and EntryIsUsableVector(converted) then
					displaySize = converted
				end
			end
			if EntryIsUsableVector(displaySize) then
				local maxSize = math.max(math.abs(tonumber(OrdersSafeGet(displaySize, "X")) or 0), math.abs(tonumber(OrdersSafeGet(displaySize, "Y")) or 0))
				if maxSize > 5.0 then
					return displaySize
				end
			end
		end
	end
	return Vector2(48.0, 160.0)
end

local function EntryGetVelocityLength(character)
	local velocity = OrdersSafeGet(OrdersSafeGet(OrdersSafeGet(character, "AnimController"), "Collider"), "LinearVelocity")
	if not velocity then return 0.0 end
	local okLength, length = pcall(function () return velocity.Length() end)
	if okLength and length then return tonumber(length) or 0.0 end
	local lengthSq = EntryVectorLengthSquared(velocity)
	if lengthSq == math.huge then return 0.0 end
	return math.sqrt(math.max(lengthSq, 0.0))
end

local function EntryGetVanillaSwimProgress(character, targetPos, targetHull)
	local pos = OrdersSafeGet(character, "WorldPosition")
	if not pos or not targetPos then
		return false, "missing position"
	end
	local diff = targetPos - pos
	local horizontalDistance = math.abs(tonumber(OrdersSafeGet(diff, "X")) or 0)
	local verticalDistance = math.abs(tonumber(OrdersSafeGet(diff, "Y")) or 0)
	local currentHull = OrdersSafeGet(character, "CurrentHull")
	if currentHull ~= targetHull then
		verticalDistance = verticalDistance * 2.0
	end
	local colliderSize = EntryGetColliderDisplaySize(character)
	local colliderMax = math.max(math.abs(tonumber(OrdersSafeGet(colliderSize, "X")) or 48.0), math.abs(tonumber(OrdersSafeGet(colliderSize, "Y")) or 160.0))
	local velocityLength = EntryGetVelocityLength(character)
	local distanceMultiplier = 1.0 + (5.0 - 1.0) * EntryClamp(velocityLength / 10.0, 0.0, 1.0)
	local targetDistance = math.max(colliderMax / 2.0 * distanceMultiplier, 0.5)
	local vanillaDistance = horizontalDistance + verticalDistance
	local reached = vanillaDistance < targetDistance
	local info = "vanillaDistance=" .. tostring(vanillaDistance) .. " targetDistance=" .. tostring(targetDistance) .. " horizontal=" .. tostring(horizontalDistance) .. " vertical=" .. tostring(verticalDistance) .. " velocity=" .. tostring(velocityLength) .. " currentHull=" .. OrdersEntityName(currentHull) .. " targetHull=" .. OrdersEntityName(targetHull)
	return reached, info, vanillaDistance, targetDistance
end

local function EntryIsCloseToTargetSubVanilla(character, targetSub)
	local pos = OrdersSafeGet(character, "WorldPosition")
	local subPos = OrdersSafeGet(targetSub, "WorldPosition")
	if not pos or not subPos then
		return false, "missing position"
	end

	local subSize = 0.0
	local borders = OrdersSafeGet(targetSub, "Borders")
	local size = OrdersSafeGet(borders, "Size")
	if EntryIsUsableVector(size) then
		subSize = math.max(math.abs(tonumber(OrdersSafeGet(size, "X")) or 0), math.abs(tonumber(OrdersSafeGet(size, "Y")) or 0)) / 2.0
	end
	if subSize <= 0 and targetSub and targetSub.GetDockedBorders then
		local okBorders, dockedBorders = pcall(function () return targetSub.GetDockedBorders() end)
		if okBorders and dockedBorders then
			local width = math.abs(tonumber(OrdersSafeGet(dockedBorders, "Width")) or 0)
			local height = math.abs(tonumber(OrdersSafeGet(dockedBorders, "Height")) or 0)
			subSize = math.max(width, height) / 2.0
		end
	end
	if subSize <= 0 then
		subSize = 1000.0
	end

	local margin = 500.0
	local limit = subSize + margin
	local distSq = DistanceSquared(pos, subPos)
	local limitSq = limit * limit
	return distSq < limitSq, "distSq=" .. tostring(distSq) .. " limitSq=" .. tostring(limitSq) .. " subSize=" .. tostring(subSize) .. " margin=" .. tostring(margin)
end

local function EntryRaycastObstacle(fromWorld, toWorld, targetSub)
	if not fromWorld or not toWorld or not Submarine then return nil end
	local fromSim = EntryWorldToSim(fromWorld)
	local toSim = EntryWorldToSim(toWorld)
	if not fromSim or not toSim then return nil end

	local hitBody = nil
	local okCheck, checkBody = pcall(function ()
		return Submarine.CheckVisibility(fromSim, toSim, true, false, true, true, true)
	end)
	if okCheck then hitBody = checkBody end

	if not hitBody and Submarine.PickBody then
		local collisionCategory = Physics and Physics.CollisionWall or nil
		if bit32 and Physics and Physics.CollisionWall and Physics.CollisionLevel then
			collisionCategory = bit32.bor(Physics.CollisionWall, Physics.CollisionLevel)
		end
		local okPick, pickBody = pcall(function ()
			return Submarine.PickBody(fromSim, toSim, nil, collisionCategory, true, nil, true)
		end)
		if okPick then hitBody = pickBody end
		if not hitBody then
			local okPick4, pickBody4 = pcall(function ()
				return Submarine.PickBody(fromSim, toSim, nil, collisionCategory)
			end)
			if okPick4 then hitBody = pickBody4 end
		end
	end

	local fraction = EntryGetLastPickedFraction()
	if not hitBody or fraction >= 0.995 then return nil end

	local userData = OrdersSafeGet(hitBody, "UserData")
	local hitSub = OrdersSafeGet(userData, "Submarine")
	local isTargetSub = targetSub ~= nil and (hitSub == targetSub or userData == targetSub)
	local isLevel = hitSub == nil and userData ~= nil and not targetSub
	local hitWorld = fromWorld + (toWorld - fromWorld) * fraction
	return { body = hitBody, userData = userData, hitSub = hitSub, isTargetSub = isTargetSub, isLevel = isLevel, fraction = fraction, hitWorld = hitWorld }
end

local function EntryHasDirectTargetSight(fromWorld, toWorld, targetSub, acceptTargetSubHit)
	local hit = EntryRaycastObstacle(fromWorld, toWorld, targetSub)
	if not hit then return true, nil end
	local fraction = tonumber(hit.fraction) or 0
	if acceptTargetSubHit and hit.isTargetSub then
		return true, "target-sub accepted frac=" .. tostring(hit.fraction)
	end
	if hit.isTargetSub and fraction > 0.96 then
		return true, "target-edge frac=" .. tostring(hit.fraction)
	end
	return false, "blocked by " .. OrdersEntityName(OrdersSafeGet(hit, "userData")) .. " frac=" .. tostring(hit.fraction)
end

local function EntryRaycastApproachDirection(character, pos, targetPos, targetSub)
	local desired = EntryNormalizeVector(targetPos - pos)
	if not desired then return nil, nil end
	local distSq = DistanceSquared(pos, targetPos)
	local lookAhead = math.min(math.sqrt(math.max(distSq, 0)), 720.0)
	lookAhead = math.max(lookAhead, 260.0)
	local directHit = EntryRaycastObstacle(pos, pos + desired * lookAhead, targetSub)
	if not directHit then
		return desired, nil
	end

	local outward = EntryNormalizeVector((directHit.hitWorld or pos) - OrdersSafeGet(targetSub, "WorldPosition")) or EntryNormalizeVector(pos - OrdersSafeGet(targetSub, "WorldPosition"))
	if not outward then outward = EntryRotateVector90(desired, 1) end
	local tangentA = EntryRotateVector90(outward, 1)
	local tangentB = EntryRotateVector90(outward, -1)
	local tangent = tangentA
	if tangentB and tangentA and EntryVectorLengthSquared(tangentB - desired) < EntryVectorLengthSquared(tangentA - desired) then
		tangent = tangentB
	end

	local sideLookAhead = math.min(lookAhead, 520.0)
	local sideADir = tangentA and EntryNormalizeVector(desired + tangentA * 0.85)
	local sideBDir = tangentB and EntryNormalizeVector(desired + tangentB * 0.85)
	local sideAHit = sideADir and EntryRaycastObstacle(pos, pos + sideADir * sideLookAhead, targetSub)
	local sideBHit = sideBDir and EntryRaycastObstacle(pos, pos + sideBDir * sideLookAhead, targetSub)
	if sideAHit and not sideBHit then
		tangent = tangentB
	elseif sideBHit and not sideAHit then
		tangent = tangentA
	end

	local safeDir = EntryNormalizeVector(desired * 0.35 + tangent * 0.85 + outward * 0.65) or desired
	local hitName = OrdersEntityName(OrdersSafeGet(directHit, "userData"))
	return safeDir, "hit=" .. hitName .. " frac=" .. tostring(directHit.fraction)
end

local function EntryRaycastLineOfSightTarget(pos, targetPos, targetSub, tunnelDir, centerPos, acceptTargetSubHit)
	if not pos or not targetPos then return targetPos, nil end
	local directVisible, directInfo = EntryHasDirectTargetSight(pos, targetPos, targetSub, acceptTargetSubHit)
	if directVisible then return targetPos, directInfo end

	local forward = EntryNormalizeVector(targetPos - pos) or EntryNormalizeVector(tunnelDir)
	local tangent = EntryRotateVector90(EntryNormalizeVector(tunnelDir) or forward, 1)
	local outward = nil
	if centerPos then
		outward = EntryNormalizeVector(targetPos - centerPos)
	end
	outward = outward or EntryNormalizeVector(pos - OrdersSafeGet(targetSub, "WorldPosition"))
	local offsets = { 36, -36, 72, -72, 120, -120, 180, -180 }

	if tangent then
		for _, offset in ipairs(offsets) do
			local candidate = targetPos + tangent * offset
			if not EntryRaycastObstacle(pos, candidate, targetSub) then
				return candidate, "los tangent offset=" .. tostring(offset)
			end
		end
	end
	if outward then
		for _, offset in ipairs(offsets) do
			local candidate = targetPos + outward * offset
			if not EntryRaycastObstacle(pos, candidate, targetSub) then
				return candidate, "los outward offset=" .. tostring(offset)
			end
		end
	end
	if tangent and outward then
		for _, offset in ipairs({ 72, -72, 120, -120 }) do
			local candidate = targetPos + tangent * offset + outward * 48.0
			if not EntryRaycastObstacle(pos, candidate, targetSub) then
				return candidate, "los mixed offset=" .. tostring(offset)
			end
		end
	end

	local fallbackDir, fallbackInfo = EntryRaycastApproachDirection(nil, pos, targetPos, targetSub)
	if fallbackDir then
		return pos + fallbackDir * 260.0, "los blocked; fallback " .. tostring(fallbackInfo)
	end
	return targetPos, "los blocked; direct fallback"
end

local function EntryGetActiveOrders()
	if not GameMain or not GameMain.GameSession or not GameMain.GameSession.CrewManager then return nil end
	return OrdersSafeGet(GameMain.GameSession.CrewManager, "ActiveOrders")
end

local function EntryGetActiveOrderAt(activeOrders, index)
	if not activeOrders then return nil end
	local ok, activeOrder = pcall(function () return activeOrders[index] end)
	if ok then return activeOrder end
	return nil
end

local function EntryRemoveActiveOrderAt(activeOrders, index)
	if not activeOrders then return false end
	local ok = pcall(function () activeOrders.RemoveAt(index) end)
	if ok then return true end
	local activeOrder = EntryGetActiveOrderAt(activeOrders, index)
	if not activeOrder then return false end
	local okRemove = pcall(function () activeOrders.Remove(activeOrder) end)
	return okRemove == true
end

local function EntryFindFollowActiveOrderByTarget(uiIconTarget)
	if not uiIconTarget or not OrderPrefab then return nil end
	local activeOrders = EntryGetActiveOrders()
	local count = tonumber(OrdersSafeGet(activeOrders, "Count")) or 0
	if count <= 0 then return nil end
	local followPrefab = OrderPrefab.Prefabs["follow"]
	if not followPrefab then return nil end

	for i = count - 1, 0, -1 do
		local activeOrder = EntryGetActiveOrderAt(activeOrders, i)
		local order = OrdersSafeGet(activeOrder, "Order")
		if order and OrdersSafeGet(order, "Prefab") == followPrefab and OrdersSafeGet(order, "TargetEntity") == uiIconTarget then
			return activeOrder
		end
	end
	return nil
end

local function RemoveStoredEntryIcon(visual)
	if not visual or not visual.uiActiveOrder then return false end
	local activeOrders = EntryGetActiveOrders()
	local count = tonumber(OrdersSafeGet(activeOrders, "Count")) or 0
	for i = count - 1, 0, -1 do
		if EntryGetActiveOrderAt(activeOrders, i) == visual.uiActiveOrder then
			local removed = EntryRemoveActiveOrderAt(activeOrders, i)
			visual.uiActiveOrder = nil
			return removed
		end
	end
	visual.uiActiveOrder = nil
	return false
end

local function RemoveEntryIconByOrder(uiOrder)
	if not uiOrder then return false end
	local activeOrders = EntryGetActiveOrders()
	local count = tonumber(OrdersSafeGet(activeOrders, "Count")) or 0
	local removed = false
	for i = count - 1, 0, -1 do
		local activeOrder = EntryGetActiveOrderAt(activeOrders, i)
		if OrdersSafeGet(activeOrder, "Order") == uiOrder then
			if EntryRemoveActiveOrderAt(activeOrders, i) then
				removed = true
			end
		end
	end
	return removed
end

local function RemoveEntryIcon(uiIconTarget)
	if not uiIconTarget or not OrderPrefab then return false end
	local activeOrders = EntryGetActiveOrders()
	local count = tonumber(OrdersSafeGet(activeOrders, "Count")) or 0
	if count <= 0 then return false end
	local followPrefab = OrderPrefab.Prefabs["follow"]
	if not followPrefab then return false end

	local removed = false
	for i = count - 1, 0, -1 do
		local activeOrder = EntryGetActiveOrderAt(activeOrders, i)
		local order = OrdersSafeGet(activeOrder, "Order")
		if order and OrdersSafeGet(order, "Prefab") == followPrefab and OrdersSafeGet(order, "TargetEntity") == uiIconTarget then
			if EntryRemoveActiveOrderAt(activeOrders, i) then
				removed = true
			end
		end
	end
	return removed
end

local function RemoveEntryIconVisual(visual)
	if not visual then return false end
	local removed = false
	if RemoveStoredEntryIcon(visual) then removed = true end
	if RemoveEntryIconByOrder(visual.uiOrder) then removed = true end
	if RemoveEntryIcon(visual.uiIconTarget or visual.target) then removed = true end
	visual.uiOrder = nil
	visual.uiActiveOrder = nil
	return removed
end

local function RemoveEntryIconVisualWithWaypoint(visual, orderName, reason)
	if not visual then return false end
	local removedIcon = RemoveEntryIconVisual(visual)
	if visual.tempWaypoint then
		RemoveTemporaryEntryWaypoint(visual.tempWaypoint, orderName)
		visual.tempWaypoint = nil
	end
	PrintOrdersStepInfo((orderName or "ENTER_BEACON") .. ": removed current target follow UI icon removed=" .. tostring(removedIcon) .. " label=" .. tostring(visual.label) .. " reason=" .. tostring(reason) .. " target=" .. OrdersEntityName(visual.uiIconTarget or visual.target) .. " pos=" .. OrdersVectorText(visual.pos))
	return removedIcon
end

local function ClearEntryGapVisual(orderName)
	local visual = AI_NPC.Orders.EntryGapVisual
	if not visual then return end
	AI_NPC.Orders.EntryGapVisual = nil
	
	
	local item = visual.item
	if item then
		pcall(function ()
			if visual.prevExternalHighlight ~= nil then item.ExternalHighlight = visual.prevExternalHighlight end
			if visual.prevHighlightColor ~= nil then item.HighlightColor = visual.prevHighlightColor end
			if visual.prevSpriteColor ~= nil then item.SpriteColor = visual.prevSpriteColor end
		end)
	end
	local removedIcon = RemoveEntryIconVisual(visual)
	PrintOrdersStepInfo((orderName or "ENTER_BEACON") .. ": removed entry gap follow UI icon removed=" .. tostring(removedIcon) .. " target=" .. OrdersEntityName(visual.uiIconTarget or visual.target) .. " pos=" .. OrdersVectorText(visual.pos))
end

local function HighlightEntryGapVisual(gap, orderName, targetSub, character)
	ClearEntryGapVisual(orderName)
	if not gap then return end
	local gapPos = OrdersSafeGet(gap, "WorldPosition")
	local item = GetEntryGapDoorItem(gap)
	local visual = { gap = gap, item = item, pos = gapPos }
	AI_NPC.Orders.EntryGapVisual = visual

	local uiIconOk = false
	local uiIconErr = nil
	local uiIconTarget = item
	local okUi, errUi = pcall(function ()
		local followPrefab = OrderPrefab.Prefabs["follow"]
		if followPrefab and uiIconTarget and GameMain and GameMain.GameSession and GameMain.GameSession.CrewManager then
			
			
			local uiOrder = Order(followPrefab, uiIconTarget, nil, character, true)
			visual.uiOrder = uiOrder
			visual.uiIconTarget = uiIconTarget
			GameMain.GameSession.CrewManager.AddOrder(uiOrder, 90.0)
			pcall(function ()
				visual.uiActiveOrder = EntryFindFollowActiveOrderByTarget(uiIconTarget)
			end)
			uiIconOk = true
		end
	end)
	if not okUi then uiIconErr = errUi end
	if uiIconOk then
		PrintOrdersStepInfo((orderName or "ENTER_BEACON") .. ": added entry gap follow UI icon target=" .. OrdersEntityName(uiIconTarget) .. " gapPos=" .. OrdersVectorText(gapPos))
	else
		PrintOrdersFailInfo((orderName or "ENTER_BEACON") .. ": failed to add entry gap follow UI icon target=" .. OrdersEntityName(uiIconTarget) .. " gapPos=" .. OrdersVectorText(gapPos) .. " err=" .. tostring(uiIconErr))
	end

	Timer.Wait(function ()
		if AI_NPC.Orders.EntryGapVisual == visual then
			ClearEntryGapVisual(orderName)
		end
	end, 90000)
end

local function EntryGetDockingPortComponent(item)
	if not item or not item.GetComponentString then return nil end
	local ok, port = pcall(function () return item.GetComponentString("DockingPort") end)
	if ok then return port end
	return nil
end

local function EntryDockingPortItem(port)
	return OrdersSafeGet(port, "Item") or OrdersSafeGet(port, "item")
end

local function EntryDockingPortDoor(port)
	return OrdersSafeGet(port, "Door")
end

local function EntryDockingPortDoorItem(port)
	local door = EntryDockingPortDoor(port)
	return OrdersSafeGet(door, "Item") or OrdersSafeGet(door, "item")
end

local function EntryFindWaypointForDockingGap(gap, sub, orderName)
	if not gap or not sub then return nil end
	local waypointList = OrdersSafeGet(WayPoint, "WayPointList")
	if not waypointList then return nil end

	local bestWp = nil
	local bestDist = math.huge
	local pathCount = 0
	local refPos = OrdersSafeGet(gap, "WorldPosition")
	for wp in waypointList do
		if wp and OrdersSafeGet(wp, "Submarine") == sub and OrdersSafeGet(wp, "ConnectedGap") == gap then
			local d = DistanceSquared(refPos, OrdersSafeGet(wp, "WorldPosition"))
			if IsPathWaypoint(wp) then
				pathCount = pathCount + 1
				if d < bestDist then
					bestWp = wp
					bestDist = d
				end
			elseif not bestWp and d < bestDist then
				bestWp = wp
				bestDist = d
			end
		end
	end
	if bestWp then
		PrintOrdersStepInfo((orderName or "ENTER") .. ": docked route waypoint gap=" .. OrdersEntityName(gap) .. " sub=" .. OrdersEntityName(sub) .. " waypoint=" .. OrdersEntityName(bestWp) .. " pos=" .. OrdersVectorText(OrdersSafeGet(bestWp, "WorldPosition")) .. " pathCount=" .. tostring(pathCount) .. " distSq=" .. tostring(bestDist))
	end
	return bestWp
end

local function EntryDirectionSign(value)
	value = tonumber(value) or 0
	if value > 0 then return 1 end
	if value < 0 then return -1 end
	return 0
end

local function EntryDockingForcedSign(port, isHorizontal)
	local forced = string.lower(tostring(OrdersSafeGet(port, "ForceDockingDirection") or ""))
	if isHorizontal then
		if string.find(forced, "left", 1, true) then return -1 end
		if string.find(forced, "right", 1, true) then return 1 end
	else
		if string.find(forced, "bottom", 1, true) then return -1 end
		if string.find(forced, "top", 1, true) then return 1 end
	end
	return nil
end

local function EntryAxisDeltaSign(sourceItem, targetItem, sourceSub, targetSub, isHorizontal)
	local sourcePos = OrdersSafeGet(sourceItem, "WorldPosition")
	local targetPos = OrdersSafeGet(targetItem, "WorldPosition")
	if sourcePos and targetPos then
		local delta = isHorizontal
			and ((tonumber(OrdersSafeGet(targetPos, "X")) or 0) - (tonumber(OrdersSafeGet(sourcePos, "X")) or 0))
			or ((tonumber(OrdersSafeGet(targetPos, "Y")) or 0) - (tonumber(OrdersSafeGet(sourcePos, "Y")) or 0))
		local sign = EntryDirectionSign(delta)
		if sign ~= 0 then return sign, "docking item coordinates" end
	end
	sourcePos = OrdersSafeGet(sourceSub, "WorldPosition")
	targetPos = OrdersSafeGet(targetSub, "WorldPosition")
	if sourcePos and targetPos then
		local delta = isHorizontal
			and ((tonumber(OrdersSafeGet(targetPos, "X")) or 0) - (tonumber(OrdersSafeGet(sourcePos, "X")) or 0))
			or ((tonumber(OrdersSafeGet(targetPos, "Y")) or 0) - (tonumber(OrdersSafeGet(sourcePos, "Y")) or 0))
		local sign = EntryDirectionSign(delta)
		if sign ~= 0 then return sign, "submarine coordinates" end
	end
	return 1, "default"
end

local function EntryDockingAxisInfo(sourcePort, targetPort, sourceItem, targetItem, sourceSub, targetSub)
	local isHorizontal = OrdersSafeGet(sourcePort, "IsHorizontal") == true
	local sign = EntryDirectionSign(OrdersSafeGet(sourcePort, "DockingDir"))
	local directionSource = "DockingDir"
	if sign == 0 then
		local forced = EntryDockingForcedSign(sourcePort, isHorizontal)
		if forced then
			sign = forced
			directionSource = "source ForceDockingDirection"
		end
	end
	if sign == 0 then
		local targetForced = EntryDockingForcedSign(targetPort, isHorizontal)
		if targetForced then
			sign = -targetForced
			directionSource = "target ForceDockingDirection inverse"
		end
	end
	if sign == 0 then
		sign, directionSource = EntryAxisDeltaSign(sourceItem, targetItem, sourceSub, targetSub, isHorizontal)
	end

	local dir = isHorizontal and Vector2(sign, 0) or Vector2(0, sign)
	local inputType = nil
	local inputName = nil
	if isHorizontal then
		if sign > 0 then
			inputType = InputType.Right
			inputName = "Right"
		else
			inputType = InputType.Left
			inputName = "Left"
		end
	else
		if sign > 0 then
			inputType = InputType.Up
			inputName = "Up"
		else
			inputType = InputType.Down
			inputName = "Down"
		end
	end
	return {
		isHorizontal = isHorizontal,
		axisName = isHorizontal and "horizontal" or "vertical",
		sign = sign,
		dir = dir,
		inputType = inputType,
		inputName = inputName,
		directionSource = directionSource
	}
end

local function EntryRequestDockingDoorOpen(door)
	if not door then return end
	pcall(function () door.ShouldBeOpen = true end)
end

local function EntryBuildDockedRouteCandidate(character, sourceSub, targetSub, sourcePort, sourcePortItem, targetPort, orderName)
	if not sourcePort or not sourcePortItem or not targetPort then return nil end
	local targetPortItem = EntryDockingPortItem(targetPort)
	if not targetPortItem or OrdersSafeGet(targetPortItem, "Submarine") ~= targetSub then return nil end
	local sourceDoor = EntryDockingPortDoor(sourcePort)
	local targetDoor = EntryDockingPortDoor(targetPort)
	local sourceDoorItem = EntryDockingPortDoorItem(sourcePort)
	local targetDoorItem = EntryDockingPortDoorItem(targetPort)
	local sourceGap = OrdersSafeGet(sourceDoor, "LinkedGap")
	local targetGap = OrdersSafeGet(targetDoor, "LinkedGap")
	local sourceWp = EntryFindWaypointForDockingGap(sourceGap, sourceSub, orderName .. " docked-source")
	local targetWp = EntryFindWaypointForDockingGap(targetGap, targetSub, orderName .. " docked-target")
	local axis = EntryDockingAxisInfo(sourcePort, targetPort, sourcePortItem, targetPortItem, sourceSub, targetSub)
	local targetEntity = sourceWp or sourceDoorItem or sourcePortItem
	local targetPos = OrdersSafeGet(targetEntity, "WorldPosition") or OrdersSafeGet(sourcePortItem, "WorldPosition")
	local distSq = DistanceSquared(OrdersSafeGet(character, "WorldPosition"), targetPos)
	return {
		sourceSub = sourceSub,
		targetSub = targetSub,
		sourcePort = sourcePort,
		sourcePortItem = sourcePortItem,
		sourceDoor = sourceDoor,
		sourceDoorItem = sourceDoorItem,
		sourceGap = sourceGap,
		sourceWaypoint = sourceWp,
		targetPort = targetPort,
		targetPortItem = targetPortItem,
		targetDoor = targetDoor,
		targetDoorItem = targetDoorItem,
		targetGap = targetGap,
		targetWaypoint = targetWp,
		targetEntity = targetEntity,
		targetPos = targetPos,
		distSq = distSq,
		isHorizontal = axis.isHorizontal,
		axisName = axis.axisName,
		sign = axis.sign,
		dir = axis.dir,
		inputType = axis.inputType,
		inputName = axis.inputName,
		directionSource = axis.directionSource
	}
end

local function EntryDockedRouteText(route)
	if not route then return "nil" end
	return "sourceSub=" .. OrdersEntityName(route.sourceSub)
		.. " targetSub=" .. OrdersEntityName(route.targetSub)
		.. " sourcePort=" .. OrdersEntityName(route.sourcePortItem)
		.. " sourceDoor=" .. OrdersEntityName(route.sourceDoorItem)
		.. " sourceWaypoint=" .. OrdersEntityName(route.sourceWaypoint)
		.. " targetPort=" .. OrdersEntityName(route.targetPortItem)
		.. " targetDoor=" .. OrdersEntityName(route.targetDoorItem)
		.. " targetWaypoint=" .. OrdersEntityName(route.targetWaypoint)
		.. " targetEntity=" .. OrdersEntityName(route.targetEntity)
		.. " targetPos=" .. OrdersVectorText(route.targetPos)
		.. " axis=" .. tostring(route.axisName)
		.. " sign=" .. tostring(route.sign)
		.. " input=" .. tostring(route.inputName)
		.. " directionSource=" .. tostring(route.directionSource)
		.. " sourceDockingDir=" .. tostring(OrdersSafeGet(route.sourcePort, "DockingDir"))
		.. " targetDockingDir=" .. tostring(OrdersSafeGet(route.targetPort, "DockingDir"))
		.. " sourceForce=" .. tostring(OrdersSafeGet(route.sourcePort, "ForceDockingDirection"))
		.. " targetForce=" .. tostring(OrdersSafeGet(route.targetPort, "ForceDockingDirection"))
		.. " sourceDocked=" .. tostring(OrdersSafeGet(route.sourcePort, "Docked"))
		.. " targetDocked=" .. tostring(OrdersSafeGet(route.targetPort, "Docked"))
		.. " distSq=" .. tostring(route.distSq)
end

local function EntryDictionaryCountText(dict)
	local count = OrdersSafeGet(dict, "Count")
	if count ~= nil then return tostring(count) end
	return "nil"
end

local function EntryDictionaryGet(dict, key)
	if not dict or not key then return nil, "missing" end
	local okIndex, value = pcall(function () return dict[key] end)
	if okIndex and value then return value, "indexer" end
	local okContains, contains = pcall(function () return dict.ContainsKey(key) end)
	if okContains and contains then
		local okContainedIndex, containedValue = pcall(function () return dict[key] end)
		if okContainedIndex and containedValue then return containedValue, "contains+indexer" end
	end
	local okEnum, enumValue = pcall(function ()
		for pair in dict do
			local pairKey = OrdersSafeGet(pair, "Key") or OrdersSafeGet(pair, "key")
			local pairValue = OrdersSafeGet(pair, "Value") or OrdersSafeGet(pair, "value")
			if pairKey == key then return pairValue end
		end
		return nil
	end)
	if okEnum and enumValue then return enumValue, "enumerator" end
	return nil, okIndex and "miss" or tostring(value)
end

local function EntryBuildConnectedDockingRouteCandidate(character, sourceSub, targetSub, orderName)
	local sourcePorts = OrdersSafeGet(sourceSub, "ConnectedDockingPorts")
	local targetPorts = OrdersSafeGet(targetSub, "ConnectedDockingPorts")
	local sourcePort, sourceMethod = EntryDictionaryGet(sourcePorts, targetSub)
	local targetPort, targetMethod = EntryDictionaryGet(targetPorts, sourceSub)
	if sourcePort and not targetPort then
		targetPort = OrdersSafeGet(sourcePort, "DockingTarget")
		targetMethod = "source DockingTarget"
	end
	if targetPort and not sourcePort then
		sourcePort = OrdersSafeGet(targetPort, "DockingTarget")
		sourceMethod = "target DockingTarget"
	end

	local sourceItem = EntryDockingPortItem(sourcePort)
	local targetItem = EntryDockingPortItem(targetPort)
	if sourceItem and targetItem and OrdersSafeGet(sourceItem, "Submarine") == targetSub and OrdersSafeGet(targetItem, "Submarine") == sourceSub then
		sourcePort, targetPort = targetPort, sourcePort
		sourceItem, targetItem = targetItem, sourceItem
		sourceMethod = tostring(sourceMethod) .. "/swapped"
		targetMethod = tostring(targetMethod) .. "/swapped"
	end

	PrintOrdersStepInfo(orderName .. ": connected docking dictionary scan sourceCount=" .. EntryDictionaryCountText(sourcePorts) .. " targetCount=" .. EntryDictionaryCountText(targetPorts) .. " sourceMethod=" .. tostring(sourceMethod) .. " targetMethod=" .. tostring(targetMethod) .. " sourcePort=" .. OrdersEntityName(sourceItem) .. " targetPort=" .. OrdersEntityName(targetItem))
	if sourceItem and OrdersSafeGet(sourceItem, "Submarine") == sourceSub and targetPort then
		local route = EntryBuildDockedRouteCandidate(character, sourceSub, targetSub, sourcePort, sourceItem, targetPort, orderName)
		if route then return route end
	end
	return nil
end

local function EntryCollectDockingPortsForSub(sub)
	local ports = {}
	if not sub or not Item or not Item.ItemList then return ports end
	for item in Item.ItemList do
		if item and not OrdersSafeGet(item, "Removed") and OrdersSafeGet(item, "Submarine") == sub then
			local port = EntryGetDockingPortComponent(item)
			if port then
				table.insert(ports, { port = port, item = item })
			end
		end
	end
	return ports
end

local function EntryFindSpatialDockingRoute(character, sourceSub, targetSub, orderName)
	local sourcePorts = EntryCollectDockingPortsForSub(sourceSub)
	local targetPorts = EntryCollectDockingPortsForSub(targetSub)
	local bestRoute = nil
	local bestScore = math.huge
	local pairCount = 0
	local maxPortDistSq = 250000

	for _, sourceEntry in ipairs(sourcePorts) do
		for _, targetEntry in ipairs(targetPorts) do
			if OrdersSafeGet(sourceEntry.port, "IsHorizontal") == OrdersSafeGet(targetEntry.port, "IsHorizontal") then
				local sourcePos = OrdersSafeGet(sourceEntry.item, "WorldPosition")
				local targetPos = OrdersSafeGet(targetEntry.item, "WorldPosition")
				local portDistSq = DistanceSquared(sourcePos, targetPos)
				if portDistSq < maxPortDistSq then
					pairCount = pairCount + 1
					local route = EntryBuildDockedRouteCandidate(character, sourceSub, targetSub, sourceEntry.port, sourceEntry.item, targetEntry.port, orderName)
					if route then
						local score = portDistSq + (tonumber(route.distSq) or math.huge) * 0.01
						PrintOrdersStepInfo(orderName .. ": spatial docking candidate[" .. tostring(pairCount) .. "] sourcePort=" .. OrdersEntityName(sourceEntry.item) .. " targetPort=" .. OrdersEntityName(targetEntry.item) .. " sourcePos=" .. OrdersVectorText(sourcePos) .. " targetPos=" .. OrdersVectorText(targetPos) .. " portDistSq=" .. tostring(portDistSq) .. " score=" .. tostring(score) .. " route={" .. EntryDockedRouteText(route) .. "}")
						if score < bestScore then
							bestScore = score
							bestRoute = route
						end
					end
				end
			end
		end
	end

	PrintOrdersStepInfo(orderName .. ": spatial docking scan sourcePorts=" .. tostring(#sourcePorts) .. " targetPorts=" .. tostring(#targetPorts) .. " closePairs=" .. tostring(pairCount) .. " selected=" .. OrdersEntityName(OrdersSafeGet(bestRoute, "sourcePortItem")) .. " score=" .. tostring(bestScore))
	return bestRoute
end

local function FindDockedEntryRoute(character, sourceSub, targetSub, orderName)
	if not character or not sourceSub or not targetSub or sourceSub == targetSub or not Item or not Item.ItemList then return nil end
	local bestRoute = nil
	local candidateCount = 0
	local sourcePortCount = 0
	local sourceTargetCount = 0
	local targetPortCount = 0
	local targetInverseCount = 0

	local function consider(route, sourceLabel)
		if not route then return end
		candidateCount = candidateCount + 1
		PrintOrdersStepInfo(orderName .. ": docked entry candidate[" .. tostring(candidateCount) .. "] source=" .. tostring(sourceLabel) .. " " .. EntryDockedRouteText(route))
		if not bestRoute or (tonumber(route.distSq) or math.huge) < (tonumber(bestRoute.distSq) or math.huge) then
			bestRoute = route
		end
	end

	consider(EntryBuildConnectedDockingRouteCandidate(character, sourceSub, targetSub, orderName), "connected-docking-dictionary")

	for item in Item.ItemList do
		if item and not OrdersSafeGet(item, "Removed") and OrdersSafeGet(item, "Submarine") == sourceSub then
			local sourcePort = EntryGetDockingPortComponent(item)
			local targetPort = OrdersSafeGet(sourcePort, "DockingTarget")
			if sourcePort then sourcePortCount = sourcePortCount + 1 end
			if targetPort then sourceTargetCount = sourceTargetCount + 1 end
			consider(EntryBuildDockedRouteCandidate(character, sourceSub, targetSub, sourcePort, item, targetPort, orderName), "source-port-scan")
		end
	end

	for item in Item.ItemList do
		if item and not OrdersSafeGet(item, "Removed") and OrdersSafeGet(item, "Submarine") == targetSub then
			local targetPort = EntryGetDockingPortComponent(item)
			local sourcePort = OrdersSafeGet(targetPort, "DockingTarget")
			local sourceItem = EntryDockingPortItem(sourcePort)
			if targetPort then targetPortCount = targetPortCount + 1 end
			if sourcePort then targetInverseCount = targetInverseCount + 1 end
			if sourceItem and OrdersSafeGet(sourceItem, "Submarine") == sourceSub then
				consider(EntryBuildDockedRouteCandidate(character, sourceSub, targetSub, sourcePort, sourceItem, targetPort, orderName), "target-port-inverse-scan")
			end
		end
	end

	if not bestRoute then
		consider(EntryFindSpatialDockingRoute(character, sourceSub, targetSub, orderName), "spatial-port-pair-scan")
	end

	if bestRoute then
		PrintOrdersStepInfo(orderName .. ": selected docked entry route " .. EntryDockedRouteText(bestRoute))
	else
		PrintOrdersStepInfo(orderName .. ": no engaged docking-port route between sourceSub=" .. OrdersEntityName(sourceSub) .. " and targetSub=" .. OrdersEntityName(targetSub) .. " candidates=" .. tostring(candidateCount) .. " sourcePorts=" .. tostring(sourcePortCount) .. " sourceDockingTargets=" .. tostring(sourceTargetCount) .. " targetPorts=" .. tostring(targetPortCount) .. " targetInverseTargets=" .. tostring(targetInverseCount))
	end
	return bestRoute
end

local function EnterGeneratedSubInterior(source, character, remaining_orders, orderName, displayName, targetSub, targetWpOverride, exteriorReferenceOverride)
	if not character or not OrdersSafeGet(character, "AIController") then return end
	DismissChatMovementOrders(character, "before " .. tostring(orderName or "generated-sub entry"))
	local previousCleanup = AI_NPC.Orders.EntryCleanupArtifacts
	if previousCleanup then
		pcall(previousCleanup)
		AI_NPC.Orders.EntryCleanupArtifacts = nil
	end
	AI_NPC.Orders.EntryRunId = (AI_NPC.Orders.EntryRunId or 0) + 1
	local entryRunId = AI_NPC.Orders.EntryRunId
	AI_NPC.Orders.EntryDiag = { active = true, runId = entryRunId, characterId = OrdersSafeGet(character, "ID"), orderName = orderName, targetSub = targetSub, objectiveActCounts = {} }
	local entryChatOrder = nil
	local gapApproachIconShown = false
	local currentTargetIconWaypoint = nil
	local currentTargetVisual = nil
	local currentTargetVisualByLabel = {}
	local function RemoveCurrentTargetVisualRecord(visual, reason)
		if not visual then return end
		local visualWaypoint = visual.tempWaypoint
		currentTargetVisualByLabel[tostring(visual.label)] = nil
		if currentTargetVisual == visual then
			currentTargetVisual = nil
		end
		RemoveEntryIconVisualWithWaypoint(visual, orderName, reason)
		if currentTargetIconWaypoint == visualWaypoint then
			currentTargetIconWaypoint = nil
		end
	end
	local function ClearCurrentTargetMarker(reason)
		local visual = currentTargetVisual
		currentTargetVisual = nil
		if visual then
			RemoveCurrentTargetVisualRecord(visual, reason)
		end
		if currentTargetIconWaypoint then
			RemoveTemporaryEntryWaypoint(currentTargetIconWaypoint, orderName)
		end
		currentTargetIconWaypoint = nil
	end
	local function ClearTargetMarkerLabel(label, reason)
		local visual = currentTargetVisualByLabel[tostring(label)]
		if visual then
			RemoveCurrentTargetVisualRecord(visual, reason)
		end
	end
	local function CleanupEntryArtifacts()
		if AI_NPC.Orders.EntryDiag and AI_NPC.Orders.EntryDiag.runId == entryRunId then
			AI_NPC.Orders.EntryDiag.active = false
		end
		if entryChatOrder then
			pcall(function () entryChatOrder.ForceHighestPriority = false end)
			pcall(function () entryChatOrder.KeepActiveWithoutSubObjectives = false end)
		end
		ClearCurrentTargetMarker("cleanup")
		ClearTargetMarkerLabel("through gap", "cleanup")
		ClearTargetMarkerLabel("interior waypoint", "cleanup")
		ClearEntryGapVisual(orderName)
		if AI_NPC.Orders.EntryCleanupArtifacts == CleanupEntryArtifacts then
			AI_NPC.Orders.EntryCleanupArtifacts = nil
		end
	end
	local function CompleteEntryScript(reason)
		ClearTargetMarkerLabel("interior waypoint", "script completion: " .. tostring(reason))
		CleanupEntryArtifacts()
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
	end
	AI_NPC.Orders.EntryCleanupArtifacts = CleanupEntryArtifacts
	local function IsCurrentEntryRun()
		if AI_NPC.Orders.EntryRunId ~= entryRunId then
			CleanupEntryArtifacts()
			return false
		end
		
		
		
		if entryChatOrder then
			local ok, currentChatOrder = pcall(function () return GetChatCommandsOrder(character) end)
			if not ok or currentChatOrder ~= entryChatOrder then
				CleanupEntryArtifacts()
				return false
			end
		end
		return true
	end

	if not targetSub then
		DebugOrdersSpeak(character, "Could not find a " .. displayName .. ". Skipping.")
		PrintOrdersFailInfo(orderName .. ": target submarine not found")
		if AI_NPC.Orders.EntryDiag and AI_NPC.Orders.EntryDiag.runId == entryRunId then
			AI_NPC.Orders.EntryDiag.active = false
		end
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		return
	end

	PrintOrdersStepInfo(orderName .. ": bot=" .. OrdersEntityName(character) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
	PrintOrdersStepInfo(orderName .. ": target=" .. OrdersEntityName(targetSub) .. " worldPos=" .. OrdersVectorText(OrdersSafeGet(targetSub, "WorldPosition")))
	PrintOrdersStepInfo(orderName .. ": route build=vanilla-swim-node-progress-diag-v29-suppress-find-safety")

	local targetWp = targetWpOverride or FindBestInteriorWaypoint(character, targetSub, orderName)
	if not targetWp then
		DebugOrdersSpeak(character, "Could not find a way inside the " .. displayName .. ". Skipping.")
		PrintOrdersFailInfo(orderName .. ": no interior waypoint found on " .. OrdersEntityName(targetSub))
		if AI_NPC.Orders.EntryDiag and AI_NPC.Orders.EntryDiag.runId == entryRunId then
			AI_NPC.Orders.EntryDiag.active = false
		end
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		return
	end
	if targetWpOverride then
		PrintOrdersStepInfo(orderName .. ": using provided final interior waypoint target=" .. OrdersEntityName(targetWp) .. " worldPos=" .. OrdersVectorText(OrdersSafeGet(targetWp, "WorldPosition")) .. " hull=" .. OrdersEntityName(OrdersSafeGet(targetWp, "CurrentHull")))
	end

	local targetHull = OrdersSafeGet(targetWp, "CurrentHull")
	PrintOrdersStepInfo(orderName .. ": selected waypoint=" .. OrdersEntityName(targetWp) .. " worldPos=" .. OrdersVectorText(OrdersSafeGet(targetWp, "WorldPosition")) .. " hull=" .. OrdersEntityName(targetHull) .. " targetSub=" .. OrdersEntityName(OrdersSafeGet(targetWp, "Submarine")))

	local manager = character.AIController.ObjectiveManager
	local chatorder = GetOrCreateChatCommandsOrder(character, source)
	entryChatOrder = chatorder
	pcall(function () chatorder.Hurry = true end)
	pcall(function () chatorder.ForceHighestPriority = true end)
	pcall(function () chatorder.Priority = 120 end)
	pcall(function () chatorder.KeepActiveWithoutSubObjectives = true end)
	PrintOrdersStepInfo(orderName .. ": DIAG entry tracking start runId=" .. tostring(entryRunId) .. " characterId=" .. tostring(OrdersSafeGet(character, "ID")) .. " snapshot=" .. OrdersCharacterDiagSnapshot(character))
	local lastAnnouncedEntryTarget = nil
	local function RetireEntrySubObjective(objective, reason)
		if not objective then return end
		local objectiveText = OrdersObjectiveDiagText(objective)
		local removedOk, removedErr = pcall(function () chatorder.RemoveSubObjective(objective) end)
		if removedOk then
			PrintOrdersStepInfo(orderName .. ": retired subobjective reason=" .. tostring(reason) .. " objective={" .. objectiveText .. "}")
			return
		end
		pcall(function () objective.Abandon = true end)
		pcall(function () objective.IsCompleted = true end)
		pcall(function () objective.Priority = 0 end)
		pcall(function () objective.BasePriority = 0 end)
		PrintOrdersFailInfo(orderName .. ": could not remove subobjective directly; marked inactive reason=" .. tostring(reason) .. " err=" .. tostring(removedErr) .. " objective={" .. objectiveText .. "}")
	end

	local function AnnounceEntryTarget(label, targetEntity, targetPos)
		if not IsCurrentEntryRun() then return end
		local name = OrdersEntityName(targetEntity)
		local pos = targetPos or OrdersSafeGet(targetEntity, "WorldPosition")
		local posText = OrdersVectorText(pos)
		local key = tostring(label) .. "|" .. tostring(name) .. "|" .. tostring(posText)
		if lastAnnouncedEntryTarget == key then return end
		lastAnnouncedEntryTarget = key
		PrintOrdersStepInfo(orderName .. ": target changed -> " .. tostring(label) .. " target=" .. tostring(name) .. " pos=" .. tostring(posText))
		DebugOrdersSpeak(character, "Target changed: " .. tostring(label) .. " " .. tostring(name) .. " " .. tostring(posText) .. ".")
	end

	local lastSuppressedSafetyLogTick = nil
	local function SuppressEntrySafetyObjective(reason, tick)
		if not manager then return end
		local ok, active = pcall(function () return manager.GetCurrentObjective() end)
		if not ok or not active then return end
		local isFindSafety = false
		pcall(function ()
			isFindSafety = LuaUserData.IsTargetType(active, "Barotrauma.AIObjectiveFindSafety")
		end)
		if not isFindSafety and string.find(tostring(active), "AIObjectiveFindSafety", 1, true) then
			isFindSafety = true
		end
		if not isFindSafety then return end
		pcall(function () active.Abandon = true end)
		pcall(function () active.IsCompleted = true end)
		pcall(function () active.Priority = 0 end)
		pcall(function () active.BasePriority = 0 end)
		pcall(function () character.AIController.SteeringManager.Reset() end)
		if tick == nil or tick == 1 or tick == 30 or tick == 60 or tick == 120 or tick == 240 or tick == 400 or tick == 800 then
			local key = tostring(reason) .. ":" .. tostring(tick)
			if lastSuppressedSafetyLogTick ~= key then
				lastSuppressedSafetyLogTick = key
				PrintOrdersStepInfo(orderName .. ": suppressed competing find-safety objective during entry phase=" .. tostring(reason) .. " tick=" .. tostring(tick) .. " objective={" .. OrdersObjectiveDiagText(active) .. "} snapshot=" .. OrdersCharacterDiagSnapshot(character))
			end
		end
	end

	local function queueInteriorGoto()
		if not IsCurrentEntryRun() then return end
		local gotoObjective = AIObjectiveGoTo(targetWp, character, manager, true)
		ConfigureEntryGoTo(gotoObjective)
		gotoObjective.CloseEnough = 160
		local interiorFinished = false

		local function finishInterior(reason)
			if interiorFinished or not IsCurrentEntryRun() then return end
			interiorFinished = true
			pcall(function () character.AIController.SteeringManager.Reset() end)
			DebugOrdersSpeak(character, "Reached the " .. displayName .. ".")
			PrintOrdersStepInfo(orderName .. ": reached interior waypoint (" .. tostring(reason) .. ") botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
			CompleteEntryScript("interior reached: " .. tostring(reason))
		end

		gotoObjective.Completed.add(function ()
			finishInterior("objective completed")
		end)

		gotoObjective.Abandoned.add(function ()
			if interiorFinished or not IsCurrentEntryRun() then return end
			PrintOrdersFailInfo(orderName .. ": interior goto abandoned for " .. OrdersEntityName(targetSub) .. " botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
			CompleteEntryScript("interior abandoned")
		end)

		PrintOrdersStepInfo(orderName .. ": queueing interior goto target=" .. OrdersEntityName(targetWp) .. " pos=" .. OrdersVectorText(OrdersSafeGet(targetWp, "WorldPosition")))
		AnnounceEntryTarget("interior waypoint", targetWp)
		if not IsCurrentEntryRun() then return end
		chatorder.AddNewSubObjective(gotoObjective, true)
		UpdateOrderTooltip(chatorder.identifier, character, "Entering " .. displayName .. ".")
		local interiorTicks = 0
		local interiorTickMs = 250
		local function interiorWatchdog()
			if interiorFinished or not IsCurrentEntryRun() then return end
			interiorTicks = interiorTicks + 1
			local pos = OrdersSafeGet(character, "WorldPosition")
			local targetPos = OrdersSafeGet(targetWp, "WorldPosition")
			local currentHull = OrdersSafeGet(character, "CurrentHull")
			local currentSub = OrdersSafeGet(character, "Submarine")
			local distSq = DistanceSquared(pos, targetPos)
			if interiorTicks == 4 or interiorTicks == 12 or interiorTicks == 24 or interiorTicks == 40 or interiorTicks == 60 then
				PrintOrdersStepInfo(orderName .. ": interior goto watchdog " .. tostring(interiorTicks * interiorTickMs) .. "ms distSq=" .. tostring(distSq) .. " botHull=" .. OrdersEntityName(currentHull) .. " botSub=" .. OrdersEntityName(currentSub) .. " botPos=" .. OrdersVectorText(pos) .. " target=" .. OrdersVectorText(targetPos))
			end
			
			
			
			
			if currentSub == targetSub and currentHull ~= nil and distSq < 48400 then
				finishInterior("watchdog near target")
				return
			end
			if interiorTicks >= 80 then
				if currentSub == targetSub and currentHull ~= nil then
					finishInterior("watchdog inside target sub timeout")
				else
					PrintOrdersFailInfo(orderName .. ": interior goto watchdog timeout outside target; botHull=" .. OrdersEntityName(currentHull) .. " botSub=" .. OrdersEntityName(currentSub) .. " botPos=" .. OrdersVectorText(pos) .. " distSq=" .. tostring(distSq))
					CompleteEntryScript("interior timeout outside target")
				end
				return
			end
			Timer.Wait(interiorWatchdog, interiorTickMs)
		end
		Timer.Wait(interiorWatchdog, interiorTickMs)
	end

	local exteriorReferenceWp = exteriorReferenceOverride or targetWp
	if exteriorReferenceOverride then
		PrintOrdersStepInfo(orderName .. ": using provided airlock/exterior reference waypoint=" .. OrdersEntityName(exteriorReferenceWp) .. " worldPos=" .. OrdersVectorText(OrdersSafeGet(exteriorReferenceWp, "WorldPosition")) .. " hull=" .. OrdersEntityName(OrdersSafeGet(exteriorReferenceWp, "CurrentHull")))
	end
	local targetExteriorWp = FindBestExteriorWaypoint(character, targetSub, exteriorReferenceWp, orderName)
	local targetEntryHull = FindBestEntryHull(character, targetSub, orderName)
	local targetEntryGap = FindBestEntryGap(character, targetSub, targetEntryHull, targetExteriorWp, orderName)
	ClearEntryGapVisual(orderName)
	local targetAirlockDoorRoute = FindBestAirlockDoorRoute(character, targetSub, targetEntryHull, targetExteriorWp, orderName)
	local function ShowGapApproachIcon()
		if gapApproachIconShown or not targetEntryGap then return end
		gapApproachIconShown = true
		HighlightEntryGapVisual(targetEntryGap, orderName, targetSub, character)
	end
	local entryDiagSourceSub = nil
	local entryDiagSourceExteriorWp = nil
	local entryDiagSourceExteriorPos = nil
	local function FindEntryDiagHomeSub()
		local bestFriendly = nil
		local bestFriendlyDistSq = math.huge
		local bestAny = nil
		local bestAnyDistSq = math.huge
		local charPos = OrdersSafeGet(character, "WorldPosition")
		if not Submarine or not Submarine.Loaded then return nil, "none" end
		for sub in Submarine.Loaded do
			if sub and sub ~= targetSub then
				local subPos = OrdersSafeGet(sub, "WorldPosition")
				local distSq = DistanceSquared(charPos, subPos)
				if distSq < bestAnyDistSq then
					bestAny = sub
					bestAnyDistSq = distSq
				end
				if OrdersSafeGet(sub, "TeamID") == OrdersSafeGet(character, "TeamID") and distSq < bestFriendlyDistSq then
					bestFriendly = sub
					bestFriendlyDistSq = distSq
				end
			end
		end
		if bestFriendly then return bestFriendly, "nearest friendly non-target sub" end
		if bestAny then return bestAny, "nearest non-target sub" end
		return nil, "none"
	end

	local function queueTargetEntryHullGoto()
		if targetEntryHull then
			local entryPos = OrdersSafeGet(targetEntryHull, "WorldPosition")

			local function queueFinalEntryHull(reason)
				if targetEntryGap then
					local gap = targetEntryGap
					local flowHull = OrdersSafeGet(gap, "FlowTargetHull") or targetEntryHull
					local gapPos = OrdersSafeGet(gap, "WorldPosition")
					local insideDoor = (targetAirlockDoorRoute and targetAirlockDoorRoute.guessedDoor) or GetEntryGapDoorItem(gap)
					local insideDoorComponent = GetDoorComponentForEntity(insideDoor)
					local gapDoorComponent = GetEntryGapDoorItem(gap)
					local gapDoorOpenComponent = GetDoorComponentForEntity(gapDoorComponent)
					local doorPos = OrdersSafeGet(insideDoor, "WorldPosition")
					local flowHullPos = OrdersSafeGet(flowHull, "WorldPosition") or entryPos
					local steerTargetPos = doorPos or flowHullPos
					local steerTargetDir = nil
					if gapPos and steerTargetPos then
						steerTargetDir = EntryNormalizeVector(steerTargetPos - gapPos)
					end
					if gapPos and not steerTargetDir then
						steerTargetPos = flowHullPos or entryPos
					end
					
					
					
					
					local tunnelAxisTarget = steerTargetPos or flowHullPos or entryPos
					local tunnelDir = gapPos and tunnelAxisTarget and EntryNormalizeVector(tunnelAxisTarget - gapPos)
					if not tunnelDir and gapPos and entryPos then
						tunnelDir = EntryNormalizeVector(entryPos - gapPos)
					end
					local outerStagePos = gapPos
					local throughStagePos = gapPos
					local innerStagePos = steerTargetPos or flowHullPos or entryPos or gapPos
					if tunnelDir and gapPos then
						outerStagePos = gapPos - tunnelDir * 140.0
						throughStagePos = gapPos + tunnelDir * 80.0
					end
					local tunnelStage = 1
					
					
					
					
					
					local selectedAiTargetEntity = insideDoor or gapDoorComponent or flowHull
					local selectedAiTarget = OrdersSafeGet(selectedAiTargetEntity, "AiTarget")
					
					
					
					
					
					
					
					local gapContinued = false
					local gapTicks = 0
					local gapTickMs = 50
					local gapMaxTicks = 400 
					local gapRayTicks = 0
					local lastGapRayInfo = "none"

					local function continueAfterGap(reason2)
						if gapContinued or not IsCurrentEntryRun() then return end
						gapContinued = true
						pcall(function () character.AIController.SteeringManager.Reset() end)
						PrintOrdersStepInfo(orderName .. ": direct gap tunnel continue (" .. tostring(reason2) .. "); queueing interior leg. gap=" .. OrdersEntityName(gap) .. " botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
						ClearTargetMarkerLabel("through gap", "gap tunnel handoff")
						if IsCurrentEntryRun() then queueInteriorGoto() end
					end

					local function steerGapStep()
						if gapContinued or not IsCurrentEntryRun() then return end
						gapTicks = gapTicks + 1
						SuppressEntrySafetyObjective("direct gap tunnel", gapTicks)
						local pos = OrdersSafeGet(character, "WorldPosition")
						local currentHull = OrdersSafeGet(character, "CurrentHull")
						local currentSub = OrdersSafeGet(character, "Submarine")
						local gapDistSq = DistanceSquared(pos, gapPos)
						local entryDistSq = DistanceSquared(pos, entryPos)
						local currentStageTarget = innerStagePos
						local currentStageHull = targetEntryHull
						if tunnelStage == 1 then
							currentStageTarget = outerStagePos
							currentStageHull = nil
						elseif tunnelStage == 2 then
							currentStageTarget = throughStagePos
							currentStageHull = targetEntryHull
						end
						local stageDistSq = DistanceSquared(pos, currentStageTarget)
						local stageReached, stageProgressInfo = EntryGetVanillaSwimProgress(character, currentStageTarget, currentStageHull)
						local nextStageVisible = false
						local nextStageSightInfo = nil
						if tunnelStage == 1 then
							nextStageVisible, nextStageSightInfo = EntryHasDirectTargetSight(pos, throughStagePos, targetSub)
						elseif tunnelStage == 2 then
							nextStageVisible, nextStageSightInfo = EntryHasDirectTargetSight(pos, innerStagePos, targetSub)
						end
						if tunnelStage == 1 and stageReached then
							tunnelStage = 2
							PrintOrdersStepInfo(orderName .. ": direct gap tunnel stage advance outer-align -> through-gap. botPos=" .. OrdersVectorText(pos) .. " nextTarget=" .. OrdersVectorText(throughStagePos) .. " stageDistSq=" .. tostring(stageDistSq) .. " stageProgress=" .. tostring(stageProgressInfo) .. " nextStageVisible=" .. tostring(nextStageVisible) .. " nextStageSight=" .. tostring(nextStageSightInfo))
							AnnounceEntryTarget("through gap", gap, throughStagePos)
							currentStageTarget = throughStagePos
							currentStageHull = targetEntryHull
							stageDistSq = DistanceSquared(pos, currentStageTarget)
							stageReached, stageProgressInfo = EntryGetVanillaSwimProgress(character, currentStageTarget, currentStageHull)
						elseif tunnelStage == 2 and stageReached then
							tunnelStage = 3
							PrintOrdersStepInfo(orderName .. ": direct gap tunnel stage advance through-gap -> inner-door. botPos=" .. OrdersVectorText(pos) .. " nextTarget=" .. OrdersVectorText(innerStagePos) .. " stageDistSq=" .. tostring(stageDistSq) .. " stageProgress=" .. tostring(stageProgressInfo) .. " nextStageVisible=" .. tostring(nextStageVisible) .. " nextStageSight=" .. tostring(nextStageSightInfo) .. " botSub=" .. OrdersEntityName(currentSub))
							ClearTargetMarkerLabel("through gap", "through gap reached")
							AnnounceEntryTarget("inner door", insideDoor or flowHull, innerStagePos)
							currentStageTarget = innerStagePos
							currentStageHull = targetEntryHull
							stageDistSq = DistanceSquared(pos, currentStageTarget)
							stageReached, stageProgressInfo = EntryGetVanillaSwimProgress(character, currentStageTarget, currentStageHull)
						end
						if gapTicks == 1 or gapTicks == 30 or gapTicks == 60 or gapTicks == 100 or gapTicks == 160 or gapTicks == 220 or gapTicks == 300 or gapTicks == 400 then
							PrintOrdersStepInfo(orderName .. ": direct gap tunnel watchdog " .. tostring(gapTicks * gapTickMs) .. "ms stage=" .. tostring(tunnelStage) .. " stageTarget=" .. OrdersVectorText(currentStageTarget) .. " stageDistSq=" .. tostring(stageDistSq) .. " stageReached=" .. tostring(stageReached) .. " stageProgress=" .. tostring(stageProgressInfo) .. " nextStageVisible=" .. tostring(nextStageVisible) .. " nextStageSight=" .. tostring(nextStageSightInfo) .. " gap=" .. OrdersEntityName(gap) .. " flowHull=" .. OrdersEntityName(flowHull) .. " hull=" .. OrdersEntityName(currentHull) .. " botSub=" .. OrdersEntityName(currentSub) .. " botPos=" .. OrdersVectorText(pos) .. " gapDistSq=" .. tostring(gapDistSq) .. " entryDistSq=" .. tostring(entryDistSq) .. " gapRayTicks=" .. tostring(gapRayTicks) .. " lastGapRay=" .. tostring(lastGapRayInfo))
						end
						
						
						
						
						
						
						if currentHull == targetEntryHull or (currentSub == targetSub and currentHull ~= nil) then
							continueAfterGap("target hull reached " .. tostring(gapTicks * gapTickMs) .. "ms")
							return
						end
						if currentSub == targetSub and currentHull == nil and (gapTicks == 1 or gapTicks == 30 or gapTicks == 60 or gapTicks == 100 or gapTicks == 160 or gapTicks == 220 or gapTicks == 300 or gapTicks == 400) then
							PrintOrdersStepInfo(orderName .. ": direct gap tunnel touched target sub but hull still nil; holding gap steering before interior handoff. botPos=" .. OrdersVectorText(pos) .. " gapDistSq=" .. tostring(gapDistSq) .. " entryDistSq=" .. tostring(entryDistSq))
						end
						if currentSub ~= nil and currentSub ~= targetSub then
							gapContinued = true
							PrintOrdersFailInfo(orderName .. ": direct gap tunnel pulled into non-target sub; restarting exterior gap approach instead of waiting for timeout. wrongSub=" .. OrdersEntityName(currentSub) .. " targetSub=" .. OrdersEntityName(targetSub) .. " botHull=" .. OrdersEntityName(currentHull) .. " botPos=" .. OrdersVectorText(pos) .. " gapDistSq=" .. tostring(gapDistSq) .. " entryDistSq=" .. tostring(entryDistSq))
							pcall(function () character.AIController.SteeringManager.Reset() end)
							if IsCurrentEntryRun() then queueTargetEntryHullGoto() end
							return
						end
						if gapTicks >= gapMaxTicks then
							PrintOrdersFailInfo(orderName .. ": direct gap tunnel timeout; falling back to manual short-entry hull steering. gap=" .. OrdersEntityName(gap) .. " botHull=" .. OrdersEntityName(currentHull) .. " botSub=" .. OrdersEntityName(currentSub) .. " botPos=" .. OrdersVectorText(pos) .. " gapDistSq=" .. tostring(gapDistSq) .. " entryDistSq=" .. tostring(entryDistSq))
							targetEntryGap = nil
							if IsCurrentEntryRun() then queueFinalEntryHull("direct gap tunnel timeout") end
							return
						end
						local ok, err = pcall(function ()
							
							
							
							if selectedAiTarget then
								character.AIController.SelectTarget(selectedAiTarget)
							end
							
							
							
							if gapDoorOpenComponent then
								pcall(function () gapDoorOpenComponent.ShouldBeOpen = true end)
								pcall(function () gapDoorOpenComponent.IsOpen = true end)
							end
							character.AIController.SteeringManager.Reset()
							
							
							
							
							local manualPos = currentStageTarget or innerStagePos or entryPos or gapPos
							local aimPos, gapRayInfo = EntryRaycastLineOfSightTarget(pos, manualPos, targetSub, tunnelDir, gapPos, true)
							if gapRayInfo then
								gapRayTicks = gapRayTicks + 1
								lastGapRayInfo = gapRayInfo .. " aim=" .. OrdersVectorText(aimPos)
							end
							local dir = EntryNormalizeVector(aimPos - pos) or EntryNormalizeVector(manualPos - pos)
							if not dir then return end
							AimEntryMovementAt(character, aimPos)
							character.AIController.SteeringManager.SteeringManual(1.0, dir * 10.0)
							
							
							
						end)
						if not ok then
							PrintOrdersFailInfo(orderName .. ": direct gap tunnel error; falling back to manual short-entry. err=" .. tostring(err))
							targetEntryGap = nil
							if IsCurrentEntryRun() then queueFinalEntryHull("direct gap tunnel error") end
							return
						end
						Timer.Wait(steerGapStep, gapTickMs)
					end

					if gapDoorOpenComponent then
						pcall(function () gapDoorOpenComponent.ShouldBeOpen = true end)
						pcall(function () gapDoorOpenComponent.IsOpen = true end)
					end
					PrintOrdersStepInfo(orderName .. ": starting staged outer-door tunnel entry gap=" .. OrdersEntityName(gap) .. " gapPos=" .. OrdersVectorText(gapPos) .. " flowHull=" .. OrdersEntityName(flowHull) .. " gapDoorComponent=" .. OrdersEntityName(gapDoorComponent) .. " gapDoorOpenComponent=" .. OrdersEntityName(gapDoorOpenComponent) .. " insideDoor=" .. OrdersEntityName(insideDoor) .. " insideDoorComponent=" .. OrdersEntityName(insideDoorComponent) .. " doorPos=" .. OrdersVectorText(doorPos) .. " outerStagePos=" .. OrdersVectorText(outerStagePos) .. " throughStagePos=" .. OrdersVectorText(throughStagePos) .. " innerStagePos=" .. OrdersVectorText(innerStagePos) .. " doorOpen=" .. tostring(OrdersSafeGet(insideDoorComponent, "IsOpen")) .. " selectedAiTargetEntity=" .. OrdersEntityName(selectedAiTargetEntity) .. " reason=" .. tostring(reason) .. " timeout=20000ms")
					AnnounceEntryTarget("outer gap", gap, outerStagePos)
					UpdateOrderTooltip(chatorder.identifier, character, "Entering " .. displayName .. " gap.")
					Timer.Wait(steerGapStep, gapTickMs)
					return
				end
				if targetAirlockDoorRoute and targetAirlockDoorRoute.outsideDoor then
					local route = targetAirlockDoorRoute
					local function queueDoorGoto(doorItem, label, onDone)
						local doorObjective = AIObjectiveGoTo(doorItem, character, manager, true)
						ConfigureEntryGoTo(doorObjective)
						doorObjective.CloseEnough = 120
						doorObjective.ExtraDistanceOutsideSub = 60
						doorObjective.ExtraDistanceWhileSwimming = 60
						
						
						
						
						doorObjective.Completed.add(function ()
							if not IsCurrentEntryRun() then return end
							PrintOrdersStepInfo(orderName .. ": reached airlock " .. label .. " door=" .. OrdersEntityName(doorItem) .. "; botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
							onDone()
						end)
						doorObjective.Abandoned.add(function ()
							if not IsCurrentEntryRun() then return end
							PrintOrdersFailInfo(orderName .. ": airlock " .. label .. " door goto abandoned; falling back to manual short entry. door=" .. OrdersEntityName(doorItem) .. " botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
							targetAirlockDoorRoute = nil
							if IsCurrentEntryRun() then queueFinalEntryHull("airlock " .. label .. " door abandoned") end
						end)
						PrintOrdersStepInfo(orderName .. ": queueing airlock " .. label .. " door goto door=" .. OrdersEntityName(doorItem) .. " pos=" .. OrdersVectorText(OrdersSafeGet(doorItem, "WorldPosition")) .. " reason=" .. tostring(reason))
						AnnounceEntryTarget("airlock " .. tostring(label) .. " door", doorItem)
						if not IsCurrentEntryRun() then return end
						chatorder.AddNewSubObjective(doorObjective, true)
						UpdateOrderTooltip(chatorder.identifier, character, "Entering " .. displayName .. " airlock.")
					end

					local function afterOutsideDoor()
						if OrdersSafeGet(character, "CurrentHull") == targetEntryHull or OrdersSafeGet(character, "Submarine") == targetSub then
							if route.innerDoor then
								queueDoorGoto(route.innerDoor, "inner", function ()
									PrintOrdersStepInfo(orderName .. ": airlock inner door completed; queueing interior leg")
									queueInteriorGoto()
								end)
							else
								PrintOrdersStepInfo(orderName .. ": airlock outside door completed and target hull/sub reached; queueing interior leg")
								queueInteriorGoto()
							end
						else
							PrintOrdersFailInfo(orderName .. ": airlock outside door completed but bot still outside target sub; falling back to manual short entry. botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")))
							targetAirlockDoorRoute = nil
							if IsCurrentEntryRun() then queueFinalEntryHull("airlock outside door completed outside") end
						end
					end

					PrintOrdersStepInfo(orderName .. ": using explicit airlock door route before interior goto outsideDoor=" .. OrdersEntityName(route.outsideDoor) .. " innerDoor=" .. OrdersEntityName(route.innerDoor))
					queueDoorGoto(route.outsideDoor, "outside", afterOutsideDoor)
					return
				end

				
				
				
				
				
				
				
				local entryContinued = false
				local entryTicks = 0
				local entryTickMs = 50
				local entryMaxTicks = 400 
				local nearEntryLogThresholdSq = 62500 

				local function continueAfterEntry(reason2)
					if entryContinued or not IsCurrentEntryRun() then return end
					entryContinued = true
					pcall(function () character.AIController.SteeringManager.Reset() end)
					PrintOrdersStepInfo(orderName .. ": manual short entry continue (" .. tostring(reason2) .. "); queueing interior leg. botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")) .. " entryDistSq=" .. tostring(DistanceSquared(OrdersSafeGet(character, "WorldPosition"), entryPos)))
					if IsCurrentEntryRun() then queueInteriorGoto() end
				end

				local function manualEntryStep()
					if entryContinued or not IsCurrentEntryRun() then return end
					entryTicks = entryTicks + 1
					SuppressEntrySafetyObjective("manual short entry", entryTicks)
					local pos = OrdersSafeGet(character, "WorldPosition")
					local currentHull = OrdersSafeGet(character, "CurrentHull")
					local currentSub = OrdersSafeGet(character, "Submarine")
					local entryDistSq = DistanceSquared(pos, entryPos)
					if entryTicks == 1 or entryTicks == 30 or entryTicks == 60 or entryTicks == 100 or entryTicks == 160 or entryTicks == 220 or entryTicks == 300 then
						PrintOrdersStepInfo(orderName .. ": manual short entry watchdog " .. tostring(entryTicks * entryTickMs) .. "ms hull=" .. OrdersEntityName(currentHull) .. " botSub=" .. OrdersEntityName(currentSub) .. " botPos=" .. OrdersVectorText(pos) .. " entryHull=" .. OrdersEntityName(targetEntryHull) .. " entryDistSq=" .. tostring(entryDistSq))
					end
					if currentHull == targetEntryHull or currentSub == targetSub then
						continueAfterEntry("target hull/sub reached " .. tostring(entryTicks * entryTickMs) .. "ms")
						return
					end
					if entryDistSq < nearEntryLogThresholdSq and (entryTicks == 30 or entryTicks == 60 or entryTicks == 100 or entryTicks == 160 or entryTicks == 220 or entryTicks == 300 or entryTicks == 400) then
						PrintOrdersStepInfo(orderName .. ": manual short entry near target but still outside; holding manual entry until target hull/sub. entryDistSq=" .. tostring(entryDistSq) .. " hull=" .. OrdersEntityName(currentHull) .. " botSub=" .. OrdersEntityName(currentSub))
					end
					if entryTicks >= entryMaxTicks then
						PrintOrdersFailInfo(orderName .. ": manual short entry timeout while still outside target hull/sub; stopping entry order instead of queueing interior goto that would path back to the source airlock. botHull=" .. OrdersEntityName(currentHull) .. " botSub=" .. OrdersEntityName(currentSub) .. " botPos=" .. OrdersVectorText(pos) .. " entryDistSq=" .. tostring(entryDistSq))
						DebugOrdersSpeak(character, "I reached the " .. displayName .. " exterior but couldn't get through the airlock.")
						CleanupEntryArtifacts()
						AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
						return
					end
					local ok, err = pcall(function ()
						local dir = Vector2.Normalize(entryPos - pos)
						character.AIController.SteeringManager.Reset()
						AimEntryMovementAt(character, entryPos)
						character.AIController.SteeringManager.SteeringManual(1.0, dir * 10.0)
						if character.AnimController and character.AnimController.InWater then
							
							
							character.AIController.SteeringManager.SteeringAvoid(0.05, 8, 25)
						end
					end)
					if not ok then
						PrintOrdersFailInfo(orderName .. ": manual short entry steering error: " .. tostring(err))
						continueAfterEntry("manual short entry steering error")
						return
					end
					Timer.Wait(manualEntryStep, entryTickMs)
				end

				PrintOrdersStepInfo(orderName .. ": queueing manual short entry hull=" .. OrdersEntityName(targetEntryHull) .. " reason=" .. tostring(reason) .. " pos=" .. OrdersVectorText(entryPos) .. " exteriorWp=" .. OrdersEntityName(targetExteriorWp) .. " exteriorWpPos=" .. OrdersVectorText(OrdersSafeGet(targetExteriorWp, "WorldPosition")) .. " requiresTargetHullOrSub=true nearLogDistSq=" .. tostring(nearEntryLogThresholdSq) .. " timeout=20000ms")
				AnnounceEntryTarget("entry hull", targetEntryHull, entryPos)
				UpdateOrderTooltip(chatorder.identifier, character, "Entering " .. displayName .. ".")
				Timer.Wait(manualEntryStep, entryTickMs)
			end

			
			
			
			
			
			
			
			local targetEntryDoorItem = (targetAirlockDoorRoute and targetAirlockDoorRoute.guessedDoor) or GetEntryGapDoorItem(targetEntryGap)
			
			
			
			
			local manualTarget = targetEntryGap or targetEntryDoorItem or targetExteriorWp or targetEntryHull
			local manualPos = OrdersSafeGet(manualTarget, "WorldPosition") or entryPos
			local manualTargetName = OrdersEntityName(manualTarget)
			local manualApproachMode = "direct"
			local manualGapPos = OrdersSafeGet(targetEntryGap, "WorldPosition")
			local manualTunnelDir = nil
			local manualNextStagePos = manualPos
			if targetEntryGap and manualGapPos then
				local tunnelAnchor = OrdersSafeGet(targetEntryDoorItem, "WorldPosition")
				local tunnelAnchorDir = nil
				if tunnelAnchor then
					tunnelAnchorDir = EntryNormalizeVector(tunnelAnchor - manualGapPos)
				end
				if not tunnelAnchorDir then
					tunnelAnchor = entryPos or OrdersSafeGet(targetEntryHull, "WorldPosition")
				end
				local tunnelDir = tunnelAnchorDir or (tunnelAnchor and EntryNormalizeVector(tunnelAnchor - manualGapPos))
				if tunnelDir then
					manualTunnelDir = tunnelDir
					manualNextStagePos = manualGapPos - tunnelDir * 140.0
					manualPos = manualGapPos - tunnelDir * 220.0
					manualApproachMode = "gap standoff"
				end
			end
			
			
			
			local manualStage = 1
			local manualStageLabel = "manual approach"
			local manualStageEntity = manualTarget
			local manualStageTarget = manualPos
			local manualStageHull = OrdersSafeGet(manualTarget, "CurrentHull")
			if targetEntryGap then
				manualStageHull = nil
			end
			local bestManualDistSq = math.huge
			local stuckTicks = 0
			local continued = false
			local manualTicks = 0
			local manualTickMs = 50
			local manualMaxTicks = 800 
			local rayAvoidTicks = 0
			local lastRayAvoidInfo = "none"
			local diagLastPos = nil
			local diagLastStageDistSq = nil
			local diagLastSourceDistSq = nil
			local function continueAfterManual(reason)
				if continued or not IsCurrentEntryRun() then return end
				continued = true
				pcall(function () character.AIController.SteeringManager.Reset() end)
				local pos = OrdersSafeGet(character, "WorldPosition")
				local manualDistSq = DistanceSquared(pos, manualPos)
				local entryDistSq = DistanceSquared(pos, entryPos)
				local nextStageDistSq = DistanceSquared(pos, manualNextStagePos)
				
				
				
				
				
				
				PrintOrdersStepInfo(orderName .. ": manual exterior approach continue (" .. tostring(reason) .. "); switching to direct gap tunnel before interior goto. botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(pos) .. " manualStage=" .. tostring(manualStage) .. " manualStageLabel=" .. tostring(manualStageLabel) .. " manualTarget=" .. manualTargetName .. " manualDistSq=" .. tostring(manualDistSq) .. " nextStageDistSq=" .. tostring(nextStageDistSq) .. " entryDistSq=" .. tostring(entryDistSq))
				if IsCurrentEntryRun() then queueFinalEntryHull(reason) end
			end

			local function manualApproachStep()
				if continued or not IsCurrentEntryRun() then return end
				manualTicks = manualTicks + 1
				SuppressEntrySafetyObjective("manual exterior approach", manualTicks)
				local pos = OrdersSafeGet(character, "WorldPosition")
				local manualDistSq = DistanceSquared(pos, manualPos)
				local entryDistSq = DistanceSquared(pos, entryPos)
				local gapDistSq = DistanceSquared(pos, manualGapPos)
				local nextStageDistSq = DistanceSquared(pos, manualNextStagePos)
				local manualStageDistSq = DistanceSquared(pos, manualStageTarget)
				local sourceExteriorDistSq = DistanceSquared(pos, entryDiagSourceExteriorPos)
				local diagMovementText = EntryDiagMovementText(diagLastPos, pos, diagLastStageDistSq, manualStageDistSq, diagLastSourceDistSq, sourceExteriorDistSq)
				local manualStageReached, manualStageProgressInfo = EntryGetVanillaSwimProgress(character, manualStageTarget, manualStageHull)
				local manualStageVisible, manualStageSightInfo = EntryHasDirectTargetSight(pos, manualStageTarget, targetSub, true)
				local nextStageVisible = false
				local nextStageSightInfo = nil
				local nextStageSkipVisible = false
				local nextStageSkipSightInfo = nil
				if targetEntryGap and manualNextStagePos then
					nextStageVisible, nextStageSightInfo = EntryHasDirectTargetSight(pos, manualNextStagePos, targetSub, true)
					nextStageSkipVisible, nextStageSkipSightInfo = EntryHasDirectTargetSight(pos, manualNextStagePos, targetSub, false)
				end
				local closeToTargetSub, closeToTargetSubInfo = EntryIsCloseToTargetSubVanilla(character, targetSub)
				if targetEntryGap and manualStage == 1 and nextStageSkipVisible and not closeToTargetSub then
					PrintOrdersStepInfo(orderName .. ": manual exterior approach vanilla outside skip manual approach -> outer gap. botPos=" .. OrdersVectorText(pos) .. " stageTarget=" .. OrdersVectorText(manualStageTarget) .. " stageDistSq=" .. tostring(manualStageDistSq) .. " stageProgress=" .. tostring(manualStageProgressInfo) .. " nextStageVisible=" .. tostring(nextStageVisible) .. " nextStageSight=" .. tostring(nextStageSightInfo) .. " nextStageSkipSight=" .. tostring(nextStageSkipSightInfo) .. " targetSubClose=" .. tostring(closeToTargetSub) .. " targetSubCloseInfo=" .. tostring(closeToTargetSubInfo))
					manualStage = 2
					manualStageLabel = "outer gap"
					manualStageEntity = targetEntryGap
					manualStageTarget = manualNextStagePos
					manualStageHull = nil
					AnnounceEntryTarget("outer gap", manualStageEntity, manualStageTarget)
					Timer.Wait(manualApproachStep, manualTickMs)
					return
				end
				if manualStageReached then
					if targetEntryGap and manualStage == 1 then
						PrintOrdersStepInfo(orderName .. ": manual exterior approach stage advance manual approach -> outer gap. botPos=" .. OrdersVectorText(pos) .. " stageTarget=" .. OrdersVectorText(manualStageTarget) .. " stageDistSq=" .. tostring(manualStageDistSq) .. " stageProgress=" .. tostring(manualStageProgressInfo) .. " nextStageVisible=" .. tostring(nextStageVisible) .. " nextStageSight=" .. tostring(nextStageSightInfo) .. " nextStageSkipSight=" .. tostring(nextStageSkipSightInfo) .. " targetSubClose=" .. tostring(closeToTargetSub) .. " targetSubCloseInfo=" .. tostring(closeToTargetSubInfo))
						manualStage = 2
						manualStageLabel = "outer gap"
						manualStageEntity = targetEntryGap
						manualStageTarget = manualNextStagePos
						manualStageHull = nil
						AnnounceEntryTarget("outer gap", manualStageEntity, manualStageTarget)
						Timer.Wait(manualApproachStep, manualTickMs)
						return
					end
					continueAfterManual("vanilla swim node reached " .. tostring(manualTicks * manualTickMs) .. "ms")
					return
				end
				local manualSteerTarget = manualStageLabel
				local manualSteerMode = manualStageVisible and "directLOS" or "raycast"
				local manualSteerPos = manualStageTarget
				local approachDistSq = manualStageDistSq
				local manualSwimSpeed = 10.0
				if approachDistSq < bestManualDistSq - 400 then
					bestManualDistSq = approachDistSq
					stuckTicks = 0
				else
					stuckTicks = stuckTicks + 1
				end
				if targetEntryGap and (stuckTicks == 40 or stuckTicks == 100 or stuckTicks == 200 or stuckTicks == 400) then
					PrintOrdersStepInfo(orderName .. ": manual exterior approach tracking slow progress. stuckMs=" .. tostring(stuckTicks * manualTickMs) .. " target=" .. manualTargetName .. " mode=" .. manualApproachMode .. " manualStage=" .. tostring(manualStage) .. " manualStageLabel=" .. tostring(manualStageLabel) .. " manualSteerTarget=" .. tostring(manualSteerTarget) .. " manualSteerMode=" .. tostring(manualSteerMode) .. " manualSwimSpeed=" .. tostring(manualSwimSpeed) .. " manualStageDistSq=" .. tostring(manualStageDistSq) .. " manualStageReached=" .. tostring(manualStageReached) .. " manualStageProgress=" .. tostring(manualStageProgressInfo) .. " manualStageVisible=" .. tostring(manualStageVisible) .. " manualStageSight=" .. tostring(manualStageSightInfo) .. " manualDistSq=" .. tostring(manualDistSq) .. " gapDistSq=" .. tostring(gapDistSq) .. " nextStageDistSq=" .. tostring(nextStageDistSq) .. " nextStageVisible=" .. tostring(nextStageVisible) .. " nextStageSight=" .. tostring(nextStageSightInfo) .. " nextStageSkipSight=" .. tostring(nextStageSkipSightInfo) .. " targetSubClose=" .. tostring(closeToTargetSub) .. " targetSubCloseInfo=" .. tostring(closeToTargetSubInfo) .. " bestApproachDistSq=" .. tostring(bestManualDistSq) .. " rayAvoidTicks=" .. tostring(rayAvoidTicks) .. " lastRayAvoid=" .. tostring(lastRayAvoidInfo) .. " botPos=" .. OrdersVectorText(pos))
				end
				if manualTicks == 1 or manualTicks == 30 or manualTicks == 60 or manualTicks == 120 or manualTicks == 200 or manualTicks == 300 or manualTicks == 440 or manualTicks == 600 or manualTicks == 800 then
					PrintOrdersStepInfo(orderName .. ": manual exterior approach watchdog " .. tostring(manualTicks * manualTickMs) .. "ms hull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(pos) .. " manualTarget=" .. manualTargetName .. " mode=" .. manualApproachMode .. " manualStage=" .. tostring(manualStage) .. " manualStageLabel=" .. tostring(manualStageLabel) .. " manualStageTarget=" .. OrdersVectorText(manualStageTarget) .. " manualStageDistSq=" .. tostring(manualStageDistSq) .. " manualStageReached=" .. tostring(manualStageReached) .. " manualStageProgress=" .. tostring(manualStageProgressInfo) .. " manualStageVisible=" .. tostring(manualStageVisible) .. " manualStageSight=" .. tostring(manualStageSightInfo) .. " manualSteerTarget=" .. tostring(manualSteerTarget) .. " manualSteerMode=" .. tostring(manualSteerMode) .. " manualSwimSpeed=" .. tostring(manualSwimSpeed) .. " manualDistSq=" .. tostring(manualDistSq) .. " gapDistSq=" .. tostring(gapDistSq) .. " nextStage=" .. OrdersVectorText(manualNextStagePos) .. " nextStageDistSq=" .. tostring(nextStageDistSq) .. " nextStageVisible=" .. tostring(nextStageVisible) .. " nextStageSight=" .. tostring(nextStageSightInfo) .. " nextStageSkipSight=" .. tostring(nextStageSkipSightInfo) .. " targetSubClose=" .. tostring(closeToTargetSub) .. " targetSubCloseInfo=" .. tostring(closeToTargetSubInfo) .. " entryDistSq=" .. tostring(entryDistSq) .. " rayAvoidTicks=" .. tostring(rayAvoidTicks) .. " lastRayAvoid=" .. tostring(lastRayAvoidInfo))
					PrintOrdersStepInfo(orderName .. ": DIAG manual sample " .. tostring(manualTicks * manualTickMs) .. "ms sourceSub=" .. OrdersEntityName(entryDiagSourceSub) .. " sourceExterior=" .. OrdersEntityName(entryDiagSourceExteriorWp) .. " sourceExteriorPos=" .. OrdersVectorText(entryDiagSourceExteriorPos) .. " sourceExteriorDistSq=" .. OrdersNumberText(sourceExteriorDistSq) .. " stageTarget=" .. OrdersVectorText(manualStageTarget) .. " stageDistSq=" .. OrdersNumberText(manualStageDistSq) .. " movement=" .. diagMovementText .. " snapshot=" .. OrdersCharacterDiagSnapshot(character))
					diagLastPos = pos
					diagLastStageDistSq = manualStageDistSq
					diagLastSourceDistSq = sourceExteriorDistSq
				end
				if manualTicks >= manualMaxTicks then
					PrintOrdersFailInfo(orderName .. ": manual exterior approach timeout; trying final entry hull fallback. botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(pos) .. " mode=" .. manualApproachMode .. " manualDistSq=" .. tostring(manualDistSq) .. " gapDistSq=" .. tostring(gapDistSq) .. " nextStageDistSq=" .. tostring(nextStageDistSq) .. " nextStageVisible=" .. tostring(nextStageVisible) .. " nextStageSight=" .. tostring(nextStageSightInfo) .. " entryDistSq=" .. tostring(entryDistSq) .. " rayAvoidTicks=" .. tostring(rayAvoidTicks) .. " lastRayAvoid=" .. tostring(lastRayAvoidInfo))
					continueAfterManual("manual timeout")
					return
				end
				local ok, err = pcall(function ()
					local dir, rayAvoidInfo = nil, nil
					if manualSteerMode == "directLOS" then
						dir = EntryNormalizeVector(manualSteerPos - pos)
					else
						dir, rayAvoidInfo = EntryRaycastApproachDirection(character, pos, manualSteerPos, targetSub)
					end
					if rayAvoidInfo then
						rayAvoidTicks = rayAvoidTicks + 1
						lastRayAvoidInfo = rayAvoidInfo
					end
					dir = dir or EntryNormalizeVector(manualSteerPos - pos) or EntryNormalizeVector(manualNextStagePos - pos) or EntryNormalizeVector(entryPos - pos)
					if not dir then return end
					local aimPos = (manualSteerMode == "directLOS") and manualSteerPos or (rayAvoidInfo and (pos + dir * 520.0) or manualSteerPos)
					character.AIController.SteeringManager.Reset()
					AimEntryMovementAt(character, aimPos)
					character.AIController.SteeringManager.SteeringManual(1.0, dir * manualSwimSpeed)
					if manualTicks == 1 or manualTicks == 30 or manualTicks == 60 or manualTicks == 120 or manualTicks == 200 or manualTicks == 300 or manualTicks == 440 or manualTicks == 600 or manualTicks == 800 then
						PrintOrdersStepInfo(orderName .. ": DIAG manual steering issued " .. tostring(manualTicks * manualTickMs) .. "ms dir=" .. OrdersVectorText(dir) .. " aimPos=" .. OrdersVectorText(aimPos) .. " cursor=" .. OrdersVectorText(OrdersSafeGet(character, "CursorPosition")) .. " steerMode=" .. tostring(manualSteerMode) .. " snapshot=" .. OrdersCharacterDiagSnapshot(character))
					end
					
					
					
					if character.AnimController and character.AnimController.InWater then
						if manualSteerMode ~= "directLOS" then
							if targetEntryGap then
								
								
								
								local avoidWeight = 8
								if rayAvoidInfo then
									avoidWeight = approachDistSq > 250000 and 6 or 12
								elseif nextStageVisible then
									avoidWeight = 3
								elseif approachDistSq <= 250000 then
									avoidWeight = 25
								end
								character.AIController.SteeringManager.SteeringAvoid(0.05, 8, avoidWeight)
							else
								character.AIController.SteeringManager.SteeringAvoid(0.05, 8, 25)
							end
						end
					end
				end)
				if not ok then
					PrintOrdersFailInfo(orderName .. ": manual exterior approach steering error: " .. tostring(err))
					continueAfterManual("manual steering error")
					return
				end
				Timer.Wait(manualApproachStep, manualTickMs)
			end

			PrintOrdersStepInfo(orderName .. ": queueing manual exterior approach target=" .. manualTargetName .. " pos=" .. OrdersVectorText(manualPos) .. " mode=" .. manualApproachMode .. " gapPos=" .. OrdersVectorText(manualGapPos) .. " nextStagePos=" .. OrdersVectorText(manualNextStagePos) .. " targetSub=" .. OrdersEntityName(targetSub) .. " tick=" .. tostring(manualTickMs) .. "ms timeout=40000ms stageProgress=vanilla-swim-node manualStage=" .. tostring(manualStage) .. " manualStageLabel=" .. tostring(manualStageLabel) .. " entryPos=" .. OrdersVectorText(entryPos))
			ShowGapApproachIcon()
			AnnounceEntryTarget("manual approach", manualTarget, manualPos)
			UpdateOrderTooltip(chatorder.identifier, character, "Swimming to " .. displayName .. ".")
			Timer.Wait(manualApproachStep, manualTickMs)
		else
			PrintOrdersFailInfo(orderName .. ": no return-style target entry hull; using direct interior goto")
			queueInteriorGoto()
		end
	end

	local function queueTargetExteriorGoto()
		local exteriorPos = OrdersSafeGet(targetExteriorWp, "WorldPosition")
		local exteriorTarget = targetExteriorWp
		if exteriorTarget then
			
			
			
			
			
			
			
			local swimObjective = AIObjectiveGoTo(exteriorTarget, character, manager, true)
			ConfigureEntryGoTo(swimObjective)
			swimObjective.UsePathingOutside = false
			
			
			
			swimObjective.CloseEnough = 220
			swimObjective.ExtraDistanceOutsideSub = 0
			swimObjective.ExtraDistanceWhileSwimming = 0

			local swimContinued = false
			local function continueAfterSwim(reason)
				if swimContinued then return end
				swimContinued = true
				RetireEntrySubObjective(swimObjective, "target-exterior handoff: " .. tostring(reason))
				pcall(function () character.AIController.SteeringManager.Reset() end)
				PrintOrdersStepInfo(orderName .. ": target-exterior swim continue (" .. tostring(reason) .. "); queueing target entry hull. botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")) .. " distSq=" .. tostring(DistanceSquared(OrdersSafeGet(character, "WorldPosition"), exteriorPos)))
				if IsCurrentEntryRun() then queueTargetEntryHullGoto() end
			end

			swimObjective.Completed.add(function ()
				continueAfterSwim("objective completed")
			end)

			swimObjective.Abandoned.add(function ()
				PrintOrdersFailInfo(orderName .. ": direct target exterior swim abandoned; trying target entry hull anyway. botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
				continueAfterSwim("objective abandoned")
			end)

			local function swimWatchdog(delayMs)
				Timer.Wait(function ()
					if swimContinued then return end
					local d = DistanceSquared(OrdersSafeGet(character, "WorldPosition"), exteriorPos)
					PrintOrdersStepInfo(orderName .. ": target-exterior swim watchdog " .. tostring(delayMs) .. "ms hull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")) .. " distSq=" .. tostring(d))
					if d < 160000 then
						continueAfterSwim("distance watchdog " .. tostring(delayMs) .. "ms")
					end
				end, delayMs)
			end

			PrintOrdersStepInfo(orderName .. ": queueing direct target exterior waypoint=" .. OrdersEntityName(exteriorTarget) .. " pos=" .. OrdersVectorText(exteriorPos) .. " targetSub=" .. OrdersEntityName(OrdersSafeGet(exteriorTarget, "Submarine")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " closeEnough=220 extras=0 watchdog=1500/3000/6000/10000/15000ms thresholdDistSq=160000 targetEntryHull=" .. OrdersEntityName(targetEntryHull) .. " targetEntryHullPos=" .. OrdersVectorText(OrdersSafeGet(targetEntryHull, "WorldPosition")))
			AnnounceEntryTarget("target exterior", exteriorTarget, exteriorPos)
			if not IsCurrentEntryRun() then return end
			chatorder.AddNewSubObjective(swimObjective, true)
			swimWatchdog(1500)
			swimWatchdog(3000)
			swimWatchdog(6000)
			swimWatchdog(10000)
			swimWatchdog(15000)
			UpdateOrderTooltip(chatorder.identifier, character, "Swimming to " .. displayName .. ".")
		else
			PrintOrdersFailInfo(orderName .. ": no target exterior world point; queueing target entry hull directly")
			queueTargetEntryHullGoto()
		end
	end

	local function queueDockedEntryRoute(route)
		if not route or not route.targetEntity then return false end
		local dockObjective = AIObjectiveGoTo(route.targetEntity, character, manager, true)
		ConfigureEntryGoTo(dockObjective)
		dockObjective.BasePriority = 120
		pcall(function () dockObjective.Priority = 120 end)
		dockObjective.CloseEnough = 50
		dockObjective.ExtraDistanceOutsideSub = 0
		dockObjective.ExtraDistanceWhileSwimming = 0
		dockObjective.AllowGoingOutside = false
		dockObjective.ForceHighestPriority = true
		dockObjective.SpeakIfFails = false

		local dockContinued = false
		local manualStarted = false
		local manualFinished = false
		local dockWatchdogTicks = 0
		local dockWatchdogTickMs = 250

		local function isInTargetSub()
			local currentHull = OrdersSafeGet(character, "CurrentHull")
			local currentSub = OrdersSafeGet(character, "Submarine")
			return currentSub == targetSub or OrdersSafeGet(currentHull, "Submarine") == targetSub
		end

		local function finishDockedRoute(reason)
			if manualFinished or not IsCurrentEntryRun() then return end
			manualFinished = true
			dockContinued = true
			pcall(function () character.AIController.SteeringManager.Reset() end)
			RetireEntrySubObjective(dockObjective, "docked route reached target: " .. tostring(reason))
			DebugOrdersSpeak(character, "Reached the " .. displayName .. ".")
			PrintOrdersStepInfo(orderName .. ": docked entry reached target sub (" .. tostring(reason) .. ") route={" .. EntryDockedRouteText(route) .. "} botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
			CompleteEntryScript("docked route reached target sub: " .. tostring(reason))
		end

		local function requestDockingDoors()
			EntryRequestDockingDoorOpen(route.sourceDoor)
			EntryRequestDockingDoorOpen(route.targetDoor)
		end

		local function startManualDockTransition(reason)
			if manualStarted or manualFinished or not IsCurrentEntryRun() then return end
			manualStarted = true
			dockContinued = true
			RetireEntrySubObjective(dockObjective, "docked route manual handoff: " .. tostring(reason))
			local manualTicks = 0
			local manualTickMs = 50
			local manualMaxTicks = 400
			local selectedAiTargetEntity = route.sourceDoorItem or route.sourcePortItem
			local selectedAiTarget = OrdersSafeGet(selectedAiTargetEntity, "AiTarget")
			local sourcePos = OrdersSafeGet(route.sourcePortItem, "WorldPosition") or route.targetPos
			local targetAimPos = OrdersSafeGet(route.targetPortItem, "WorldPosition") or OrdersSafeGet(route.targetDoorItem, "WorldPosition") or (sourcePos and (sourcePos + route.dir * 400.0)) or route.targetPos
			local targetStableTicks = 0
			local targetStableRequiredTicks = 4

			local function manualDockStep()
				if manualFinished or not IsCurrentEntryRun() then return end
				manualTicks = manualTicks + 1
				SuppressEntrySafetyObjective("docked manual transition", manualTicks)
				requestDockingDoors()
				local pos = OrdersSafeGet(character, "WorldPosition")
				local currentHull = OrdersSafeGet(character, "CurrentHull")
				local currentSub = OrdersSafeGet(character, "Submarine")
				local dockDistSq = DistanceSquared(pos, route.targetPos)
				if manualTicks == 1 or manualTicks == 20 or manualTicks == 60 or manualTicks == 120 or manualTicks == 220 or manualTicks == 320 or manualTicks == 400 then
					PrintOrdersStepInfo(orderName .. ": docked manual transition watchdog " .. tostring(manualTicks * manualTickMs) .. "ms axis=" .. tostring(route.axisName) .. " input=" .. tostring(route.inputName) .. " directionSource=" .. tostring(route.directionSource) .. " stableTargetTicks=" .. tostring(targetStableTicks) .. " dockDistSq=" .. tostring(dockDistSq) .. " botHull=" .. OrdersEntityName(currentHull) .. " botSub=" .. OrdersEntityName(currentSub) .. " botPos=" .. OrdersVectorText(pos) .. " route={" .. EntryDockedRouteText(route) .. "}")
				end
				local crossed = isInTargetSub()
				if crossed then
					targetStableTicks = targetStableTicks + 1
					if targetStableTicks >= targetStableRequiredTicks then
						finishDockedRoute("manual transition stable " .. tostring(targetStableTicks * manualTickMs) .. "ms total=" .. tostring(manualTicks * manualTickMs) .. "ms")
						return
					end
				else
					targetStableTicks = 0
				end
				if manualTicks >= manualMaxTicks then
					PrintOrdersFailInfo(orderName .. ": docked manual transition timeout; bot did not cross into target sub. axis=" .. tostring(route.axisName) .. " input=" .. tostring(route.inputName) .. " route={" .. EntryDockedRouteText(route) .. "} botHull=" .. OrdersEntityName(currentHull) .. " botSub=" .. OrdersEntityName(currentSub) .. " botPos=" .. OrdersVectorText(pos) .. " dockDistSq=" .. tostring(dockDistSq))
					DebugOrdersSpeak(character, "I reached the docking port but couldn't cross into the " .. displayName .. ".")
					CompleteEntryScript("docked route manual timeout")
					return
				end
				local ok, err = pcall(function ()
					if selectedAiTarget then
						character.AIController.SelectTarget(selectedAiTarget)
					end
					character.AIController.SteeringManager.Reset()
					AimEntryMovementAt(character, targetAimPos)
					if route.inputType then
						character.SetInput(route.inputType, false, true)
					end
					character.AIController.SteeringManager.SteeringManual(1.0, route.dir * 10.0)
					if manualTicks == 1 or manualTicks == 20 or manualTicks == 60 or manualTicks == 120 or manualTicks == 220 or manualTicks == 320 or manualTicks == 400 then
						PrintOrdersStepInfo(orderName .. ": docked manual steering issued " .. tostring(manualTicks * manualTickMs) .. "ms aimPos=" .. OrdersVectorText(targetAimPos) .. " selectedAiTargetEntity=" .. OrdersEntityName(selectedAiTargetEntity))
					end
				end)
				if not ok then
					PrintOrdersFailInfo(orderName .. ": docked manual transition steering error: " .. tostring(err))
					CompleteEntryScript("docked route manual steering error")
					return
				end
				Timer.Wait(manualDockStep, manualTickMs)
			end

			PrintOrdersStepInfo(orderName .. ": starting docked manual transition reason=" .. tostring(reason) .. " route={" .. EntryDockedRouteText(route) .. "} aimPos=" .. OrdersVectorText(targetAimPos) .. " stableMs=" .. tostring(targetStableRequiredTicks * manualTickMs) .. " timeout=20000ms")
			AnnounceEntryTarget("docked transition", route.targetPortItem or route.targetDoorItem, targetAimPos)
			UpdateOrderTooltip(chatorder.identifier, character, "Crossing docked " .. displayName .. " port.")
			Timer.Wait(manualDockStep, manualTickMs)
		end

		local function continueAfterDockGoto(reason)
			if dockContinued or not IsCurrentEntryRun() then return end
			if isInTargetSub() then
				finishDockedRoute("docked goto reached target: " .. tostring(reason))
				return
			end
			startManualDockTransition(reason)
		end

		dockObjective.Completed.add(function ()
			continueAfterDockGoto("objective completed")
		end)

		dockObjective.Abandoned.add(function ()
			if not IsCurrentEntryRun() then return end
			PrintOrdersFailInfo(orderName .. ": docked docking-port goto abandoned; trying manual transition anyway. route={" .. EntryDockedRouteText(route) .. "} botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
			continueAfterDockGoto("objective abandoned")
		end)

		local function dockWatchdog()
			if dockContinued or manualStarted or manualFinished or not IsCurrentEntryRun() then return end
			dockWatchdogTicks = dockWatchdogTicks + 1
			requestDockingDoors()
			local elapsedMs = dockWatchdogTicks * dockWatchdogTickMs
			local pos = OrdersSafeGet(character, "WorldPosition")
			local distSq = DistanceSquared(pos, route.targetPos)
			local currentHull = OrdersSafeGet(character, "CurrentHull")
			local currentSub = OrdersSafeGet(character, "Submarine")
			if dockWatchdogTicks == 1 or dockWatchdogTicks == 4 or dockWatchdogTicks == 8 or dockWatchdogTicks == 16 or dockWatchdogTicks == 32 or dockWatchdogTicks == 60 or dockWatchdogTicks == 80 then
				PrintOrdersStepInfo(orderName .. ": docked goto watchdog " .. tostring(elapsedMs) .. "ms distSq=" .. tostring(distSq) .. " botHull=" .. OrdersEntityName(currentHull) .. " botSub=" .. OrdersEntityName(currentSub) .. " botPos=" .. OrdersVectorText(pos) .. " route={" .. EntryDockedRouteText(route) .. "}")
			end
			if isInTargetSub() then
				finishDockedRoute("dock watchdog target sub " .. tostring(elapsedMs) .. "ms")
				return
			end
			if distSq < 2500 then
				startManualDockTransition("dock watchdog near port " .. tostring(elapsedMs) .. "ms")
				return
			end
			if elapsedMs >= 20000 then
				PrintOrdersFailInfo(orderName .. ": docked docking-port goto timed out before reaching port; falling back to normal entry route. route={" .. EntryDockedRouteText(route) .. "} botHull=" .. OrdersEntityName(currentHull) .. " botSub=" .. OrdersEntityName(currentSub) .. " botPos=" .. OrdersVectorText(pos) .. " distSq=" .. tostring(distSq))
				dockContinued = true
				RetireEntrySubObjective(dockObjective, "docked route goto timeout")
				if IsCurrentEntryRun() then queueTargetEntryHullGoto() end
				return
			end
			Timer.Wait(dockWatchdog, dockWatchdogTickMs)
		end

		PrintOrdersStepInfo(orderName .. ": queueing docked docking-port route route={" .. EntryDockedRouteText(route) .. "} closeEnough=50 priority=120")
		AnnounceEntryTarget("docked docking port", route.targetEntity, route.targetPos)
		requestDockingDoors()
		if not IsCurrentEntryRun() then return false end
		chatorder.AddNewSubObjective(dockObjective, true)
		Timer.Wait(dockWatchdog, dockWatchdogTickMs)
		UpdateOrderTooltip(chatorder.identifier, character, "Moving to docked " .. displayName .. " port.")
		return true
	end

	local sourceSub = OrdersSafeGet(character, "Submarine")
	local characterHull = OrdersSafeGet(character, "CurrentHull")
	local sourceExteriorWp = nil
	local sourceExitReason = nil
	local diagSourceReason = "character.Submarine"
	local diagSourceSub = sourceSub
	if not diagSourceSub or diagSourceSub == targetSub then
		diagSourceSub, diagSourceReason = FindEntryDiagHomeSub()
	end
	if diagSourceSub and diagSourceSub ~= targetSub then
		local diagCandidateSourceExteriorWp = FindBestExteriorWaypoint(character, diagSourceSub, targetExteriorWp or targetWp, orderName .. " source-diag")
		local diagSourceExitDistSq = DistanceSquared(OrdersSafeGet(character, "WorldPosition"), OrdersSafeGet(diagCandidateSourceExteriorWp, "WorldPosition"))
		entryDiagSourceSub = diagSourceSub
		entryDiagSourceExteriorWp = diagCandidateSourceExteriorWp
		entryDiagSourceExteriorPos = OrdersSafeGet(diagCandidateSourceExteriorWp, "WorldPosition")
		PrintOrdersStepInfo(orderName .. ": DIAG source reference reason=" .. tostring(diagSourceReason) .. " sourceSub=" .. OrdersEntityName(entryDiagSourceSub) .. " sourceExterior=" .. OrdersEntityName(entryDiagSourceExteriorWp) .. " sourceExteriorPos=" .. OrdersVectorText(entryDiagSourceExteriorPos) .. " sourceExitDistSq=" .. tostring(diagSourceExitDistSq) .. " characterHull=" .. OrdersEntityName(characterHull) .. " behaviorSourceSub=" .. OrdersEntityName(sourceSub))
	end
	if sourceSub and sourceSub ~= targetSub then
		local candidateSourceExteriorWp = FindBestExteriorWaypoint(character, sourceSub, targetExteriorWp or targetWp, orderName .. " source-exit")
		local sourceExitDistSq = DistanceSquared(OrdersSafeGet(character, "WorldPosition"), OrdersSafeGet(candidateSourceExteriorWp, "WorldPosition"))
		if characterHull then
			sourceExteriorWp = candidateSourceExteriorWp
			sourceExitReason = "inside source hull"
		elseif candidateSourceExteriorWp then
			PrintOrdersStepInfo(orderName .. ": skipping own-sub exterior leg; bot is already outside/in water, ignoring source-sub pointer. botHull=" .. OrdersEntityName(characterHull) .. " botSub=" .. OrdersEntityName(sourceSub) .. " sourceExterior=" .. OrdersEntityName(candidateSourceExteriorWp) .. " sourceExitDistSq=" .. tostring(sourceExitDistSq))
		end
	end

	local dockedRoute = nil
	if sourceSub and sourceSub ~= targetSub then
		dockedRoute = FindDockedEntryRoute(character, sourceSub, targetSub, orderName)
		if dockedRoute and characterHull then
			PrintOrdersStepInfo(orderName .. ": source sub is docked to target; using docked-port route instead of own-sub exterior exit. botHull=" .. OrdersEntityName(characterHull) .. " botSub=" .. OrdersEntityName(sourceSub) .. " targetSub=" .. OrdersEntityName(targetSub))
			queueDockedEntryRoute(dockedRoute)
			return
		elseif dockedRoute then
			PrintOrdersStepInfo(orderName .. ": docked route exists but bot is already outside/in water, so not returning to source dock. botHull=" .. OrdersEntityName(characterHull) .. " botSub=" .. OrdersEntityName(sourceSub) .. " route={" .. EntryDockedRouteText(dockedRoute) .. "}")
		end
	end

	if sourceExteriorWp then
		local exitObjective = AIObjectiveGoTo(sourceExteriorWp, character, manager, true)
		ConfigureEntryGoTo(exitObjective)
		
		
		
		exitObjective.CloseEnough = 220
		exitObjective.ExtraDistanceOutsideSub = 0
		exitObjective.ExtraDistanceWhileSwimming = 0

		local sourceExitContinued = false
		local function continueAfterSourceExit(reason)
			if sourceExitContinued or not IsCurrentEntryRun() then return end
			sourceExitContinued = true
			RetireEntrySubObjective(exitObjective, "source-exit handoff: " .. tostring(reason))
			pcall(function () character.AIController.SteeringManager.Reset() end)
			PrintOrdersStepInfo(orderName .. ": source-exit continue (" .. tostring(reason) .. "); queueing target leg immediately. botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
			if not IsCurrentEntryRun() then return end
			if targetEntryHull then
				
				
				
				
				PrintOrdersStepInfo(orderName .. ": source-exit complete; queueing target entry hull directly instead of target exterior waypoint")
				queueTargetEntryHullGoto()
			else
				queueTargetExteriorGoto()
			end
		end

		exitObjective.Completed.add(function ()
			continueAfterSourceExit("objective completed")
		end)

		exitObjective.Abandoned.add(function ()
			if not IsCurrentEntryRun() then return end
			PrintOrdersFailInfo(orderName .. ": own-sub exterior exit abandoned; queueing target exterior leg anyway. botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
			continueAfterSourceExit("objective abandoned")
		end)

		local sourceExitWatchdogTicks = 0
		local sourceExitWatchdogTickMs = 250
		local sourceExitLooseThresholdSq = 250000 
		local sourceExitTightThresholdSq = 122500 
		local function sourceExitWatchdog()
			if sourceExitContinued or not IsCurrentEntryRun() then return end
			sourceExitWatchdogTicks = sourceExitWatchdogTicks + 1
			local elapsedMs = sourceExitWatchdogTicks * sourceExitWatchdogTickMs
			local pos = OrdersSafeGet(character, "WorldPosition")
			local exitDistSq = DistanceSquared(pos, OrdersSafeGet(sourceExteriorWp, "WorldPosition"))
			local currentHull = OrdersSafeGet(character, "CurrentHull")
			local currentSub = OrdersSafeGet(character, "Submarine")
			if sourceExitWatchdogTicks == 1 or sourceExitWatchdogTicks == 4 or sourceExitWatchdogTicks == 8 or sourceExitWatchdogTicks == 10 or sourceExitWatchdogTicks == 12 or sourceExitWatchdogTicks == 16 or sourceExitWatchdogTicks == 24 or sourceExitWatchdogTicks == 32 then
				PrintOrdersStepInfo(orderName .. ": source-exit watchdog " .. tostring(elapsedMs) .. "ms hull=" .. OrdersEntityName(currentHull) .. " botSub=" .. OrdersEntityName(currentSub) .. " botPos=" .. OrdersVectorText(pos) .. " exitDistSq=" .. tostring(exitDistSq))
			end
			if currentHull == nil and ((currentSub ~= sourceSub and exitDistSq < sourceExitLooseThresholdSq) or exitDistSq < sourceExitTightThresholdSq) then
				continueAfterSourceExit("outside watchdog " .. tostring(elapsedMs) .. "ms")
				return
			end
			if elapsedMs < 8000 then
				Timer.Wait(sourceExitWatchdog, sourceExitWatchdogTickMs)
			end
		end

		PrintOrdersStepInfo(orderName .. ": queueing own-sub exterior exit target=" .. OrdersEntityName(sourceExteriorWp) .. " pos=" .. OrdersVectorText(OrdersSafeGet(sourceExteriorWp, "WorldPosition")) .. " distSq=" .. tostring(DistanceSquared(OrdersSafeGet(character, "WorldPosition"), OrdersSafeGet(sourceExteriorWp, "WorldPosition"))) .. " closeEnough=220 extras=0 watchdog=250ms-repeat looseThresholdSq=" .. tostring(sourceExitLooseThresholdSq) .. " tightThresholdSq=" .. tostring(sourceExitTightThresholdSq) .. " reason=" .. tostring(sourceExitReason))
		AnnounceEntryTarget("source exit", sourceExteriorWp)
		if not IsCurrentEntryRun() then return end
		chatorder.AddNewSubObjective(exitObjective, true)
		Timer.Wait(sourceExitWatchdog, sourceExitWatchdogTickMs)
		UpdateOrderTooltip(chatorder.identifier, character, "Leaving submarine to approach " .. displayName .. ".")
	else
		PrintOrdersStepInfo(orderName .. ": no own-sub exterior leg needed/found; queueing manual target entry approach")
		queueTargetEntryHullGoto()
	end
end

local function EnterBeaconStationVanillaCenter_Obsolete(source, character, remaining_orders, first_order)
	local beacon = FindBeaconStation(character)
	local orderName = "ENTER_BEACON"
	local displayName = "beacon station"
	if not character or not OrdersSafeGet(character, "AIController") then return end

	local previousCleanup = AI_NPC.Orders.EntryCleanupArtifacts
	if previousCleanup then
		pcall(previousCleanup)
		AI_NPC.Orders.EntryCleanupArtifacts = nil
	end
	AI_NPC.Orders.EntryRunId = (AI_NPC.Orders.EntryRunId or 0) + 1
	local entryRunId = AI_NPC.Orders.EntryRunId
	AI_NPC.Orders.EntryDiag = { active = true, runId = entryRunId, characterId = OrdersSafeGet(character, "ID"), orderName = orderName, targetSub = beacon, objectiveActCounts = {} }

	local manager = character.AIController.ObjectiveManager
	local chatorder = nil
	local finished = false
	local lastSafetySuppressLogTick = nil

	local function cleanup()
		if AI_NPC.Orders.EntryDiag and AI_NPC.Orders.EntryDiag.runId == entryRunId then
			AI_NPC.Orders.EntryDiag.active = false
		end
		if chatorder then
			pcall(function () chatorder.ForceHighestPriority = false end)
		end
		if AI_NPC.Orders.EntryCleanupArtifacts == cleanup then
			AI_NPC.Orders.EntryCleanupArtifacts = nil
		end
	end

	local function isCurrentRun()
		if AI_NPC.Orders.EntryRunId ~= entryRunId then
			cleanup()
			return false
		end
		return true
	end

	local function suppressFindSafety(phase, tick)
		if not manager then return end
		local ok, active = pcall(function () return manager.GetCurrentObjective() end)
		if not ok or not active then return end
		local isFindSafety = false
		pcall(function ()
			isFindSafety = LuaUserData.IsTargetType(active, "Barotrauma.AIObjectiveFindSafety")
		end)
		if not isFindSafety and string.find(tostring(active), "AIObjectiveFindSafety", 1, true) then
			isFindSafety = true
		end
		if not isFindSafety then return end
		pcall(function () active.Abandon = true end)
		pcall(function () active.IsCompleted = true end)
		pcall(function () active.Priority = 0 end)
		pcall(function () active.BasePriority = 0 end)
		pcall(function () character.AIController.SteeringManager.Reset() end)
		if tick == nil or tick == 1 or tick == 4 or tick == 8 or tick == 16 or tick == 32 then
			local key = tostring(phase) .. ":" .. tostring(tick)
			if lastSafetySuppressLogTick ~= key then
				lastSafetySuppressLogTick = key
				PrintOrdersStepInfo(orderName .. ": suppressed competing find-safety objective phase=" .. tostring(phase) .. " tick=" .. tostring(tick) .. " objective={" .. OrdersObjectiveDiagText(active) .. "} snapshot=" .. OrdersCharacterDiagSnapshot(character))
			end
		end
	end

	local function finish(reason, success)
		if finished then return end
		finished = true
		pcall(function () character.AIController.SteeringManager.Reset() end)
		PrintOrdersStepInfo(orderName .. ": finished reason=" .. tostring(reason) .. " success=" .. tostring(success) .. " botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
		if success then
			DebugOrdersSpeak(character, "Reached the " .. displayName .. ".")
		end
		cleanup()
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
	end

	AI_NPC.Orders.EntryCleanupArtifacts = cleanup

	if not beacon then
		DebugOrdersSpeak(character, "Could not find a " .. displayName .. ". Skipping.")
		PrintOrdersFailInfo(orderName .. ": target submarine not found")
		finish("beacon not found", false)
		return
	end

	local targetCenterWp, targetCenterPos = FindInteriorCenterWaypoint(character, beacon, orderName)
	if not targetCenterWp then
		DebugOrdersSpeak(character, "Could not find a pathable center inside the " .. displayName .. ". Skipping.")
		PrintOrdersFailInfo(orderName .. ": no interior center waypoint found on " .. OrdersEntityName(beacon))
		finish("no center waypoint", false)
		return
	end

	local fallbackCenterExteriorWp = FindBestExteriorWaypoint(character, beacon, targetCenterWp, orderName .. " center-fallback-approach")
	local targetEntryHull = FindBestEntryHull(character, beacon, orderName .. " airlock-approach")
	local targetEntryGap = FindBestEntryGap(character, beacon, targetEntryHull, fallbackCenterExteriorWp, orderName .. " airlock-approach")
	local approachReference = targetEntryGap or targetEntryHull or fallbackCenterExteriorWp or targetCenterWp
	local approachWp = FindBestExteriorWaypoint(character, beacon, approachReference, orderName .. " airlock-approach")
	if not approachWp then approachWp = fallbackCenterExteriorWp end
	PrintOrdersStepInfo(orderName .. ": route build=vanilla-center-v2-airlock-approach bot=" .. OrdersEntityName(character) .. " botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")) .. " beacon=" .. OrdersEntityName(beacon) .. " beaconPos=" .. OrdersVectorText(OrdersSafeGet(beacon, "WorldPosition")) .. " center=" .. OrdersVectorText(targetCenterPos) .. " centerWp=" .. OrdersEntityName(targetCenterWp) .. " centerWpPos=" .. OrdersVectorText(OrdersSafeGet(targetCenterWp, "WorldPosition")) .. " entryHull=" .. OrdersEntityName(targetEntryHull) .. " entryHullPos=" .. OrdersVectorText(OrdersSafeGet(targetEntryHull, "WorldPosition")) .. " entryGap=" .. OrdersEntityName(targetEntryGap) .. " entryGapPos=" .. OrdersVectorText(OrdersSafeGet(targetEntryGap, "WorldPosition")) .. " approachRef=" .. OrdersEntityName(approachReference) .. " approachRefPos=" .. OrdersVectorText(OrdersSafeGet(approachReference, "WorldPosition")) .. " approachWp=" .. OrdersEntityName(approachWp) .. " approachWpPos=" .. OrdersVectorText(OrdersSafeGet(approachWp, "WorldPosition")) .. " fallbackCenterExterior=" .. OrdersEntityName(fallbackCenterExteriorWp) .. " fallbackCenterExteriorPos=" .. OrdersVectorText(OrdersSafeGet(fallbackCenterExteriorWp, "WorldPosition")))

	chatorder = GetOrCreateChatCommandsOrder(character, source)
	pcall(function () chatorder.Hurry = true end)
	pcall(function () chatorder.ForceHighestPriority = true end)
	pcall(function () chatorder.Priority = 120 end)

	local function addSubObjective(objective, tooltip)
		if not isCurrentRun() or finished then return end
		chatorder.AddNewSubObjective(objective, true)
		UpdateOrderTooltip(chatorder.identifier, character, tooltip)
	end

	local queueInteriorCenter
	local queueBeaconApproach

	queueInteriorCenter = function(reason)
		if not isCurrentRun() or finished then return end
		local gotoObjective = AIObjectiveGoTo(targetCenterWp, character, manager, true)
		ConfigureHighPriorityEntryGoTo(gotoObjective, 80)
		local continued = false

		local function completeInterior(reason2, success)
			if continued or not isCurrentRun() or finished then return end
			continued = true
			finish("interior center " .. tostring(reason2), success)
		end

		gotoObjective.Completed.add(function ()
			completeInterior("objective completed", true)
		end)

		gotoObjective.Abandoned.add(function ()
			PrintOrdersFailInfo(orderName .. ": interior-center goto abandoned target=" .. OrdersEntityName(targetCenterWp) .. " botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
			completeInterior("objective abandoned", false)
		end)

		local ticks = 0
		local tickMs = 250
		local function watchdog()
			if continued or not isCurrentRun() or finished then return end
			ticks = ticks + 1
			suppressFindSafety("interior-center", ticks)
			local pos = OrdersSafeGet(character, "WorldPosition")
			local distSq = DistanceSquared(pos, OrdersSafeGet(targetCenterWp, "WorldPosition"))
			local currentHull = OrdersSafeGet(character, "CurrentHull")
			local currentSub = OrdersSafeGet(character, "Submarine")
			if ticks == 1 or ticks == 4 or ticks == 12 or ticks == 24 or ticks == 40 or ticks == 60 then
				PrintOrdersStepInfo(orderName .. ": interior-center watchdog " .. tostring(ticks * tickMs) .. "ms distSq=" .. tostring(distSq) .. " hull=" .. OrdersEntityName(currentHull) .. " botSub=" .. OrdersEntityName(currentSub) .. " target=" .. OrdersEntityName(targetCenterWp) .. " targetPos=" .. OrdersVectorText(OrdersSafeGet(targetCenterWp, "WorldPosition")) .. " reason=" .. tostring(reason))
			end
			if currentSub == beacon and currentHull ~= nil and distSq < 40000 then
				completeInterior("watchdog inside beacon near center", true)
				return
			end
			if ticks >= 120 then
				completeInterior("watchdog timeout", currentSub == beacon and currentHull ~= nil)
				return
			end
			Timer.Wait(watchdog, tickMs)
		end

		PrintOrdersStepInfo(orderName .. ": queueing high-priority vanilla goto to interior center target=" .. OrdersEntityName(targetCenterWp) .. " pos=" .. OrdersVectorText(OrdersSafeGet(targetCenterWp, "WorldPosition")) .. " reason=" .. tostring(reason) .. " priority=120 closeEnough=80")
		addSubObjective(gotoObjective, "Entering " .. displayName .. ".")
		Timer.Wait(watchdog, tickMs)
	end

	queueBeaconApproach = function(reason)
		if not isCurrentRun() or finished then return end
		if OrdersSafeGet(character, "Submarine") == beacon and OrdersSafeGet(character, "CurrentHull") ~= nil then
			PrintOrdersStepInfo(orderName .. ": already inside beacon before approach; queueing interior center. reason=" .. tostring(reason))
			queueInteriorCenter("already inside beacon")
			return
		end
		if not approachWp then
			PrintOrdersFailInfo(orderName .. ": no beacon approach waypoint; queueing interior center directly")
			queueInteriorCenter("no approach waypoint")
			return
		end

		local approachObjective = AIObjectiveGoTo(approachWp, character, manager, true)
		ConfigureHighPriorityEntryGoTo(approachObjective, 220)
		local continued = false

		local function continueAfterApproach(reason2)
			if continued or not isCurrentRun() or finished then return end
			continued = true
			pcall(function () character.AIController.SteeringManager.Reset() end)
			PrintOrdersStepInfo(orderName .. ": beacon approach continue (" .. tostring(reason2) .. "); queueing vanilla interior center. botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
			queueInteriorCenter("after beacon approach: " .. tostring(reason2))
		end

		approachObjective.Completed.add(function ()
			continueAfterApproach("objective completed")
		end)

		approachObjective.Abandoned.add(function ()
			PrintOrdersFailInfo(orderName .. ": beacon approach goto abandoned; queueing interior center anyway. approach=" .. OrdersEntityName(approachWp) .. " botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
			continueAfterApproach("objective abandoned")
		end)

		local ticks = 0
		local tickMs = 250
		local approachThresholdSq = 160000
		local function watchdog()
			if continued or not isCurrentRun() or finished then return end
			ticks = ticks + 1
			suppressFindSafety("beacon-approach", ticks)
			local pos = OrdersSafeGet(character, "WorldPosition")
			local distSq = DistanceSquared(pos, OrdersSafeGet(approachWp, "WorldPosition"))
			local currentHull = OrdersSafeGet(character, "CurrentHull")
			local currentSub = OrdersSafeGet(character, "Submarine")
			if ticks == 1 or ticks == 4 or ticks == 12 or ticks == 24 or ticks == 40 or ticks == 60 then
				PrintOrdersStepInfo(orderName .. ": beacon approach watchdog " .. tostring(ticks * tickMs) .. "ms distSq=" .. tostring(distSq) .. " hull=" .. OrdersEntityName(currentHull) .. " botSub=" .. OrdersEntityName(currentSub) .. " approach=" .. OrdersEntityName(approachWp) .. " approachPos=" .. OrdersVectorText(OrdersSafeGet(approachWp, "WorldPosition")) .. " reason=" .. tostring(reason))
			end
			if currentSub == beacon or distSq < approachThresholdSq then
				continueAfterApproach("watchdog threshold " .. tostring(ticks * tickMs) .. "ms")
				return
			end
			if ticks >= 80 then
				continueAfterApproach("watchdog timeout")
				return
			end
			Timer.Wait(watchdog, tickMs)
		end

		PrintOrdersStepInfo(orderName .. ": queueing high-priority vanilla beacon approach waypoint=" .. OrdersEntityName(approachWp) .. " pos=" .. OrdersVectorText(OrdersSafeGet(approachWp, "WorldPosition")) .. " reason=" .. tostring(reason) .. " priority=120 closeEnough=220")
		addSubObjective(approachObjective, "Swimming to " .. displayName .. ".")
		Timer.Wait(watchdog, tickMs)
	end

	local sourceSub = OrdersSafeGet(character, "Submarine")
	local characterHull = OrdersSafeGet(character, "CurrentHull")
	if sourceSub and sourceSub ~= beacon and characterHull then
		local sourceExitWp = FindBestExteriorWaypoint(character, sourceSub, approachWp or targetCenterWp, orderName .. " source-exit")
		if sourceExitWp then
			local exitObjective = AIObjectiveGoTo(sourceExitWp, character, manager, true)
			ConfigureHighPriorityEntryGoTo(exitObjective, 220)
			local continued = false

			local function continueAfterSourceExit(reason)
				if continued or not isCurrentRun() or finished then return end
				continued = true
				pcall(function () character.AIController.SteeringManager.Reset() end)
				PrintOrdersStepInfo(orderName .. ": source-exit continue (" .. tostring(reason) .. "); queueing beacon approach. botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
				queueBeaconApproach("after source exit: " .. tostring(reason))
			end

			exitObjective.Completed.add(function ()
				continueAfterSourceExit("objective completed")
			end)

			exitObjective.Abandoned.add(function ()
				PrintOrdersFailInfo(orderName .. ": source-exit goto abandoned; queueing beacon approach anyway. sourceExit=" .. OrdersEntityName(sourceExitWp) .. " botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
				continueAfterSourceExit("objective abandoned")
			end)

			local ticks = 0
			local tickMs = 250
			local looseThresholdSq = 250000
			local tightThresholdSq = 122500
			local function watchdog()
				if continued or not isCurrentRun() or finished then return end
				ticks = ticks + 1
				suppressFindSafety("source-exit", ticks)
				local pos = OrdersSafeGet(character, "WorldPosition")
				local exitDistSq = DistanceSquared(pos, OrdersSafeGet(sourceExitWp, "WorldPosition"))
				local currentHull = OrdersSafeGet(character, "CurrentHull")
				local currentSub = OrdersSafeGet(character, "Submarine")
				if ticks == 1 or ticks == 4 or ticks == 8 or ticks == 12 or ticks == 16 or ticks == 24 or ticks == 32 then
					PrintOrdersStepInfo(orderName .. ": source-exit watchdog " .. tostring(ticks * tickMs) .. "ms hull=" .. OrdersEntityName(currentHull) .. " botSub=" .. OrdersEntityName(currentSub) .. " botPos=" .. OrdersVectorText(pos) .. " exitDistSq=" .. tostring(exitDistSq) .. " sourceExit=" .. OrdersEntityName(sourceExitWp))
				end
				if currentHull == nil and ((currentSub ~= sourceSub and exitDistSq < looseThresholdSq) or exitDistSq < tightThresholdSq) then
					continueAfterSourceExit("outside watchdog " .. tostring(ticks * tickMs) .. "ms")
					return
				end
				if ticks >= 32 then
					continueAfterSourceExit("source-exit watchdog timeout")
					return
				end
				if ticks < 32 then
					Timer.Wait(watchdog, tickMs)
				end
			end

			PrintOrdersStepInfo(orderName .. ": queueing high-priority source exit waypoint=" .. OrdersEntityName(sourceExitWp) .. " pos=" .. OrdersVectorText(OrdersSafeGet(sourceExitWp, "WorldPosition")) .. " sourceSub=" .. OrdersEntityName(sourceSub) .. " priority=120 closeEnough=220")
			addSubObjective(exitObjective, "Leaving submarine to approach " .. displayName .. ".")
			Timer.Wait(watchdog, tickMs)
			return
		end
		PrintOrdersFailInfo(orderName .. ": inside source hull but no source exit waypoint found; queueing beacon approach directly. sourceSub=" .. OrdersEntityName(sourceSub))
	elseif sourceSub and sourceSub ~= beacon and not characterHull then
		PrintOrdersStepInfo(orderName .. ": already outside/in water; ignoring source-sub pointer and queueing beacon approach. sourceSub=" .. OrdersEntityName(sourceSub) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
	end

	queueBeaconApproach("no source exit needed")
end

local function EnterBeaconStation(source, character, remaining_orders, first_order)
	local beacon = FindBeaconStation(character)
	local centerWp = nil
	local entryReferenceWp = nil
	if beacon then
		centerWp = FindInteriorCenterWaypoint(character, beacon, "ENTER_BEACON center-target")
		entryReferenceWp = FindEntryHullInteriorWaypoint(character, beacon, "ENTER_BEACON airlock-reference")
		PrintOrdersStepInfo("ENTER_BEACON: restored airlock entry pipeline; centerTarget=" .. OrdersEntityName(centerWp) .. " centerPos=" .. OrdersVectorText(OrdersSafeGet(centerWp, "WorldPosition")) .. " airlockReference=" .. OrdersEntityName(entryReferenceWp) .. " airlockReferencePos=" .. OrdersVectorText(OrdersSafeGet(entryReferenceWp, "WorldPosition")))
	end
	EnterGeneratedSubInterior(source, character, remaining_orders, "ENTER_BEACON", "beacon station", beacon, centerWp, entryReferenceWp)
end

local function EnterNearestWreck(source, character, remaining_orders, first_order)
	local wreck = FindNearestWreck(character)
	EnterGeneratedSubInterior(source, character, remaining_orders, "ENTER_WRECK", "nearest wreck", wreck)
end

function AI_NPC.Orders.DebugEntryTargets()
	local probe = OrdersSafeGet(Character, "Controlled")
	if not probe and Character and Character.CharacterList then
		for c in Character.CharacterList do
			if c and OrdersSafeGet(c, "IsHuman") then
				probe = c
				break
			end
		end
	end

	print("[AI_NPC Orders/DEBUG] === entry target scan ===")
	print("[AI_NPC Orders/DEBUG] probe=" .. OrdersEntityName(probe) .. " sub=" .. OrdersEntityName(OrdersSafeGet(probe, "Submarine")) .. " pos=" .. OrdersVectorText(OrdersSafeGet(probe, "WorldPosition")))

	local oldDebugOrders = AI_NPC.Config.DebugOrders
	AI_NPC.Config.DebugOrders = true

	local beacon = FindBeaconStation(probe)
	print("[AI_NPC Orders/DEBUG] beacon=" .. OrdersEntityName(beacon) .. " pos=" .. OrdersVectorText(OrdersSafeGet(beacon, "WorldPosition")))
	local beaconWp = FindBestInteriorWaypoint(probe, beacon, "DEBUG_ENTER_BEACON")
	print("[AI_NPC Orders/DEBUG] beacon waypoint=" .. OrdersEntityName(beaconWp) .. " pos=" .. OrdersVectorText(OrdersSafeGet(beaconWp, "WorldPosition")) .. " hull=" .. OrdersEntityName(OrdersSafeGet(beaconWp, "CurrentHull")))
	local beaconExterior = FindBestExteriorWaypoint(probe, beacon, beaconWp, "DEBUG_ENTER_BEACON")
	print("[AI_NPC Orders/DEBUG] beacon exterior=" .. OrdersEntityName(beaconExterior) .. " pos=" .. OrdersVectorText(OrdersSafeGet(beaconExterior, "WorldPosition")))

	local wreck = FindNearestWreck(probe)
	print("[AI_NPC Orders/DEBUG] wreck=" .. OrdersEntityName(wreck) .. " pos=" .. OrdersVectorText(OrdersSafeGet(wreck, "WorldPosition")))
	local wreckWp = FindBestInteriorWaypoint(probe, wreck, "DEBUG_ENTER_WRECK")
	print("[AI_NPC Orders/DEBUG] wreck waypoint=" .. OrdersEntityName(wreckWp) .. " pos=" .. OrdersVectorText(OrdersSafeGet(wreckWp, "WorldPosition")) .. " hull=" .. OrdersEntityName(OrdersSafeGet(wreckWp, "CurrentHull")))
	local wreckExterior = FindBestExteriorWaypoint(probe, wreck, wreckWp, "DEBUG_ENTER_WRECK")
	print("[AI_NPC Orders/DEBUG] wreck exterior=" .. OrdersEntityName(wreckExterior) .. " pos=" .. OrdersVectorText(OrdersSafeGet(wreckExterior, "WorldPosition")))

	AI_NPC.Config.DebugOrders = oldDebugOrders
	print("[AI_NPC Orders/DEBUG] === end entry target scan ===")
end



local OffHomeRepairFixActions = nil
local OffHomeRepairRelationTypes = nil
local OffHomeRepairBrokenThreshold = 50.0

local function IsOffHomeRepairItemFullyRepaired(item)
	local isFull = OrdersSafeGet(item, "IsFullCondition")
	if isFull ~= nil then return isFull == true end
	local condition = tonumber(OrdersSafeGet(item, "ConditionPercentage")) or 0.0
	return condition >= 100.0
end

local function IsOffHomeRepairContext(character)
	local currentSub = OrdersSafeGet(character, "Submarine")
	local currentHull = OrdersSafeGet(character, "CurrentHull")
	if not currentSub or not currentHull then return false, currentSub end

	local isMainSub = false
	pcall(function () isMainSub = currentSub == Submarine.MainSub end)
	if isMainSub then return false, currentSub end

	local subTeam = OrdersSafeGet(currentSub, "TeamID")
	local charTeam = OrdersSafeGet(character, "TeamID")
	if subTeam ~= nil and charTeam ~= nil and subTeam == charTeam then
		local isWreck = OrdersSafeGet(currentSub, "IsWreck")
		local isBeacon = false
		pcall(function () isBeacon = Level.Loaded and currentSub == Level.Loaded.BeaconStation end)
		if not isWreck and not isBeacon then return false, currentSub end
	end

	return true, currentSub
end

local function IsGenericRepairTarget(target, target_type)
	if not target and not target_type then return true end
	local token = tostring(target or "")
	local tokenType = tostring(target_type or "")
	if token == "" or token == "all" or token == "everything" or token == "systems" or token == "system" or token == "components" or token == "component" or token == "items" or token == "item" or token == "objects" or token == "object" or token == "room" or token == "interior" or token == "here" then return true end
	if token == "repair" or token == "repairs" or token == "damaged" or token == "broken" then return true end
	if tokenType == "all" or tokenType == "systems" or tokenType == "components" or tokenType == "items" or tokenType == "objects" or tokenType == "room" or tokenType == "interior" then return true end
	return false
end

local function RepairTargetMatches(item, target, target_type)
	if IsGenericRepairTarget(target, target_type) then return true end
	if not item or not item.Prefab then return false end

	local name = string.lower(OrdersEntityName(item))
	local identifier = ""
	local prefabIdentifier = OrdersSafeGet(item.Prefab, "Identifier")
	local prefabIdentifierValue = OrdersSafeGet(prefabIdentifier, "Value")
	if prefabIdentifierValue then
		identifier = string.lower(tostring(prefabIdentifierValue))
	elseif prefabIdentifier then
		identifier = string.lower(tostring(prefabIdentifier))
	end

	local targetFound = target and (string.find(name, target, 1, true) or string.find(identifier, target, 1, true))
	local typeFound = target_type and (string.find(name, target_type, 1, true) or string.find(identifier, target_type, 1, true))
	if target and target_type then return targetFound or typeFound end
	return targetFound or typeFound
end

local function ItemBelongsToSubInterior(item, currentSub)
	if not item or not currentSub then return false end
	if OrdersSafeGet(item, "Submarine") == currentSub then return true end

	local ok, found = pcall(function () return currentSub:IsEntityFoundOnThisSub(item, false) end)
	return ok and found
end

local function GetRepairComponents(item)
	local components = {}
	if not item then return components end

	local repairables = OrdersSafeGet(item, "Repairables")
	if repairables then
		for repairable in repairables do
			if repairable then table.insert(components, repairable) end
		end
	end

	if #components == 0 then
		local ok, repairable = pcall(function () return item.GetComponent(Components.Repairable) end)
		if ok and repairable then table.insert(components, repairable) end
	end

	return components
end

local function GetOffHomeRepairAction()
	if OffHomeRepairFixActions == false then return 1 end
	if not OffHomeRepairFixActions then
		local ok, value = pcall(function () return LuaUserData.CreateEnumTable("Barotrauma.Items.Components.Repairable+FixActions") end)
		OffHomeRepairFixActions = ok and value or false
	end
	return OffHomeRepairFixActions and OffHomeRepairFixActions.Repair or 1
end

local function GetOffHomeRepairRelationTypes()
	if OffHomeRepairRelationTypes == false then return nil end
	if not OffHomeRepairRelationTypes then
		local ok, value = pcall(function () return LuaUserData.CreateEnumTable("Barotrauma.RelatedItem+RelationType") end)
		OffHomeRepairRelationTypes = ok and value or false
	end
	return OffHomeRepairRelationTypes or nil
end

local function FindNextOffHomeRepairTarget(character, currentSub, target, target_type, skipped)
	local bestItem = nil
	local bestScore = -math.huge
	local scanned = 0
	local broken = 0
	local matched = 0

	for item in Item.RepairableItems do
		if item and not OrdersSafeGet(item, "Removed") then
			scanned = scanned + 1
			if item.HasTag and item.HasTag("door") then goto continue_repair_scan end
			if not ItemBelongsToSubInterior(item, currentSub) then goto continue_repair_scan end

			local condition = tonumber(OrdersSafeGet(item, "ConditionPercentage")) or 100.0
			if condition >= OffHomeRepairBrokenThreshold then goto continue_repair_scan end
			broken = broken + 1
			if not RepairTargetMatches(item, target, target_type) then goto continue_repair_scan end
			matched = matched + 1
			local id = OrdersSafeGet(item, "ID")
			if skipped and id and skipped[id] then goto continue_repair_scan end

			local components = GetRepairComponents(item)
			if #components == 0 then goto continue_repair_scan end

			local distSq = 0.0
			local charPos = OrdersSafeGet(character, "WorldPosition")
			local itemPos = OrdersSafeGet(item, "WorldPosition")
			if charPos and itemPos then distSq = DistanceSquared(charPos, itemPos) or 0.0 end
			local score = ((100.0 - condition) * 100000.0) - (distSq / 10000.0)
			if score > bestScore then
				bestScore = score
				bestItem = item
			end
		end
		::continue_repair_scan::
	end

	return bestItem, scanned, broken, matched
end

local function AimPositionForRepairItem(character, item)
	local pos = OrdersSafeGet(item, "WorldPosition")
	if not pos then return nil end
	local sub = OrdersSafeGet(character, "Submarine")
	if sub then return pos - sub.Position end
	return pos
end

local function TryInteractForRepair(character, item)
	pcall(function () item.TryInteract(character, false, false, true) end)
	pcall(function () item.TryInteract(character, false, true, false) end)
	pcall(function () item.TryInteract(character, true, false, false) end)
	pcall(function () character.SelectedItem = item end)
end

local function RelatedRepairItemMatches(relatedItem, item)
	if not relatedItem or not item or OrdersSafeGet(item, "Removed") then return false end
	local condition = OrdersSafeGet(item, "Condition")
	if condition ~= nil and (tonumber(condition) or 0.0) <= 0.0 then return false end
	local ok, result = pcall(function () return relatedItem.MatchesItem(item) end)
	if not ok then
		ok, result = pcall(function () return relatedItem:MatchesItem(item) end)
	end
	return ok and result
end

local function RelatedRepairItemLabel(relatedItem)
	local label = OrdersSafeGet(relatedItem, "JoinedIdentifiers")
	if label and tostring(label) ~= "" then return tostring(label) end
	local identifiers = OrdersSafeGet(relatedItem, "Identifiers")
	if identifiers then return tostring(identifiers) end
	return "required repair tool"
end

local function RepairToolPreferenceScore(item)
	if not item or not item.Prefab then return -math.huge end
	local score = tonumber(OrdersSafeGet(item.Prefab, "AddedRepairSpeedMultiplier")) or 0.0
	if item.HasTag and item.HasTag("multitool") then score = score + 1.0 end
	local prefabIdentifier = OrdersSafeGet(item.Prefab, "Identifier")
	local prefabIdentifierValue = OrdersSafeGet(prefabIdentifier, "Value")
	if prefabIdentifierValue and tostring(prefabIdentifierValue) == "repairpack" then score = score + 1.0 end
	return score
end

local function AddOffHomeRepairToolTag(tags, seen, tag)
	if not tag or tag == "" or seen[tag] then return end
	seen[tag] = true
	table.insert(tags, tag)
end

local function AddOffHomeElectricalRepairToolTags(tags, seen)
	AddOffHomeRepairToolTag(tags, seen, "repairpack")
	AddOffHomeRepairToolTag(tags, seen, "multitool")
	AddOffHomeRepairToolTag(tags, seen, "screwdriver")
	AddOffHomeRepairToolTag(tags, seen, "screwdriveritem")
	AddOffHomeRepairToolTag(tags, seen, "electricalrepairtool")
end

local function AddOffHomeMechanicalRepairToolTags(tags, seen)
	AddOffHomeRepairToolTag(tags, seen, "repairpack")
	AddOffHomeRepairToolTag(tags, seen, "multitool")
	AddOffHomeRepairToolTag(tags, seen, "wrench")
	AddOffHomeRepairToolTag(tags, seen, "wrenchitem")
	AddOffHomeRepairToolTag(tags, seen, "mechanicalrepairtool")
end

local function AddOffHomeGenericRepairToolTags(tags, seen)
	AddOffHomeElectricalRepairToolTags(tags, seen)
	AddOffHomeMechanicalRepairToolTags(tags, seen)
end

local function AddOffHomeRepairSkillToolTags(tags, seen, value)
	local text = string.lower(tostring(value or ""))
	if string.find(text, "electrical", 1, true) then
		AddOffHomeElectricalRepairToolTags(tags, seen)
	end
	if string.find(text, "mechanical", 1, true) then
		AddOffHomeMechanicalRepairToolTags(tags, seen)
	end
end

local function BuildOffHomeRepairToolTags(repairable)
	local tags = {}
	local seen = {}
	local requiredSkills = OrdersSafeGet(repairable, "RequiredSkills")
	if requiredSkills then
		pcall(function ()
			for skill in requiredSkills do
				AddOffHomeRepairSkillToolTags(tags, seen, OrdersIdentifierText(skill))
				AddOffHomeRepairSkillToolTags(tags, seen, OrdersSafeGet(skill, "Identifier"))
			end
		end)
	end

	AddOffHomeRepairSkillToolTags(tags, seen, OrdersSafeGet(repairable, "Header"))
	AddOffHomeRepairSkillToolTags(tags, seen, OrdersSafeGet(repairable, "header"))
	AddOffHomeRepairSkillToolTags(tags, seen, OrdersSafeGet(repairable, "Msg"))
	AddOffHomeRepairSkillToolTags(tags, seen, OrdersSafeGet(repairable, "msg"))

	if #tags == 0 then
		AddOffHomeGenericRepairToolTags(tags, seen)
	end
	return tags
end

local function ItemHasOffHomeRepairToolTag(item, tag)
	if not item or not tag or tag == "" then return false end
	local prefab = OrdersSafeGet(item, "Prefab")
	local identifier = string.lower(OrdersIdentifierText(prefab))
	if identifier == tag then return true end
	if item.HasTag then
		local ok, result = pcall(function () return item.HasTag(tag) end)
		if ok and result then return true end
		ok, result = pcall(function () return item:HasTag(tag) end)
		if ok and result then return true end
	end
	return false
end

local function ItemMatchesOffHomeRepairToolTags(item, tags)
	if not item or OrdersSafeGet(item, "Removed") then return false end
	local condition = OrdersSafeGet(item, "Condition")
	if condition ~= nil and (tonumber(condition) or 0.0) <= 0.0 then return false end
	for _, tag in ipairs(tags) do
		if ItemHasOffHomeRepairToolTag(item, tag) then return true end
	end
	return false
end

local function OffHomeRepairInventoryContainer(inv)
	if not inv then return nil end
	local ok, container = pcall(function () return inv.Container end)
	if ok and container then return container end
	return nil
end

local function OffHomeRepairInventoryOwnerName(inv, character)
	if not inv then return "unknown inventory" end
	if character and inv == character.Inventory then return "bot inventory" end
	local container = OffHomeRepairInventoryContainer(inv)
	if container then return OrdersEntityName(container) end
	return "container"
end

local function OffHomeRepairInventoryVisitKey(inv)
	if not inv then return nil end
	local container = OffHomeRepairInventoryContainer(inv)
	if container then
		return OrdersSafeGet(container, "ID") or container
	end
	return inv
end

local function OffHomeRepairInventoryVisitKeyText(inv)
	local key = OffHomeRepairInventoryVisitKey(inv)
	return tostring(key or "nil")
end

local function OffHomeRepairParentInventory(item, fallbackInventory)
	if not item then return fallbackInventory end
	local ok, parentInventory = pcall(function () return item.ParentInventory end)
	if ok and parentInventory then return parentInventory end
	return fallbackInventory
end

local function GetOffHomeNestedItemInventory(item)
	if not item then return nil end

	local container = item.GetComponentString and item.GetComponentString("ItemContainer")
	if container then
		local ok, nestedInventory = pcall(function () return container.Inventory end)
		if ok and nestedInventory then return nestedInventory end
		nestedInventory = OrdersSafeGet(container, "Inventory")
		if nestedInventory then return nestedInventory end
	end

	local ok, ownInventory = pcall(function () return item.OwnInventory end)
	if ok and ownInventory then return ownInventory end
	ownInventory = OrdersSafeGet(item, "OwnInventory")
	if ownInventory then return ownInventory end

	local inventory = OrdersSafeGet(item, "Inventory")
	if inventory then return inventory end
	return nil
end

local function AddOffHomeRepairToolCandidate(candidates, candidateSeen, item, tags, ownerLabel)
	if OrdersItemIgnoredByAI(item) then return end
	if not ItemMatchesOffHomeRepairToolTags(item, tags) then return end
	local id = OrdersSafeGet(item, "ID") or tostring(item)
	if candidateSeen[id] then return end
	candidateSeen[id] = true
	table.insert(candidates, { item = item, score = RepairToolPreferenceScore(item), ownerLabel = ownerLabel })
end

local function CollectEquippedOffHomeRepairToolCandidates(character, tags, candidates, candidateSeen)
	local heldItems = OrdersSafeGet(character, "HeldItems")
	if not heldItems then return end
	pcall(function ()
		for heldItem in heldItems do
			AddOffHomeRepairToolCandidate(candidates, candidateSeen, heldItem, tags, "held items")
		end
	end)
end

local function CollectInventoryOffHomeRepairToolCandidates(inv, tags, depth, seen, seenInventories, candidates, candidateSeen, stats, character)
	if not inv or depth > 8 then return end
	seen = seen or {}
	seenInventories = seenInventories or {}
	stats = stats or { scanned = 0, nested = 0, nestedInventories = {} }
	local inventoryKey = OffHomeRepairInventoryVisitKey(inv)
	if seenInventories[inventoryKey] then return end
	seenInventories[inventoryKey] = true

	local okItems, allItems = pcall(function () return inv.AllItems end)
	if not okItems or not allItems then return end

	for inventoryItem in allItems do
		if inventoryItem and not OrdersSafeGet(inventoryItem, "Removed") then
			if OrdersItemIgnoredByAI(inventoryItem) then goto continue_inventory_item end
			stats.scanned = stats.scanned + 1
			local id = OrdersSafeGet(inventoryItem, "ID") or tostring(inventoryItem)
			if not seen[id] then
				seen[id] = true
				local parentInventory = OffHomeRepairParentInventory(inventoryItem, inv)
				AddOffHomeRepairToolCandidate(candidates, candidateSeen, inventoryItem, tags, OffHomeRepairInventoryOwnerName(parentInventory, character))

				local nestedInventory = GetOffHomeNestedItemInventory(inventoryItem)
				if nestedInventory then
					stats.nested = stats.nested + 1
					local nestedEntry = "depth=" .. tostring(depth + 1) .. " container=" .. OrdersEntityName(inventoryItem) .. " scanOwner=" .. OffHomeRepairInventoryOwnerName(inv, character) .. " nestedOwner=" .. OffHomeRepairInventoryOwnerName(nestedInventory, character) .. " invKey=" .. OffHomeRepairInventoryVisitKeyText(nestedInventory) .. " inv=" .. tostring(nestedInventory)
					table.insert(stats.nestedInventories, nestedEntry)
					PrintOrdersStepInfo("REPAIR off-home fallback nested inventory " .. nestedEntry)
					CollectInventoryOffHomeRepairToolCandidates(nestedInventory, tags, depth + 1, seen, seenInventories, candidates, candidateSeen, stats, character)
				end
			end
		end
		::continue_inventory_item::
	end
end

local function GetOffHomeRepairToolCandidates(character, tags)
	local candidates = {}
	local candidateSeen = {}
	local stats = { scanned = 0, nested = 0, nestedInventories = {} }
	CollectEquippedOffHomeRepairToolCandidates(character, tags, candidates, candidateSeen)
	CollectInventoryOffHomeRepairToolCandidates(character and character.Inventory, tags, 0, {}, {}, candidates, candidateSeen, stats, character)
	table.sort(candidates, function (a, b)
		return (a.score or -math.huge) > (b.score or -math.huge)
	end)
	PrintOrdersStepInfo("REPAIR off-home fallback tool scan tags=" .. table.concat(tags, ",") .. " scanned=" .. tostring(stats.scanned) .. " nested=" .. tostring(stats.nested) .. " candidates=" .. tostring(#candidates))
	if #stats.nestedInventories == 0 then
		PrintOrdersStepInfo("REPAIR off-home fallback nested inventory list: none")
	else
		for index, entry in ipairs(stats.nestedInventories) do
			PrintOrdersStepInfo("REPAIR off-home fallback nested inventory list[" .. tostring(index) .. "] " .. tostring(entry))
		end
	end
	for index, candidate in ipairs(candidates) do
		if index > 3 then break end
		PrintOrdersStepInfo("REPAIR off-home fallback candidate " .. tostring(index) .. "=" .. OrdersEntityName(candidate.item) .. " owner=" .. tostring(candidate.ownerLabel) .. " score=" .. tostring(candidate.score))
	end
	return candidates
end

local function ForEachOffHomeEquippedRepairRequirement(repairable, callback)
	local requiredItems = OrdersSafeGet(repairable, "RequiredItems")
	if not requiredItems then return 0 end

	local count = 0
	local function EmitList(list)
		if not list then return end
		pcall(function ()
			for relatedItem in list do
				if relatedItem and not OrdersSafeGet(relatedItem, "IsOptional") and not OrdersSafeGet(relatedItem, "RequireEmpty") and not OrdersSafeGet(relatedItem, "MatchOnEmpty") then
					count = count + 1
					callback(relatedItem)
				end
			end
		end)
	end

	local relationTypes = GetOffHomeRepairRelationTypes()
	local equippedRelation = relationTypes and relationTypes.Equipped
	if equippedRelation then
		local list = nil
		pcall(function () list = requiredItems[equippedRelation] end)
		if not list then
			pcall(function ()
				if requiredItems.ContainsKey and requiredItems.ContainsKey(equippedRelation) then
					list = requiredItems[equippedRelation]
				end
			end)
		end
		EmitList(list)
		if count > 0 then return count end
	end

	pcall(function ()
		for pair in requiredItems do
			local key = OrdersSafeGet(pair, "Key")
			local keyText = tostring(key)
			if (equippedRelation and key == equippedRelation) or string.find(keyText, "Equipped", 1, true) then
				EmitList(OrdersSafeGet(pair, "Value"))
			end
		end
	end)

	return count
end

local function FindEquippedRepairRequirementItem(character, relatedItem)
	if not character or not relatedItem then return nil end
	local bestItem = nil
	local bestScore = -math.huge
	local heldItems = OrdersSafeGet(character, "HeldItems")
	if heldItems then
		for heldItem in heldItems do
			if not OrdersItemIgnoredByAI(heldItem) and RelatedRepairItemMatches(relatedItem, heldItem) then
				local score = RepairToolPreferenceScore(heldItem)
				if not bestItem or score > bestScore then
					bestItem = heldItem
					bestScore = score
				end
			end
		end
	end
	return bestItem, bestScore
end

local function ScanInventoryForRepairRequirement(inv, relatedItem, depth, seen, best)
	if not inv or not relatedItem or depth > 6 then return best end
	seen = seen or {}
	best = best or { item = nil, score = -math.huge }
	local okItems, allItems = pcall(function () return inv.AllItems end)
	if not okItems or not allItems then return best end

	for inventoryItem in allItems do
		if inventoryItem and not OrdersSafeGet(inventoryItem, "Removed") then
			if OrdersItemIgnoredByAI(inventoryItem) then goto continue_repair_scan_item end
			local id = OrdersSafeGet(inventoryItem, "ID") or tostring(inventoryItem)
			if not seen[id] then
				seen[id] = true
				if RelatedRepairItemMatches(relatedItem, inventoryItem) then
					local score = RepairToolPreferenceScore(inventoryItem)
					if not best.item or score > best.score then
						best.item = inventoryItem
						best.score = score
					end
				end

				local nestedInventory = GetOffHomeNestedItemInventory(inventoryItem)
				if nestedInventory then
					best = ScanInventoryForRepairRequirement(nestedInventory, relatedItem, depth + 1, seen, best)
				end
			end
		end
		::continue_repair_scan_item::
	end

	return best
end

local function OffHomeRepairInventoryFindIndex(inv, item)
	if not inv or not item then return -1 end
	local ok, result = pcall(function () return inv:FindIndex(item) end)
	if ok and result ~= nil then return tonumber(result) or -1 end
	ok, result = pcall(function () return inv.FindIndex(item) end)
	if ok and result ~= nil then return tonumber(result) or -1 end
	return -1
end

local function OffHomeRepairInventoryGetItemAt(inv, index)
	if not inv or index == nil then return nil end
	local ok, result = pcall(function () return inv:GetItemAt(index) end)
	if ok then return result end
	ok, result = pcall(function () return inv.GetItemAt(index) end)
	if ok then return result end
	return nil
end

local function OffHomeRepairCanPutInSlot(inv, item, index)
	if not inv or not item or index == nil then return false end
	local ok, result = pcall(function () return inv:CanBePutInSlot(item, index, true) end)
	if ok then return result end
	ok, result = pcall(function () return inv.CanBePutInSlot(item, index, true) end)
	if ok then return result end
	return false
end

local function OffHomeRepairTryPutItemIntoSlot(inv, item, index, allowSwapping, character, label)
	if not inv or not item or index == nil then return false end
	if OrdersItemIgnoredByAI(item) then return false end
	local ok, result = pcall(function () return inv:TryPutItem(item, index, allowSwapping, false, character) end)
	if not ok then
		ok, result = pcall(function () return inv.TryPutItem(item, index, allowSwapping, false, character) end)
	end
	local message = "REPAIR off-home move repair tool " .. OrdersEntityName(item) .. " -> " .. tostring(label) .. "[" .. tostring(index) .. "] allowSwap=" .. tostring(allowSwapping) .. " ok=" .. tostring(ok) .. " result=" .. tostring(result)
	if ok and result then
		PrintOrdersStepInfo(message)
		return true
	end
	PrintOrdersFailInfo(message)
	return false
end

local function FindOffHomeRepairFreeRootInventorySlot(character, tool)
	local inv = character and character.Inventory
	local capacity = tonumber(OrdersSafeGet(inv, "Capacity")) or 0
	for index = 0, capacity - 1 do
		if not OffHomeRepairInventoryGetItemAt(inv, index) and OffHomeRepairCanPutInSlot(inv, tool, index) then
			return index
		end
	end
	return nil
end

local function EnsureOffHomeRepairToolInRootInventory(character, tool)
	if not character or not character.Inventory or not tool then return false end
	if OrdersItemIgnoredByAI(tool) then return false end
	if OffHomeRepairInventoryFindIndex(character.Inventory, tool) >= 0 then return true end

	local freeSlot = FindOffHomeRepairFreeRootInventorySlot(character, tool)
	if freeSlot ~= nil then
		if OffHomeRepairTryPutItemIntoSlot(character.Inventory, tool, freeSlot, false, character, "bot inventory free slot") then
			return true
		end
		local message = "I couldn't move " .. string.lower(OrdersEntityName(tool)) .. " into a free inventory slot."
		PrintOrdersFailInfo("REPAIR off-home failed to move repair tool into free root inventory slot tool=" .. OrdersEntityName(tool) .. " slot=" .. tostring(freeSlot))
		DebugOrdersSpeak(character, message)
		return false
	end

	local capacity = tonumber(OrdersSafeGet(character.Inventory, "Capacity")) or 0
	local lastSlot = capacity - 1
	if lastSlot < 0 then
		PrintOrdersFailInfo("REPAIR off-home cannot move repair tool; character inventory has no slots tool=" .. OrdersEntityName(tool))
		DebugOrdersSpeak(character, "I couldn't move " .. string.lower(OrdersEntityName(tool)) .. " into my inventory.")
		return false
	end

	local displaced = OffHomeRepairInventoryGetItemAt(character.Inventory, lastSlot)
	if OffHomeRepairTryPutItemIntoSlot(character.Inventory, tool, lastSlot, true, character, "bot inventory last slot") then
		PrintOrdersStepInfo("REPAIR off-home staged repair tool by swapping last root slot tool=" .. OrdersEntityName(tool) .. " displaced=" .. OrdersEntityName(displaced))
		return true
	end

	PrintOrdersFailInfo("REPAIR off-home failed to swap repair tool into last root inventory slot tool=" .. OrdersEntityName(tool) .. " displaced=" .. OrdersEntityName(displaced) .. " slot=" .. tostring(lastSlot))
	DebugOrdersSpeak(character, "I couldn't make room for " .. string.lower(OrdersEntityName(tool)) .. " in my inventory.")
	return false
end

local function EquipOffHomeRepairTool(character, tool)
	if not character or not tool or OrdersSafeGet(tool, "Removed") then return false end
	if OrdersItemIgnoredByAI(tool) then return false end
	if not character.Inventory then return false end

	local function IsHeld()
		local heldItems = OrdersSafeGet(character, "HeldItems")
		if not heldItems then return false end
		for heldItem in heldItems do
			if heldItem == tool then return true end
		end
		return false
	end

	if IsHeld() then return true end

	if not EnsureOffHomeRepairToolInRootInventory(character, tool) then
		return false
	end

	if character.AIController then
		pcall(function () character.AIController.TakeItem(tool, character.Inventory, true, false, true, true, true) end)
	end
	if IsHeld() then return true end

	local allowedSlots = OrdersSafeGet(tool, "AllowedSlots")
	if allowedSlots then
		pcall(function () character.Inventory.TryPutItem(tool, character, allowedSlots, true) end)
		if IsHeld() then return true end
		pcall(function () character.Inventory:TryPutItem(tool, character, allowedSlots, true) end)
		if IsHeld() then return true end
	end

	pcall(function () character.Inventory.TryPutItem(tool, character, { InvSlotType.LeftHand, InvSlotType.RightHand }, true) end)
	if IsHeld() then return true end

	pcall(function () character.Inventory:TryPutItem(tool, character, { InvSlotType.LeftHand, InvSlotType.RightHand }, true) end)
	if IsHeld() then return true end

	PrintOrdersFailInfo("REPAIR off-home repair tool was staged but could not be equipped tool=" .. OrdersEntityName(tool))
	DebugOrdersSpeak(character, "I moved " .. string.lower(OrdersEntityName(tool)) .. " into my inventory, but couldn't equip it.")
	return false
end

local function RepairableHasRequiredItemsForCharacter(repairable, character)
	local ok, result = pcall(function () return repairable.HasRequiredItems(character, false) end)
	if ok then return result end
	ok, result = pcall(function () return repairable:HasRequiredItems(character, false) end)
	if ok then return result end
	return true
end

local function EnsureOffHomeRepairSkillToolEquipped(character, item, repairable)
	local tags = BuildOffHomeRepairToolTags(repairable)
	local candidates = GetOffHomeRepairToolCandidates(character, tags)
	if #candidates == 0 then
		PrintOrdersFailInfo("REPAIR off-home no fallback repair tool candidates item=" .. OrdersEntityName(item) .. " tags=" .. table.concat(tags, ","))
		return false, "required repair tool"
	end

	for _, candidate in ipairs(candidates) do
		local tool = candidate.item
		if tool and EquipOffHomeRepairTool(character, tool) then
			PrintOrdersStepInfo("REPAIR off-home equipped fallback repair tool " .. OrdersEntityName(tool) .. " for " .. OrdersEntityName(item) .. " tags=" .. table.concat(tags, ","))
			if RepairableHasRequiredItemsForCharacter(repairable, character) then
				return true, nil
			end
		else
			PrintOrdersFailInfo("REPAIR off-home fallback repair tool could not be equipped tool=" .. OrdersEntityName(tool) .. " item=" .. OrdersEntityName(item))
		end
	end

	return false, "required repair tool"
end

local function EnsureOffHomeRepairToolsEquipped(character, item)
	for _, repairable in ipairs(GetRepairComponents(item)) do
		local missingRequirement = nil
		ForEachOffHomeEquippedRepairRequirement(repairable, function (relatedItem)
			if missingRequirement then return end

			local heldTool, heldScore = FindEquippedRepairRequirementItem(character, relatedItem)
			local best = ScanInventoryForRepairRequirement(character.Inventory, relatedItem, 0, {})
			local tool = best and best.item or nil
			local toolScore = best and best.score or -math.huge
			if heldTool and (not tool or heldScore >= toolScore) then return end

			if tool and EquipOffHomeRepairTool(character, tool) then
				PrintOrdersStepInfo("REPAIR off-home equipped required tool " .. OrdersEntityName(tool) .. " for " .. OrdersEntityName(item))
				return
			end

			missingRequirement = RelatedRepairItemLabel(relatedItem)
		end)

		if missingRequirement then
			local equippedFallback, fallbackMissing = EnsureOffHomeRepairSkillToolEquipped(character, item, repairable)
			if not equippedFallback then
				return false, missingRequirement or fallbackMissing or "required repair tool"
			end
		end

		if not RepairableHasRequiredItemsForCharacter(repairable, character) then
			local equippedFallback, fallbackMissing = EnsureOffHomeRepairSkillToolEquipped(character, item, repairable)
			if not equippedFallback then
				return false, fallbackMissing or "required repair tool"
			end
		end

		if not RepairableHasRequiredItemsForCharacter(repairable, character) then
			return false, "required repair tool"
		end
	end

	return true, nil
end

local function StartRepairingOffHomeItem(character, item)
	local hasTools, missingRequirement = EnsureOffHomeRepairToolsEquipped(character, item)
	if not hasTools then return false, missingRequirement end

	TryInteractForRepair(character, item)
	local components = GetRepairComponents(item)
	local action = GetOffHomeRepairAction()
	local started = false

	for _, repairable in ipairs(components) do
		local currentFixer = OrdersSafeGet(repairable, "CurrentFixer")
		if currentFixer == character then
			started = true
		else
			local ok, value = pcall(function () return repairable.StartRepairing(character, action) end)
			if not ok then
				ok, value = pcall(function () return repairable.StartRepairing(character, 1) end)
			end
			started = started or (ok and value ~= false)
		end
	end

	return started, nil
end

local function StopRepairingOffHomeItem(character, item)
	local components = GetRepairComponents(item)
	for _, repairable in ipairs(components) do
		pcall(function () repairable.StopRepairing(character) end)
	end
	if OrdersSafeGet(character, "SelectedItem") == item then
		pcall(function () character.SelectedItem = nil end)
	end
end

local function IsActivelyRepairingOffHomeItem(character, item)
	for _, repairable in ipairs(GetRepairComponents(item)) do
		if OrdersSafeGet(repairable, "CurrentFixer") == character then
			return true
		end
	end
	return false
end

local function IsActivelyRepairingAnythingOffHome(character)
	for item in Item.RepairableItems do
		if item and not OrdersSafeGet(item, "Removed") and IsActivelyRepairingOffHomeItem(character, item) then
			return true
		end
	end
	return false
end

local function RepairOffHomeInterior(source, character, target, target_type, remaining_orders, first_order, currentSub)
	local manager = OrdersSafeGet(OrdersSafeGet(character, "AIController"), "ObjectiveManager")
	if not manager then
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		return
	end

	local effectiveTarget = target
	local effectiveTargetType = target_type
	if IsGenericRepairTarget(target, target_type) then
		effectiveTarget = nil
		effectiveTargetType = nil
	end

	local chatorder = GetOrCreateChatCommandsOrder(character, source)
	pcall(function () chatorder.Hurry = true end)
	pcall(function () chatorder.Priority = 120 end)
	pcall(function () chatorder.KeepActiveWithoutSubObjectives = true end)

	local skipped = {}
	local activeItem = nil
	local finished = false

	local function ClearRepairState()
		if character then
			Globals.AimStates[character.ID] = nil
		end
		if character and character.AIController then
			character.AIController.freezeAI = false
			character.AIController.Enabled = true
		end
		if activeItem then
			EntityReservations.Release(activeItem, "repair", character)
			StopRepairingOffHomeItem(character, activeItem)
		end
		activeItem = nil
	end

	local function FinishOffHomeRepair(message)
		if finished then return end
		finished = true
		ClearRepairState()
		pcall(function () chatorder.KeepActiveWithoutSubObjectives = false end)
		if message then DebugOrdersSpeak(character, message) end
		DismissCurrentChatCommandsOrder(character, "off-home repair finished")
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
	end

	local function CancelOffHomeRepair(message)
		if finished then return end
		finished = true
		ClearRepairState()
		pcall(function () chatorder.KeepActiveWithoutSubObjectives = false end)
		if message then DebugOrdersSpeak(character, message) end
		DismissCurrentChatCommandsOrder(character, "off-home repair canceled")
		DismissCurrentChatCommandsOrder(character, "off-home repair canceled cleanup")
	end

	local function StopOffHomeRepairIfChatOrderDismissed(context)
		if finished then return true end
		if IsChatCommandsOrderStillActive(character, chatorder) then return false end
		finished = true
		ClearRepairState()
		pcall(function () chatorder.KeepActiveWithoutSubObjectives = false end)
		PrintOrdersStepInfo("REPAIR off-home stopped because chat_commands order was dismissed context=" .. tostring(context or "unknown"))
		return true
	end

	pcall(function ()
		chatorder.Abandoned.add(function ()
			StopOffHomeRepairIfChatOrderDismissed("chatorder-abandoned")
		end)
	end)

	local function HasBrokenRepairTargetsRemaining()
		local _, _, broken, matched = FindNextOffHomeRepairTarget(character, currentSub, effectiveTarget, effectiveTargetType, nil)
		if effectiveTarget or effectiveTargetType then return matched > 0 end
		return broken > 0
	end

	local function QueueNextRepairTarget()
		if finished then return end
		if StopOffHomeRepairIfChatOrderDismissed("queue-next") then return end
		if not character or character.Removed or character.IsDead then
			FinishOffHomeRepair(nil)
			return
		end

		local currentCharacterSub = OrdersSafeGet(character, "Submarine")
		local currentHull = OrdersSafeGet(character, "CurrentHull")
		if currentCharacterSub ~= currentSub or not currentHull then
			FinishOffHomeRepair("I am no longer inside that structure. Stopping repairs.")
			return
		end

		local item, scanned, broken, matched = FindNextOffHomeRepairTarget(character, currentSub, effectiveTarget, effectiveTargetType, skipped)
		PrintOrdersStepInfo("REPAIR off-home scan sub=" .. OrdersEntityName(currentSub) .. " scanned=" .. tostring(scanned) .. " broken=" .. tostring(broken) .. " matched=" .. tostring(matched) .. " selected=" .. OrdersEntityName(item))

		if not item then
			if broken > 0 and matched == 0 and (effectiveTarget or effectiveTargetType) then
				FinishOffHomeRepair("Could not find a broken " .. tostring(effectiveTarget or effectiveTargetType) .. " in this interior.")
			elseif broken > 0 then
				FinishOffHomeRepair("I couldn't reach any remaining broken systems in this interior.")
			else
				FinishOffHomeRepair("All broken systems in this interior are repaired.")
			end
			return
		end

		activeItem = item
		EntityReservations.Reserve(item, "repair", character, 30000)

		local itemName = string.lower(OrdersEntityName(item))
		local orderText = "Repairing " .. itemName .. " in " .. OrdersEntityName(currentSub) .. "."
		DebugOrdersSpeak(character, orderText)
		UpdateOrderTooltip(chatorder.identifier, character, orderText)

		local function ReleaseActiveItem()
			if activeItem then
				EntityReservations.Release(activeItem, "repair", character)
			end
		end

		local function StartGotoStallWatchdog(gotoObjective, gotoItem, gotoItemName)
			local tickMs = 500
			local stallLimitMs = 5000
			local movementThresholdSq = 15.0 * 15.0
			local stillMs = 0
			local lastPos = OrdersSafeGet(character, "WorldPosition")

			local function WatchGotoStall()
				if finished then return end
				if StopOffHomeRepairIfChatOrderDismissed("goto-stall-watchdog") then return end
				if not activeItem or activeItem ~= gotoItem then return end
				if not gotoItem or gotoItem.Removed then return end
				if OrdersSafeGet(gotoObjective, "IsCompleted") then return end
				if IsActivelyRepairingAnythingOffHome(character) then return end
				if not HasBrokenRepairTargetsRemaining() then return end

				local currentPos = OrdersSafeGet(character, "WorldPosition")
				if currentPos and lastPos then
					local movedSq = DistanceSquared(currentPos, lastPos) or 0.0
					if movedSq <= movementThresholdSq then
						stillMs = stillMs + tickMs
					else
						stillMs = 0
						lastPos = currentPos
					end

					if stillMs >= stallLimitMs then
						PrintOrdersFailInfo("REPAIR off-home goto stall item=" .. OrdersEntityName(gotoItem) .. " pos=" .. OrdersVectorText(currentPos) .. " stillMs=" .. tostring(stillMs) .. " movedSq=" .. tostring(movedSq))
						CancelOffHomeRepair("Cannot find a way to '" .. tostring(gotoItemName) .. "'.")
						return
					end
				else
					lastPos = currentPos
				end

				Timer.Wait(WatchGotoStall, tickMs)
			end

			Timer.Wait(WatchGotoStall, tickMs)
		end

		local function BeginManualRepair()
			if finished then return end
			if StopOffHomeRepairIfChatOrderDismissed("begin-manual-repair") then return end
			if not activeItem or activeItem.Removed then
				ReleaseActiveItem()
				activeItem = nil
				QueueNextRepairTarget()
				return
			end

			PrintOrdersStepInfo("REPAIR off-home begin manual repair item=" .. OrdersEntityName(activeItem) .. " condition=" .. tostring(OrdersSafeGet(activeItem, "ConditionPercentage")) .. " pos=" .. OrdersVectorText(OrdersSafeGet(activeItem, "WorldPosition")))
			local started, missingRequirement = StartRepairingOffHomeItem(character, activeItem)
			if not started then
				local id = OrdersSafeGet(activeItem, "ID")
				if id then skipped[id] = true end
				PrintOrdersFailInfo("REPAIR off-home could not start repair on " .. OrdersEntityName(activeItem) .. " missing=" .. tostring(missingRequirement))
				if missingRequirement then
					DebugOrdersSpeak(character, "I need " .. tostring(missingRequirement) .. " to repair " .. string.lower(OrdersEntityName(activeItem)) .. ".")
				end
				ReleaseActiveItem()
				ClearRepairState()
				QueueNextRepairTarget()
				return
			end

			local ticks = 0
			local maxTicks = 900

			local function RepairTick()
				if finished then return end
				if StopOffHomeRepairIfChatOrderDismissed("repair-tick") then return end
				if not character or character.Removed or character.IsDead or not activeItem or activeItem.Removed then
					ReleaseActiveItem()
					ClearRepairState()
					QueueNextRepairTarget()
					return
				end

				if OrdersSafeGet(character, "Submarine") ~= currentSub or not OrdersSafeGet(character, "CurrentHull") then
					ReleaseActiveItem()
					FinishOffHomeRepair("I am no longer inside that structure. Stopping repairs.")
					return
				end

				ticks = ticks + 1
				local condition = tonumber(OrdersSafeGet(activeItem, "ConditionPercentage")) or 100.0
				if IsOffHomeRepairItemFullyRepaired(activeItem) then
					PrintOrdersStepInfo("REPAIR off-home completed item=" .. OrdersEntityName(activeItem) .. " condition=" .. tostring(condition))
					ReleaseActiveItem()
					ClearRepairState()
					Timer.Wait(QueueNextRepairTarget, 100)
					return
				end

				if ticks >= maxTicks then
					local id = OrdersSafeGet(activeItem, "ID")
					if id then skipped[id] = true end
					PrintOrdersFailInfo("REPAIR off-home timed out item=" .. OrdersEntityName(activeItem) .. " condition=" .. tostring(condition))
					ReleaseActiveItem()
					ClearRepairState()
					Timer.Wait(QueueNextRepairTarget, 100)
					return
				end

				local canInteract = true
				if character.CanInteractWith then
					local ok, result = pcall(function () return character:CanInteractWith(activeItem) end)
					canInteract = (not ok) or result
				end
				if not canInteract then
					local id = OrdersSafeGet(activeItem, "ID")
					if id then skipped[id] = true end
					PrintOrdersFailInfo("REPAIR off-home lost interaction range item=" .. OrdersEntityName(activeItem))
					ReleaseActiveItem()
					ClearRepairState()
					Timer.Wait(QueueNextRepairTarget, 100)
					return
				end

				AI_NPC.Orders.SetCharacterState(character, true, AimPositionForRepairItem(character, activeItem), false, true, false, false, false)
				pcall(function () character.SelectedItem = activeItem end)

				local activelyRepairing = false
				activelyRepairing = IsActivelyRepairingOffHomeItem(character, activeItem)
				if not activelyRepairing then
					StartRepairingOffHomeItem(character, activeItem)
				end

				Timer.Wait(RepairTick, 100)
			end

			RepairTick()
		end

		if character.CanInteractWith then
			local ok, canInteract = pcall(function () return character:CanInteractWith(item) end)
			if ok and canInteract then
				BeginManualRepair()
				return
			end
		end

		local gotoObjective = AIObjectiveGoTo(item, character, manager)
		gotoObjective.BasePriority = 120
		gotoObjective.CloseEnough = 80
		PrintOrdersStepInfo("REPAIR off-home queue goto item=" .. OrdersEntityName(item) .. " pos=" .. OrdersVectorText(OrdersSafeGet(item, "WorldPosition")))
		gotoObjective.Completed.add(function ()
			if StopOffHomeRepairIfChatOrderDismissed("goto-completed") then return end
			BeginManualRepair()
		end)
		gotoObjective.Abandoned.add(function ()
			if StopOffHomeRepairIfChatOrderDismissed("goto-abandoned") then return end
			local id = OrdersSafeGet(item, "ID")
			if id then skipped[id] = true end
			PrintOrdersFailInfo("REPAIR off-home goto abandoned item=" .. OrdersEntityName(item))
			ReleaseActiveItem()
			activeItem = nil
			QueueNextRepairTarget()
		end)

		chatorder.AddNewSubObjective(gotoObjective, true)
		StartGotoStallWatchdog(gotoObjective, item, itemName)
	end

	DebugOrdersSpeak(character, "Scanning broken systems in this interior.")
	QueueNextRepairTarget()
end




local function Repair(source, character, target, target_type, remaining_orders, first_order)
	DismissInteriorTaskMovementOrders(character, "before REPAIR")
	local useOffHomeRepair, offHomeSub = IsOffHomeRepairContext(character)
	if useOffHomeRepair then
		RepairOffHomeInterior(source, character, target, target_type, remaining_orders, first_order, offHomeSub)
		return
	end

	local found_item = nil
	if target then
		found_item = FindRepairable(character, target, target_type, true)
	end

	if found_item then
		PrintOrdersDebugInfo(found_item)
		local manager = character.AIController.ObjectiveManager
		local getRepairObjective = AIObjectiveRepairItem(character, found_item, manager, 1, true)
		getRepairObjective.BasePriority = 100
		getRepairObjective.Completed.add(function ()
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		end)
		
		getRepairObjective.Abandoned.add(function ()
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		end)	
		
		local chatorder = GetOrCreateChatCommandsOrder(character, source)
		chatorder.AddNewSubObjective(getRepairObjective, true)

		local OrderText = "Repairing " .. string.lower(found_item.Prefab.Name.Value) .. "."
		UpdateOrderTooltip(chatorder.identifier, character, OrderText)
	else
		if target and not character.Submarine then
			DebugOrdersSpeak(character, "I'm not on a submarine right now, so I can't accept specific repair orders. Accepting general repair orders instead.")
		elseif target then
			DebugOrdersSpeak(character, "Could not find broken " .. target .. " for repair command. Accepting general repair orders.")
		else
			DebugOrdersSpeak(character, "No repair target specified. Accepting general repair orders.")
		end

		local repairPrefab = OrderPrefab.Prefabs["repairsystems"]
		local repairOrder = Order(repairPrefab, nil, character).WithManualPriority(CharacterInfo.HighestManualOrderPriority)
		SetOrder(repairOrder, character, source, first_order and not AI_NPC.Config.EnableChat)
		
		local fixleaksPrefab = OrderPrefab.Prefabs["fixleaks"]
		local fixleaksOrder = Order(fixleaksPrefab, nil, character).WithManualPriority(CharacterInfo.HighestManualOrderPriority)
		SetOrder(fixleaksOrder, character, source, false)
		
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
	end
end



local function PrintFoundItemIdentifiers(found_items)
    if not found_items or #found_items == 0 then
        print("[FindItem] No items found.")
        return
    end

    for i = 1, #found_items do
        local entry = found_items[i]
        local item = entry and entry.item

        local id = "<missing>"
        if item and item.Prefab and item.Prefab.Identifier then
            id = tostring(item.Prefab.Identifier.Value)
        end

        local score = entry and entry.matchScore or 0
        local dist  = entry and entry.distance or 0

        print(string.format("[FindItem] #%d: %s | score=%.2f | distance=%.3f", i, id, score, dist))
    end
end

local function BuildUniqueIdentifierTable(found_items)
    local set = {}
    local list = {}
	local unique_list = {}

    if not found_items then return unique_list, list end

    for i = 1, #found_items do
        local entry = found_items[i]
        local item = entry and entry.item
        if entry.matchScore >= 1 and item and item.Prefab and item.Prefab.Identifier then
			if entry.matchScore >= 2 then
				return { tostring(item.Prefab.Identifier.Value) }
			else
				local id = tostring(item.Prefab.Identifier.Value)
				table.insert(list, id)
				if not set[id] then
					set[id] = true
					table.insert(unique_list, id)
				end
			end
        end
    end

    return unique_list, list
end

local function GetItem(source, character, target, target_type, remaining_orders, first_order, current_order)
	DismissInteriorTaskMovementOrders(character, "before GET")
	local found_items = {}
	
	if target then
		found_items = AI_NPC.Utils.FindItemOnAnyFriendlySubmarine(character, target, target_type, 5000, false, true, false, false, false)
	end

	if #found_items > 0 then
		MarkRepeatedOrderFound(current_order)
		
		
		PrintOrdersDebugInfo(found_items[1].item)
		local OrderText = "Getting " .. string.lower(found_items[1].item.Prefab.Name.Value) .. "."
		DebugOrdersSpeak(character, OrderText)
		local manager = character.AIController.ObjectiveManager


		
		
		



		
		
		EntityReservations.Reserve(found_items[1].item, "getitem", character)
		local getItemObjective = AIObjectiveGetItem(character, found_items[1].item, manager, true) 
		getItemObjective.BasePriority = 120

		
		
		getItemObjective.GetItemPriority = function(item)
				if item == found_items[1].item then 
				
				if OrdersItemIgnoredByAI(item) then return 0 end
				if not item.HasAccess(character) then return 0 end

				
				if character.IsItemTakenBySomeoneElse(item) then return 0 end
			
				return 100
			end
			return 1
		end

		
		local MapEntityCategory = LuaUserData.CreateEnumTable("Barotrauma.MapEntityCategory")
		local AutoEquip = not found_items[1].item.HasTag("handlocker") and (bit32.band(found_items[1].item.Prefab.Category, MapEntityCategory.Equipment) ~= 0)

		getItemObjective.Wear = AutoEquip
		getItemObjective.Equip = AutoEquip
		
		
		
		
		getItemObjective.Completed.add(function ()
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		end)
		
		
		getItemObjective.Abandoned.add(function ()
				
				local gotoItemObjective = AIObjectiveGoTo(found_items[1].item, character, manager)
				gotoItemObjective.BasePriority = 120
				gotoItemObjective.Completed.add(function ()
					if OrdersItemIgnoredByAI(found_items[1].item) then
						EntityReservations.Release(found_items[1].item, "getitem", character)
						AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
						return
					end
					character.AIController.TakeItem(found_items[1].item, character.Inventory, AutoEquip, AutoEquip, true, true, true)
					
					AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
				end)

				local chatorder = GetOrCreateChatCommandsOrder(character, source)
				pcall(function () chatorder.Hurry = true end)
				pcall(function () chatorder.Priority = 120 end)
				chatorder.AddNewSubObjective(gotoItemObjective, true)
		end)
		
		local chatorder = GetOrCreateChatCommandsOrder(character, source)
		pcall(function () chatorder.Hurry = true end)
		pcall(function () chatorder.Priority = 120 end)
		chatorder.AddNewSubObjective(getItemObjective, true)
		UpdateOrderTooltip(chatorder.identifier, character, OrderText)
	else
		CancelRemainingRepeatedBatch(remaining_orders, current_order)
		if not ShouldSuppressRepeatedMiss(current_order) then
			DebugOrdersSpeak(character, "Could not find " .. target .. " for get command. Skipping.")
		end
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
	end
end

local function Fight(source, character, target, target_type, remaining_orders, first_order)
	DismissChatMovementOrders(character, "before FIGHT")
	local found_target = nil
	
	if target and target == "me" then
		found_target = source
	elseif target then
		found_target = FindCharacter(character, target, target_type, true, false)
	end

	if found_target then
		PrintOrdersDebugInfo(found_target)
		local OrderText = "Fighting " .. tostring(found_target.Name) .. "."
		DebugOrdersSpeak(character, OrderText)
		local manager = character.AIController.ObjectiveManager
		local gotoObjective = AIObjectiveGoTo(found_target, character, manager)
		gotoObjective.BasePriority = 120
		pcall(function () gotoObjective.Priority = 120 end)
		gotoObjective.CloseEnoughMultiplier = Utils.RandomDecimal(1, 2, 1)
		
		gotoObjective.Completed.add(function ()
			character.AIController.AddCombatObjective(AIObjectiveCombat.CombatMode.Offensive, found_target)
		end)

		local chatorder = GetOrCreateChatCommandsOrder(character, source)
		pcall(function () chatorder.Priority = 120 end)
		chatorder.AddNewSubObjective(gotoObjective, true)
		UpdateOrderTooltip(chatorder.identifier, character, OrderText)
	else
		if target then
			DebugOrdersSpeak(character, "Could not find " .. target .. " to fight. Accepting general fight intruder order instead.")
		else
			DebugOrdersSpeak(character, "No target specified. Accepting general fight intruder order instead.")
		end

		local orderPrefab = OrderPrefab.Prefabs["fightintruders"]
		local order = Order(orderPrefab, nil, source).WithManualPriority(120)
		SetOrder(order, character, source, first_order and not AI_NPC.Config.EnableChat)
	end
end

local function Arrest(source, character, target, target_type, remaining_orders, first_order)
	DismissChatMovementOrders(character, "before ARREST")
	local found_target = nil
	
	if target and target == "me" then
		found_target = source
	elseif target then
		found_target = FindCharacter(character, target, target_type, true, false)
	end

	if found_target then
		PrintOrdersDebugInfo(found_target)
		local OrderText = "Arresting " .. tostring(found_target.Name) .. "."
		DebugOrdersSpeak(character, OrderText)
		local manager = character.AIController.ObjectiveManager
		local gotoObjective = AIObjectiveGoTo(found_target, character, manager)
		gotoObjective.BasePriority = 120
		pcall(function () gotoObjective.Priority = 120 end)
		gotoObjective.CloseEnoughMultiplier = Utils.RandomDecimal(1, 2, 1)
		
		gotoObjective.Completed.add(function ()
			character.AIController.AddCombatObjective(AIObjectiveCombat.CombatMode.Arrest, found_target)
		end)

		local chatorder = GetOrCreateChatCommandsOrder(character, source)
		pcall(function () chatorder.Priority = 120 end)
		chatorder.AddNewSubObjective(gotoObjective, true)
		UpdateOrderTooltip(chatorder.identifier, character, OrderText)
	else
		if target then
			DebugOrdersSpeak(character, "Could not find " .. target .. " to arrest. Accepting general fight intruder order instead.")
		else
			DebugOrdersSpeak(character, "No target specified. Accepting general fight intruder order instead.")
		end

		local orderPrefab = OrderPrefab.Prefabs["fightintruders"]
		local order = Order(orderPrefab, nil, source).WithManualPriority(120)
		SetOrder(order, character, source, first_order and not AI_NPC.Config.EnableChat)
	end
end


local function FindHandcuffsOnCharacter(targetCharacter)
	if not targetCharacter or not targetCharacter.Inventory or not targetCharacter.Inventory.AllItems then return nil end
	for item in targetCharacter.Inventory.AllItems do
		if item and not item.Removed then
			if OrdersItemIgnoredByAI(item) then goto continue_cuffs_item end
			local identifier = item.Prefab and tostring(item.Prefab.Identifier) or ""
			local isHandcuffs = identifier == "handcuffs"
			local hasHandlockerTag = false
			pcall(function() hasHandlockerTag = item.HasTag and item.HasTag("handlocker") end)
			if isHandcuffs or hasHandlockerTag then
				return item
			end
		end
		::continue_cuffs_item::
	end
	return nil
end

local function ReleaseCuffs(source, character, target, target_type, remaining_orders, first_order)
	DismissChatMovementOrders(character, "before RELEASE")
	local found_target = nil

	if target and target == "me" then
		found_target = source
	elseif target then
		found_target = FindCharacter(character, target, target_type, true, false)
	end

	if not found_target then
		if target then
			DebugOrdersSpeak(character, "Could not find " .. target .. " to release. Skipping.")
			PrintOrdersFailInfo("RELEASE target not found: " .. tostring(target) .. " " .. tostring(target_type))
		else
			DebugOrdersSpeak(character, "No target specified for release command. Skipping.")
			PrintOrdersFailInfo("RELEASE missing target")
		end
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		return
	end

	PrintOrdersDebugInfo(found_target)
	local OrderText = "Releasing " .. tostring(found_target.Name) .. " and taking the handcuffs."
	DebugOrdersSpeak(character, OrderText)
	PrintOrdersStepInfo("RELEASE target=" .. tostring(found_target.Name))
	local manager = character.AIController.ObjectiveManager
	local gotoObjective = AIObjectiveGoTo(found_target, character, manager)
	gotoObjective.BasePriority = 120
	pcall(function () gotoObjective.Priority = 120 end)
	gotoObjective.CloseEnoughMultiplier = Utils.RandomDecimal(1, 2, 1)

	local function TakeCuffsAndContinue()
		if not found_target or found_target.Removed then
			PrintOrdersFailInfo("RELEASE target removed before cuff transfer")
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			return
		end

		local cuffs = FindHandcuffsOnCharacter(found_target)
		if not cuffs then
			DebugOrdersSpeak(character, tostring(found_target.Name) .. " is not wearing handcuffs.")
			PrintOrdersFailInfo("RELEASE no handcuffs found on target=" .. tostring(found_target.Name))
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			return
		end

		PrintOrdersDebugInfo(cuffs)
		PrintOrdersStepInfo("RELEASE found cuffs item=" .. tostring(cuffs.Prefab and cuffs.Prefab.Identifier) .. " on target=" .. tostring(found_target.Name))

		local success = false
		pcall(function()
			character.SelectCharacter(found_target)
		end)

		if character.AIController and character.Inventory then
			local ok, result = pcall(function()
				return character.AIController.TakeItem(cuffs, character.Inventory, false, false)
			end)
			success = ok and result ~= false and cuffs.ParentInventory == character.Inventory
			if not ok then PrintOrdersFailInfo("RELEASE AIController.TakeItem error: " .. tostring(result)) end
		end

		if not success and character.Inventory then
			local ok, result = pcall(function()
				return character.Inventory.TryPutItem(cuffs, character, cuffs.AllowedSlots, true)
			end)
			success = ok and result ~= false and cuffs.ParentInventory == character.Inventory
			if not ok then PrintOrdersFailInfo("RELEASE Inventory.TryPutItem error: " .. tostring(result)) end
		end

		if success then
			DebugOrdersSpeak(character, "Removed handcuffs from " .. tostring(found_target.Name) .. ".")
			PrintOrdersStepInfo("RELEASE transferred cuffs to bot inventory: " .. tostring(character.Name))
		else
			DebugOrdersSpeak(character, "Could not take the handcuffs from " .. tostring(found_target.Name) .. ".")
			PrintOrdersFailInfo("RELEASE cuff transfer failed; parent inventory=" .. tostring(cuffs.ParentInventory))
		end

		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
	end

	gotoObjective.Completed.add(function ()
		TakeCuffsAndContinue()
	end)

	gotoObjective.Abandoned.add(function ()
		PrintOrdersFailInfo("RELEASE goto abandoned target=" .. tostring(found_target.Name))
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
	end)

	local chatorder = GetOrCreateChatCommandsOrder(character, source)
	pcall(function () chatorder.Priority = 120 end)
	chatorder.AddNewSubObjective(gotoObjective, true)
	UpdateOrderTooltip(chatorder.identifier, character, OrderText)
end

local function DropItem(source, character, target, target_type, remaining_orders, first_order, current_order)
	local function FindIgnoredDropMatch()
		if not character or not character.Inventory or not target then return nil end
		for item in character.Inventory.AllItems do
			if item and OrdersItemIgnoredByAI(item) and item.Prefab then
				local name = string.lower(tostring(item.Prefab.Name and item.Prefab.Name.Value or ""))
				local id = string.lower(tostring(item.Prefab.Identifier and item.Prefab.Identifier.Value or ""))
				local targetMatch = target and (string.find(name, target, 1, true) or string.find(id, target, 1, true) or OrdersItemHasTagSafe(item, target))
				local typeMatch = target_type and (string.find(name, target_type, 1, true) or string.find(id, target_type, 1, true) or OrdersItemHasTagSafe(item, target_type))
				if (targetMatch and not target_type) or (targetMatch and typeMatch) or (not targetMatch and typeMatch) then
					return item
				end
			end
		end
		return nil
	end

	local found_item = nil
	if target then
		found_item = FindItemInInventory(character, target, target_type, true)
	end

	if found_item then
		MarkRepeatedOrderFound(current_order)
		if OrdersItemIgnoredByAI(found_item) then
			CancelRemainingRepeatedBatch(remaining_orders, current_order)
			DebugOrdersSpeak(character, "I cannot safely drop that item. Skipping.")
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			return
		end
		PrintOrdersDebugInfo(found_item)
		DebugOrdersSpeak(character, "Dropping " .. string.lower(found_item.Prefab.Name.Value) .. ".")
		found_item.DontCleanUp = true
		found_item.Drop(character)
	else
		local ignored_item = FindIgnoredDropMatch()
		if ignored_item then
			CancelRemainingRepeatedBatch(remaining_orders, current_order)
			PrintOrdersFailInfo("DROP refused ignorebyai item: " .. OrdersEntityName(ignored_item))
			DebugOrdersSpeak(character, "I cannot safely drop " .. string.lower(OrdersEntityName(ignored_item)) .. ". Skipping.")
		else
			CancelRemainingRepeatedBatch(remaining_orders, current_order)
			if not ShouldSuppressRepeatedMiss(current_order) then
				DebugOrdersSpeak(character, "Could not find " .. target .. " in inventory for drop command. Skipping")
			end
		end
	end

	AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
end

local function GiveItem(source, character, target, target_type, remaining_orders, first_order, current_order)
	DismissInteriorTaskMovementOrders(character, "before GIVE_ME")
	local found_item = nil
	if target then
		found_item = FindItemInInventory(character, target, target_type, true)
	end

	local function IsCloseEnoughToGive()
		if not source or not character or not source.WorldPosition or not character.WorldPosition then return false end
		local dx = source.WorldPosition.X - character.WorldPosition.X
		local dy = source.WorldPosition.Y - character.WorldPosition.Y
		return (dx * dx + dy * dy) < (180 * 180)
	end

	local function TransferItemAndContinue()
		if OrdersItemIgnoredByAI(found_item) then
			PrintOrdersFailInfo("GIVE_ME skipped ignorebyai item before transfer: " .. OrdersEntityName(found_item))
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			return
		end
		if found_item and not found_item.Removed and found_item.ParentInventory == character.Inventory then
			character.SelectCharacter(source)

			if SERVER then 
				character.SelectedCharacter.Inventory.TryPutItem(found_item, source, found_item.AllowedSlots);
			else
				if source.AIController then
					
					local success = source.AIController.TakeItem(found_item, source.Inventory, false)
					if not success then
						found_item.DontCleanUp = true
						found_item.Drop(character)
					end
				else
					
					local success = source.Inventory.TryPutItem(found_item, source, found_item.AllowedSlots, true)
					if not success then
						found_item.DontCleanUp = true
						found_item.Drop(character)
					end
				end
			end
		end

		Timer.Wait(function () AI_NPC.Orders.ProcessOrder(source, character, remaining_orders) end, 100)
	end

	if found_item then
		MarkRepeatedOrderFound(current_order)
		PrintOrdersDebugInfo(found_item)
		local OrderText = "Giving " .. string.lower(found_item.Prefab.Name.Value) .. " to " .. source.Name .. "."
		DebugOrdersSpeak(character, OrderText)

		if found_item.ParentInventory == character.Inventory then
			character.Inventory.TryPutItem(found_item, character, { InvSlotType.LeftHand, InvSlotType.RightHand }, true)
		end

		
		
		
		if IsCloseEnoughToGive() then
			TransferItemAndContinue()
			return
		end

		local manager = character.AIController.ObjectiveManager
		local gotoObjective = AIObjectiveGoTo(source, character, manager)
		gotoObjective.BasePriority = 120
		

		gotoObjective.Completed.add(function ()
			TransferItemAndContinue()
		end)
		
		
		gotoObjective.Abandoned.add(function ()
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		end)
		
		local chatorder = GetOrCreateChatCommandsOrder(character, source)
		pcall(function () chatorder.Hurry = true end)
		pcall(function () chatorder.Priority = 120 end)
		chatorder.AddNewSubObjective(gotoObjective, true)
		UpdateOrderTooltip(chatorder.identifier, character, OrderText)
	else
		CancelRemainingRepeatedBatch(remaining_orders, current_order)
		if not ShouldSuppressRepeatedMiss(current_order) then
			DebugOrdersSpeak(character, "Could not find " .. target .. " for give command. Skipping.")
		end
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
	end
end

local function TakeItem(source, character, target, target_type, remaining_orders, first_order, current_order)
	DismissInteriorTaskMovementOrders(character, "before TAKE")
	local found_item = nil
	if target then
		found_item = FindItemInInventory(source, target, target_type, true)
	end

	if found_item then
		MarkRepeatedOrderFound(current_order)
		PrintOrdersDebugInfo(found_item)
		local OrderText = "Taking " .. string.lower(found_item.Prefab.Name.Value) .. " from " .. source.Name .. "."
		DebugOrdersSpeak(character, OrderText)
		local manager = character.AIController.ObjectiveManager
		local gotoObjective = AIObjectiveGoTo(source, character, manager)
		
		gotoObjective.BasePriority = 100

		
		local MapEntityCategory = LuaUserData.CreateEnumTable("Barotrauma.MapEntityCategory")
		local AutoEquip = not found_item.HasTag("handlocker") and (bit32.band(found_item.Prefab.Category, MapEntityCategory.Equipment) ~= 0)

		gotoObjective.Completed.add(function ()
			
			if OrdersItemIgnoredByAI(found_item) then
				PrintOrdersFailInfo("TAKE skipped ignorebyai item before transfer: " .. OrdersEntityName(found_item))
			elseif found_item.ParentInventory == source.Inventory then
				character.SelectCharacter(source)
				character.AIController.TakeItem(found_item, character.Inventory, AutoEquip, AutoEquip)
			end
			
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		end)
		
		gotoObjective.Abandoned.add(function ()
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		end)
		
		local chatorder = GetOrCreateChatCommandsOrder(character, source)
		chatorder.AddNewSubObjective(gotoObjective, true)
		UpdateOrderTooltip(chatorder.identifier, character, OrderText)
	else
		CancelRemainingRepeatedBatch(remaining_orders, current_order)
		if not ShouldSuppressRepeatedMiss(current_order) then
			DebugOrdersSpeak(character, "Could not find " .. target .. " for take command. Skipping.")
		end
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
	end
end

local function FindUsableFabricatorCandidates(character)
	local regular = {}
	local medical = {}

	if not character or not character.Submarine then return regular, medical end

	local currentSub = character.Submarine

	local function isOnReachableSub(item)
		if not item or not item.Submarine then return false, false end
		if currentSub.IsEntityFoundOnThisSub and currentSub.IsEntityFoundOnThisSub(item, false) then return true, true end
		if currentSub.IsEntityFoundOnThisSub and currentSub.IsEntityFoundOnThisSub(item, true) then return true, false end
		if item.Submarine == currentSub then return true, true end
		if currentSub.IsConnectedTo and currentSub:IsConnectedTo(item.Submarine) then return true, false end
		return false, false
	end

	local function addCandidate(item)
		if not item or item.Removed or not item.Prefab or item.ParentInventory then return end
		if EntityReservations.IsReserved(item, "fabricate", character) then return end

		local reachable, sameSub = isOnReachableSub(item)
		if not reachable then return end

		local component = item.GetComponentString("Fabricator")
		if not component then return end

		local dx = item.WorldPosition.X - character.WorldPosition.X
		local dy = item.WorldPosition.Y - character.WorldPosition.Y
		local candidate = { item = item, component = component, sameSub = sameSub, distSq = dx * dx + dy * dy }

		if item.HasTag("medicalfabricator") then
			table.insert(medical, candidate)
		elseif item.HasTag("fabricator") then
			table.insert(regular, candidate)
		end
	end

	
	
	for _, item in pairs(Item.ItemList) do
		addCandidate(item)
	end

	local function sortCandidates(a, b)
		if a.sameSub ~= b.sameSub then return a.sameSub end
		return a.distSq < b.distSq
	end
	table.sort(regular, sortCandidates)
	table.sort(medical, sortCandidates)

	return regular, medical
end

local function Fabricate(source, character, target, target_type, remaining_orders, first_order)
	DismissInteriorTaskMovementOrders(character, "before FABRICATE")
	local function GetExtendedIngredients(fabricator_component, character)
		fabricator_component.user = character
		fabricator_component:RefreshAvailableIngredients()

		local ingredients = {}

		
		for key in fabricator_component.availableIngredients.Keys do
			for item in fabricator_component.availableIngredients[key] do
				if not OrdersItemIgnoredByAI(item) then
					table.insert(ingredients, item)
				end
			end
		end

		
		for item in character.Inventory.AllItems do
			if item and not item.Removed and not OrdersItemIgnoredByAI(item) then
				table.insert(ingredients, item)
			end
		end

		return ingredients
	end

	
	local function CanBeFabricated(fabricator_component, recipe, availableItems, character, debug)
		if not recipe or not availableItems then
			PrintOrdersDebugInfo("Missing recipe or available items.")
			return false
		end

		
		if recipe.RequiresRecipe and fabricator_component.MissingRequiredRecipe(recipe, character) then
			PrintOrdersDebugInfo("Character is missing the required recipe for: " .. recipe.TargetItem.Name.Value)
			return false
		end

		local matchedItems = {}

		for _, required in ipairs(recipe.RequiredItems) do
			local count = 0
			local requiredAmount = required.Amount or 1
			local matchedThisRequirement = false

			for _, item in ipairs(availableItems) do
				if item and not item.Removed and not matchedItems[item] and required:MatchesItem(item) then
					count = count + 1
					matchedItems[item] = true
					if count >= requiredAmount then
						matchedThisRequirement = true
						break
					end
				end
			end

			if count < requiredAmount then
				PrintOrdersDebugInfo("Missing requirement: needed " .. requiredAmount .. ", found " .. count)
				return false
			end
		end

		PrintOrdersDebugInfo("All required ingredients found for: " .. recipe.TargetItem.Name.Value)
		return true
	end

	
	local function GetCraftableRecipe(fabricator_component, itemToCraft, itemToCraftType, character)
		local found_recipe = nil
		local best_score = -1

		if not fabricator_component then return nil end

		fabricator_component.user = character
		fabricator_component.RefreshAvailableIngredients()
		local all_ingredients = GetExtendedIngredients(fabricator_component, character)

		for _, recipe in pairs(fabricator_component.fabricationRecipes) do
			local name = string.lower(recipe.TargetItem.Name.Value)
			local id = string.lower(recipe.TargetItemPrefabIdentifier.ToString())
			local score = -1

			local name_has_target = itemToCraft and string.find(name, itemToCraft)
			local name_has_type = itemToCraftType and string.find(name, itemToCraftType)

			local id_has_target = itemToCraft and string.find(id, itemToCraft)
			local id_has_type = itemToCraftType and string.find(id, itemToCraftType)

			
			if name_has_target and name_has_type then
				score = 4
			elseif name_has_target then
				score = 3
			elseif name_has_type then
				score = 2
			elseif id_has_target and id_has_type then
				score = 1
			elseif id_has_target or id_has_type then
				score = 0
			end

			if score > best_score and CanBeFabricated(fabricator_component, recipe, all_ingredients, character) then
				best_score = score
				found_recipe = recipe
				if score == 4 then break end 
			end
		end
		if found_recipe then
			print(found_recipe.TargetItem.Name.Value)
		end
		return found_recipe
	end
	
	
	local function TurnOnFabricator(fabricator_component, amount, recipe, character)
		
		local function ClearFabricatorOutput(component, character)
			local inv = component.OutputContainer and component.OutputContainer.Inventory
			if not inv or not inv.AllItems then
				PrintOrdersDebugInfo("Fabricator has no OutputContainer.Inventory.")
				return false
			end

			
			local outs = {}
			for it in inv.AllItems do
				if it and not it.Removed and not OrdersItemIgnoredByAI(it) then table.insert(outs, it) end
			end
			if #outs == 0 then return false end

			local cleared = 0
			for _, it in ipairs(outs) do
				
				pcall(function() it.DontCleanUp = false end)

				
				local placed = false
				local ok, res = pcall(function()
					
					return character.Inventory:TryPutItem(it, character)
				end)
				placed = ok and res or false

				if not placed then
					
					pcall(function() it:Drop(character) end)
				end

				
				if character.AIController and character.AIController.HandleRelocation then
					pcall(function() character.AIController:HandleRelocation(it) end)
				end

				cleared = cleared + 1
			end

			PrintOrdersDebugInfo(("Cleared %d item(s) from fabricator output."):format(cleared))
			return true
		end

		ClearFabricatorOutput(fabricator_component, character)

		fabricator_component.AmountToFabricate = amount
		fabricator_component.StartFabricating(recipe, character)
		return true
	end

	local fabricator_candidates, medical_fabricator_candidates = FindUsableFabricatorCandidates(character)

	local fabricator_to_use = nil
	local component_to_use = nil
	local recipe = nil

	for _, candidate in ipairs(fabricator_candidates) do
		PrintOrdersDebugInfo("Fabricator candidate: " .. candidate.item.ToString())
		recipe = GetCraftableRecipe(candidate.component, target, target_type, character)
		if recipe then
			fabricator_to_use = candidate.item
			component_to_use = candidate.component
			break
		end
	end

	if not fabricator_to_use then
		for _, candidate in ipairs(medical_fabricator_candidates) do
			PrintOrdersDebugInfo("Medical fabricator candidate: " .. candidate.item.ToString())
			recipe = GetCraftableRecipe(candidate.component, target, target_type, character)
			if recipe then
				fabricator_to_use = candidate.item
				component_to_use = candidate.component
				break
			end
		end
	end

	if recipe and fabricator_to_use and component_to_use then
		EntityReservations.Reserve(fabricator_to_use, "fabricate", character, 20000)
		PrintOrdersDebugInfo("Recipe: " .. recipe.DisplayName.Value)
		local OrderText = "Going to " .. string.lower(fabricator_to_use.Prefab.Name.Value) .. " to craft " .. string.lower(recipe.TargetItem.Name.Value) .. "."
		DebugOrdersSpeak(character, OrderText)

		local manager = character.AIController.ObjectiveManager

		local gotoItemObjective = AIObjectiveGoTo(fabricator_to_use, character, manager)
		gotoItemObjective.BasePriority = 120
		
		gotoItemObjective.Completed.add(function ()
			local elapsed = 0
			local timeout = 20

			
			







			
			
			
			local function WaitUntilFabricationDone()
				Timer.Wait(function ()
					if not component_to_use.IsActive or elapsed >= timeout then
						EntityReservations.Release(fabricator_to_use, "fabricate", character)
					else
						elapsed = elapsed + 1
						WaitUntilFabricationDone()
					end
				end, 1000)
			end

			
			
			component_to_use.user = character
			character.SelectedItem = component_to_use.Item

			
			TurnOnFabricator(component_to_use, 1, recipe, character)

			
			
			
			WaitUntilFabricationDone()
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)

		end)
		
		local chatorder = GetOrCreateChatCommandsOrder(character, source)
		pcall(function () chatorder.Hurry = true end)
		pcall(function () chatorder.Priority = 120 end)
		chatorder.AddNewSubObjective(gotoItemObjective, true)
		UpdateOrderTooltip(chatorder.identifier, character, OrderText)
	else
		if not recipe then
			PrintOrdersFailInfo("CRAFT " .. tostring(target) .. ": no recipe/fabricator path succeeded; skipping")
			DebugOrdersSpeak(character, "Failed to find a recipe for " .. target .. " at a fabricator with the required ingredients. Skipping.")
		else
			PrintOrdersFailInfo("CRAFT " .. tostring(target) .. ": recipe selected but fabricator/component missing or craft start failed; skipping")
			DebugOrdersSpeak(character, "Failed to craft " .. target .. ". Skipping.")
		end
		
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		return
	end
end

local function FindIngredientsAndFabricate(source, character, target, target_type, remaining_orders, first_order)
	DismissInteriorTaskMovementOrders(character, "before CRAFT")

	
	local tempTaggedItems = {}
	local selfIngredientTagPrefix = "aicraft_lowcond"
	local AllowRecycling = true
	local ingredientFilterRejectsLogged = {}

	local function ToDebugString(value)
		if value == nil then return "nil" end
		local ok, result = pcall(function()
			if value.ToString then return value:ToString() end
			return tostring(value)
		end)
		if ok then return tostring(result) end
		return tostring(value)
	end

	local function ItemDebugName(item)
		if not item then return "nil item" end
		local id = "unknown"
		pcall(function()
			if item.Prefab and item.Prefab.Identifier then id = ToDebugString(item.Prefab.Identifier) end
		end)
		local name = id
		pcall(function()
			if item.Prefab and item.Prefab.Name and item.Prefab.Name.Value then name = tostring(item.Prefab.Name.Value) end
		end)
		local itemId = "?"
		pcall(function() itemId = tostring(item.ID) end)
		return string.format("%s/%s#%s", tostring(name), tostring(id), tostring(itemId))
	end

	local function IdentListDebug(list)
		local out = {}
		for _, v in ipairs(list or {}) do table.insert(out, ToDebugString(v)) end
		return table.concat(out, ", ")
	end

	local function LogIngredientStep(msg)
		PrintOrdersStepInfo("CRAFT " .. tostring(target) .. ": " .. tostring(msg))
	end

	local function LogIngredientFail(msg)
		PrintOrdersFailInfo("CRAFT " .. tostring(target) .. ": " .. tostring(msg))
	end

	local function LogFilterReject(item, tag, reason)
		local key = tostring(reason) .. "|" .. ItemDebugName(item) .. "|" .. tostring(tag)
		if ingredientFilterRejectsLogged[key] then return end
		ingredientFilterRejectsLogged[key] = true
		LogIngredientFail("ingredient ItemFilter rejected " .. ItemDebugName(item) .. " for tag " .. tostring(tag) .. ": " .. tostring(reason))
	end

	LogIngredientStep("starting ingredient-aware fabrication order; target_type=" .. tostring(target_type))

	
	local function ShouldItemBeConsideredFetchable(item, character)
		if not item or item.Removed then LogIngredientFail("fetchable scan skipped removed/nil item"); return false end
		if OrdersItemIgnoredByAI(item) then return false end
		if not character or not character.Submarine then LogIngredientFail("fetchable scan failed: character has no submarine context"); return false end
		if not character.Submarine:IsEntityFoundOnThisSub(item, true) then return false end

		
		if not item:HasAccess(character) then return false end
		if character:IsItemTakenBySomeoneElse(item) then return false end

		
		if not character:IsOnFriendlyTeam(item.Submarine.TeamID) then return false end
		
		
		

		return true
	end

	
	local function GetFetchableItems(character)
		local items = {}
		for it in Item.ItemList do
			if ShouldItemBeConsideredFetchable(it, character) then
				table.insert(items, it)
			end
		end
		return items
	end

	
	local function GetExtendedIngredients(fabricator_component, character)
		fabricator_component.user = character
		fabricator_component:RefreshAvailableIngredients()

		local ingredients = {}

		
		for key in fabricator_component.availableIngredients.Keys do
			for item in fabricator_component.availableIngredients[key] do
				if not OrdersItemIgnoredByAI(item) then
					table.insert(ingredients, item)
				end
			end
		end

		
		for item in character.Inventory.AllItems do
			if item and not item.Removed and not OrdersItemIgnoredByAI(item) then
				table.insert(ingredients, item)
			end
		end

		return ingredients
	end

	
	local function safeget(obj, field)
		local ok, val = pcall(function() return obj[field] end)
		if ok then return val end
		return nil
	end

	
	local function resolveTagsToIdentifiers(tagsEnumerable)
		local results = {}
		if not tagsEnumerable then return results end
		
		local tags = {}
		for t in tagsEnumerable do tags[t] = true end

		for prefab in ItemPrefab.Prefabs do
			
			if prefab and prefab.Tags then
				for tag, _ in pairs(tags) do
					if prefab.Tags:Contains(tag) then
						table.insert(results, prefab.Identifier)
						break
					end
				end
			end
		end
		return results
	end

	
	local function GetRequirementIdentifiers(required)
		local ids = {}

		
		local identifiers = safeget(required, "Identifiers")
		if identifiers then
			for id in identifiers do table.insert(ids, id) end
			if #ids > 0 then return ids end
		end

		
		local allowed = safeget(required, "AllowedIdentifiers")
		if allowed then
			for id in allowed do table.insert(ids, id) end
			if #ids > 0 then return ids end
		end

		
		local prefab = safeget(required, "ItemPrefab")
		if prefab and prefab.Identifier then
			table.insert(ids, prefab.Identifier)
			return ids
		end

		
		local prefabs = safeget(required, "ItemPrefabs")
		if prefabs then
			for p in prefabs do
				if p and p.Identifier then table.insert(ids, p.Identifier) end
			end
			if #ids > 0 then return ids end
		end

		
		local tags = safeget(required, "Tags")
		if tags then
			ids = resolveTagsToIdentifiers(tags)
			if #ids > 0 then return ids end
		end

		return ids 
	end

	local function IdentifiersEqual(a, b)
		if not a or not b then return false end
		local sa = (type(a) == "string") and a or (a.ToString and a:ToString()) or tostring(a)
		local sb = (type(b) == "string") and b or (b.ToString and b:ToString()) or tostring(b)
		return sa == sb
	end

	local function IdKey(id)
		return (type(id)=="string") and id or (id.ToString and id:ToString()) or tostring(id)
	end

	local function AsIdentifier(id)
		return (type(id)=="string") and Identifier(id) or id
	end

	
	local function CountByIdentifier(items, id)
		local c = 0
		for _, it in ipairs(items) do
			if it and it.Prefab and it.Prefab.Identifier and IdentifiersEqual(it.Prefab.Identifier, id) then
				c = c + 1
			end
		end
		return c
	end

	
	
	
	local function SelectIdentifiersForRequirement(required, needed, availableOnSub, reserve)
		reserve = reserve or {}
		local result = {}
		local allowed = GetRequirementIdentifiers(required) or {}
		if #allowed == 0 or needed <= 0 then return result, reserve end

		
		local counts = {}
		for _, id in ipairs(allowed) do
			local k = IdKey(id)
			if reserve[k] == nil then
				reserve[k] = CountByIdentifier(availableOnSub, id)
			end
			counts[k] = reserve[k]
		end

		
		table.sort(allowed, function(a, b)
			return (counts[IdKey(a)] or 0) > (counts[IdKey(b)] or 0)
		end)

		
		for _, id in ipairs(allowed) do
			local k = IdKey(id)
			local have = counts[k] or 0
			if have > 0 then
				local take = math.min(needed - #result, have)
				for i = 1, take do table.insert(result, AsIdentifier(id)) end
				reserve[k] = have - take
				if #result >= needed then break end
			end
		end

		
		if #result < needed then
			local fill = AsIdentifier(allowed[1])
			for i = #result + 1, needed do table.insert(result, fill) end
		end

		return result, reserve
	end

	
	local function IsRecyclingRecipe(recipe, required)
		local ids = GetRequirementIdentifiers(required) or {}
		local targetId = recipe.TargetItemPrefabIdentifier
		for _, id in ipairs(ids) do
			if IdentifiersEqual(id, targetId) then return true end
		end
		return false
	end

	
	local function ItemCanBeRecycled(required, item, recipe)
		if not (item and required and required:MatchesItem(item)) then return false end

		if AllowRecycling and IsRecyclingRecipe(recipe, required) then
			local ok, suitable = pcall(function()
				return required:IsConditionSuitable(item.Condition)
			end)
			if ok then return suitable end
			return false
		end
		return true
	end

	
	local function TagLowConditionRecyclingIngredients(recipe, required, needed, character)
		local taggedIdents = {}
		if needed <= 0 or not character or not character.Submarine then return taggedIdents end

		local targetId = recipe.TargetItemPrefabIdentifier
		local tagBase  = string.format("%s_%s_%d", selfIngredientTagPrefix,
									(targetId.ToString and targetId:ToString()) or tostring(targetId),
									character.ID)

		local count = 0
		for item in Item.ItemList do
			if item and not item.Removed
			and item.Prefab and item.Prefab.Identifier
			and character.Submarine:IsEntityFoundOnThisSub(item, true)
			
			and IdentifiersEqual(item.Prefab.Identifier, targetId)
			and required:MatchesItem(item)
			and required:IsConditionSuitable(item.Condition) then
				local tagStr = string.format("%s_%d", tagBase, item.ID or math.random(1, 1e6))
				local tag = Identifier(tagStr)
				item:AddTag(tag)
				tempTaggedItems[tagStr] = item
				table.insert(taggedIdents, tag)
				count = count + 1
				if count >= needed then break end
			end
		end
		return taggedIdents
	end

	
	local function CleanupTempTags()
		for tagStr, it in pairs(tempTaggedItems) do
			local tag = Identifier(tagStr)
			if it and not it.Removed then
				it:RemoveTag(tag)
			end
			tempTaggedItems[tagStr] = nil
		end
	end

	local function NormalizeCraftText(value)
		if not value then return "" end
		local s = string.lower(tostring(value))
		
		
		
		s = string.gsub(s, "[%s%-%_]+", "")
		return s
	end

	local function CanonicalCraftTarget(value)
		local normalized = NormalizeCraftText(value)
		if normalized == "c4" or normalized == "c4block" or normalized == "c4charge" or normalized == "c4explosive" then
			return "c4block"
		end
		return normalized
	end

	local function IsExactRecipeMatch(recipe, target, target_type)
		if not recipe or not target then return false end
		local name = string.lower(recipe.TargetItem.Name.Value)
		local id = ""
		pcall(function() id = string.lower(recipe.TargetItemPrefabIdentifier.ToString()) end)
		target = string.lower(target)
		local normalizedName = NormalizeCraftText(name)
		local normalizedId = NormalizeCraftText(id)
		local normalizedTarget = NormalizeCraftText(target)
		local canonicalTarget = CanonicalCraftTarget(target)
		if not target_type or target_type == "" then
			
			
			return name == target
				or id == target
				or normalizedName == normalizedTarget
				or normalizedId == normalizedTarget
				or normalizedName == canonicalTarget
				or normalizedId == canonicalTarget
		end
		
		local ttype = string.lower(target_type)
		local normalizedType = NormalizeCraftText(ttype)
		local haystack = normalizedName .. " " .. normalizedId
		return string.find(haystack, canonicalTarget, 1, true) and string.find(haystack, normalizedType, 1, true)
	end

	local function GetMissingRequirementCounts(recipe, availableItems)
		local missing = {}
		if not recipe or not availableItems then return missing end

		local matched = {}
		for _, required in ipairs(recipe.RequiredItems) do
			local requiredAmount = required.Amount or 1
			local have = 0

			for _, it in ipairs(availableItems) do
				if it and not it.Removed and not matched[it] and required:MatchesItem(it) and ItemCanBeRecycled(required, it, recipe) then
					have = have + 1
					matched[it] = true
					if have >= requiredAmount then break end
				end
			end

			local short = requiredAmount - have
			if short > 0 then
				table.insert(missing, { required = required, short = short })
			end
		end
		return missing
	end

	
	local function SumShortages(shortages)
		local n = 0
		for _, s in ipairs(shortages or {}) do n = n + (s.short or 0) end
		return n
	end

	
	local function CountSatisfiedNow(recipe, availableNow)
		local matched, have = {}, 0
		for _, required in ipairs(recipe.RequiredItems) do
			local need, got = required.Amount or 1, 0
			for _, it in ipairs(availableNow) do
				if it and not it.Removed and not matched[it]
				and ItemCanBeRecycled(required, it, recipe) then
					matched[it] = true
					got = got + 1
					if got >= need then break end
				end
			end
			have = have + math.min(got, need)
		end
		return have
	end

	
	
	local function FindBestExactMatchRecipe(fabricator_component, target, target_type, character)
		fabricator_component.user = character
		fabricator_component:RefreshAvailableIngredients()

		local availableNow   = GetExtendedIngredients(fabricator_component, character)
		local availableOnSub = GetFetchableItems(character)


		local zeroCandidate, zeroShortagesNow = nil, nil
		local best, bestShortagesNow = nil, {}
		local bestMissingOnSub, bestMissingNow, bestSatisfiedNow = math.huge, math.huge, -1

		for _, r in pairs(fabricator_component.fabricationRecipes) do
			if IsExactRecipeMatch(r, target, target_type) then
				local shortagesNow  = GetMissingRequirementCounts(r, availableNow)   or {}
				local shortagesSub  = GetMissingRequirementCounts(r, availableOnSub) or {}
				local missingNow    = SumShortages(shortagesNow)
				local missingOnSub  = SumShortages(shortagesSub)
				local satisfiedNow  = CountSatisfiedNow(r, availableNow)

				
				if missingOnSub == 0 then
					zeroCandidate, zeroShortagesNow = r, shortagesNow
					break
				end

				local better =
					(missingOnSub < bestMissingOnSub) or
					(missingOnSub == bestMissingOnSub and missingNow < bestMissingNow) or
					(missingOnSub == bestMissingOnSub and missingNow == bestMissingNow and satisfiedNow > bestSatisfiedNow)

				if better then
					best, bestShortagesNow = r, shortagesNow
					bestMissingOnSub, bestMissingNow, bestSatisfiedNow = missingOnSub, missingNow, satisfiedNow
				end
			end
		end

		if zeroCandidate then
			return zeroCandidate, (zeroShortagesNow or {}), availableNow
		end
		return best, (bestShortagesNow or {}), availableNow
	end

	
	local function CanBeFabricated(fabricator_component, recipe, availableItems, character, debug)
		if not recipe or not availableItems then
			PrintOrdersDebugInfo("Missing recipe or available items.")
			return false
		end

		
		if recipe.RequiresRecipe and fabricator_component.MissingRequiredRecipe(recipe, character) then
			PrintOrdersDebugInfo("Character is missing the required recipe for: " .. recipe.TargetItem.Name.Value)
			return false
		end

		local matchedItems = {}

		for _, required in ipairs(recipe.RequiredItems) do
			local count = 0
			local requiredAmount = required.Amount or 1
			local matchedThisRequirement = false

			for _, item in ipairs(availableItems) do
				if item and not item.Removed and not matchedItems[item] and required:MatchesItem(item) then
					count = count + 1
					matchedItems[item] = true
					if count >= requiredAmount then
						matchedThisRequirement = true
						break
					end
				end
			end

			if count < requiredAmount then
				PrintOrdersDebugInfo("Missing requirement: needed " .. requiredAmount .. ", found " .. count)
				return false
			end
		end

		PrintOrdersDebugInfo("All required ingredients found for: " .. recipe.TargetItem.Name.Value)
		return true
	end

	
	local function GetCraftableRecipe(fabricator_component, itemToCraft, itemToCraftType, character, requireAllIngredients)
		requireAllIngredients = requireAllIngredients ~= false  
		local found_recipe, best_score = nil, -1
		local found_has_all_mats = false

		if not fabricator_component then return nil, false end

		local found_recipe = nil
		local best_score = -1

		if not fabricator_component then return nil end

		fabricator_component.user = character
		fabricator_component:RefreshAvailableIngredients()
		local all_ingredients = GetExtendedIngredients(fabricator_component, character)

		for _, recipe in pairs(fabricator_component.fabricationRecipes) do
			local name = string.lower(recipe.TargetItem.Name.Value)
			local id = string.lower(recipe.TargetItemPrefabIdentifier.ToString())
			local score = -1

			local name_has_target = itemToCraft and string.find(name, itemToCraft, 1, true)
			local name_has_type   = itemToCraftType and string.find(name, itemToCraftType, 1, true)
			local id_has_target   = itemToCraft and string.find(id, itemToCraft, 1, true)
			local id_has_type     = itemToCraftType and string.find(id, itemToCraftType, 1, true)

			
			if name_has_target and name_has_type then
				score = 4
			elseif name_has_target then
				score = 3
			elseif name_has_type then
				score = 2
			elseif id_has_target and id_has_type then
				score = 1
			elseif id_has_target or id_has_type then
				score = 0
			end

			if score > -1 then
				local canCraft = CanBeFabricated(fabricator_component, recipe, all_ingredients, character)
				
				if (requireAllIngredients and canCraft) or (not requireAllIngredients) then
					if score > best_score then
						best_score = score
						found_recipe = recipe
						found_has_all_mats = canCraft
						if score == 4 and (requireAllIngredients and canCraft) then break end
					end
				end
			end
		end
		if found_recipe then
			print(found_recipe.TargetItem.Name.Value)
		end
		return found_recipe, found_has_all_mats
	end

	
	local function TurnOnFabricator(fabricator_component, amount, recipe, character)

		
		local function ClearFabricatorOutput(component, character)
			local inv = component.OutputContainer and component.OutputContainer.Inventory
			if not inv or not inv.AllItems then
				PrintOrdersDebugInfo("Fabricator has no OutputContainer.Inventory.")
				return false
			end

			
			local outs = {}
			for it in inv.AllItems do
				if it and not it.Removed and not OrdersItemIgnoredByAI(it) then table.insert(outs, it) end
			end
			if #outs == 0 then return false end

			local cleared = 0
			for _, it in ipairs(outs) do
				
				pcall(function() it.DontCleanUp = false end)

				
				local placed = false
				local ok, res = pcall(function()
					
					return character.Inventory:TryPutItem(it, character)
				end)
				placed = ok and res or false

				if not placed then
					
					pcall(function() it:Drop(character) end)
				end

				
				if character.AIController and character.AIController.HandleRelocation then
					pcall(function() character.AIController:HandleRelocation(it) end)
				end

				cleared = cleared + 1
			end

			PrintOrdersDebugInfo(("Cleared %d item(s) from fabricator output."):format(cleared))
			return true
		end

		ClearFabricatorOutput(fabricator_component, character)

		fabricator_component.AmountToFabricate = amount
		fabricator_component.StartFabricating(recipe, character)
		return true
	end

	local function GoToAndFabricate(source, character, remaining_orders, fabricator_to_use, component_to_use, recipe)
		EntityReservations.Reserve(fabricator_to_use, "fabricate", character, 20000)
		PrintOrdersDebugInfo("Recipe: " .. recipe.DisplayName.Value)
		local OrderText = "Going to " .. string.lower(fabricator_to_use.Prefab.Name.Value) .. 
						" to craft " .. string.lower(recipe.TargetItem.Name.Value) .. "."
		DebugOrdersSpeak(character, OrderText)

		local manager = character.AIController.ObjectiveManager
		local gotoItemObjective = AIObjectiveGoTo(fabricator_to_use, character, manager)
		gotoItemObjective.BasePriority = 120

		gotoItemObjective.Completed.add(function ()
			local elapsed, timeout = 0, 20
			local function WaitUntilFabricationDone()
				Timer.Wait(function ()
					if not component_to_use.IsActive or elapsed >= timeout then
						EntityReservations.Release(fabricator_to_use, "fabricate", character)
					else
						elapsed = elapsed + 1
						WaitUntilFabricationDone()
					end
				end, 1000)
			end

			component_to_use.user = character
			character.SelectedItem = component_to_use.Item
			TurnOnFabricator(component_to_use, 1, recipe, character)

			
			
			
			WaitUntilFabricationDone()
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		end)

		local chatorder = GetOrCreateChatCommandsOrder(character, source)
		pcall(function () chatorder.Hurry = true end)
		pcall(function () chatorder.Priority = 120 end)
		chatorder.AddNewSubObjective(gotoItemObjective, true)
		UpdateOrderTooltip(chatorder.identifier, character, OrderText)
	end

	local fabricator_candidates, medical_fabricator_candidates = FindUsableFabricatorCandidates(character)
	local found_fabricator = fabricator_candidates[1] and fabricator_candidates[1].item or nil
	local found_medical_fabricator = medical_fabricator_candidates[1] and medical_fabricator_candidates[1].item or nil

	
	local requireSameSubForFallback = true

	local fabricator_to_use = nil
	local component_to_use = nil
	local recipe = nil

	local recipeHasMats = false
	if found_fabricator then
		PrintOrdersDebugInfo("Fabricator: " .. found_fabricator.ToString())
		local fabricator_component = found_fabricator and found_fabricator.GetComponentString("Fabricator") or nil
		recipe, recipeHasMats = GetCraftableRecipe(fabricator_component, target, target_type, character, true)
		if recipe then
			fabricator_to_use = found_fabricator
			component_to_use = fabricator_component
		end
	end

	if not recipe and found_fabricator and requireSameSubForFallback then
		local fabricator_component = found_fabricator.GetComponentString("Fabricator")
		local bestRecipe, shortagesNow = FindBestExactMatchRecipe(fabricator_component, target, target_type, character)
		if bestRecipe and SumShortages(shortagesNow) > 0 then
			PrintOrdersDebugInfo("Fallback exact match found on current sub's fabricator, missing ingredients.")
			recipe = bestRecipe
			fabricator_to_use = found_fabricator
			component_to_use = fabricator_component

			local desiredIdentifiers = {}
			local availableOnSub = GetFetchableItems(character)
			LogIngredientStep("fallback recipe selected; fetchable items on friendly/current sub=" .. tostring(#availableOnSub) .. "; shortages=" .. tostring(SumShortages(shortagesNow)))
			local reserve = {}
			for _, s in ipairs(shortagesNow or {}) do
				if AllowRecycling and IsRecyclingRecipe(recipe, s.required) then
					local tagIdents = TagLowConditionRecyclingIngredients(recipe, s.required, s.short, character)
					for _, tg in ipairs(tagIdents) do
						table.insert(desiredIdentifiers, tg)
						PrintOrdersDebugInfo("Will fetch (tagged low-condition self-item): " .. tostring(tg))
					end
					local remaining = s.short - #tagIdents
					if remaining > 0 then
						
						local ids = GetRequirementIdentifiers(s.required)
						local pick = ids and ids[1] or nil
						if pick then
							if type(pick) == "string" then pick = Identifier(pick) end
							for i = 1, remaining do table.insert(desiredIdentifiers, pick) end
							PrintOrdersDebugInfo(string.format("Will fetch (fallback id): %s x%d", tostring(pick), remaining))
						end
					end
				else
					
					local picks; picks, reserve = SelectIdentifiersForRequirement(s.required, s.short, availableOnSub, reserve)
					for _, pid in ipairs(picks) do
						table.insert(desiredIdentifiers, pid)
					end
					
					do
						local labels = {}
						for _, pid in ipairs(picks) do table.insert(labels, tostring(pid)) end
						PrintOrdersDebugInfo("Will fetch: " .. table.concat(labels, ", "))
					end
				end
			end

			if #desiredIdentifiers > 0 then
				LogIngredientStep("desiredIdentifiers=[" .. IdentListDebug(desiredIdentifiers) .. "]")
				local mgr = character.AIController.ObjectiveManager
				local getItems = AIObjectiveGetItems(character, mgr, desiredIdentifiers)
				getItems.BasePriority = 120
				
				
				
				
				
				getItems.AllowStealing = true
				getItems.RequireAllItems = true
				getItems.Completed.add(function ()
					LogIngredientStep("AIObjectiveGetItems completed; refreshing fabricator ingredients")
					CleanupTempTags()
					component_to_use.user = character
					component_to_use:RefreshAvailableIngredients()
					local refreshed = GetExtendedIngredients(component_to_use, character)
					if not CanBeFabricated(component_to_use, recipe, refreshed, character) then
						LogIngredientFail("get-items completed but recipe still cannot be fabricated after refresh")
						DebugOrdersSpeak(character, "Couldn't acquire all ingredients for " .. recipe.TargetItem.Name.Value .. ". Skipping.")
						AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
						return
					end
					LogIngredientStep("ingredients verified after gathering; going to fabricator")
					GoToAndFabricate(source, character, remaining_orders, fabricator_to_use, component_to_use, recipe)
				end)
				getItems.Abandoned.add(function ()
					LogIngredientFail("AIObjectiveGetItems abandoned before all ingredients were gathered; desiredIdentifiers=[" .. IdentListDebug(desiredIdentifiers) .. "]")
				end)
				local chatorder = GetOrCreateChatCommandsOrder(character, source)
				chatorder.AddNewSubObjective(getItems, true)
				UpdateOrderTooltip(chatorder.identifier, character, "Gathering missing ingredients…")
				DebugOrdersSpeak(character, "Gathering missing ingredients before crafting.")
				return
			else
				LogIngredientFail("recipe has shortages but no desiredIdentifiers were generated")
			end
		end
	end

	if not recipe and found_medical_fabricator then
		PrintOrdersDebugInfo("Medical Fabricator: " .. found_medical_fabricator.ToString())
		local medical_fabricator_component = found_medical_fabricator and found_medical_fabricator.GetComponentString("Fabricator") or nil
		recipe, recipeHasMats = GetCraftableRecipe(medical_fabricator_component, target, target_type, character, true)
		if recipe then
			fabricator_to_use = found_medical_fabricator
			component_to_use = medical_fabricator_component
		end
	end

	if not recipe and found_medical_fabricator and requireSameSubForFallback then
		local medical_fabricator_component = found_medical_fabricator.GetComponentString("Fabricator")
		local bestRecipe, shortagesNow = FindBestExactMatchRecipe(medical_fabricator_component, target, target_type, character)
		if bestRecipe and SumShortages(shortagesNow) > 0 then
			PrintOrdersDebugInfo("Fallback exact match found on current sub's fabricator, missing ingredients.")
			recipe = bestRecipe
			fabricator_to_use = found_medical_fabricator
			component_to_use = medical_fabricator_component

			local desiredIdentifiers = {}
			local availableOnSub = GetFetchableItems(character)
			LogIngredientStep("medical fallback recipe selected; fetchable items on friendly/current sub=" .. tostring(#availableOnSub) .. "; shortages=" .. tostring(SumShortages(shortagesNow)))
			local reserve = {}
			for _, s in ipairs(shortagesNow or {}) do
				if AllowRecycling and IsRecyclingRecipe(recipe, s.required) then
					local tagIdents = TagLowConditionRecyclingIngredients(recipe, s.required, s.short, character)
					for _, tg in ipairs(tagIdents) do
						table.insert(desiredIdentifiers, tg)
						PrintOrdersDebugInfo("Will fetch (tagged low-condition self-item): " .. tostring(tg))
					end
					local remaining = s.short - #tagIdents
					if remaining > 0 then
						
						local ids = GetRequirementIdentifiers(s.required)
						local pick = ids and ids[1] or nil
						if pick then
							if type(pick) == "string" then pick = Identifier(pick) end
							for i = 1, remaining do table.insert(desiredIdentifiers, pick) end
							PrintOrdersDebugInfo(string.format("Will fetch (fallback id): %s x%d", tostring(pick), remaining))
						end
					end
				else
					
					local picks; picks, reserve = SelectIdentifiersForRequirement(s.required, s.short, availableOnSub, reserve)
					for _, pid in ipairs(picks) do
						table.insert(desiredIdentifiers, pid)
					end
					
					do
						local labels = {}
						for _, pid in ipairs(picks) do table.insert(labels, tostring(pid)) end
						PrintOrdersDebugInfo("Will fetch: " .. table.concat(labels, ", "))
					end
				end
			end

			if #desiredIdentifiers > 0 then
				LogIngredientStep("medical desiredIdentifiers=[" .. IdentListDebug(desiredIdentifiers) .. "]")
				local mgr = character.AIController.ObjectiveManager
				local getItems = AIObjectiveGetItems(character, mgr, desiredIdentifiers)
				getItems.BasePriority = 120
				
				
				
				
				
				getItems.AllowStealing = true
				getItems.RequireAllItems = true
				getItems.Completed.add(function ()
					LogIngredientStep("AIObjectiveGetItems completed; refreshing fabricator ingredients")
					CleanupTempTags()
					component_to_use.user = character
					component_to_use:RefreshAvailableIngredients()
					local refreshed = GetExtendedIngredients(component_to_use, character)
					if not CanBeFabricated(component_to_use, recipe, refreshed, character) then
						LogIngredientFail("get-items completed but recipe still cannot be fabricated after refresh")
						DebugOrdersSpeak(character, "Couldn't acquire all ingredients for " .. recipe.TargetItem.Name.Value .. ". Skipping.")
						AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
						return
					end
					LogIngredientStep("ingredients verified after gathering; going to fabricator")
					GoToAndFabricate(source, character, remaining_orders, fabricator_to_use, component_to_use, recipe)
				end)
				getItems.Abandoned.add(function ()
					LogIngredientFail("AIObjectiveGetItems abandoned before all ingredients were gathered; desiredIdentifiers=[" .. IdentListDebug(desiredIdentifiers) .. "]")
				end)
				local chatorder = GetOrCreateChatCommandsOrder(character, source)
				chatorder.AddNewSubObjective(getItems, true)
				UpdateOrderTooltip(chatorder.identifier, character, "Gathering missing ingredients…")
				DebugOrdersSpeak(character, "Gathering missing ingredients before crafting.")
				return
			else
				LogIngredientFail("medical recipe has shortages but no desiredIdentifiers were generated")
			end
		end
	end
	
	if recipe and fabricator_to_use and component_to_use then
		LogIngredientStep("recipe and fabricator/component ready; going to fabricator")
		GoToAndFabricate(source, character, remaining_orders, fabricator_to_use, component_to_use, recipe)
	else
		if not recipe then
			LogIngredientFail("no recipe/fabricator path succeeded; skipping")
			DebugOrdersSpeak(character, "Failed to find a recipe for " .. target .. " at a fabricator with the required ingredients. Skipping.")
		else
			LogIngredientFail("recipe selected but fabricator/component missing; skipping")
			DebugOrdersSpeak(character, "Failed to craft " .. target .. ". Skipping.")
		end
		
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		return
	end
end

local function Operate(source, character, target, target_type, remaining_orders, first_order)
	DismissInteriorTaskMovementOrders(character, "before OPERATE")
	local found_target = nil
	if target then
		found_target = FindOperable(character, target, target_type, true)
	end

	if found_target then
		EntityReservations.Reserve(found_target, "operate", character)
		if found_target.HasTag("turret") then
			local OrderText = "Operating the " .. string.lower(found_target.Prefab.Name.Value) .. "."
			DebugOrdersSpeak(character, OrderText)
			local chatorder = GetOrCreateChatCommandsOrder(character, source)
			local orderPrefab = OrderPrefab.Prefabs["operateweapons"]
			local order = Order(orderPrefab, found_target, found_target.GetComponentString("Turret")).WithManualPriority(chatorder.Priority+1)
			SetOrder(order, character, source, first_order and not AI_NPC.Config.EnableChat)

			if next(remaining_orders) then
				chatorder.WaitForCompletion = "operateweapons"
				OrderText = "Waiting for Operate Weapons order to complete."
				PrintOrdersDebugInfo("Setting wait for completion to operateweapons.")
				chatorder.WaitForCompletionAction = function()
					EntityReservations.Release(found_target, "operate", character)
					PrintOrdersDebugInfo("Done waiting for completion.")
					chatorder.WaitForCompletion = ""
					chatorder.WaitForCompletionAction = nil
					AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
				end
			else
				AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			end
			UpdateOrderTooltip(chatorder.identifier, character, OrderText)
		elseif found_target.HasTag("reactor") then
			local OrderText = "Operating the " .. string.lower(found_target.Prefab.Name.Value) .. "."
			DebugOrdersSpeak(character, OrderText)
			local chatorder = GetOrCreateChatCommandsOrder(character, source)
			local orderPrefab = OrderPrefab.Prefabs["operatereactor"]
			local order = Order(orderPrefab, "powerup", found_target, found_target.GetComponentString("Reactor")).WithManualPriority(chatorder.Priority+1)
			SetOrder(order, character, source, first_order and not AI_NPC.Config.EnableChat)

			if next(remaining_orders) then
				chatorder.WaitForCompletion = "operatereactor"
				OrderText = "Waiting for Operate Reactor order to complete."
				PrintOrdersDebugInfo("Setting wait for completion to operatereactor.")
				chatorder.WaitForCompletionAction = function()
					EntityReservations.Release(found_target, "operate", character)
					PrintOrdersDebugInfo("Done waiting for completion.")
					chatorder.WaitForCompletion = ""
					chatorder.WaitForCompletionAction = nil
					AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
				end
			else
				AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			end
			UpdateOrderTooltip(chatorder.identifier, character, OrderText)
		end
	else
		DebugOrdersSpeak(character, "Could not find unoccupied " .. target .. " for operate command. Skipping.")
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
	end
end

local function ReturnIsGeneratedSub(sub)
	if not sub then return false end
	if OrdersSafeGet(sub, "IsWreck") == true or OrdersSafeGet(sub, "IsBeacon") == true then return true end
	if IsSubmarineFlagSet(sub, "IsWreck") or IsSubmarineFlagSet(sub, "IsBeacon") then return true end
	local level = OrdersSafeGet(Level, "Loaded")
	if sub == OrdersSafeGet(level, "BeaconStation") then return true end
	local wrecks = OrdersSafeGet(level, "Wrecks")
	if wrecks then
		for wreck in wrecks do
			if wreck == sub then return true end
		end
	end
	return false
end

local function FindReturnHomeSubmarine(source, character)
	local currentHull = OrdersSafeGet(character, "CurrentHull")
	local currentSub = OrdersSafeGet(currentHull, "Submarine") or OrdersSafeGet(character, "Submarine")
	local mainSub = OrdersSafeGet(Submarine, "MainSub")
	if mainSub then return mainSub, "Submarine.MainSub" end

	local sourceSub = OrdersSafeGet(source, "Submarine")
	if sourceSub then return sourceSub, "source.Submarine" end

	local mainSubs = OrdersSafeGet(Submarine, "MainSubs")
	if mainSubs then
		for sub in mainSubs do
			if sub then return sub, "Submarine.MainSubs" end
		end
	end

	local loadedSubs = OrdersSafeGet(Submarine, "Loaded")
	if not loadedSubs then return nil, "none" end

	local characterPos = OrdersSafeGet(character, "WorldPosition")
	local characterTeam = OrdersSafeGet(character, "TeamID")
	local bestFriendly = nil
	local bestFriendlyDistSq = math.huge
	local bestAny = nil
	local bestAnyDistSq = math.huge
	for sub in loadedSubs do
		if sub and sub ~= currentSub and not ReturnIsGeneratedSub(sub) then
			local distSq = DistanceSquared(characterPos, OrdersSafeGet(sub, "WorldPosition"))
			if distSq < bestAnyDistSq then
				bestAny = sub
				bestAnyDistSq = distSq
			end
			if characterTeam ~= nil and OrdersSafeGet(sub, "TeamID") == characterTeam and distSq < bestFriendlyDistSq then
				bestFriendly = sub
				bestFriendlyDistSq = distSq
			end
		end
	end
	if bestFriendly then return bestFriendly, "nearest friendly non-generated sub" end
	if bestAny then return bestAny, "nearest non-generated sub" end
	return nil, "none"
end

local function VanillaReturnToSubmarine(source, character, target, remaining_orders, first_order)
	DismissChatMovementOrders(character, "before vanilla return")
	local manager = character.AIController.ObjectiveManager
	local returnObjective = AIObjectiveReturn(character, source, manager)
	returnObjective.BasePriority = 120
	pcall(function () returnObjective.Priority = 120 end)
	
	returnObjective.Completed.add(function ()
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
	end)

	returnObjective.Abandoned.add(function ()
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
	end)
	
	local OrderText = "Returning to the submarine."
	DebugOrdersSpeak(character, OrderText)
	local chatorder = GetOrCreateChatCommandsOrder(character, source)
	pcall(function () chatorder.Priority = 120 end)
	chatorder.AddNewSubObjective(returnObjective, true)
	UpdateOrderTooltip(chatorder.identifier, character, OrderText)
end

local function ReturnToSubmarine(source, character, target, remaining_orders, first_order)
	if not character or not OrdersSafeGet(character, "AIController") then return end
	DismissChatMovementOrders(character, "before GO_TO_SUBMARINE")
	local orderName = "GO_TO_SUBMARINE"
	local currentHull = OrdersSafeGet(character, "CurrentHull")
	local characterSub = OrdersSafeGet(character, "Submarine")
	local currentSub = OrdersSafeGet(currentHull, "Submarine") or characterSub
	local homeSub, homeReason = FindReturnHomeSubmarine(source, character)
	PrintOrdersStepInfo(orderName .. ": return request bot=" .. OrdersEntityName(character) .. " botHull=" .. OrdersEntityName(currentHull) .. " hullSub=" .. OrdersEntityName(OrdersSafeGet(currentHull, "Submarine")) .. " charSub=" .. OrdersEntityName(characterSub) .. " sourceSub=" .. OrdersEntityName(currentSub) .. " homeSub=" .. OrdersEntityName(homeSub) .. " homeReason=" .. tostring(homeReason) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))

	if not currentHull or not currentSub or not homeSub or currentSub == homeSub then
		PrintOrdersStepInfo(orderName .. ": using vanilla return; docked manual preconditions not met")
		VanillaReturnToSubmarine(source, character, target, remaining_orders, first_order)
		return
	end

	local dockedRoute = FindDockedEntryRoute(character, currentSub, homeSub, orderName)
	if not dockedRoute then
		PrintOrdersStepInfo(orderName .. ": using vanilla return; no docked route from current sub to home sub")
		VanillaReturnToSubmarine(source, character, target, remaining_orders, first_order)
		return
	end

	local previousEntryCleanup = AI_NPC.Orders.EntryCleanupArtifacts
	if previousEntryCleanup then
		pcall(previousEntryCleanup)
		AI_NPC.Orders.EntryCleanupArtifacts = nil
	end

	AI_NPC.Orders.DockedReturnRunId = (AI_NPC.Orders.DockedReturnRunId or 0) + 1
	local returnRunId = AI_NPC.Orders.DockedReturnRunId
	local manager = character.AIController.ObjectiveManager
	local chatorder = GetOrCreateChatCommandsOrder(character, source)
	pcall(function () chatorder.Hurry = true end)
	pcall(function () chatorder.Priority = 120 end)
	pcall(function () chatorder.KeepActiveWithoutSubObjectives = true end)

	local finished = false
	local lastSafetySuppressLogTick = nil

	local function cleanup()
		if chatorder then
			pcall(function () chatorder.ForceHighestPriority = false end)
			pcall(function () chatorder.KeepActiveWithoutSubObjectives = false end)
		end
	end

	local function isCurrentRun()
		if AI_NPC.Orders.DockedReturnRunId ~= returnRunId then
			cleanup()
			return false
		end
		local ok, currentChatOrder = pcall(function () return GetChatCommandsOrder(character) end)
		if not ok or currentChatOrder ~= chatorder then
			cleanup()
			return false
		end
		return true
	end

	local function removeSubObjective(objective, reason)
		if not objective then return end
		local objectiveText = OrdersObjectiveDiagText(objective)
		local removedOk, removedErr = pcall(function () chatorder.RemoveSubObjective(objective) end)
		if removedOk then
			PrintOrdersStepInfo(orderName .. ": retired return subobjective reason=" .. tostring(reason) .. " objective={" .. objectiveText .. "}")
			return
		end
		pcall(function () objective.Abandon = true end)
		pcall(function () objective.IsCompleted = true end)
		pcall(function () objective.Priority = 0 end)
		pcall(function () objective.BasePriority = 0 end)
		PrintOrdersFailInfo(orderName .. ": could not remove return subobjective directly; marked inactive reason=" .. tostring(reason) .. " err=" .. tostring(removedErr) .. " objective={" .. objectiveText .. "}")
	end

	local function suppressFindSafety(phase, tick)
		if not manager then return end
		local ok, active = pcall(function () return manager.GetCurrentObjective() end)
		if not ok or not active then return end
		local isFindSafety = false
		pcall(function ()
			isFindSafety = LuaUserData.IsTargetType(active, "Barotrauma.AIObjectiveFindSafety")
		end)
		if not isFindSafety and string.find(tostring(active), "AIObjectiveFindSafety", 1, true) then
			isFindSafety = true
		end
		if not isFindSafety then return end
		pcall(function () active.Abandon = true end)
		pcall(function () active.IsCompleted = true end)
		pcall(function () active.Priority = 0 end)
		pcall(function () active.BasePriority = 0 end)
		pcall(function () character.AIController.SteeringManager.Reset() end)
		if tick == nil or tick == 1 or tick == 20 or tick == 60 or tick == 120 or tick == 240 or tick == 400 then
			local key = tostring(phase) .. ":" .. tostring(tick)
			if lastSafetySuppressLogTick ~= key then
				lastSafetySuppressLogTick = key
				PrintOrdersStepInfo(orderName .. ": suppressed competing find-safety objective during docked return phase=" .. tostring(phase) .. " tick=" .. tostring(tick) .. " objective={" .. OrdersObjectiveDiagText(active) .. "} snapshot=" .. OrdersCharacterDiagSnapshot(character))
			end
		end
	end

	local function requestDockingDoors()
		EntryRequestDockingDoorOpen(dockedRoute.sourceDoor)
		EntryRequestDockingDoorOpen(dockedRoute.targetDoor)
	end

	local function finish(reason, success)
		if finished then return end
		finished = true
		pcall(function () character.AIController.SteeringManager.Reset() end)
		cleanup()
		PrintOrdersStepInfo(orderName .. ": docked return finished reason=" .. tostring(reason) .. " success=" .. tostring(success) .. " botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")) .. " route={" .. EntryDockedRouteText(dockedRoute) .. "}")
		if success then
			DebugOrdersSpeak(character, "Returned to the home submarine.")
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		else
			DebugOrdersSpeak(character, "I reached the docking port but couldn't return to the submarine.")
			VanillaReturnToSubmarine(source, character, target, remaining_orders, first_order)
		end
	end

	local dockObjective = nil
	local homeReturnFinishQueued = false

	local function isCharacterSubHome()
		return OrdersSafeGet(character, "Submarine") == homeSub
	end

	local function hullNameText(hull)
		local displayName = OrdersSafeGet(hull, "DisplayName")
		local value = OrdersSafeGet(displayName, "Value") or displayName
		return string.lower(tostring(value or OrdersEntityName(hull) or ""))
	end

	local function hullDisplayText(hull)
		local displayName = OrdersSafeGet(hull, "DisplayName")
		local value = OrdersSafeGet(displayName, "Value") or displayName
		if value == nil then return "" end
		return string.match(tostring(value), "^%s*(.-)%s*$") or ""
	end

	local function isLikelyAirlockHull(hull)
		local name = hullNameText(hull)
		return string.find(name, "airlock", 1, true) ~= nil
			or string.find(name, "docking", 1, true) ~= nil
			or string.find(name, "dock", 1, true) ~= nil
	end

	local function homeDockingHull()
		local hull = OrdersSafeGet(dockedRoute.targetWaypoint, "CurrentHull")
		if hull then return hull, "target waypoint hull" end
		hull = OrdersSafeGet(dockedRoute.targetGap, "FlowTargetHull")
		if hull then return hull, "target gap flow hull" end
		hull = OrdersSafeGet(OrdersSafeGet(dockedRoute.targetDoor, "LinkedGap"), "FlowTargetHull")
		if hull then return hull, "target door linked gap flow hull" end
		hull = OrdersSafeGet(dockedRoute.targetDoorItem, "CurrentHull")
		if hull then return hull, "target door item hull" end
		return nil, "none"
	end

	local function findHomeAirlockClearanceWaypoint()
		local waypointList = OrdersSafeGet(WayPoint, "WayPointList")
		if not waypointList then return nil, nil, "waypoint list unavailable", 0 end

		local dockingHull, dockingHullReason = homeDockingHull()
		local startHull = OrdersSafeGet(character, "CurrentHull")
		if not dockingHull and startHull and OrdersSafeGet(startHull, "Submarine") == homeSub then
			dockingHull = startHull
			dockingHullReason = "bot current hull after docked transition"
		end
		local referencePos = OrdersSafeGet(character, "WorldPosition") or dockedRoute.targetPos
		local scanned = 0
		local interior = 0
		local preferred = nil
		local preferredDist = math.huge
		local differentHull = nil
		local differentHullDist = math.huge
		local nonAirlock = nil
		local nonAirlockDist = math.huge
		local any = nil
		local anyDist = math.huge

		for wp in waypointList do
			if wp and OrdersSafeGet(wp, "Submarine") == homeSub then
				scanned = scanned + 1
				if IsPathWaypoint(wp) then
					interior = interior + 1
					local hull = OrdersSafeGet(wp, "CurrentHull")
					local pos = OrdersSafeGet(wp, "WorldPosition")
					local dist = DistanceSquared(referencePos, pos)
					local isDockingHull = dockingHull and hull == dockingHull
					local isStartHull = startHull and hull == startHull
					local isAirlock = isLikelyAirlockHull(hull)
					if dist < anyDist then
						any = wp
						anyDist = dist
					end
					if not isAirlock and dist < nonAirlockDist then
						nonAirlock = wp
						nonAirlockDist = dist
					end
					if not isDockingHull and not isStartHull and dist < differentHullDist then
						differentHull = wp
						differentHullDist = dist
					end
					if not isDockingHull and not isStartHull and not isAirlock and dist < preferredDist then
						preferred = wp
						preferredDist = dist
					end
				end
			end
		end

		local selected = preferred or differentHull or nonAirlock or any
		local selectedDist = preferred and preferredDist or (differentHull and differentHullDist or (nonAirlock and nonAirlockDist or anyDist))
		local selectedKind = preferred and "different non-airlock hull" or (differentHull and "different hull" or (nonAirlock and "nearest non-airlock hull" or "nearest interior path"))
		local selectedHull = OrdersSafeGet(selected, "CurrentHull")
		PrintOrdersStepInfo(orderName .. ": home airlock clearance waypoint scan scanned=" .. tostring(scanned) .. " interiorPath=" .. tostring(interior) .. " dockingHull=" .. OrdersEntityName(dockingHull) .. " dockingHullReason=" .. tostring(dockingHullReason) .. " startHull=" .. OrdersEntityName(startHull) .. " selectedKind=" .. tostring(selectedKind) .. " selected=" .. OrdersEntityName(selected) .. " selectedHull=" .. OrdersEntityName(selectedHull) .. " selectedPos=" .. OrdersVectorText(OrdersSafeGet(selected, "WorldPosition")) .. " selectedDistSq=" .. tostring(selectedDist))
		return selected, dockingHull, selectedKind, interior, selectedHull
	end

	local function findHomeNamedRoomClearanceCandidates()
		local dockingHull, dockingHullReason = homeDockingHull()
		local startHull = OrdersSafeGet(character, "CurrentHull")
		if not dockingHull and startHull and OrdersSafeGet(startHull, "Submarine") == homeSub then
			dockingHull = startHull
			dockingHullReason = "bot current hull after docked transition"
		end

		local referencePos = OrdersSafeGet(character, "WorldPosition") or dockedRoute.targetPos
		local waypointByHull = {}
		local waypointCount = 0
		local waypointList = OrdersSafeGet(WayPoint, "WayPointList")
		if waypointList then
			for wp in waypointList do
				if wp and OrdersSafeGet(wp, "Submarine") == homeSub and IsPathWaypoint(wp) then
					local hull = OrdersSafeGet(wp, "CurrentHull")
					if hull and not waypointByHull[hull] then
						waypointByHull[hull] = wp
						waypointCount = waypointCount + 1
					end
				end
			end
		end

		local candidates = {}
		local scanned = 0
		local skippedUnnamed = 0
		local skippedAirlock = 0
		local skippedStart = 0
		local skippedNoPath = 0
		local ok, err = pcall(function ()
			for hull in homeSub.GetHulls(false) do
				scanned = scanned + 1
				local name = hullDisplayText(hull)
				local lowerName = string.lower(name)
				if name == "" or lowerName == "nil" or lowerName == "hull" then
					skippedUnnamed = skippedUnnamed + 1
				elseif hull == dockingHull or hull == startHull then
					skippedStart = skippedStart + 1
				elseif isLikelyAirlockHull(hull) then
					skippedAirlock = skippedAirlock + 1
				elseif not waypointByHull[hull] then
					skippedNoPath = skippedNoPath + 1
				else
					local pos = OrdersSafeGet(hull, "WorldPosition")
					table.insert(candidates, {
						hull = hull,
						name = name,
						pos = pos,
						waypoint = waypointByHull[hull],
						dist = DistanceSquared(referencePos, pos)
					})
				end
			end
		end)

		if not ok then
			PrintOrdersFailInfo(orderName .. ": home named-room clearance scan failed: " .. tostring(err))
			return {}, dockingHull, dockingHullReason, startHull
		end

		table.sort(candidates, function (a, b)
			return (a.dist or math.huge) < (b.dist or math.huge)
		end)

		local preview = {}
		for i = 1, math.min(#candidates, 6) do
			local candidate = candidates[i]
			table.insert(preview, tostring(i) .. "=" .. tostring(candidate.name) .. "@" .. OrdersVectorText(candidate.pos) .. "/d=" .. tostring(candidate.dist))
		end

		PrintOrdersStepInfo(orderName .. ": home named-room clearance scan scanned=" .. tostring(scanned) .. " candidates=" .. tostring(#candidates) .. " waypoints=" .. tostring(waypointCount) .. " dockingHull=" .. OrdersEntityName(dockingHull) .. " dockingHullReason=" .. tostring(dockingHullReason) .. " startHull=" .. OrdersEntityName(startHull) .. " skippedUnnamed=" .. tostring(skippedUnnamed) .. " skippedStart=" .. tostring(skippedStart) .. " skippedAirlock=" .. tostring(skippedAirlock) .. " skippedNoPath=" .. tostring(skippedNoPath) .. " preview={" .. table.concat(preview, " | ") .. "}")
		return candidates, dockingHull, dockingHullReason, startHull
	end

	local function finishDockedReturnAtHome(reason)
		if homeReturnFinishQueued or finished or not isCurrentRun() then return end
		homeReturnFinishQueued = true
		if dockObjective then
			removeSubObjective(dockObjective, "home return finish handoff: " .. tostring(reason))
			dockObjective = nil
		end
		pcall(function () character.AIController.SteeringManager.Reset() end)
		local success = isCharacterSubHome()
		if not success then
			PrintOrdersStepInfo(orderName .. ": docked return home reached check failed; finishing without clearance goto reason=" .. tostring(reason) .. " homeSub=" .. OrdersEntityName(homeSub) .. " botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
			finish("home sub reached after docked return: " .. tostring(reason), false)
			return
		end

		local clearanceCandidates = findHomeNamedRoomClearanceCandidates()

		if not clearanceCandidates or #clearanceCandidates == 0 then
			PrintOrdersStepInfo(orderName .. ": docked return home reached; no named room clearance candidates available reason=" .. tostring(reason) .. " homeSub=" .. OrdersEntityName(homeSub) .. " botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
			finish("home sub reached after docked return: " .. tostring(reason), true)
			return
		end

		local clearanceFinished = false
		local clearanceObjective = nil
		local currentClearanceCandidate = clearanceCandidates[1]
		local function finishHomeRoomClear(clearReason)
			if clearanceFinished or finished or not isCurrentRun() then return end
			clearanceFinished = true
			removeSubObjective(clearanceObjective, "home room-clear finished: " .. tostring(clearReason))
			pcall(function () character.AIController.SteeringManager.Reset() end)
			local stillHome = isCharacterSubHome()
			PrintOrdersStepInfo(orderName .. ": docked return home room-clear finished reason=" .. tostring(clearReason) .. " success=" .. tostring(stillHome) .. " room=" .. tostring(currentClearanceCandidate and currentClearanceCandidate.name or "nil") .. " target=" .. OrdersEntityName(currentClearanceCandidate and currentClearanceCandidate.hull or nil) .. " waypoint=" .. OrdersEntityName(currentClearanceCandidate and currentClearanceCandidate.waypoint or nil) .. " waypointPos=" .. OrdersVectorText(OrdersSafeGet(currentClearanceCandidate and currentClearanceCandidate.waypoint or nil, "WorldPosition")) .. " botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
			finish("home sub reached after docked return and room clear: " .. tostring(reason) .. " / " .. tostring(clearReason), stillHome)
		end

		clearanceObjective = AIObjectiveGoTo(currentClearanceCandidate.hull, character, manager)
		clearanceObjective.BasePriority = 120
		pcall(function () clearanceObjective.Priority = 120 end)
		clearanceObjective.CloseEnough = math.random(80, 100)
		clearanceObjective.CloseEnoughMultiplier = 1
		clearanceObjective.SpeakIfFails = false

		clearanceObjective.Completed.add(function ()
			finishHomeRoomClear("reached nearest named room " .. tostring(currentClearanceCandidate.name))
		end)

		clearanceObjective.Abandoned.add(function ()
			finishHomeRoomClear("nearest named room abandoned " .. tostring(currentClearanceCandidate.name))
		end)

		local clearanceTicks = 0
		local clearanceTickMs = 100
		local clearanceMaxTicks = 40
		local function clearanceWatchdog()
			if clearanceFinished or finished or not isCurrentRun() then return end
			clearanceTicks = clearanceTicks + 1
			local elapsedMs = clearanceTicks * clearanceTickMs
			if clearanceTicks == 1 or clearanceTicks == 5 or clearanceTicks == 10 or clearanceTicks == 20 or clearanceTicks == 40 or clearanceTicks == clearanceMaxTicks then
				local activeText = "nil"
				local okActive, activeObjective = pcall(function () return manager.GetCurrentObjective() end)
				if okActive and activeObjective then activeText = OrdersObjectiveDiagText(activeObjective) end
				PrintOrdersStepInfo(orderName .. ": docked return home named-room-clear watchdog " .. tostring(elapsedMs) .. "ms room=" .. tostring(currentClearanceCandidate.name) .. " target=" .. OrdersEntityName(currentClearanceCandidate.hull) .. " targetPos=" .. OrdersVectorText(OrdersSafeGet(currentClearanceCandidate.hull, "WorldPosition")) .. " waypoint=" .. OrdersEntityName(currentClearanceCandidate.waypoint) .. " waypointPos=" .. OrdersVectorText(OrdersSafeGet(currentClearanceCandidate.waypoint, "WorldPosition")) .. " botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")) .. " active={" .. activeText .. "}")
			end
			if clearanceTicks >= clearanceMaxTicks then
				finishHomeRoomClear("nearest named room timeout " .. tostring(currentClearanceCandidate.name) .. " " .. tostring(elapsedMs) .. "ms")
				return
			end
			Timer.Wait(clearanceWatchdog, clearanceTickMs)
		end

		PrintOrdersStepInfo(orderName .. ": docked return home reached; queueing nearest named-room-clear goto reason=" .. tostring(reason) .. " roomsFound=" .. tostring(#clearanceCandidates) .. " room=" .. tostring(currentClearanceCandidate.name) .. " target=" .. OrdersEntityName(currentClearanceCandidate.hull) .. " targetPos=" .. OrdersVectorText(OrdersSafeGet(currentClearanceCandidate.hull, "WorldPosition")) .. " waypoint=" .. OrdersEntityName(currentClearanceCandidate.waypoint) .. " waypointPos=" .. OrdersVectorText(OrdersSafeGet(currentClearanceCandidate.waypoint, "WorldPosition")) .. " closeEnough=" .. tostring(clearanceObjective.CloseEnough) .. " maxMs=" .. tostring(clearanceMaxTicks * clearanceTickMs) .. " botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
		UpdateOrderTooltip(chatorder.identifier, character, "Moving to " .. tostring(currentClearanceCandidate.name) .. ".")
		chatorder.AddNewSubObjective(clearanceObjective, true)
		Timer.Wait(clearanceWatchdog, clearanceTickMs)
	end

	dockObjective = AIObjectiveGoTo(dockedRoute.targetEntity, character, manager, true)
	ConfigureEntryGoTo(dockObjective)
	dockObjective.BasePriority = 120
	pcall(function () dockObjective.Priority = 120 end)
	dockObjective.CloseEnough = 50
	dockObjective.ExtraDistanceOutsideSub = 0
	dockObjective.ExtraDistanceWhileSwimming = 0
	dockObjective.AllowGoingOutside = false
	dockObjective.SpeakIfFails = false

	local dockContinued = false
	local manualStarted = false

	local function startManualTransition(reason)
		if manualStarted or finished or not isCurrentRun() then return end
		manualStarted = true
		dockContinued = true
		removeSubObjective(dockObjective, "docked return manual handoff: " .. tostring(reason))
		dockObjective = nil
		local manualTicks = 0
		local manualTickMs = 50
		local manualMaxTicks = 400
		local selectedAiTargetEntity = dockedRoute.sourceDoorItem or dockedRoute.sourcePortItem
		local selectedAiTarget = OrdersSafeGet(selectedAiTargetEntity, "AiTarget")
		local sourcePos = OrdersSafeGet(dockedRoute.sourcePortItem, "WorldPosition") or dockedRoute.targetPos
		local targetAimPos = OrdersSafeGet(dockedRoute.targetPortItem, "WorldPosition") or OrdersSafeGet(dockedRoute.targetDoorItem, "WorldPosition") or (sourcePos and (sourcePos + dockedRoute.dir * 400.0)) or dockedRoute.targetPos
		local homeStableTicks = 0
		local homeStableRequiredTicks = 4

		local function manualStep()
			if finished or not isCurrentRun() then return end
			manualTicks = manualTicks + 1
			suppressFindSafety("manual-transition", manualTicks)
			requestDockingDoors()
			local pos = OrdersSafeGet(character, "WorldPosition")
			local currentHullNow = OrdersSafeGet(character, "CurrentHull")
			local currentSubNow = OrdersSafeGet(character, "Submarine")
			local dockDistSq = DistanceSquared(pos, dockedRoute.targetPos)
			if manualTicks == 1 or manualTicks == 20 or manualTicks == 60 or manualTicks == 120 or manualTicks == 220 or manualTicks == 320 or manualTicks == 400 then
				PrintOrdersStepInfo(orderName .. ": docked return manual watchdog " .. tostring(manualTicks * manualTickMs) .. "ms axis=" .. tostring(dockedRoute.axisName) .. " input=" .. tostring(dockedRoute.inputName) .. " directionSource=" .. tostring(dockedRoute.directionSource) .. " stableHomeTicks=" .. tostring(homeStableTicks) .. " dockDistSq=" .. tostring(dockDistSq) .. " botHull=" .. OrdersEntityName(currentHullNow) .. " botSub=" .. OrdersEntityName(currentSubNow) .. " botPos=" .. OrdersVectorText(pos) .. " route={" .. EntryDockedRouteText(dockedRoute) .. "}")
			end
			local crossed = isCharacterSubHome()
			if crossed then
				homeStableTicks = homeStableTicks + 1
				if homeStableTicks >= homeStableRequiredTicks then
					finishDockedReturnAtHome("manual transition stable " .. tostring(homeStableTicks * manualTickMs) .. "ms total=" .. tostring(manualTicks * manualTickMs) .. "ms")
					return
				end
			else
				homeStableTicks = 0
			end
			if manualTicks >= manualMaxTicks then
				PrintOrdersFailInfo(orderName .. ": docked return manual transition timeout; bot did not cross into home sub. route={" .. EntryDockedRouteText(dockedRoute) .. "} botHull=" .. OrdersEntityName(currentHullNow) .. " botSub=" .. OrdersEntityName(currentSubNow) .. " botPos=" .. OrdersVectorText(pos) .. " dockDistSq=" .. tostring(dockDistSq))
				finish("manual transition timeout", false)
				return
			end
			local ok, err = pcall(function ()
				if selectedAiTarget then
					character.AIController.SelectTarget(selectedAiTarget)
				end
				character.AIController.SteeringManager.Reset()
				AimEntryMovementAt(character, targetAimPos)
				if dockedRoute.inputType then
					character.SetInput(dockedRoute.inputType, false, true)
				end
				character.AIController.SteeringManager.SteeringManual(1.0, dockedRoute.dir * 10.0)
				if manualTicks == 1 or manualTicks == 20 or manualTicks == 60 or manualTicks == 120 or manualTicks == 220 or manualTicks == 320 or manualTicks == 400 then
					PrintOrdersStepInfo(orderName .. ": docked return manual steering issued " .. tostring(manualTicks * manualTickMs) .. "ms aimPos=" .. OrdersVectorText(targetAimPos) .. " selectedAiTargetEntity=" .. OrdersEntityName(selectedAiTargetEntity))
				end
			end)
			if not ok then
				PrintOrdersFailInfo(orderName .. ": docked return manual steering error: " .. tostring(err))
				finish("manual steering error", false)
				return
			end
			Timer.Wait(manualStep, manualTickMs)
		end

		PrintOrdersStepInfo(orderName .. ": starting docked return manual transition reason=" .. tostring(reason) .. " route={" .. EntryDockedRouteText(dockedRoute) .. "} aimPos=" .. OrdersVectorText(targetAimPos) .. " stableMs=" .. tostring(homeStableRequiredTicks * manualTickMs) .. " timeout=20000ms")
		UpdateOrderTooltip(chatorder.identifier, character, "Crossing docked home submarine port.")
		Timer.Wait(manualStep, manualTickMs)
	end

	local function continueAfterDockGoto(reason)
		if dockContinued or finished or not isCurrentRun() then return end
		if isCharacterSubHome() then
			finishDockedReturnAtHome("docked goto reached home: " .. tostring(reason))
			return
		end
		startManualTransition(reason)
	end

	dockObjective.Completed.add(function ()
		continueAfterDockGoto("objective completed")
	end)

	dockObjective.Abandoned.add(function ()
		if finished or not isCurrentRun() then return end
		PrintOrdersFailInfo(orderName .. ": docked return docking-port goto abandoned; trying manual transition anyway. route={" .. EntryDockedRouteText(dockedRoute) .. "} botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
		continueAfterDockGoto("objective abandoned")
	end)

	local dockWatchdogTicks = 0
	local dockWatchdogTickMs = 250
	local function dockWatchdog()
		if dockContinued or manualStarted or finished or not isCurrentRun() then return end
		dockWatchdogTicks = dockWatchdogTicks + 1
		suppressFindSafety("goto-docking-port", dockWatchdogTicks)
		requestDockingDoors()
		local elapsedMs = dockWatchdogTicks * dockWatchdogTickMs
		local pos = OrdersSafeGet(character, "WorldPosition")
		local distSq = DistanceSquared(pos, dockedRoute.targetPos)
		local currentHullNow = OrdersSafeGet(character, "CurrentHull")
		local currentSubNow = OrdersSafeGet(character, "Submarine")
		if dockWatchdogTicks == 1 or dockWatchdogTicks == 4 or dockWatchdogTicks == 8 or dockWatchdogTicks == 16 or dockWatchdogTicks == 32 or dockWatchdogTicks == 60 or dockWatchdogTicks == 80 then
			PrintOrdersStepInfo(orderName .. ": docked return goto watchdog " .. tostring(elapsedMs) .. "ms distSq=" .. tostring(distSq) .. " botHull=" .. OrdersEntityName(currentHullNow) .. " botSub=" .. OrdersEntityName(currentSubNow) .. " botPos=" .. OrdersVectorText(pos) .. " route={" .. EntryDockedRouteText(dockedRoute) .. "}")
		end
		if isCharacterSubHome() then
			finishDockedReturnAtHome("goto watchdog home sub " .. tostring(elapsedMs) .. "ms")
			return
		end
		if distSq < 2500 then
			startManualTransition("dock watchdog near port " .. tostring(elapsedMs) .. "ms")
			return
		end
		if elapsedMs >= 20000 then
			PrintOrdersFailInfo(orderName .. ": docked return docking-port goto timed out before reaching port; falling back to vanilla return. route={" .. EntryDockedRouteText(dockedRoute) .. "} botHull=" .. OrdersEntityName(currentHullNow) .. " botSub=" .. OrdersEntityName(currentSubNow) .. " botPos=" .. OrdersVectorText(pos) .. " distSq=" .. tostring(distSq))
			dockContinued = true
			removeSubObjective(dockObjective, "docked return goto timeout")
			finish("docking-port goto timeout", false)
			return
		end
		Timer.Wait(dockWatchdog, dockWatchdogTickMs)
	end

	local orderText = "Returning to the home submarine through the docked port."
	DebugOrdersSpeak(character, orderText)
	PrintOrdersStepInfo(orderName .. ": queueing docked return docking-port route route={" .. EntryDockedRouteText(dockedRoute) .. "} closeEnough=50 priority=120")
	requestDockingDoors()
	if not isCurrentRun() then return end
	chatorder.AddNewSubObjective(dockObjective, true)
	Timer.Wait(dockWatchdog, dockWatchdogTickMs)
	UpdateOrderTooltip(chatorder.identifier, character, orderText)
end

local function Dive(source, character, target, remaining_orders, first_order)
	if not character or not OrdersSafeGet(character, "AIController") then return end
	DismissChatMovementOrders(character, "before DIVE")
	local orderName = "DIVE"
	local currentHull = OrdersSafeGet(character, "CurrentHull")
	local characterSub = OrdersSafeGet(character, "Submarine")
	local sourceSub = OrdersSafeGet(currentHull, "Submarine") or characterSub or OrdersSafeGet(Submarine, "MainSub")
	local sourceAirlockHull = sourceSub and FindBestEntryHull(character, sourceSub, orderName .. " nearest-airlock") or nil
	local sourceExteriorReference = sourceAirlockHull or currentHull or character
	local sourceExteriorWp = sourceSub and FindBestExteriorWaypoint(character, sourceSub, sourceExteriorReference, orderName .. " source-exit") or nil

	PrintOrdersStepInfo(orderName .. ": request bot=" .. OrdersEntityName(character) .. " botHull=" .. OrdersEntityName(currentHull) .. " charSub=" .. OrdersEntityName(characterSub) .. " sourceSub=" .. OrdersEntityName(sourceSub) .. " sourceAirlock=" .. OrdersEntityName(sourceAirlockHull) .. " sourceAirlockPos=" .. OrdersVectorText(OrdersSafeGet(sourceAirlockHull, "WorldPosition")) .. " sourceExterior=" .. OrdersEntityName(sourceExteriorWp) .. " sourceExteriorPos=" .. OrdersVectorText(OrdersSafeGet(sourceExteriorWp, "WorldPosition")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))

	if currentHull and not sourceExteriorWp then
		DebugOrdersSpeak(character, "I can't find an exit from the submarine.")
		PrintOrdersFailInfo(orderName .. ": inside submarine but no exterior waypoint found sourceSub=" .. OrdersEntityName(sourceSub) .. " botHull=" .. OrdersEntityName(currentHull))
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		return
	end

	AI_NPC.Orders.DiveRunId = (AI_NPC.Orders.DiveRunId or 0) + 1
	local diveRunId = AI_NPC.Orders.DiveRunId
	local manager = character.AIController.ObjectiveManager
	local chatorder = GetOrCreateChatCommandsOrder(character, source)
	pcall(function () chatorder.Hurry = true end)
	pcall(function () chatorder.ForceHighestPriority = true end)
	pcall(function () chatorder.Priority = 120 end)
	pcall(function () chatorder.KeepActiveWithoutSubObjectives = true end)

	local finished = false
	local airlockObjective = nil
	local exitObjective = nil

	local function cleanup()
		if chatorder then
			pcall(function () chatorder.ForceHighestPriority = false end)
			pcall(function () chatorder.KeepActiveWithoutSubObjectives = false end)
		end
	end

	local function isCurrentDiveRun()
		if AI_NPC.Orders.DiveRunId ~= diveRunId then
			cleanup()
			return false
		end
		local ok, currentChatOrder = pcall(function () return GetChatCommandsOrder(character) end)
		if not ok or currentChatOrder ~= chatorder then
			cleanup()
			return false
		end
		return true
	end

	local function removeDiveSubObjective(objective, reason)
		if not objective then return end
		local objectiveText = OrdersObjectiveDiagText(objective)
		local removedOk, removedErr = pcall(function () chatorder.RemoveSubObjective(objective) end)
		if removedOk then
			PrintOrdersStepInfo(orderName .. ": retired subobjective reason=" .. tostring(reason) .. " objective={" .. objectiveText .. "}")
			return
		end
		pcall(function () objective.Abandon = true end)
		pcall(function () objective.IsCompleted = true end)
		pcall(function () objective.Priority = 0 end)
		pcall(function () objective.BasePriority = 0 end)
		PrintOrdersFailInfo(orderName .. ": could not remove subobjective directly; marked inactive reason=" .. tostring(reason) .. " err=" .. tostring(removedErr) .. " objective={" .. objectiveText .. "}")
	end

	local function finishDive(reason, success)
		if finished then return end
		finished = true
		removeDiveSubObjective(airlockObjective, "dive finished: " .. tostring(reason))
		airlockObjective = nil
		removeDiveSubObjective(exitObjective, "dive finished: " .. tostring(reason))
		exitObjective = nil
		pcall(function () character.AIController.SteeringManager.Reset() end)
		pcall(function () AI_NPC.Orders.SetCharacterState(character, false, nil, false, false, false, false, false) end)
		cleanup()
		PrintOrdersStepInfo(orderName .. ": finished reason=" .. tostring(reason) .. " success=" .. tostring(success) .. " botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
		if success then
			DebugOrdersSpeak(character, "Waiting outside.")
			ApplyPriorityWaitOrder(source, character, 120, "DIVE completed")
			if next(remaining_orders) then
				AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			else
				DismissCurrentChatCommandsOrder(character, "DIVE completed")
			end
		else
			DebugOrdersSpeak(character, "I couldn't leave the submarine.")
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		end
	end

	local function getAwayDirection()
		local pos = OrdersSafeGet(character, "WorldPosition")
		local subPos = OrdersSafeGet(sourceSub, "WorldPosition")
		local exitPos = OrdersSafeGet(sourceExteriorWp, "WorldPosition")
		local dir = EntryNormalizeVector(pos and subPos and (pos - subPos) or nil)
		if not dir then dir = EntryNormalizeVector(exitPos and subPos and (exitPos - subPos) or nil) end
		if not dir then dir = EntryNormalizeVector(pos and exitPos and (pos - exitPos) or nil) end
		if not dir then dir = Vector2(0, -1) end
		return dir
	end

	local function startSwimAway(reason)
		if finished or not isCurrentDiveRun() then return end
		removeDiveSubObjective(airlockObjective, "dive swim-away handoff: " .. tostring(reason))
		airlockObjective = nil
		removeDiveSubObjective(exitObjective, "dive swim-away handoff: " .. tostring(reason))
		exitObjective = nil
		pcall(function () character.AIController.SteeringManager.Reset() end)
		local swimTicks = 0
		local swimTickMs = 50
		local swimMaxTicks = 60
		local function swimStep()
			if finished or not isCurrentDiveRun() then return end
			swimTicks = swimTicks + 1
			local pos = OrdersSafeGet(character, "WorldPosition")
			local dir = getAwayDirection()
			local aimPos = pos and (pos + dir * 800.0) or nil
			if swimTicks == 1 or swimTicks == 20 or swimTicks == 40 or swimTicks == 60 then
				PrintOrdersStepInfo(orderName .. ": swim-away watchdog " .. tostring(swimTicks * swimTickMs) .. "ms reason=" .. tostring(reason) .. " dir=" .. OrdersVectorText(dir) .. " aimPos=" .. OrdersVectorText(aimPos) .. " botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(pos))
			end
			local ok, err = pcall(function ()
				character.AIController.SteeringManager.Reset()
				AimEntryMovementAt(character, aimPos)
				character.AIController.SteeringManager.SteeringManual(1.0, dir * 10.0)
			end)
			if not ok then
				PrintOrdersFailInfo(orderName .. ": swim-away steering error: " .. tostring(err))
				finishDive("swim-away steering error", false)
				return
			end
			if swimTicks >= swimMaxTicks then
				finishDive("swam away for 3000ms", true)
				return
			end
			Timer.Wait(swimStep, swimTickMs)
		end
		PrintOrdersStepInfo(orderName .. ": starting swim-away reason=" .. tostring(reason) .. " sourceSub=" .. OrdersEntityName(sourceSub) .. " sourceAirlock=" .. OrdersEntityName(sourceAirlockHull) .. " sourceExterior=" .. OrdersEntityName(sourceExteriorWp) .. " durationMs=3000")
		UpdateOrderTooltip(chatorder.identifier, character, "Swimming away from the submarine.")
		Timer.Wait(swimStep, swimTickMs)
	end

	local function continueAfterExit(reason)
		if finished or not isCurrentDiveRun() then return end
		local hullNow = OrdersSafeGet(character, "CurrentHull")
		if hullNow ~= nil then
			PrintOrdersStepInfo(orderName .. ": exit phase signal while still inside; waiting for hull boundary reason=" .. tostring(reason) .. " botHull=" .. OrdersEntityName(hullNow) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
			return
		end
		startSwimAway(reason)
	end

	local queueExitStage
	queueExitStage = function(reason)
		if finished or not isCurrentDiveRun() then return end
		removeDiveSubObjective(airlockObjective, "dive airlock stage completed: " .. tostring(reason))
		airlockObjective = nil

		exitObjective = AIObjectiveGoTo(sourceExteriorWp, character, manager, true)
		ConfigureEntryGoTo(exitObjective)
		exitObjective.BasePriority = 120
		pcall(function () exitObjective.Priority = 120 end)
		local exitCloseEnough = 50
		exitObjective.CloseEnough = exitCloseEnough
		exitObjective.ExtraDistanceOutsideSub = 0
		exitObjective.ExtraDistanceWhileSwimming = 0
		exitObjective.ForceHighestPriority = true
		exitObjective.SpeakIfFails = false

		exitObjective.Completed.add(function ()
			if finished then return end
			continueAfterExit("exit objective completed")
		end)

		exitObjective.Abandoned.add(function ()
			if finished then return end
			if OrdersSafeGet(character, "CurrentHull") == nil then
				continueAfterExit("exit objective abandoned outside")
			else
				PrintOrdersFailInfo(orderName .. ": exit goto abandoned while still inside sourceExterior=" .. OrdersEntityName(sourceExteriorWp) .. " botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
				finishDive("exit objective abandoned inside", false)
			end
		end)

		local exitWatchdogTicks = 0
		local exitWatchdogTickMs = 250
		local exitLooseThresholdSq = 250000
		local exitTightThresholdSq = 122500
		local function exitWatchdog()
			if finished or not isCurrentDiveRun() then return end
			exitWatchdogTicks = exitWatchdogTicks + 1
			local elapsedMs = exitWatchdogTicks * exitWatchdogTickMs
			local pos = OrdersSafeGet(character, "WorldPosition")
			local exitDistSq = DistanceSquared(pos, OrdersSafeGet(sourceExteriorWp, "WorldPosition"))
			local hullNow = OrdersSafeGet(character, "CurrentHull")
			if exitWatchdogTicks == 1 or exitWatchdogTicks == 4 or exitWatchdogTicks == 8 or exitWatchdogTicks == 16 or exitWatchdogTicks == 24 or exitWatchdogTicks == 32 then
				PrintOrdersStepInfo(orderName .. ": exit watchdog " .. tostring(elapsedMs) .. "ms hull=" .. OrdersEntityName(hullNow) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(pos) .. " exitDistSq=" .. tostring(exitDistSq))
			end
			if hullNow == nil and ((OrdersSafeGet(character, "Submarine") ~= sourceSub and exitDistSq < exitLooseThresholdSq) or exitDistSq < exitTightThresholdSq) then
				continueAfterExit("outside watchdog " .. tostring(elapsedMs) .. "ms")
				return
			end
			if elapsedMs >= 8000 then
				finishDive("exit watchdog timeout", false)
				return
			end
			Timer.Wait(exitWatchdog, exitWatchdogTickMs)
		end

		local orderText = "Leaving the submarine."
		PrintOrdersStepInfo(orderName .. ": queueing source exterior exit reason=" .. tostring(reason) .. " target=" .. OrdersEntityName(sourceExteriorWp) .. " pos=" .. OrdersVectorText(OrdersSafeGet(sourceExteriorWp, "WorldPosition")) .. " sourceAirlock=" .. OrdersEntityName(sourceAirlockHull) .. " sourceAirlockPos=" .. OrdersVectorText(OrdersSafeGet(sourceAirlockHull, "WorldPosition")) .. " closeEnough=" .. tostring(exitCloseEnough) .. " watchdog=8000ms")
		chatorder.AddNewSubObjective(exitObjective, true)
		Timer.Wait(exitWatchdog, exitWatchdogTickMs)
		UpdateOrderTooltip(chatorder.identifier, character, orderText)
	end

	if not currentHull then
		DebugOrdersSpeak(character, "Swimming away from the submarine.")
		PrintOrdersStepInfo(orderName .. ": bot already outside; skipping airlock and exit goto")
		startSwimAway("already outside")
		return
	end

	if not sourceAirlockHull or currentHull == sourceAirlockHull then
		DebugOrdersSpeak(character, "Leaving the submarine.")
		PrintOrdersStepInfo(orderName .. ": already at source airlock or no airlock target; queueing exterior directly currentHull=" .. OrdersEntityName(currentHull) .. " sourceAirlock=" .. OrdersEntityName(sourceAirlockHull))
		queueExitStage("already at airlock")
		return
	end

	airlockObjective = AIObjectiveGoTo(sourceAirlockHull, character, manager, true)
	ConfigureEntryGoTo(airlockObjective)
	airlockObjective.BasePriority = 120
	pcall(function () airlockObjective.Priority = 120 end)
	local airlockCloseEnough = 80
	airlockObjective.CloseEnough = airlockCloseEnough
	airlockObjective.ExtraDistanceOutsideSub = 0
	airlockObjective.ExtraDistanceWhileSwimming = 0
	airlockObjective.AllowGoingOutside = false
	airlockObjective.ForceHighestPriority = true
	airlockObjective.SpeakIfFails = false

	airlockObjective.Completed.add(function ()
		if finished then return end
		queueExitStage("airlock objective completed")
	end)

	airlockObjective.Abandoned.add(function ()
		if finished then return end
		if OrdersSafeGet(character, "CurrentHull") == sourceAirlockHull then
			queueExitStage("airlock objective abandoned at airlock")
		else
			PrintOrdersFailInfo(orderName .. ": airlock goto abandoned before reaching airlock sourceAirlock=" .. OrdersEntityName(sourceAirlockHull) .. " botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
			finishDive("airlock objective abandoned before airlock", false)
		end
	end)

	local airlockWatchdogTicks = 0
	local airlockWatchdogTickMs = 250
	local function airlockWatchdog()
		if finished or not airlockObjective or not isCurrentDiveRun() then return end
		airlockWatchdogTicks = airlockWatchdogTicks + 1
		local elapsedMs = airlockWatchdogTicks * airlockWatchdogTickMs
		local hullNow = OrdersSafeGet(character, "CurrentHull")
		if airlockWatchdogTicks == 1 or airlockWatchdogTicks == 4 or airlockWatchdogTicks == 8 or airlockWatchdogTicks == 16 or airlockWatchdogTicks == 24 or airlockWatchdogTicks == 32 then
			PrintOrdersStepInfo(orderName .. ": airlock watchdog " .. tostring(elapsedMs) .. "ms hull=" .. OrdersEntityName(hullNow) .. " target=" .. OrdersEntityName(sourceAirlockHull) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")))
		end
		if hullNow == sourceAirlockHull then
			queueExitStage("airlock watchdog " .. tostring(elapsedMs) .. "ms")
			return
		end
		if elapsedMs >= 8000 then
			finishDive("airlock watchdog timeout", false)
			return
		end
		Timer.Wait(airlockWatchdog, airlockWatchdogTickMs)
	end

	local orderText = "Going to the airlock."
	DebugOrdersSpeak(character, orderText)
	PrintOrdersStepInfo(orderName .. ": queueing source airlock target=" .. OrdersEntityName(sourceAirlockHull) .. " pos=" .. OrdersVectorText(OrdersSafeGet(sourceAirlockHull, "WorldPosition")) .. " exterior=" .. OrdersEntityName(sourceExteriorWp) .. " exteriorPos=" .. OrdersVectorText(OrdersSafeGet(sourceExteriorWp, "WorldPosition")) .. " closeEnough=" .. tostring(airlockCloseEnough) .. " watchdog=8000ms")
	chatorder.AddNewSubObjective(airlockObjective, true)
	Timer.Wait(airlockWatchdog, airlockWatchdogTickMs)
	UpdateOrderTooltip(chatorder.identifier, character, orderText)
end

local function IsEnterDockedFriendlySub(character, sub)
	if not character or not sub then return false end
	local subTeam = OrdersSafeGet(sub, "TeamID")
	local characterTeam = OrdersSafeGet(character, "TeamID")
	if subTeam ~= nil and characterTeam ~= nil and subTeam == characterTeam then return true end
	if subTeam ~= nil then
		local ok, friendly = pcall(function () return character.IsOnFriendlyTeam(subTeam) end)
		if ok and friendly == true then return true end
	end
	return false
end

local function IsEnterDockedTargetCandidate(character, sub, homeSub, sourceSub)
	if not sub or sub == homeSub or sub == sourceSub then return false end
	local isBeacon = OrdersSafeGet(sub, "IsBeacon") == true or IsSubmarineFlagSet(sub, "IsBeacon")
	if IsSubmarineFlagSet(sub, "IsOutpost") then return false end
	if not isBeacon and IsEnterDockedFriendlySub(character, sub) then return false end
	return true
end

local function FindEnterDockedTargetSubmarine(source, character)
	local orderName = "ENTER_DOCKED"
	local currentHull = OrdersSafeGet(character, "CurrentHull")
	local currentSub = OrdersSafeGet(currentHull, "Submarine") or OrdersSafeGet(character, "Submarine")
	local homeSub, homeReason = FindReturnHomeSubmarine(source, character)
	local sourceSub = currentSub
	local sourceReason = "character current sub"
	if not sourceSub or not IsEnterDockedFriendlySub(character, sourceSub) then
		sourceSub = homeSub
		sourceReason = "home sub fallback: " .. tostring(homeReason)
	end
	if not sourceSub then
		PrintOrdersFailInfo(orderName .. ": could not determine source/home submarine for docked entry target scan")
		return nil, nil, nil
	end

	local loadedSubs = OrdersSafeGet(Submarine, "Loaded")
	if not loadedSubs then
		PrintOrdersFailInfo(orderName .. ": Submarine.Loaded unavailable during docked target scan")
		return nil, sourceSub, nil
	end

	local bestSub = nil
	local bestRoute = nil
	local bestScore = math.huge
	local candidateCount = 0
	local routedCount = 0

	for sub in loadedSubs do
		if IsEnterDockedTargetCandidate(character, sub, homeSub, sourceSub) then
			candidateCount = candidateCount + 1
			local route = FindDockedEntryRoute(character, sourceSub, sub, orderName .. " target-scan")
			local subPos = OrdersSafeGet(sub, "WorldPosition")
			local distSq = DistanceSquared(OrdersSafeGet(character, "WorldPosition"), subPos)
			if route then
				routedCount = routedCount + 1
				local routeDistSq = tonumber(route.distSq) or math.huge
				local score = routeDistSq + (distSq * 0.001)
				PrintOrdersStepInfo(orderName .. ": docked target candidate[" .. tostring(candidateCount) .. "] routed=" .. tostring(routedCount) .. " sub=" .. OrdersEntityName(sub) .. " sourceSub=" .. OrdersEntityName(sourceSub) .. " sourceReason=" .. tostring(sourceReason) .. " distSq=" .. tostring(distSq) .. " score=" .. tostring(score) .. " route={" .. EntryDockedRouteText(route) .. "}")
				if score < bestScore then
					bestScore = score
					bestSub = sub
					bestRoute = route
				end
			else
				PrintOrdersStepInfo(orderName .. ": docked target candidate[" .. tostring(candidateCount) .. "] has no active docking route from sourceSub=" .. OrdersEntityName(sourceSub) .. " sub=" .. OrdersEntityName(sub) .. " distSq=" .. tostring(distSq))
			end
		end
	end

	PrintOrdersStepInfo(orderName .. ": target scan sourceSub=" .. OrdersEntityName(sourceSub) .. " homeSub=" .. OrdersEntityName(homeSub) .. " currentSub=" .. OrdersEntityName(currentSub) .. " candidates=" .. tostring(candidateCount) .. " routed=" .. tostring(routedCount) .. " selected=" .. OrdersEntityName(bestSub) .. " score=" .. tostring(bestScore))
	return bestSub, sourceSub, bestRoute
end

local function EnterDockedSubmarine(source, character, remaining_orders, first_order)
	local targetSub = FindEnterDockedTargetSubmarine(source, character)
	EnterGeneratedSubInterior(source, character, remaining_orders, "ENTER_DOCKED", "docked submarine", targetSub)
end

local function StoreItem(source, character, target, target_type, remaining_orders, first_order, current_order)
	DismissInteriorTaskMovementOrders(character, "before STORE")
	local found_item = nil
	if target then
		found_item = FindItemInInventory(character, target, target_type, true)
	end

	if found_item then
		MarkRepeatedOrderFound(current_order)
		if OrdersItemIgnoredByAI(found_item) then
			DebugOrdersSpeak(character, "I cannot safely store that item. Skipping.")
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			return
		end
		PrintOrdersDebugInfo(found_item)
		local OrderText = "Storing " .. string.lower(found_item.Prefab.Name.Value) .. "."
		DebugOrdersSpeak(character, OrderText)
		found_item.DontCleanUp = false
		
		local manager = character.AIController.ObjectiveManager
		local cleanupObjective = AIObjectiveCleanupItem(found_item, character, manager)
		cleanupObjective.BasePriority = 100
		
		cleanupObjective.Completed.add(function ()
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		end)
	
		cleanupObjective.Abandoned.add(function ()
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		end)
		
		local chatorder = GetOrCreateChatCommandsOrder(character, source)
		chatorder.AddNewSubObjective(cleanupObjective, true)
		UpdateOrderTooltip(chatorder.identifier, character, OrderText)
	else
		CancelRemainingRepeatedBatch(remaining_orders, current_order)
		if not ShouldSuppressRepeatedMiss(current_order) then
			DebugOrdersSpeak(character, "Could not find " .. target .. " for store command. Skipping.")
		end
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
	end
end

local function Rescue(source, character, target, remaining_orders, first_order)
	DismissChatMovementOrders(character, "before RESCUE")
	local found_target = nil
	
	if target and target == "me" then
		found_target = source
	elseif target then
		
		found_target = FindCharacter(character, target, nil, true, true)
	end

	if found_target then
		PrintOrdersDebugInfo(found_target)
		local OrderText = "Giving medical attention to " .. found_target.Name .. "!"
		DebugOrdersSpeak(character, OrderText)

		local manager = character.AIController.ObjectiveManager
		local rescueObjective = AIObjectiveRescue(character, found_target, manager)
		rescueObjective.BasePriority = 120
		pcall(function () rescueObjective.Priority = 120 end)
		
		rescueObjective.Completed.add(function ()
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		end)
		
		rescueObjective.Abandoned.add(function ()
			local orderPrefab = OrderPrefab.Prefabs["rescue"]
			local order = Order(orderPrefab, "rescue all", nil, nil).WithManualPriority(120)
			SetOrder(order, character, source, first_order and not AI_NPC.Config.EnableChat)
			
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		end)
		
		local chatorder = GetOrCreateChatCommandsOrder(character, source)
		pcall(function () chatorder.Priority = 120 end)
		chatorder.AddNewSubObjective(rescueObjective, true)
		UpdateOrderTooltip(chatorder.identifier, character, OrderText)
	else
		if target then
			DebugOrdersSpeak(character, "Could not find " .. target .. " to save. Accepting general rescue order instead.")
		else
			DebugOrdersSpeak(character, "No target specified. Accepting general rescue order instead.")
		end

		local orderPrefab = OrderPrefab.Prefabs["rescue"]
		local order = Order(orderPrefab, "rescue all", nil, nil).WithManualPriority(120)
		SetOrder(order, character, source, first_order and not AI_NPC.Config.EnableChat)
	
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
	end
end



local function Steer(source, character, option, remaining_orders, first_order)
	PrintOrdersStepInfo("STEER " .. tostring(option) .. ": requested by " .. OrdersEntityName(source) .. " for " .. OrdersEntityName(character))
	DismissChatMovementOrders(character, "before STEER")
	DismissSteerOrdersBeforeSubmarineMovement(character)

	
	local navterminal = GetOperatedNavTerminal(character)
	if navterminal then
		PrintOrdersStepInfo("STEER " .. tostring(option) .. ": using already-operated nav terminal " .. OrdersEntityName(navterminal))
	end
	if not navterminal then
		
		navterminal = FindNavTerminal(character, true)
		if navterminal then
			PrintOrdersStepInfo("STEER " .. tostring(option) .. ": found nav terminal " .. OrdersEntityName(navterminal))
		end
	end

	if navterminal then
		local steering = navterminal.GetComponentString("Steering")
		if not steering then
			PrintOrdersFailInfo("STEER " .. tostring(option) .. ": nav terminal has no Steering component: " .. OrdersEntityName(navterminal))
			DebugOrdersSpeak(character, "Nav terminal has no Steering component. Skipping.")
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			return
		end

		EntityReservations.Reserve(navterminal, "operate", character)
		PrintOrdersStepInfo("STEER " .. tostring(option) .. ": reserved nav terminal " .. OrdersEntityName(navterminal))
		local OrderText = "Operating the " .. string.lower(navterminal.Prefab.Name.Value) .. "."
		DebugOrdersSpeak(character, OrderText)
		local chatorder = GetOrCreateChatCommandsOrder(character, source)
		pcall(function () chatorder.Hurry = true end)
		pcall(function () chatorder.Priority = 120 end)
		local orderPrefab = OrderPrefab.Prefabs["steer"]
		local order = Order(orderPrefab, option, navterminal, steering, source).WithManualPriority(chatorder.Priority+1)
		SetOrder(order, character, source, first_order and not AI_NPC.Config.EnableChat)
		PrintOrdersStepInfo("STEER " .. tostring(option) .. ": steer order assigned; autopilot=" .. tostring(steering.AutoPilot) .. " controlledSub=" .. tostring(steering.ControlledSub))

		if next(remaining_orders) then
			chatorder.WaitForCompletion = "steer"
			OrderText = "Waiting for Steering order to complete."
			PrintOrdersStepInfo("STEER " .. tostring(option) .. ": waiting for steer completion before continuing queued orders")
			chatorder.WaitForCompletionAction = function()
				EntityReservations.Release(navterminal, "operate", character)
				PrintOrdersStepInfo("STEER " .. tostring(option) .. ": completion callback fired; released nav terminal and continuing orders")
				chatorder.WaitForCompletion = ""
				chatorder.WaitForCompletionAction = nil
				AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			end
		else
			PrintOrdersStepInfo("STEER " .. tostring(option) .. ": no queued orders; leaving steering order active")
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		end
		UpdateOrderTooltip(chatorder.identifier, character, OrderText)
	else
		PrintOrdersFailInfo("STEER " .. tostring(option) .. ": could not find an unoccupied navigation terminal")
		DebugOrdersSpeak(character, "Could not find unoccupied navigation terminal for steer command. Skipping.")
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
	end
end


local function MoveSubmarine(source, character, x, y, remaining_orders, first_order)
	DismissChatMovementOrders(character, "before MOVE_SUBMARINE")
	local function MoveSubToCoords(source, character, navterminal, dxMeters, dyMeters, remaining_orders, first_order)
		PrintOrdersStepInfo(string.format("MOVE_SUBMARINE: preparing autopilot delta=(%.1fm, %.1fm) using %s", dxMeters, dyMeters, OrdersEntityName(navterminal)))
		local chatorder = GetOrCreateChatCommandsOrder(character, source)
		pcall(function () chatorder.Hurry = true end)
		pcall(function () chatorder.Priority = 120 end)
		local OrderText = string.format("Moving submarine (%.1fm, %.1fm).", dxMeters, dyMeters)
		DebugOrdersSpeak(character, OrderText)
		UpdateOrderTooltip(chatorder.identifier, character, OrderText)

		local orderPrefab = OrderPrefab.Prefabs["steer"]
		local steering = navterminal.GetComponentString("Steering")

		if not steering then
			PrintOrdersFailInfo("MOVE_SUBMARINE: nav terminal has no Steering component: " .. OrdersEntityName(navterminal))
			return
		end

		local sub = steering.ControlledSub
		if not sub then
			PrintOrdersFailInfo("MOVE_SUBMARINE: Steering has no ControlledSub on " .. OrdersEntityName(navterminal))
			return
		end

		
		
		if not next(remaining_orders) then
			local order = Order(orderPrefab, "maintainposition", navterminal, steering, source).WithManualPriority(chatorder.Priority+1)
			SetOrder(order, character, source, first_order and not AI_NPC.Config.EnableChat)
		end
		
		
		local dxWorld = dxMeters / Physics.DisplayToRealWorldRatio
		local dyWorld = dyMeters / Physics.DisplayToRealWorldRatio
		local targetPos = sub.WorldPosition + Vector2(dxWorld, dyWorld)

		
		steering.AutoPilot = true
		
		steering.PosToMaintain = targetPos
		PrintOrdersStepInfo(string.format("MOVE_SUBMARINE: autopilot ON; subPos=%s targetPos=%s delta=(%.1fm, %.1fm)", OrdersVectorText(sub.WorldPosition), OrdersVectorText(targetPos), dxMeters, dyMeters))
	end

	DismissSteerOrdersBeforeSubmarineMovement(character)

	local dxMeters = tonumber(x) or 0
	local dyMeters = tonumber(y) or 0
	PrintOrdersStepInfo(string.format("MOVE_SUBMARINE: requested delta=(%.1fm, %.1fm) by %s for %s", dxMeters, dyMeters, OrdersEntityName(source), OrdersEntityName(character)))

	
	if dxMeters == 0 and dyMeters == 0 then
		PrintOrdersFailInfo("MOVE_SUBMARINE: zero movement requested; skipping")
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		return
	end

	
	local navterminal = GetOperatedNavTerminal(character)
	if navterminal then
		PrintOrdersStepInfo("MOVE_SUBMARINE: using already-operated nav terminal " .. OrdersEntityName(navterminal))
		EntityReservations.Reserve(navterminal, "operate", character)
		PrintOrdersStepInfo("MOVE_SUBMARINE: reserved nav terminal " .. OrdersEntityName(navterminal))
		MoveSubToCoords(source, character, navterminal, dxMeters, dyMeters, remaining_orders, first_order)
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		return
	end

	
	navterminal = FindNavTerminal(character, true)
	if not navterminal then
		PrintOrdersFailInfo("MOVE_SUBMARINE: could not find an unoccupied navigation terminal")
		DebugOrdersSpeak(character, "Could not find a navigation terminal to move the submarine. Skipping.")
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		return
	end

	
	EntityReservations.Reserve(navterminal, "operate", character)
	PrintOrdersStepInfo("MOVE_SUBMARINE: reserved nav terminal " .. OrdersEntityName(navterminal))

	
	local OrderText = string.format("Going to navigation terminal to move submarine (%.1fm, %.1fm).", dxMeters, dyMeters)
	DebugOrdersSpeak(character, OrderText)

	local manager = character.AIController.ObjectiveManager
	local gotoObjective = AIObjectiveGoTo(navterminal, character, manager)
	gotoObjective.BasePriority = 120

	gotoObjective.Completed.add(function ()
		PrintOrdersStepInfo("MOVE_SUBMARINE: reached nav terminal " .. OrdersEntityName(navterminal))
		
		MoveSubToCoords(source, character, navterminal, dxMeters, dyMeters, remaining_orders, first_order)
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
	end)

	gotoObjective.Abandoned.add(function ()
		PrintOrdersFailInfo("MOVE_SUBMARINE: goto nav terminal abandoned: " .. OrdersEntityName(navterminal))
		DebugOrdersSpeak(character, "Couldn't reach navigation terminal. Skipping.")
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
	end)

	local chatorder = GetOrCreateChatCommandsOrder(character, source)
	pcall(function () chatorder.Hurry = true end)
	pcall(function () chatorder.Priority = 120 end)
	chatorder.AddNewSubObjective(gotoObjective, true)
	UpdateOrderTooltip(chatorder.identifier, character, OrderText)
end


local function MoveSubmarineToTarget(source, character, target, target_type, remaining_orders, first_order)
	DismissChatMovementOrders(character, "before MOVE_SUBMARINE_TO_TARGET")
	DismissSteerOrdersBeforeSubmarineMovement(character)
	PrintOrdersStepInfo("MOVE_SUBMARINE_TO_TARGET: requested target=" .. tostring(target) .. " type=" .. tostring(target_type) .. " by " .. OrdersEntityName(source) .. " for " .. OrdersEntityName(character))

	local found_target = nil
	if target and target == "me" then
		found_target = source
	elseif target then
		found_target = FindCharacterOutsideSubmarine(target, target_type, false)
	end

	if not found_target then
		PrintOrdersFailInfo("MOVE_SUBMARINE_TO_TARGET: could not find friendly outside-sub target=" .. tostring(target) .. " type=" .. tostring(target_type))
		DebugOrdersSpeak(character, "Couldn't find a friendly character to approach. Skipping.")
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		return
	end

	local function GetApproxTransducerCenter(navterminalItem)
		if navterminalItem and navterminalItem.Submarine then
			return navterminalItem.Submarine.WorldPosition
		end
		return navterminalItem.WorldPosition
	end

	
	local function GetSubRadiusTowardPointWorld(sub, worldPoint)
		if not sub then return 0 end

		local borders = sub.GetDockedBorders()
		if not borders then return 0 end

		local worldX = borders.X + sub.WorldPosition.X
		local worldY = borders.Y + sub.WorldPosition.Y
		local w = borders.Width
		local h = borders.Height

		
		local center = Vector2(worldX + w * 0.5, worldY - h * 0.5)

		local v = worldPoint - center
		if v.LengthSquared() < 0.0001 then
			return math.max(w, h) * 0.5
		end

		local dir = Vector2.Normalize(v)

		
		
		local rx = w * 0.5
		local ry = h * 0.5
		return math.abs(dir.X) * rx + math.abs(dir.Y) * ry
	end

	local function DoApproachWithNavTerminal(navterminal, dxBufferMeters)
		PrintOrdersStepInfo("MOVE_SUBMARINE_TO_TARGET: preparing approach to " .. OrdersEntityName(found_target) .. " using " .. OrdersEntityName(navterminal))
		local chatorder = GetOrCreateChatCommandsOrder(character, source)
		pcall(function () chatorder.Hurry = true end)
		pcall(function () chatorder.Priority = 120 end)

		local steering = navterminal.GetComponentString("Steering")
		local sonar    = navterminal.GetComponentString("Sonar")

		if not steering then
			PrintOrdersFailInfo("MOVE_SUBMARINE_TO_TARGET: nav terminal has no Steering component: " .. OrdersEntityName(navterminal))
			DebugOrdersSpeak(character, "Nav terminal has no Steering component. Skipping.")
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			return
		end

		local sub = steering.ControlledSub
		if not sub then
			PrintOrdersFailInfo("MOVE_SUBMARINE_TO_TARGET: Steering has no ControlledSub on " .. OrdersEntityName(navterminal))
			DebugOrdersSpeak(character, "Steering has no ControlledSub. Skipping.")
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			return
		end

		
		if not sonar then
			PrintOrdersFailInfo("MOVE_SUBMARINE_TO_TARGET: nav terminal has no Sonar component: " .. OrdersEntityName(navterminal))
			DebugOrdersSpeak(character, "Nav terminal has no Sonar component. Skipping.")
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			return
		end

		local transducerCenter = GetApproxTransducerCenter(navterminal)

		
		local distSqr = Vector2.DistanceSquared(found_target.WorldPosition, transducerCenter)
		local range = sonar.Range or 0
		local visible = (range > 0) and (distSqr <= (range * range))

		
		if not visible and found_target.Params and found_target.Params.DistantSonarRange and found_target.Params.DistantSonarRange > 0 then
			local dr = found_target.Params.DistantSonarRange
			visible = distSqr <= (dr * dr)
		end

		if not visible then
			PrintOrdersFailInfo(string.format("MOVE_SUBMARINE_TO_TARGET: target %s not visible on sonar; distSqr=%.1f range=%.1f", OrdersEntityName(found_target), tonumber(distSqr) or 0, tonumber(range) or 0))
			DebugOrdersSpeak(character, "Target isn't visible on sonar. Skipping.")
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			return
		end

		
		if not next(remaining_orders) then
			local orderPrefab = OrderPrefab.Prefabs["steer"]
			local order = Order(orderPrefab, "maintainposition", navterminal, steering, source).WithManualPriority(chatorder.Priority+1)
			SetOrder(order, character, source, first_order and not AI_NPC.Config.EnableChat)
		end

		
		local bufferMeters = tonumber(dxBufferMeters) or 1.0
		local extraCharMeters = 2.0
		
		local radiusWorld = GetSubRadiusTowardPointWorld(sub, found_target.WorldPosition)
		local safeDistWorld = (radiusWorld + (bufferMeters + extraCharMeters) / Physics.DisplayToRealWorldRatio)

		
		
		local diff = sub.WorldPosition - found_target.WorldPosition
		if diff.LengthSquared() < 0.0001 then
			PrintOrdersStepInfo("MOVE_SUBMARINE_TO_TARGET: already on top of target; holding position")
			DebugOrdersSpeak(character, "Already on top of target. Holding position.")
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			return
		end

		local dist = diff.Length()
		local awayDir = diff / dist

		if dist <= safeDistWorld then
			PrintOrdersStepInfo(string.format("MOVE_SUBMARINE_TO_TARGET: already within safe distance; distWorld=%.1f safeDistWorld=%.1f", tonumber(dist) or 0, tonumber(safeDistWorld) or 0))
			DebugOrdersSpeak(character, "Already within safe distance. Holding position.")
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			return
		end

		local desiredPos = found_target.WorldPosition + awayDir * safeDistWorld

		local OrderText = "Approaching " .. found_target.Name .. "."
		DebugOrdersSpeak(character, OrderText)
		UpdateOrderTooltip(chatorder.identifier, character, OrderText)

		
		steering.AutoPilot = true
		steering.PosToMaintain = desiredPos
		PrintOrdersStepInfo(string.format("MOVE_SUBMARINE_TO_TARGET: autopilot ON; target=%s targetPos=%s subPos=%s desiredPos=%s safeDistWorld=%.1f", OrdersEntityName(found_target), OrdersVectorText(found_target.WorldPosition), OrdersVectorText(sub.WorldPosition), OrdersVectorText(desiredPos), tonumber(safeDistWorld) or 0))

		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
	end

	
	local navterminal = GetOperatedNavTerminal(character)
	if navterminal then
		PrintOrdersStepInfo("MOVE_SUBMARINE_TO_TARGET: using already-operated nav terminal " .. OrdersEntityName(navterminal))
		EntityReservations.Reserve(navterminal, "operate", character)
		PrintOrdersStepInfo("MOVE_SUBMARINE_TO_TARGET: reserved nav terminal " .. OrdersEntityName(navterminal))
		DoApproachWithNavTerminal(navterminal, 1.0)
		return
	end

	
	navterminal = FindNavTerminal(character, true)
	if not navterminal then
		PrintOrdersFailInfo("MOVE_SUBMARINE_TO_TARGET: could not find an unoccupied navigation terminal")
		DebugOrdersSpeak(character, "Could not find a navigation terminal. Skipping.")
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		return
	end

	
	EntityReservations.Reserve(navterminal, "operate", character)
	PrintOrdersStepInfo("MOVE_SUBMARINE_TO_TARGET: reserved nav terminal " .. OrdersEntityName(navterminal))

	
	local chatorder = GetOrCreateChatCommandsOrder(character, source)
	pcall(function () chatorder.Hurry = true end)
	pcall(function () chatorder.Priority = 120 end)
	local OrderText = "Going to navigation terminal to approach " .. found_target.Name .. "."
	DebugOrdersSpeak(character, OrderText)
	UpdateOrderTooltip(chatorder.identifier, character, OrderText)

	local manager = character.AIController.ObjectiveManager
	local gotoObjective = AIObjectiveGoTo(navterminal, character, manager)
	gotoObjective.BasePriority = 120

	gotoObjective.Completed.add(function()
		PrintOrdersStepInfo("MOVE_SUBMARINE_TO_TARGET: reached nav terminal " .. OrdersEntityName(navterminal))
		DoApproachWithNavTerminal(navterminal, 1.0)
	end)

	gotoObjective.Abandoned.add(function()
		PrintOrdersFailInfo("MOVE_SUBMARINE_TO_TARGET: goto nav terminal abandoned: " .. OrdersEntityName(navterminal))
		DebugOrdersSpeak(character, "Couldn't reach navigation terminal. Skipping.")
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
	end)

	chatorder.AddNewSubObjective(gotoObjective, true)
end











































local function WaterPlants(source, character, target, remaining_orders, first_order)
	DismissInteriorTaskMovementOrders(character, "before WATER_PLANTS")
	local function FindWateringCanInInventory()
		if not character or not character.Inventory then return nil end
		for inventory_item in character.Inventory.AllItems do
			if inventory_item and not OrdersItemIgnoredByAI(inventory_item) and inventory_item.HasAccess(character) then
				local id = inventory_item.Prefab and inventory_item.Prefab.Identifier and string.lower(inventory_item.Prefab.Identifier.Value) or ""
				if id == "wateringcan" or inventory_item.HasTag("wateringcan") then
					return inventory_item
				end
			end
		end
		return nil
	end

	local function GetPlanterWaterNeed(planter)
		local living = 0
		local needsWater = false
		local lowestPercent = 1.0

		if not planter or not planter.GrowableSeeds then return false, living, lowestPercent end

		for seed in planter.GrowableSeeds do
			if seed and not seed.Decayed then
				living = living + 1
				local maxWater = seed.MaxWater or 100.0
				local health = seed.Health or 0.0
				if maxWater > 0 then
					lowestPercent = math.min(lowestPercent, health / maxWater)
				end
				
				if maxWater > 0 and (health / maxWater) < 0.95 then
					needsWater = true
				end
			end
		end

		return needsWater, living, lowestPercent
	end

	local function LooksLikePlanter(item)
		if not item or item.Removed or not item.Prefab then return false end
		local id = string.lower(item.Prefab.Identifier.Value)
		if id == "smallplanter" or string.find(id, "planter", 1, true) then return true end
		if item.HasTag("planter") then return true end
		return false
	end

	local function FindPlanterNeedingWater()
		if not character or not character.Submarine then return nil end

		local bestItem = nil
		local bestScore = -999999999
		local currentSub = character.Submarine
		local scanned = 0
		local needing = 0

		
		
		
		for _, item in pairs(Item.ItemList) do
			if item and item.Submarine == currentSub and LooksLikePlanter(item) and not item.ParentInventory then
				scanned = scanned + 1
				local planter = item.GetComponentString("Planter")
				if planter then
					local holdable = item.GetComponent(Components.Holdable)
					if holdable and holdable.Attachable and not holdable.Attached then goto continue_planter end

					local needsWater, living, lowestPercent = GetPlanterWaterNeed(planter)
					if needsWater and living > 0 then
						needing = needing + 1
						local dx = item.WorldPosition.X - character.WorldPosition.X
						local dy = item.WorldPosition.Y - character.WorldPosition.Y
						local distSq = dx * dx + dy * dy
						
						
						local score = (1.0 - lowestPercent) * 1000000.0 - (distSq / 10000.0)
						if score > bestScore then
							bestScore = score
							bestItem = item
						end
					end
				end
			end
			::continue_planter::
		end

		PrintOrdersDebugInfo("WATER_PLANTS scanned " .. tostring(scanned) .. " planter(s), " .. tostring(needing) .. " need water.")
		return bestItem
	end

	local function AimPositionFor(item)
		local pos = item.WorldPosition
		
		if character.Submarine then
			return pos - character.Submarine.Position
		end
		return pos
	end

	local function FinishWatering()
		Globals.AimStates[character.ID] = nil
		if character.AIController then
			character.AIController.freezeAI = false
			character.AIController.Enabled = true
		end
	end

	local function DismissChatCommandsOrder()
		if not character or not character.AIController or not character.CurrentOrders then return end
		local manager = character.AIController.ObjectiveManager
		if not manager then return end
		for order in character.CurrentOrders do
			if order.identifier == "chat_commands" then
				
				
				manager.DismissSelf(order)
				RemovePreviousChatCommandIcon(character)
			end
		end
	end

	local function FinishWaterPlantsOrder(message)
		FinishWatering()
		DismissChatCommandsOrder()
		if message then DebugOrdersSpeak(character, message) end
		Timer.Wait(function () AI_NPC.Orders.ProcessOrder(source, character, remaining_orders) end, 100)
	end

	local wateringCan = FindWateringCanInInventory()
	if not wateringCan then
		if target == "after_get_wateringcan" then
			FinishWaterPlantsOrder("Could not find a watering can for watering plants. Skipping.")
			return
		end
		DebugOrdersSpeak(character, "Getting a watering can before watering the plants.")
		table.insert(remaining_orders, 1, {order = "WATER_PLANTS", target = "after_get_wateringcan"})
		GetItem(source, character, "wateringcan", nil, remaining_orders, first_order)
		return
	end

	local planterItem = FindPlanterNeedingWater()
	if not planterItem then
		FinishWaterPlantsOrder("All plants are watered.")
		return
	end

	PrintOrdersDebugInfo(planterItem)
	local manager = character.AIController.ObjectiveManager
	local gotoObjective = AIObjectiveGoTo(planterItem, character, manager)
	gotoObjective.BasePriority = 100
	gotoObjective.CloseEnough = 80

	local OrderText = "Watering plants."
	DebugOrdersSpeak(character, OrderText)
	local chatorder = GetOrCreateChatCommandsOrder(character, source)
	UpdateOrderTooltip(chatorder.identifier, character, OrderText)

	gotoObjective.Completed.add(function ()
		local planter = planterItem.GetComponentString("Planter")
		if not planter then
			FinishWaterPlantsOrder(nil)
			return
		end

		wateringCan = FindWateringCanInInventory()
		if not wateringCan then
			FinishWaterPlantsOrder("I lost the watering can. Skipping watering plants.")
			return
		end

		local repairTool = wateringCan.GetComponentString("RepairTool")
		if OrdersItemIgnoredByAI(wateringCan) then
			FinishWaterPlantsOrder("I cannot safely use that watering can. Skipping watering plants.")
			return
		end
		character.AIController.TakeItem(wateringCan, character.Inventory, true, false, true, true, true)

		local ticks = 0
		local maxTicks = 80 
		local function WaterTick()
			if not character or character.Removed or character.IsDead or not planterItem or planterItem.Removed then
				FinishWaterPlantsOrder(nil)
				return
			end

			ticks = ticks + 1
			AI_NPC.Orders.SetCharacterState(character, true, AimPositionFor(planterItem), false, true, false, true, false)

			
			if repairTool then pcall(function() repairTool.Use(0.1, character) end) end

			local needsWater = false
			for seed in planter.GrowableSeeds do
				if seed and not seed.Decayed then
					local maxWater = seed.MaxWater or 100.0
					if seed.Health < maxWater then
						seed.Health = math.min(maxWater, seed.Health + 10.0)
					end
					if seed.Health < (maxWater - 0.5) then
						needsWater = true
					end
				end
			end

			if needsWater and ticks < maxTicks then
				Timer.Wait(WaterTick, 100)
			else
				FinishWatering()
				DismissChatCommandsOrder()
				
				
				if FindPlanterNeedingWater() then
					table.insert(remaining_orders, 1, {order = "WATER_PLANTS", target = "continue_watering"})
					Timer.Wait(function () AI_NPC.Orders.ProcessOrder(source, character, remaining_orders, false) end, 250)
				else
					FinishWaterPlantsOrder("All plants are watered.")
				end
			end
		end

		WaterTick()
	end)

	gotoObjective.Abandoned.add(function ()
		FinishWaterPlantsOrder("Couldn't reach a planter. Skipping watering plants.")
	end)

	chatorder.AddNewSubObjective(gotoObjective, true)
end

local AIObjectiveDeconstructItem = LuaUserData.CreateStatic("Barotrauma.AIObjectiveDeconstructItem")




local function DeconstructItem(source, character, target, target_type, remaining_orders, first_order, max_count)
	DismissInteriorTaskMovementOrders(character, "before DECONSTRUCT")
	if target and target ~= "unknown" then
		local standard_limit = 3
		local max_stack_request_limit = 63
		local function GetDeconstructLimitForItem(item)
			if not item or not item.Prefab then return standard_limit end

			local maxStack = tonumber(OrdersSafeGet(item.Prefab, "MaxStackSize"))
			if not maxStack and character and character.Inventory then
				local ok, value = pcall(function () return item.Prefab:GetMaxStackSize(character.Inventory) end)
				if ok then maxStack = tonumber(value) end
				if not maxStack then
					ok, value = pcall(function () return item.Prefab.GetMaxStackSize(character.Inventory) end)
					if ok then maxStack = tonumber(value) end
				end
			end

			if maxStack and maxStack > 1 then return math.floor(maxStack) end
			return standard_limit
		end

		local function GetDeconstructLimitForFoundItems(found_items)
			local limit = standard_limit
			for _, entry in ipairs(found_items or {}) do
				limit = math.max(limit, GetDeconstructLimitForItem(entry.item))
			end
			return limit
		end
		
		
		
		local batch_requests = {}
		local requested_total = 0
		local first_count = math.min(tonumber(max_count) or 1, max_stack_request_limit)
		if first_count < 1 then first_count = 1 end
		table.insert(batch_requests, { target = target, target_type = target_type, count = first_count })
		requested_total = requested_total + first_count

		
		
		while requested_total < max_stack_request_limit and remaining_orders[1] and string.upper(remaining_orders[1].order or "") == "DECONSTRUCT" do
			local next_target = remaining_orders[1].target and string.lower(remaining_orders[1].target) or nil
			if not next_target or next_target == "unknown" then break end
			local next_type = remaining_orders[1].target_type and string.lower(remaining_orders[1].target_type) or nil
			local next_count = math.min(tonumber(remaining_orders[1].count) or 1, max_stack_request_limit - requested_total)
			if next_count < 1 then next_count = 1 end
			table.remove(remaining_orders, 1)
			table.insert(batch_requests, { target = next_target, target_type = next_type, count = next_count })
			requested_total = requested_total + next_count
		end

		local items_to_deconstruct = {}
		local seen = {}
		local missing_targets = {}
		local batch_limit = standard_limit
		local selected_standard_items = 0
		local selected_by_prefab = {}

		for _, request in ipairs(batch_requests) do
			local found_items = AI_NPC.Utils.FindItemOnAnyFriendlySubmarine(character, request.target, request.target_type, 5000, false, true, true, false, false)
			local request_limit = GetDeconstructLimitForFoundItems(found_items)
			if request_limit > batch_limit then batch_limit = request_limit end
			local requested_count = math.min(tonumber(request.count) or 1, request_limit)
			if requested_count < 1 then requested_count = 1 end
			local batch_room = batch_limit - #items_to_deconstruct
			if batch_room > 0 then
				requested_count = math.min(requested_count, batch_room)
			else
				requested_count = 0
			end
			PrintOrdersStepInfo("DECONSTRUCT search target=" .. tostring(request.target) .. " type=" .. tostring(request.target_type) .. " count=" .. tostring(requested_count) .. " limit=" .. tostring(request_limit) .. " batchLimit=" .. tostring(batch_limit) .. " found=" .. tostring(#found_items))
			local selected_for_request = 0
			if requested_count > 0 then
				for _, entry in ipairs(found_items) do
					local item = entry.item
					if item and not item.Removed and not seen[item.ID] and not EntityReservations.IsReserved(item, "getitem", character) then
						local item_limit = GetDeconstructLimitForItem(item)
						if item_limit <= standard_limit and selected_standard_items >= standard_limit then goto continue_deconstruct_found_item end
						local prefab_key = tostring(item.Prefab.Identifier.Value)
						if item_limit > standard_limit and (selected_by_prefab[prefab_key] or 0) >= item_limit then goto continue_deconstruct_found_item end
						seen[item.ID] = true
						table.insert(items_to_deconstruct, { item = item, target = request.target, prefab_id = tostring(item.Prefab.Identifier.Value), prefab_name = tostring(item.Prefab.Name.Value) })
						EntityReservations.Reserve(item, "getitem", character, 60000)
						selected_for_request = selected_for_request + 1
						if item_limit <= standard_limit then selected_standard_items = selected_standard_items + 1 end
						selected_by_prefab[prefab_key] = (selected_by_prefab[prefab_key] or 0) + 1
						if selected_for_request >= requested_count or #items_to_deconstruct >= batch_limit then break end
					end
					::continue_deconstruct_found_item::
				end
			end
			if selected_for_request == 0 and requested_count > 0 then
				table.insert(missing_targets, request.target)
			end
			if #items_to_deconstruct >= max_stack_request_limit then break end
		end

		if #items_to_deconstruct == 0 then
			PrintOrdersFailInfo("DECONSTRUCT selected 0 items; continuing remaining orders")
			DebugOrdersSpeak(character, "Could not find items for deconstruct command. Skipping.")
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			return
		end

		for _, missing in ipairs(missing_targets) do
			PrintOrdersFailInfo("DECONSTRUCT found no item for target=" .. tostring(missing))
			DebugOrdersSpeak(character, "Could not find " .. missing .. " for deconstruct command. Skipping item.")
		end

		local manager = character.AIController.ObjectiveManager
		local chatorder = GetOrCreateChatCommandsOrder(character, source)
		pcall(function () chatorder.Hurry = true end)
		pcall(function () chatorder.Priority = 120 end)

		local function DismissChatCommandsOrderForDeconstruct(reason)
			if not character or not character.AIController or not character.CurrentOrders then return end
			local objectiveManager = character.AIController.ObjectiveManager
			if not objectiveManager then return end
			for order in character.CurrentOrders do
				if order.identifier == "chat_commands" then
					PrintOrdersStepInfo("DECONSTRUCT dismissing stale chat_commands objective before " .. tostring(reason or "next step"))
					objectiveManager.DismissSelf(order)
					RemovePreviousChatCommandIcon(character)
					break
				end
			end
		end

		local function IsInBotInventory(item)
			if not item or not character.Inventory then return false end
			for inventory_item in character.Inventory.AllItems do
				if inventory_item == item then return true end
			end
			return false
		end

		local function FindBotInventoryMatchForEntry(entry)
			if not entry or not character.Inventory then return nil end
			if entry.item and IsInBotInventory(entry.item) and not OrdersItemIgnoredByAI(entry.item) then return entry.item end
			local wanted_id = entry.prefab_id
			if not wanted_id and entry.item and entry.item.Prefab and entry.item.Prefab.Identifier then
				wanted_id = tostring(entry.item.Prefab.Identifier.Value)
			end
			if not wanted_id then return nil end
			for inventory_item in character.Inventory.AllItems do
				if inventory_item and not OrdersItemIgnoredByAI(inventory_item) and inventory_item.Prefab and inventory_item.Prefab.Identifier and tostring(inventory_item.Prefab.Identifier.Value) == wanted_id then
					return inventory_item
				end
			end
			return nil
		end

		local function DistanceSquared(a, b)
			if not a or not b then return nil end
			local dx = (tonumber(a.X) or 0) - (tonumber(b.X) or 0)
			local dy = (tonumber(a.Y) or 0) - (tonumber(b.Y) or 0)
			return dx * dx + dy * dy
		end

		local function ReleaseAllReservations()
			for _, entry in ipairs(items_to_deconstruct) do
				if entry.item then EntityReservations.Release(entry.item, "getitem", character) end
			end
		end

		local function FindUsableDeconstructorCandidate()
			local best = nil
			local bestDistSq = nil
			local scanned = 0
			local sameSub = 0
			local usable = 0

			for _, item in pairs(Item.ItemList) do
				if item and not item.Removed and not item.ParentInventory and not OrdersItemIgnoredByAI(item) then
					scanned = scanned + 1
					local component = item.GetComponentString("Deconstructor")
					local isOnCharacterSub = true
					if character.Submarine then
						local okSub, foundOnSub = pcall(function () return character.Submarine:IsEntityFoundOnThisSub(item, false) end)
						isOnCharacterSub = okSub and foundOnSub == true
					end
					if component and component.InputContainer and isOnCharacterSub and item.HasAccess(character) then
						sameSub = sameSub + 1
						local inv = component.InputContainer.Inventory
						local fitsAll = inv ~= nil
						if fitsAll then
							for _, entry in ipairs(items_to_deconstruct) do
								local inv_item = FindBotInventoryMatchForEntry(entry) or entry.item
								local canPut = inv_item and not inv_item.Removed
								if canPut and inv.CanBePut then
									local ok, result = pcall(function() return inv:CanBePut(inv_item) end)
									canPut = ok and result
								end
								if not canPut then
									fitsAll = false
									break
								end
							end
						end

						if fitsAll then
							usable = usable + 1
							local dx = item.WorldPosition.X - character.WorldPosition.X
							local dy = item.WorldPosition.Y - character.WorldPosition.Y
							local distSq = dx * dx + dy * dy
							if not best or distSq < bestDistSq then
								best = { item = item, component = component, distSq = distSq }
								bestDistSq = distSq
							end
						end
					end
				end
			end

			PrintOrdersStepInfo("DECONSTRUCT deconstructor scan scanned=" .. tostring(scanned) .. " sameSubAccessible=" .. tostring(sameSub) .. " usable=" .. tostring(usable) .. " selected=" .. OrdersEntityName(best and best.item or nil) .. " selectedPos=" .. OrdersVectorText(best and best.item and best.item.WorldPosition or nil) .. " selectedDistSq=" .. tostring(bestDistSq))
			return best
		end

		local function StartDeconstructBatch()
			local deconstructor = FindUsableDeconstructorCandidate()
			if not deconstructor then
				PrintOrdersFailInfo("DECONSTRUCT found no usable deconstructor/input slot for gathered items")
				DebugOrdersSpeak(character, "Could not find a usable deconstructor. Skipping deconstruct command.")
				ReleaseAllReservations()
				AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
				return
			end

			local OrderText = "Taking " .. tostring(#items_to_deconstruct) .. " item(s) to " .. string.lower(deconstructor.item.Prefab.Name.Value) .. " for deconstruction."
			DebugOrdersSpeak(character, OrderText)
			UpdateOrderTooltip(chatorder.identifier, character, OrderText)
			PrintOrdersStepInfo("DECONSTRUCT manual delivery to deconstructor: " .. OrdersEntityName(deconstructor.item) .. " at " .. OrdersVectorText(deconstructor.item.WorldPosition))

			
			
			
			
			DismissChatCommandsOrderForDeconstruct("deconstructor delivery")
			chatorder = GetOrCreateChatCommandsOrder(character, source)
			pcall(function () chatorder.Hurry = true end)
			pcall(function () chatorder.Priority = 120 end)
			UpdateOrderTooltip(chatorder.identifier, character, OrderText)

			local function PutItemsIntoDeconstructor()
				local moved = 0
				local inputInventory = deconstructor.component.InputContainer and deconstructor.component.InputContainer.Inventory
				if not inputInventory then
					PrintOrdersFailInfo("DECONSTRUCT selected deconstructor has no input inventory")
					ReleaseAllReservations()
					AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
					return
				end

				for index, entry in ipairs(items_to_deconstruct) do
					local item_to_deconstruct = FindBotInventoryMatchForEntry(entry) or entry.item
					if item_to_deconstruct and not item_to_deconstruct.Removed and not OrdersItemIgnoredByAI(item_to_deconstruct) then
						PrintOrdersStepInfo("DECONSTRUCT putting item " .. tostring(index) .. "/" .. tostring(#items_to_deconstruct) .. " into deconstructor input: " .. OrdersEntityName(item_to_deconstruct))
						local ok, result = pcall(function()
							return inputInventory:TryPutItem(item_to_deconstruct, character)
						end)
						if ok and result then
							moved = moved + 1
							EntityReservations.Release(item_to_deconstruct, "getitem", character)
						else
							PrintOrdersFailInfo("DECONSTRUCT TryPutItem failed for " .. OrdersEntityName(item_to_deconstruct) .. ": ok=" .. tostring(ok) .. " result=" .. tostring(result))
						end
					else
						PrintOrdersFailInfo("DECONSTRUCT item " .. tostring(index) .. " missing before deconstructor input move")
					end
				end

				if moved > 0 then
					PrintOrdersStepInfo("DECONSTRUCT activating deconstructor after manual input move; moved=" .. tostring(moved))
					local ok, err = pcall(function()
						deconstructor.component:SetActive(true, character, true)
					end)
					if not ok then
						PrintOrdersFailInfo("DECONSTRUCT SetActive failed: " .. tostring(err))
					end
					DebugOrdersSpeak(character, "Started deconstructing " .. tostring(moved) .. " item(s).")
				else
					PrintOrdersFailInfo("DECONSTRUCT moved zero gathered items into deconstructor")
					DebugOrdersSpeak(character, "Could not put the gathered item(s) into the deconstructor.")
					ReleaseAllReservations()
				end

				AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			end

			if character.CanInteractWith and character:CanInteractWith(deconstructor.item) then
				PrintOrdersStepInfo("DECONSTRUCT already close enough to deconstructor; direct input move")
				PutItemsIntoDeconstructor()
				return
			end

			local gotoDeconstructorObjective = AIObjectiveGoTo(deconstructor.item, character, manager)
			gotoDeconstructorObjective.BasePriority = 120
			gotoDeconstructorObjective.CloseEnough = math.random(80, 100)
			gotoDeconstructorObjective.CloseEnoughMultiplier = Utils.RandomDecimal(1, 2, 1)
			PrintOrdersStepInfo("DECONSTRUCT queued goto deconstructor objective: " .. OrdersEntityName(deconstructor.item) .. " closeEnough=" .. tostring(gotoDeconstructorObjective.CloseEnough) .. " multiplier=" .. tostring(gotoDeconstructorObjective.CloseEnoughMultiplier))
			gotoDeconstructorObjective.Completed.add(function ()
				PrintOrdersStepInfo("DECONSTRUCT reached deconstructor; moving gathered items into input")
				PutItemsIntoDeconstructor()
			end)
			gotoDeconstructorObjective.Abandoned.add(function ()
				PrintOrdersFailInfo("DECONSTRUCT goto deconstructor abandoned: " .. OrdersEntityName(deconstructor.item))
				DebugOrdersSpeak(character, "Couldn't reach the deconstructor. Skipping deconstruct command.")
				ReleaseAllReservations()
				AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			end)

			chatorder.AddNewSubObjective(gotoDeconstructorObjective, true)
		end

		local function GatherItemsBeforeDeconstruct(index)
			if index > #items_to_deconstruct then
				PrintOrdersStepInfo("DECONSTRUCT gather complete; delivering " .. tostring(#items_to_deconstruct) .. " item(s) to deconstructor input")
				StartDeconstructBatch()
				return
			end

			local entry = items_to_deconstruct[index]
			local item_to_get = entry.item
			if not item_to_get or item_to_get.Removed then
				PrintOrdersFailInfo("DECONSTRUCT gather item " .. tostring(index) .. " is missing/removed; skipping")
				table.remove(items_to_deconstruct, index)
				GatherItemsBeforeDeconstruct(index)
				return
			end
			if OrdersItemIgnoredByAI(item_to_get) then
				PrintOrdersFailInfo("DECONSTRUCT gather item " .. tostring(index) .. " is ignorebyai; skipping " .. OrdersEntityName(item_to_get))
				EntityReservations.Release(item_to_get, "getitem", character)
				table.remove(items_to_deconstruct, index)
				GatherItemsBeforeDeconstruct(index)
				return
			end

			if IsInBotInventory(item_to_get) then
				PrintOrdersStepInfo("DECONSTRUCT gather item " .. tostring(index) .. "/" .. tostring(#items_to_deconstruct) .. " already in bot inventory: " .. OrdersEntityName(item_to_get))
				GatherItemsBeforeDeconstruct(index + 1)
				return
			end

			local OrderText = "Getting " .. string.lower(item_to_get.Prefab.Name.Value) .. " for deconstruction"
			if #items_to_deconstruct > 1 then
				OrderText = OrderText .. " (" .. tostring(index) .. "/" .. tostring(#items_to_deconstruct) .. ")"
			end
			OrderText = OrderText .. "."
			DebugOrdersSpeak(character, OrderText)
			UpdateOrderTooltip(chatorder.identifier, character, OrderText)
			PrintOrdersStepInfo("DECONSTRUCT gather goto item " .. tostring(index) .. "/" .. tostring(#items_to_deconstruct) .. ": " .. OrdersEntityName(item_to_get) .. " at " .. OrdersVectorText(item_to_get.WorldPosition))

			local function TryTakeSelectedItem(reason)
				if OrdersItemIgnoredByAI(item_to_get) then
					PrintOrdersFailInfo("DECONSTRUCT skipped ignorebyai item before TakeItem: " .. OrdersEntityName(item_to_get))
					EntityReservations.Release(item_to_get, "getitem", character)
					table.remove(items_to_deconstruct, index)
					GatherItemsBeforeDeconstruct(index)
					return
				end
				PrintOrdersStepInfo("DECONSTRUCT taking item " .. tostring(index) .. " after " .. tostring(reason) .. ": " .. OrdersEntityName(item_to_get))
				local ok, err = pcall(function()
					character.AIController.TakeItem(item_to_get, character.Inventory, false, false, true, true, true)
				end)
				if not ok then
					PrintOrdersFailInfo("DECONSTRUCT TakeItem threw for " .. OrdersEntityName(item_to_get) .. ": " .. tostring(err))
				end
				local inventory_item = FindBotInventoryMatchForEntry(entry)
				if inventory_item then
					entry.item = inventory_item
					PrintOrdersStepInfo("DECONSTRUCT item " .. tostring(index) .. " is now in bot inventory as " .. OrdersEntityName(inventory_item))
					GatherItemsBeforeDeconstruct(index + 1)
				else
					PrintOrdersFailInfo("DECONSTRUCT could not move " .. OrdersEntityName(item_to_get) .. " into bot inventory; skipping")
					EntityReservations.Release(item_to_get, "getitem", character)
					table.remove(items_to_deconstruct, index)
					GatherItemsBeforeDeconstruct(index)
				end
			end

			
			
			
			local dist2 = DistanceSquared(character.WorldPosition, item_to_get.WorldPosition)
			if dist2 and dist2 <= (180 * 180) then
				PrintOrdersStepInfo("DECONSTRUCT item " .. tostring(index) .. " is already close; direct TakeItem without GoTo")
				TryTakeSelectedItem("close-range fast path")
				return
			end

			DismissChatCommandsOrderForDeconstruct("gather goto item " .. tostring(index))
			chatorder = GetOrCreateChatCommandsOrder(character, source)
			pcall(function () chatorder.Hurry = true end)
			pcall(function () chatorder.Priority = 120 end)
			UpdateOrderTooltip(chatorder.identifier, character, OrderText)

			local gotoItemObjective = AIObjectiveGoTo(item_to_get, character, manager)
			gotoItemObjective.BasePriority = 120
			PrintOrdersStepInfo("DECONSTRUCT queued gather goto item " .. tostring(index) .. ": " .. OrdersEntityName(item_to_get))
			gotoItemObjective.Completed.add(function ()
				PrintOrdersStepInfo("DECONSTRUCT goto completed for item " .. tostring(index))
				TryTakeSelectedItem("goto completed")
			end)
			gotoItemObjective.Abandoned.add(function ()
				PrintOrdersFailInfo("DECONSTRUCT goto abandoned for item " .. tostring(index) .. ": " .. OrdersEntityName(item_to_get))
				DebugOrdersSpeak(character, "Couldn't get " .. entry.target .. " before deconstructing. Skipping item.")
				EntityReservations.Release(item_to_get, "getitem", character)
				table.remove(items_to_deconstruct, index)
				GatherItemsBeforeDeconstruct(index)
			end)

			chatorder.AddNewSubObjective(gotoItemObjective, true)
		end

		DebugOrdersSpeak(character, "Gathering " .. tostring(#items_to_deconstruct) .. " item(s) before deconstruction.")
		GatherItemsBeforeDeconstruct(1)
		return
	end

	local orderPrefab = OrderPrefab.Prefabs["deconstructitems"]
	local order = Order(orderPrefab, Identifier.Empty, nil, nil).WithManualPriority(CharacterInfo.HighestManualOrderPriority)
	SetOrder(order, character, source, first_order and not AI_NPC.Config.EnableChat)

	DebugOrdersSpeak(character, "Accepting deconstruct marked items order.")
	AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
end

local function RechargeBatteries(source, character, target, target_type, remaining_orders, first_order)
	DismissInteriorTaskMovementOrders(character, "before RECHARGE_BATTERIES")
	local LOW_BATTERY_THRESHOLD = 80.0
	local FULL_BATTERY_THRESHOLD = 95.0
	local INTERACT_DISTANCE_SQ = 180 * 180

	local manager = character.AIController.ObjectiveManager
	local chatorder = GetOrCreateChatCommandsOrder(character, source)

	local function DistanceSquared(a, b)
		if not a or not b then return nil end
		local dx = a.X - b.X
		local dy = a.Y - b.Y
		return dx * dx + dy * dy
	end

	local function IsMobileBattery(item)
		if not item or item.Removed or not item.Prefab then return false end
		local id = string.lower(tostring(item.Prefab.Identifier.Value))
		return id == "batterycell" or id == "fulguriumbatterycell" or item.HasTag("mobilebattery")
	end

	local function BatteryChargePercent(item)
		if not item then return 0 end
		local ok, value = pcall(function()
			return item.ConditionPercentage
		end)
		if ok and value then return tonumber(value) or 0 end
		ok, value = pcall(function()
			return item.Condition
		end)
		return (ok and tonumber(value)) or 0
	end

	local function SafeInventoryContainer(inv)
		if not inv then return nil end
		local ok, container = pcall(function() return inv.Container end)
		if ok then return container end
		return nil
	end

	local function SafeParentInventory(item, fallbackInventory)
		if not item then return fallbackInventory end
		local ok, parentInventory = pcall(function() return item.ParentInventory end)
		if ok and parentInventory then return parentInventory end
		return fallbackInventory
	end

	local function SafeIsRemoved(obj)
		if not obj then return true end
		local ok, removed = pcall(function() return obj.Removed end)
		if ok and removed ~= nil then return removed end
		ok, removed = pcall(function() return obj.Item and obj.Item.Removed end)
		if ok and removed ~= nil then return removed end
		return false
	end

	local function InventoryOwnerName(inv)
		if not inv then return "unknown inventory" end
		if inv == character.Inventory then return "bot inventory" end
		local container = SafeInventoryContainer(inv)
		if container then return OrdersEntityName(container) end
		return "container"
	end

	local function DismissChatCommandsOrderForRecharge(reason)
		if not character or not character.AIController or not character.CurrentOrders then return end
		local objectiveManager = character.AIController.ObjectiveManager
		if not objectiveManager then return end
		for order in character.CurrentOrders do
			if order.identifier == "chat_commands" then
				PrintOrdersStepInfo("RECHARGE_BATTERIES dismissing stale chat_commands objective before " .. tostring(reason or "next step"))
				objectiveManager.DismissSelf(order)
				RemovePreviousChatCommandIcon(character)
				break
			end
		end
	end

	local depleted = {}
	local seenBatteries = {}

	local function ScanInventoryForLowBatteries(inv, ownerLabel, depth)
		if not inv or not inv.AllItems or depth > 5 then return end
		for item in inv.AllItems do
			if item and not item.Removed then
				if OrdersItemIgnoredByAI(item) then goto continue_battery_scan_item end
				if IsMobileBattery(item) and not OrdersItemIgnoredByAI(item) then
					local itemKey = tostring(item.ID or item)
					if not seenBatteries[itemKey] then
						seenBatteries[itemKey] = true
						local charge = BatteryChargePercent(item)
						if charge < LOW_BATTERY_THRESHOLD then
							local parentInventory = SafeParentInventory(item, inv)
							table.insert(depleted, {
								item = item,
								prefabId = string.lower(tostring(item.Prefab.Identifier.Value)),
								originalInventory = parentInventory,
								originalContainer = SafeInventoryContainer(parentInventory),
								charge = charge
							})
							PrintOrdersStepInfo("RECHARGE_BATTERIES found low battery " .. OrdersEntityName(item) .. " charge=" .. string.format("%.1f", charge) .. " in " .. InventoryOwnerName(parentInventory) .. " (scan owner=" .. tostring(ownerLabel) .. ")")
						end
					end
				end

				local container = item.GetComponentString and item.GetComponentString("ItemContainer")
				local nestedInventory = container and container.Inventory
				if nestedInventory then
					PrintOrdersStepInfo("RECHARGE_BATTERIES scanning nested inventory in " .. OrdersEntityName(item))
					ScanInventoryForLowBatteries(nestedInventory, OrdersEntityName(item), depth + 1)
				end
			end
			::continue_battery_scan_item::
		end
	end

	if character.Inventory then
		ScanInventoryForLowBatteries(character.Inventory, "bot inventory", 0)
	end

	if #depleted == 0 then
		PrintOrdersStepInfo("RECHARGE_BATTERIES found no low batteries below " .. tostring(LOW_BATTERY_THRESHOLD) .. "%")
		DebugOrdersSpeak(character, "I don't have any low batteries to recharge.")
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		return
	end

	local function FindFullBatteryInChargingDock()
		local best = nil
		local bestDistSq = nil
		for _, dockItem in pairs(Item.ItemList) do
			if dockItem and not dockItem.Removed and not OrdersItemIgnoredByAI(dockItem) and dockItem.Submarine and dockItem.HasTag("batterycellrecharger") then
				local container = dockItem.GetComponentString and dockItem.GetComponentString("ItemContainer")
				local inv = container and container.Inventory
				if inv and inv.AllItems then
					for candidate in inv.AllItems do
						if IsMobileBattery(candidate) and not OrdersItemIgnoredByAI(candidate) then
							local charge = BatteryChargePercent(candidate)
							if charge >= FULL_BATTERY_THRESHOLD then
								local dx = dockItem.WorldPosition.X - character.WorldPosition.X
								local dy = dockItem.WorldPosition.Y - character.WorldPosition.Y
								local distSq = dx * dx + dy * dy
								if not best or distSq < bestDistSq then
									best = { dock = dockItem, inventory = inv, battery = candidate, charge = charge, distSq = distSq }
									bestDistSq = distSq
								end
							end
						end
					end
				end
			end
		end
		return best
	end

	local function TryPutItemIntoInventory(item, inv, label)
		if not item or item.Removed or not inv then return false end
		if OrdersItemIgnoredByAI(item) then return false end
		local ok, result = pcall(function()
			return inv:TryPutItem(item, character)
		end)
		PrintOrdersStepInfo("RECHARGE_BATTERIES TryPutItem " .. OrdersEntityName(item) .. " -> " .. tostring(label) .. " ok=" .. tostring(ok) .. " result=" .. tostring(result))
		return ok and result
	end

	local function InventoryFindIndex(inv, item)
		if not inv or not item then return -1 end
		local ok, result = pcall(function() return inv:FindIndex(item) end)
		if ok and result then return tonumber(result) or -1 end
		return -1
	end

	local function TrySwapIntoInventorySlot(incomingItem, destinationInventory, destinationIndex, label)
		if not incomingItem or incomingItem.Removed or not destinationInventory or not destinationIndex or destinationIndex < 0 then return false end
		if OrdersItemIgnoredByAI(incomingItem) then return false end
		local ok, result = pcall(function()
			
			
			return destinationInventory:TryPutItem(incomingItem, destinationIndex, true, false, character)
		end)
		PrintOrdersStepInfo("RECHARGE_BATTERIES TrySwapIntoSlot " .. OrdersEntityName(incomingItem) .. " -> " .. tostring(label) .. "[" .. tostring(destinationIndex) .. "] ok=" .. tostring(ok) .. " result=" .. tostring(result))
		return ok and result
	end

	local function SwapOne(index)
		if index > #depleted then
			DebugOrdersSpeak(character, "Finished swapping low batteries for charged ones.")
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			return
		end

		local entry = depleted[index]
		local lowBattery = entry.item
		if not lowBattery or lowBattery.Removed or OrdersItemIgnoredByAI(lowBattery) or not IsMobileBattery(lowBattery) then
			PrintOrdersFailInfo("RECHARGE_BATTERIES low battery " .. tostring(index) .. " is missing/removed; skipping")
			SwapOne(index + 1)
			return
		end

		local charge = BatteryChargePercent(lowBattery)
		if charge >= LOW_BATTERY_THRESHOLD then
			PrintOrdersStepInfo("RECHARGE_BATTERIES battery " .. tostring(index) .. " no longer low; skipping: " .. OrdersEntityName(lowBattery) .. " charge=" .. string.format("%.1f", charge))
			SwapOne(index + 1)
			return
		end

		local full = FindFullBatteryInChargingDock()
		if not full then
			PrintOrdersFailInfo("RECHARGE_BATTERIES found no full battery in a charging dock for " .. OrdersEntityName(lowBattery))
			DebugOrdersSpeak(character, "I couldn't find a full battery in a charging dock.")
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			return
		end

		local OrderText = "Swapping low battery " .. tostring(index) .. "/" .. tostring(#depleted) .. " at " .. string.lower(OrdersEntityName(full.dock)) .. "."
		DebugOrdersSpeak(character, OrderText)
		UpdateOrderTooltip(chatorder.identifier, character, OrderText)
		PrintOrdersStepInfo("RECHARGE_BATTERIES selected full battery " .. OrdersEntityName(full.battery) .. " charge=" .. string.format("%.1f", full.charge) .. " from " .. OrdersEntityName(full.dock))

		local function DoSwapAtDock()
			local destinationInventory = entry.originalInventory or character.Inventory
			if entry.originalContainer and SafeIsRemoved(entry.originalContainer) then
				destinationInventory = character.Inventory
			end
			local destinationLabel = InventoryOwnerName(destinationInventory)

			local chargedBattery = full.battery
			if not chargedBattery or chargedBattery.Removed or OrdersItemIgnoredByAI(chargedBattery) then
				PrintOrdersFailInfo("RECHARGE_BATTERIES selected full battery disappeared before swap")
				SwapOne(index)
				return
			end

			local lowIndex = InventoryFindIndex(destinationInventory, lowBattery)
			if lowIndex >= 0 and TrySwapIntoInventorySlot(chargedBattery, destinationInventory, lowIndex, destinationLabel) then
				PrintOrdersStepInfo("RECHARGE_BATTERIES swapped via Barotrauma inventory slot swap path at " .. destinationLabel .. "[" .. tostring(lowIndex) .. "]")
			else
				PrintOrdersFailInfo("RECHARGE_BATTERIES slot-swap failed for destination " .. destinationLabel .. " index=" .. tostring(lowIndex) .. "; trying manual low-first fallback")

				
				
				if not TryPutItemIntoInventory(lowBattery, full.inventory, OrdersEntityName(full.dock)) then
					PrintOrdersFailInfo("RECHARGE_BATTERIES could not put low battery into charging dock")
					AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
					return
				end

				if not TryPutItemIntoInventory(chargedBattery, destinationInventory, destinationLabel) then
					PrintOrdersFailInfo("RECHARGE_BATTERIES could not insert full battery into destination " .. destinationLabel .. "; trying bot inventory fallback")
					if not TryPutItemIntoInventory(chargedBattery, character.Inventory, "bot inventory") then
						PrintOrdersFailInfo("RECHARGE_BATTERIES could not take/place full battery after moving low battery into charger")
						AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
						return
					end
					destinationInventory = character.Inventory
					destinationLabel = "bot inventory"
				end
			end

			PrintOrdersStepInfo("RECHARGE_BATTERIES swapped " .. OrdersEntityName(lowBattery) .. " into charger and placed/kept " .. OrdersEntityName(chargedBattery) .. " in " .. destinationLabel)
			SwapOne(index + 1)
		end

		local dist2 = DistanceSquared(character.WorldPosition, full.dock.WorldPosition)
		if dist2 and dist2 <= INTERACT_DISTANCE_SQ then
			PrintOrdersStepInfo("RECHARGE_BATTERIES already close enough to charging dock; swapping directly")
			DoSwapAtDock()
			return
		end

		DismissChatCommandsOrderForRecharge("charging dock goto")
		chatorder = GetOrCreateChatCommandsOrder(character, source)
		UpdateOrderTooltip(chatorder.identifier, character, OrderText)

		local gotoDockObjective = AIObjectiveGoTo(full.dock, character, manager)
		gotoDockObjective.BasePriority = 100
		PrintOrdersStepInfo("RECHARGE_BATTERIES queued goto charging dock: " .. OrdersEntityName(full.dock) .. " at " .. OrdersVectorText(full.dock.WorldPosition))
		gotoDockObjective.Completed.add(function ()
			PrintOrdersStepInfo("RECHARGE_BATTERIES reached charging dock; swapping battery " .. tostring(index) .. "/" .. tostring(#depleted))
			DoSwapAtDock()
		end)
		gotoDockObjective.Abandoned.add(function ()
			PrintOrdersFailInfo("RECHARGE_BATTERIES goto charging dock abandoned: " .. OrdersEntityName(full.dock))
			DebugOrdersSpeak(character, "Couldn't reach the charging dock.")
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		end)
		chatorder.AddNewSubObjective(gotoDockObjective, true)
	end

	PrintOrdersStepInfo("RECHARGE_BATTERIES starting swap for " .. tostring(#depleted) .. " low battery/batteries")
	SwapOne(1)
end


local function ReplaceOxygenTanks(source, character, target, target_type, remaining_orders, first_order)
	DismissInteriorTaskMovementOrders(character, "before REPLACE_OXYGEN_TANKS")
	local LOW_OXYGEN_THRESHOLD = 80.0
	local FULL_OXYGEN_THRESHOLD = 95.0
	local INTERACT_DISTANCE_SQ = 180 * 180

	local manager = character.AIController.ObjectiveManager
	local chatorder = GetOrCreateChatCommandsOrder(character, source)

	local function DistanceSquared(a, b)
		if not a or not b then return nil end
		local dx = a.X - b.X
		local dy = a.Y - b.Y
		return dx * dx + dy * dy
	end

	local function IsOxygenTank(item)
		if not item or item.Removed or not item.Prefab then return false end
		local id = string.lower(tostring(item.Prefab.Identifier.Value))
		return id == "oxygentank" or id == "oxygenitetank" or item.HasTag("refillableoxygensource")
	end

	local function OxygenPercent(item)
		if not item then return 0 end
		local ok, value = pcall(function()
			return item.ConditionPercentage
		end)
		if ok and value then return tonumber(value) or 0 end
		ok, value = pcall(function()
			return item.Condition
		end)
		return (ok and tonumber(value)) or 0
	end

	local function SafeInventoryContainer(inv)
		if not inv then return nil end
		local ok, container = pcall(function() return inv.Container end)
		if ok then return container end
		return nil
	end

	local function SafeParentInventory(item, fallbackInventory)
		if not item then return fallbackInventory end
		local ok, parentInventory = pcall(function() return item.ParentInventory end)
		if ok and parentInventory then return parentInventory end
		return fallbackInventory
	end

	local function SafeIsRemoved(obj)
		if not obj then return true end
		local ok, removed = pcall(function() return obj.Removed end)
		if ok and removed ~= nil then return removed end
		ok, removed = pcall(function() return obj.Item and obj.Item.Removed end)
		if ok and removed ~= nil then return removed end
		return false
	end

	local function InventoryOwnerName(inv)
		if not inv then return "unknown inventory" end
		if inv == character.Inventory then return "bot inventory" end
		local container = SafeInventoryContainer(inv)
		if container then return OrdersEntityName(container) end
		return "container"
	end

	local function DismissChatCommandsOrderForOxygen(reason)
		if not character or not character.AIController or not character.CurrentOrders then return end
		local objectiveManager = character.AIController.ObjectiveManager
		if not objectiveManager then return end
		for order in character.CurrentOrders do
			if order.identifier == "chat_commands" then
				PrintOrdersStepInfo("REPLACE_OXYGEN_TANKS dismissing stale chat_commands objective before " .. tostring(reason or "next step"))
				objectiveManager.DismissSelf(order)
				RemovePreviousChatCommandIcon(character)
				break
			end
		end
	end

	local depleted = {}
	local seen = {}
	local function ScanInventoryForLowOxygen(inv, ownerLabel, depth)
		if not inv or not inv.AllItems or depth > 6 then return end
		for item in inv.AllItems do
			if item and not item.Removed then
				if OrdersItemIgnoredByAI(item) then goto continue_oxygen_scan_item end
				if IsOxygenTank(item) and not OrdersItemIgnoredByAI(item) and not seen[item] then
					seen[item] = true
					local pct = OxygenPercent(item)
					if pct < LOW_OXYGEN_THRESHOLD then
						local parentInventory = SafeParentInventory(item, inv)
						table.insert(depleted, {
							item = item,
							originalInventory = parentInventory,
							originalContainer = SafeInventoryContainer(parentInventory),
							originalOwnerLabel = ownerLabel,
							prefabId = string.lower(tostring(item.Prefab.Identifier.Value))
						})
						PrintOrdersStepInfo("REPLACE_OXYGEN_TANKS found low tank " .. OrdersEntityName(item) .. " oxygen=" .. string.format("%.1f", pct) .. " in " .. InventoryOwnerName(parentInventory) .. " (scan owner=" .. tostring(ownerLabel) .. ")")
					end
				end
				local container = item.GetComponentString and item.GetComponentString("ItemContainer")
				local nestedInventory = container and container.Inventory
				if nestedInventory then
					PrintOrdersStepInfo("REPLACE_OXYGEN_TANKS scanning nested inventory in " .. OrdersEntityName(item))
					ScanInventoryForLowOxygen(nestedInventory, OrdersEntityName(item), depth + 1)
				end
			end
			::continue_oxygen_scan_item::
		end
	end

	if character.Inventory then
		ScanInventoryForLowOxygen(character.Inventory, "bot inventory", 0)
	end

	if #depleted == 0 then
		PrintOrdersStepInfo("REPLACE_OXYGEN_TANKS found no low oxygen tanks below " .. tostring(LOW_OXYGEN_THRESHOLD) .. "%")
		DebugOrdersSpeak(character, "I don't have any low oxygen tanks to replace.")
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		return
	end

	local function FindFullTankInOxygenShelf(preferredPrefabId)
		local best = nil
		local bestScore = nil
		for _, dockItem in pairs(Item.ItemList) do
			if dockItem and not dockItem.Removed and not OrdersItemIgnoredByAI(dockItem) and dockItem.Submarine and (dockItem.HasTag("oxygentankrefiller") or dockItem.HasTag("oxygentankcontainer")) then
				local container = dockItem.GetComponentString and dockItem.GetComponentString("ItemContainer")
				local inv = container and container.Inventory
				if inv and inv.AllItems then
					for candidate in inv.AllItems do
						if IsOxygenTank(candidate) and not OrdersItemIgnoredByAI(candidate) then
							local pct = OxygenPercent(candidate)
							if pct >= FULL_OXYGEN_THRESHOLD then
								local dx = dockItem.WorldPosition.X - character.WorldPosition.X
								local dy = dockItem.WorldPosition.Y - character.WorldPosition.Y
								local distSq = dx * dx + dy * dy
								local candidateId = string.lower(tostring(candidate.Prefab.Identifier.Value))
								local score = distSq
								if preferredPrefabId and candidateId == preferredPrefabId then score = score - 100000000 end
								if not best or score < bestScore then
									best = { dock = dockItem, inventory = inv, tank = candidate, oxygen = pct, distSq = distSq }
									bestScore = score
								end
							end
						end
					end
				end
			end
		end
		return best
	end

	local function TryPutItemIntoInventory(item, inv, label)
		if not item or item.Removed or not inv then return false end
		if OrdersItemIgnoredByAI(item) then return false end
		local ok, result = pcall(function()
			return inv:TryPutItem(item, character)
		end)
		PrintOrdersStepInfo("REPLACE_OXYGEN_TANKS TryPutItem " .. OrdersEntityName(item) .. " -> " .. tostring(label) .. " ok=" .. tostring(ok) .. " result=" .. tostring(result))
		return ok and result
	end

	local function InventoryFindIndex(inv, item)
		if not inv or not item then return -1 end
		local ok, result = pcall(function() return inv:FindIndex(item) end)
		if ok and result then return tonumber(result) or -1 end
		return -1
	end

	local function TrySwapIntoInventorySlot(incomingItem, destinationInventory, destinationIndex, label)
		if not incomingItem or incomingItem.Removed or not destinationInventory or not destinationIndex or destinationIndex < 0 then return false end
		if OrdersItemIgnoredByAI(incomingItem) then return false end
		local ok, result = pcall(function()
			return destinationInventory:TryPutItem(incomingItem, destinationIndex, true, false, character)
		end)
		PrintOrdersStepInfo("REPLACE_OXYGEN_TANKS TrySwapIntoSlot " .. OrdersEntityName(incomingItem) .. " -> " .. tostring(label) .. "[" .. tostring(destinationIndex) .. "] ok=" .. tostring(ok) .. " result=" .. tostring(result))
		return ok and result
	end

	local function SwapOne(index)
		if index > #depleted then
			DebugOrdersSpeak(character, "Finished replacing low oxygen tanks.")
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			return
		end

		local entry = depleted[index]
		local lowTank = entry.item
		if not lowTank or lowTank.Removed or OrdersItemIgnoredByAI(lowTank) or not IsOxygenTank(lowTank) then
			PrintOrdersFailInfo("REPLACE_OXYGEN_TANKS low tank " .. tostring(index) .. " is missing/removed; skipping")
			SwapOne(index + 1)
			return
		end

		local oxygen = OxygenPercent(lowTank)
		if oxygen >= LOW_OXYGEN_THRESHOLD then
			PrintOrdersStepInfo("REPLACE_OXYGEN_TANKS tank " .. tostring(index) .. " no longer low; skipping: " .. OrdersEntityName(lowTank) .. " oxygen=" .. string.format("%.1f", oxygen))
			SwapOne(index + 1)
			return
		end

		local full = FindFullTankInOxygenShelf(entry.prefabId)
		if not full then
			PrintOrdersFailInfo("REPLACE_OXYGEN_TANKS found no full oxygen tank in an oxygen shelf/refiller for " .. OrdersEntityName(lowTank))
			DebugOrdersSpeak(character, "I couldn't find a full oxygen tank in a shelf.")
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			return
		end

		local OrderText = "Replacing low oxygen tank " .. tostring(index) .. "/" .. tostring(#depleted) .. " at " .. string.lower(OrdersEntityName(full.dock)) .. "."
		DebugOrdersSpeak(character, OrderText)
		UpdateOrderTooltip(chatorder.identifier, character, OrderText)
		PrintOrdersStepInfo("REPLACE_OXYGEN_TANKS selected full tank " .. OrdersEntityName(full.tank) .. " oxygen=" .. string.format("%.1f", full.oxygen) .. " from " .. OrdersEntityName(full.dock))

		local function DoSwapAtDock()
			local destinationInventory = entry.originalInventory or character.Inventory
			if entry.originalContainer and SafeIsRemoved(entry.originalContainer) then
				destinationInventory = character.Inventory
			end
			local destinationLabel = InventoryOwnerName(destinationInventory)

			local fullTank = full.tank
			if not fullTank or fullTank.Removed or OrdersItemIgnoredByAI(fullTank) then
				PrintOrdersFailInfo("REPLACE_OXYGEN_TANKS selected full tank disappeared before swap")
				SwapOne(index)
				return
			end

			local lowIndex = InventoryFindIndex(destinationInventory, lowTank)
			if lowIndex >= 0 and TrySwapIntoInventorySlot(fullTank, destinationInventory, lowIndex, destinationLabel) then
				PrintOrdersStepInfo("REPLACE_OXYGEN_TANKS swapped via Barotrauma inventory slot swap path at " .. destinationLabel .. "[" .. tostring(lowIndex) .. "]")
			else
				PrintOrdersFailInfo("REPLACE_OXYGEN_TANKS slot-swap failed for destination " .. destinationLabel .. " index=" .. tostring(lowIndex) .. "; trying manual low-first fallback")

				if not TryPutItemIntoInventory(lowTank, full.inventory, OrdersEntityName(full.dock)) then
					PrintOrdersFailInfo("REPLACE_OXYGEN_TANKS could not put low tank into oxygen shelf/refiller")
					AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
					return
				end

				if not TryPutItemIntoInventory(fullTank, destinationInventory, destinationLabel) then
					PrintOrdersFailInfo("REPLACE_OXYGEN_TANKS could not insert full tank into destination " .. destinationLabel .. "; trying bot inventory fallback")
					if not TryPutItemIntoInventory(fullTank, character.Inventory, "bot inventory") then
						PrintOrdersFailInfo("REPLACE_OXYGEN_TANKS could not take/place full tank after moving low tank into shelf")
						AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
						return
					end
					destinationInventory = character.Inventory
					destinationLabel = "bot inventory"
				end
			end

			PrintOrdersStepInfo("REPLACE_OXYGEN_TANKS swapped " .. OrdersEntityName(lowTank) .. " into shelf/refiller and placed/kept " .. OrdersEntityName(fullTank) .. " in " .. destinationLabel)
			SwapOne(index + 1)
		end

		local dist2 = DistanceSquared(character.WorldPosition, full.dock.WorldPosition)
		if dist2 and dist2 <= INTERACT_DISTANCE_SQ then
			PrintOrdersStepInfo("REPLACE_OXYGEN_TANKS already close enough to oxygen shelf/refiller; swapping directly")
			DoSwapAtDock()
			return
		end

		DismissChatCommandsOrderForOxygen("oxygen shelf goto")
		chatorder = GetOrCreateChatCommandsOrder(character, source)
		UpdateOrderTooltip(chatorder.identifier, character, OrderText)

		local gotoDockObjective = AIObjectiveGoTo(full.dock, character, manager)
		gotoDockObjective.BasePriority = 100
		PrintOrdersStepInfo("REPLACE_OXYGEN_TANKS queued goto oxygen shelf/refiller: " .. OrdersEntityName(full.dock) .. " at " .. OrdersVectorText(full.dock.WorldPosition))
		gotoDockObjective.Completed.add(function ()
			PrintOrdersStepInfo("REPLACE_OXYGEN_TANKS reached oxygen shelf/refiller; swapping tank " .. tostring(index) .. "/" .. tostring(#depleted))
			DoSwapAtDock()
		end)
		gotoDockObjective.Abandoned.add(function ()
			PrintOrdersFailInfo("REPLACE_OXYGEN_TANKS goto oxygen shelf/refiller abandoned: " .. OrdersEntityName(full.dock))
			DebugOrdersSpeak(character, "Couldn't reach the oxygen tank shelf.")
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		end)
		chatorder.AddNewSubObjective(gotoDockObjective, true)
	end

	PrintOrdersStepInfo("REPLACE_OXYGEN_TANKS starting swap for " .. tostring(#depleted) .. " low oxygen tank(s)")
	SwapOne(1)
end


local function ExtinguishFires(source, character, target, remaining_orders, first_order)
	DismissInteriorTaskMovementOrders(character, "before EXTINGUISH_FIRES")
	local orderPrefab = OrderPrefab.Prefabs["extinguishfires"]
	local order = Order(orderPrefab, Identifier.Empty, nil, nil).WithManualPriority(CharacterInfo.HighestManualOrderPriority)
	SetOrder(order, character, source, first_order and not AI_NPC.Config.EnableChat)

	DebugOrdersSpeak(character, "Accepting extinguish fire order.")
	AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
end

local function DivingSuit(source, character, target, remaining_orders, first_order)
	DismissInteriorTaskMovementOrders(character, "before DIVING_SUIT")
	local orderPrefab = OrderPrefab.Prefabs["prepareforexpedition"]
	if not orderPrefab then
		DebugOrdersSpeak(character, "I can't find the prepare for expedition order.")
		PrintOrdersFailInfo("DIVING_SUIT: OrderPrefab prepareforexpedition not found")
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		return
	end

	local chatorder = GetOrCreateChatCommandsOrder(character, source)
	pcall(function () chatorder.Hurry = true end)
	pcall(function () chatorder.Priority = 130 end)

	local order = Order(orderPrefab, Identifier.Empty, nil, nil)
	local manualPriority = GetVanillaManualOrderPriority(character, order)
	order = order.WithManualPriority(manualPriority)
	SetOrder(order, character, source, first_order and not AI_NPC.Config.EnableChat)

	DebugOrdersSpeak(character, "Preparing for expedition.")
	PrintOrdersStepInfo("DIVING_SUIT: issued vanilla prepareforexpedition order manualPriority=" .. tostring(manualPriority) .. " objectivePriority=130 rushed=true")
	AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
end

local function PlayMusic(source, character, target, remaining_orders, first_order)
	
	local found_item = nil
	for inventory_item in character.Inventory.AllItems do
		if inventory_item and not OrdersItemIgnoredByAI(inventory_item) and inventory_item.HasAccess(character) and inventory_item.HasTag("instrument") then
			found_item = inventory_item
		end
	end

	if found_item then
		if OrdersItemIgnoredByAI(found_item) then
			DebugOrdersSpeak(character, "I cannot safely use that instrument. Skipping.")
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			return
		end
		PrintOrdersDebugInfo(found_item)
		found_item.DontCleanUp = false
		
		local aicontroller = character.AIController
		aicontroller.TakeItem(found_item, character.Inventory, true, false)
		
		AI_NPC.Orders.SetCharacterState(character, true, nil, false, true, false, true, false)

		local play_time = tonumber(target)
		if play_time and play_time > 0 then
			play_time = play_time * 1000
		else
			play_time = 11000
		end

		Timer.Wait(function()
			aicontroller.Enabled = true
			Globals.AimStates[character.ID] = nil
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		end, play_time)
	else
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
	end
end



local function HowMany(source, character, target, target_type, scope, remaining_orders, first_order)
	local function IsUnknown(value)
		if not value then return true end
		value = string.lower(tostring(value))
		return value == "" or value == "unknown" or value == "nil"
	end

	local function NormalizeText(value)
		value = string.lower(tostring(value or ""))
		value = value:gsub("[_%p]+", " ")
		value = value:gsub("%s+", " ")
		value = value:gsub("^%s+", ""):gsub("%s+$", "")
		return value
	end

	local function NormalizeToken(value)
		value = NormalizeText(value)
		if value:sub(-3) == "ies" and #value > 4 then
			value = value:sub(1, -4) .. "y"
		elseif value:sub(-1) == "s" and #value > 3 then
			value = value:sub(1, -2)
		end
		return value
	end

	local function BuildSearchTokens()
		local tokens = {}
		local function add(value)
			if IsUnknown(value) then return end
			for word in NormalizeText(value):gmatch("%S+") do
				word = NormalizeToken(word)
				if word ~= "" and word ~= "any" then table.insert(tokens, word) end
			end
		end
		add(target)
		add(target_type)
		return tokens
	end

	local function ItemHasTag(item, tag)
		if not item or not tag or tag == "" then return false end
		local ok, result = pcall(function () return item.HasTag(tag) end)
		return ok and result
	end

	local function ItemPrefabText(item, field)
		if not item or not item.Prefab then return "" end
		local value = OrdersSafeGet(item.Prefab, field)
		local text = OrdersSafeGet(value, "Value") or value
		return tostring(text or "")
	end

	local function ItemDisplayName(item)
		local prefabName = ItemPrefabText(item, "Name")
		if prefabName ~= "" then return prefabName end
		local itemName = OrdersSafeGet(item, "Name")
		if itemName and tostring(itemName) ~= "" then return tostring(itemName) end
		local identifier = ItemPrefabText(item, "Identifier")
		if identifier ~= "" then return identifier end
		return "unknown item"
	end

	local function TokenMatchesItem(token, item, name, id, compactName, compactId)
		if token == "bullet" or token == "ammo" or token == "round" then
			if ItemHasTag(item, "handheldammo") or ItemHasTag(item, "ammo") then return true end
			return string.find(name, "bullet", 1, true) or string.find(name, "round", 1, true) or string.find(name, "ammo", 1, true) or string.find(name, "shell", 1, true) or string.find(name, "magazine", 1, true)
				or string.find(id, "bullet", 1, true) or string.find(id, "round", 1, true) or string.find(id, "ammo", 1, true) or string.find(id, "shell", 1, true) or string.find(id, "magazine", 1, true)
		end
		return string.find(name, token, 1, true) or string.find(id, token, 1, true)
			or string.find(compactName, token, 1, true) or string.find(compactId, token, 1, true)
			or ItemHasTag(item, token)
	end

	local function ItemMatches(item, tokens)
		if not item or item.Removed or not item.Prefab or #tokens == 0 then return false end
		local name = NormalizeText(ItemPrefabText(item, "Name") .. " " .. tostring(OrdersSafeGet(item, "Name") or ""))
		local id = NormalizeText(ItemPrefabText(item, "Identifier"))
		local compactName = name:gsub("%s+", "")
		local compactId = id:gsub("%s+", "")
		for _, token in ipairs(tokens) do
			if not TokenMatchesItem(token, item, name, id, compactName, compactId) then
				return false
			end
		end
		return true
	end

	local function IsFreeSpaceQuery()
		local text = NormalizeText(tostring(target or "") .. " " .. tostring(target_type or ""))
		if string.find(text, "free", 1, true) or string.find(text, "space", 1, true) then return true end
		return string.find(text, "inventory", 1, true) and string.find(text, "slot", 1, true)
	end

	local function InventoryGetItemAt(inv, index)
		if not inv or index == nil then return nil end
		local ok, result = pcall(function () return inv:GetItemAt(index) end)
		if ok then return result end
		ok, result = pcall(function () return inv.GetItemAt(index) end)
		if ok then return result end
		return nil
	end

	local function CountFreeRootSlots()
		local inv = character and character.Inventory
		local capacity = tonumber(OrdersSafeGet(inv, "Capacity")) or 0
		local free = 0
		for index = 0, capacity - 1 do
			if not InventoryGetItemAt(inv, index) then free = free + 1 end
		end
		return free, capacity
	end

	local function AddGroupedItem(groups, item)
		local name = ItemDisplayName(item)
		groups.total = groups.total + 1
		groups.counts[name] = (groups.counts[name] or 0) + 1
	end

	local function FormatGroupedItemCounts(groups, fallbackLabel)
		if not groups or groups.total <= 0 then return "0 " .. tostring(fallbackLabel or "matching items") end
		local names = {}
		for name, _ in pairs(groups.counts) do
			table.insert(names, name)
		end
		table.sort(names, function (a, b) return string.lower(tostring(a)) < string.lower(tostring(b)) end)
		local parts = {}
		for _, name in ipairs(names) do
			table.insert(parts, tostring(groups.counts[name]) .. " " .. tostring(name))
		end
		if #names == 1 then
			local name = names[1]
			local count = groups.counts[name] or groups.total
			if count == 1 then return "one " .. tostring(name) end
			return tostring(count) .. " " .. tostring(name)
		end
		return tostring(groups.total) .. " matching items: " .. table.concat(parts, ", ")
	end

	local function CountCharacterInventoryItems(tokens)
		local groups = { total = 0, counts = {} }
		if not character or not character.Inventory then return groups end
		for item in character.Inventory.AllItems do
			if ItemMatches(item, tokens) then AddGroupedItem(groups, item) end
		end
		return groups
	end

	local function IsCharacterInventoryOwner(owner)
		if not owner then return false end
		local ok, result = pcall(function () return LuaUserData.IsTargetType(owner, "Barotrauma.Character") end)
		return ok and result
	end

	local function IsFriendlySubmarineItem(item)
		local sub = OrdersSafeGet(item, "Submarine")
		if not sub or not character then return false end
		local ok, friendly = pcall(function () return character.IsOnFriendlyTeam(sub.TeamID) end)
		if ok then return friendly end
		return OrdersSafeGet(sub, "TeamID") == OrdersSafeGet(character, "TeamID")
	end

	local function IsStorageItem(item)
		if not IsFriendlySubmarineItem(item) then return false end
		local rootOwner = nil
		if item.GetRootInventoryOwner then
			local ok, value = pcall(function () return item.GetRootInventoryOwner() end)
			if ok then rootOwner = value end
		end
		return not IsCharacterInventoryOwner(rootOwner)
	end

	local function CountSubmarineStorageItems(tokens)
		local groups = { total = 0, counts = {} }
		for _, item in pairs(Item.ItemList) do
			if ItemMatches(item, tokens) and IsStorageItem(item) then
				AddGroupedItem(groups, item)
			end
		end
		return groups
	end

	local normalizedScope = string.upper(tostring(scope or "SUB"))
	if normalizedScope == "ME" or normalizedScope == "MY" or normalizedScope == "SELF" or normalizedScope == "INVENTORY" then normalizedScope = "YOU" end
	if normalizedScope == "WE" or normalizedScope == "US" or normalizedScope == "SUBMARINE" or normalizedScope == "STORAGE" or normalizedScope == "THERE" then normalizedScope = "SUB" end

	if IsFreeSpaceQuery() then
		local free, capacity = CountFreeRootSlots()
		DebugOrdersSpeak(character, "I have " .. tostring(free) .. " empty inventory slot(s) out of " .. tostring(capacity) .. ".")
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders, first_order)
		return
	end

	local tokens = BuildSearchTokens()
	if #tokens == 0 then
		DebugOrdersSpeak(character, "I don't know what to count.")
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders, first_order)
		return
	end

	local label = table.concat(tokens, " ")
	if normalizedScope == "YOU" then
		local groups = CountCharacterInventoryItems(tokens)
		DebugOrdersSpeak(character, "I have " .. FormatGroupedItemCounts(groups, label) .. ".")
	else
		local groups = CountSubmarineStorageItems(tokens)
		DebugOrdersSpeak(character, "Submarine storage has " .. FormatGroupedItemCounts(groups, label) .. ".")
	end
	AI_NPC.Orders.ProcessOrder(source, character, remaining_orders, first_order)
end



local function LieInBed(source, character, target, remaining_orders, first_order)
	DismissInteriorTaskMovementOrders(character, "before LIE_IN_BED")
	local function DismissChatCommandsOrder()
		if not character or not character.AIController or not character.CurrentOrders then return end
		local manager = character.AIController.ObjectiveManager
		if not manager then return end
		for order in character.CurrentOrders do
			if order.identifier == "chat_commands" then
				
				
				manager.DismissSelf(order)
				RemovePreviousChatCommandIcon(character)
				break
			end
		end
	end

	local function normalize(value)
		if not value then return "" end
		return string.lower(tostring(value))
	end

	local requested = normalize(target)
	if requested == "unknown" or requested == "bed" or requested == "beds" or requested == "any" then requested = "" end

	local function LooksLikeUsableBed(item)
		if not item or item.Removed or not item.Prefab or item.ParentInventory then return false end
		if not character.Submarine or not item.Submarine then return false end
		if character.Submarine ~= item.Submarine and not character.Submarine.IsConnectedTo(item.Submarine) then return false end

		local id = normalize(item.Prefab.Identifier and item.Prefab.Identifier.Value)
		local name = normalize((item.Prefab.Name and item.Prefab.Name.Value) or item.Name)
		local combined = id .. " " .. name

		
		if requested ~= "prison" and string.find(combined, "prison", 1, true) then return false end

		local isBed = string.find(combined, "bed", 1, true) or string.find(combined, "bunk", 1, true) or string.find(combined, "stretcher", 1, true) or string.find(combined, "cot", 1, true)
		if not isBed then return false end

		local controller = item.GetComponent(Components.Controller)
		if not controller or controller.User ~= nil then return false end

		local interactable = false
		pcall(function() interactable = item.IsInteractable(character) end)
		if not interactable then return false end

		return true, controller, combined
	end

	local function ApplyWaitOrderAfterBed(priorityBase)
		
		
		
		
		return ApplyPriorityWaitOrder(source, character, priorityBase, "LIE_IN_BED")
	end

	local function FindBed()
		local bestBed = nil
		local bestScore = -999999999
		local scanned = 0

		for _, item in pairs(Item.ItemList) do
			local ok, controller, combined = LooksLikeUsableBed(item)
			if ok then
				scanned = scanned + 1
				local dx = item.WorldPosition.X - character.WorldPosition.X
				local dy = item.WorldPosition.Y - character.WorldPosition.Y
				local distSq = dx * dx + dy * dy
				local score = -(distSq / 10000.0)

				
				if requested ~= "" and string.find(combined, requested, 1, true) then score = score + 100000.0 end
				
				if item.Submarine == character.Submarine then score = score + 10000.0 end
				
				if string.find(combined, "hospital", 1, true) then score = score + 1000.0 end
				
				if combined == "bunk bunk" or string.find(combined, "identifier: bunk", 1, true) then score = score + 100.0 end

				if score > bestScore then
					bestScore = score
					bestBed = item
				end
			end
		end

		PrintOrdersDebugInfo("LIE_IN_BED scanned " .. tostring(scanned) .. " usable bed(s).")
		return bestBed
	end

	local bed = FindBed()
	if not bed then
		DebugOrdersSpeak(character, "Could not find a usable bed. Skipping.")
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		return
	end

	PrintOrdersDebugInfo(bed)

	local manager = character.AIController.ObjectiveManager
	local gotoObjective = AIObjectiveGoTo(bed, character, manager)
	gotoObjective.BasePriority = 120
	gotoObjective.CloseEnough = 80

	local OrderText = "Going to lie in a bed."
	if requested ~= "" then OrderText = "Going to lie in a " .. requested .. " bed." end
	DebugOrdersSpeak(character, OrderText)
	local chatorder = GetOrCreateChatCommandsOrder(character, source)
	pcall(function () chatorder.Hurry = true end)
	pcall(function () chatorder.Priority = 120 end)
	UpdateOrderTooltip(chatorder.identifier, character, OrderText)

	gotoObjective.Completed.add(function ()
		if not bed or bed.Removed then
			DebugOrdersSpeak(character, "The bed is gone. Skipping.")
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
			return
		end

		local success = false
		pcall(function() success = bed.TryInteract(character, false, true, false) end)
		if not success then
			
			pcall(function() success = bed.TryInteract(character, false, false, false) end)
		end

		if success then
			local waitApplied = ApplyWaitOrderAfterBed(OrdersSafeGet(chatorder, "Priority"))
			UpdateOrderTooltip(chatorder.identifier, character, waitApplied and "Lying in bed with Wait order active." or "Lying in bed and waiting.")
			local wakeMessage = "Please don't forget to wake me up."
			local chatType = ChatMessageType.Default
			if character.Inventory.GetItemInLimbSlot(InvSlotType.Headset) then
				chatType = ChatMessageType.Radio
			end
			character.Speak(wakeMessage, chatType, 0, "ai_lieinbed", 0)
			PrintOrdersDebugInfo("LIE_IN_BED completed; dismissing chat_commands order after applying Wait.")
			DismissChatCommandsOrder()
			
			
		else
			DebugOrdersSpeak(character, "Could not use the bed. Skipping.")
			DismissChatCommandsOrder()
			AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
		end
	end)

	gotoObjective.Abandoned.add(function ()
		DebugOrdersSpeak(character, "Could not reach a bed. Skipping.")
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders)
	end)

	
	
	
	chatorder.AddNewSubObjective(gotoObjective, true)
end


























































































local function EntryDiagObjectiveCharacter(objective)
	local character = OrdersSafeGet(objective, "character") or OrdersSafeGet(objective, "Character")
	if character then return character end
	local manager = OrdersSafeGet(objective, "objectiveManager") or OrdersSafeGet(objective, "ObjectiveManager")
	return OrdersSafeGet(manager, "character") or OrdersSafeGet(manager, "Character")
end

local function EntryDiagObjectiveAct(kind, objective)
	local diag = AI_NPC and AI_NPC.Orders and AI_NPC.Orders.EntryDiag
	if not diag or not diag.active or not diag.characterId then return end
	local character = EntryDiagObjectiveCharacter(objective)
	if not character or OrdersSafeGet(character, "ID") ~= diag.characterId then return end
	diag.objectiveActCounts = diag.objectiveActCounts or {}
	local count = (diag.objectiveActCounts[kind] or 0) + 1
	diag.objectiveActCounts[kind] = count
	if count > 3 and count % 30 ~= 0 then return end
	local idleTarget = OrdersSafeGet(objective, "currentTarget") or OrdersSafeGet(objective, "TargetHull")
	local target = OrdersSafeGet(objective, "Target") or OrdersSafeGet(objective, "target") or OrdersSafeGet(objective, "TargetEntity") or OrdersSafeGet(objective, "targetEntity")
	PrintOrdersStepInfo(tostring(diag.orderName or "ENTER") .. ": DIAG objective act kind=" .. tostring(kind) .. " count=" .. tostring(count) .. " objective={" .. OrdersObjectiveDiagText(objective) .. "} idleTarget=" .. OrdersEntityName(idleTarget) .. " idleTargetPos=" .. OrdersVectorText(OrdersSafeGet(idleTarget, "WorldPosition")) .. " rawTarget=" .. OrdersEntityName(target) .. " rawTargetPos=" .. OrdersVectorText(OrdersSafeGet(target, "WorldPosition")) .. " botHull=" .. OrdersEntityName(OrdersSafeGet(character, "CurrentHull")) .. " botSub=" .. OrdersEntityName(OrdersSafeGet(character, "Submarine")) .. " botPos=" .. OrdersVectorText(OrdersSafeGet(character, "WorldPosition")) .. " snapshot=" .. OrdersCharacterDiagSnapshot(character))
end

if not AI_NPC.Orders.EntryDiagHooksInstalled then
	AI_NPC.Orders.EntryDiagHooksInstalled = true
	local okIdle, errIdle = pcall(function ()
		Hook.Patch('Barotrauma.AIObjectiveIdle', 'Act', function(instance, ptable)
			EntryDiagObjectiveAct("idle", instance)
		end, Hook.HookMethodType.Before)
	end)
	if not okIdle then PrintOrdersFailInfo("ENTER DIAG idle hook install failed: " .. tostring(errIdle)) end
	local okReturn, errReturn = pcall(function ()
		Hook.Patch('Barotrauma.AIObjectiveReturn', 'Act', function(instance, ptable)
			EntryDiagObjectiveAct("return", instance)
		end, Hook.HookMethodType.Before)
	end)
	if not okReturn then PrintOrdersFailInfo("ENTER DIAG return hook install failed: " .. tostring(errReturn)) end
	local okGoto, errGoto = pcall(function ()
		Hook.Patch('Barotrauma.AIObjectiveGoTo', 'Act', function(instance, ptable)
			EntryDiagObjectiveAct("goto", instance)
		end, Hook.HookMethodType.Before)
	end)
	if not okGoto then PrintOrdersFailInfo("ENTER DIAG goto hook install failed: " .. tostring(errGoto)) end
end


Hook.Patch('Barotrauma.Character', 'Control', function(instance, ptable) 
	ptable.PreventExecution = false
	
	if Globals.AimStates[instance.ID] then
		if Globals.AimStates[instance.ID].Freeze and instance.IsHuman and not instance.IsPlayer and instance.AIController then
			
			instance.AIController.freezeAI = Globals.AimStates[instance.ID].Freeze
			instance.AIController.Enabled = not Globals.AimStates[instance.ID].Freeze
			instance.AIController.SteeringManager.Reset()
		end

		if Globals.AimStates[instance.ID].CursorPosition then
			instance.CursorPosition = Globals.AimStates[instance.ID].CursorPosition
		end

		instance.SetInput(InputType.Aim, Globals.AimStates[instance.ID].Click_Aim, Globals.AimStates[instance.ID].Hold_Aim)
		instance.SetInput(InputType.Shoot, Globals.AimStates[instance.ID].Click_Shoot, Globals.AimStates[instance.ID].Hold_Shoot)
		instance.SetInput(InputType.Ragdoll, false, Globals.AimStates[instance.ID].Ragdoll);

		
		if Globals.AimStates[instance.ID].Click_Aim or Globals.AimStates[instance.ID].Hold_Aim or Globals.AimStates[instance.ID].Click_Shoot or Globals.AimStates[instance.ID].Hold_Shoot then
			local Direction = LuaUserData.CreateEnumTable("Barotrauma.Direction")
			if instance.CursorPosition.X < instance.AnimController.Collider.Position.X then
				instance.AnimController.TargetDir = Direction.Left
			elseif instance.CursorPosition.X > instance.AnimController.Collider.Position.X then
				instance.AnimController.TargetDir = Direction.Right
			end
		end
	end
end, Hook.HookMethodType.Before)

function AI_NPC.Orders.SetCharacterState(character, freeze, cursor_position, click_aim, hold_aim, click_shoot, hold_shoot, ragdoll)
	
		Globals.AimStates[character.ID] = { Freeze = freeze, CursorPosition = cursor_position, Click_Aim = click_aim, Hold_Aim = hold_aim, Click_Shoot = click_shoot, Hold_Shoot = hold_shoot, Ragdoll = ragdoll }
	
		











	if Game.IsSingleplayer then
		character.IsForceRagdolled = ragdoll
	end
end

function AI_NPC.Orders.ProcessOrder(source, character, remaining_orders, first_order)
	if not next(remaining_orders) then
		local chatorder = GetChatCommandsOrder(character)
		if chatorder then
			UpdateOrderTooltip(chatorder.identifier, character, "Done.")
			
			local manager = character.AIController.ObjectiveManager
			for order in character.CurrentOrders do
				if order.identifier == "chat_commands" then
					
					
					manager.DismissSelf(order)
					RemovePreviousChatCommandIcon(character)
					break
				end
			end
		end
		return ""
	end

	local current_order = remaining_orders[1]
	local order = string.upper(current_order.order)
	local target = current_order.target and string.lower(current_order.target) or nil
	local target_type = current_order.target_type and string.lower(current_order.target_type) or nil
	local count = current_order.count
	local scope = current_order.scope

	PrintOrdersDebugInfo("Order: " .. (order or "") .. ", Target: " .. (target or "") .. (target_type and (", Type: " .. target_type) or ""))
	table.remove(remaining_orders, 1)

	
	if order == "UNKNOWN" then
		return ""
	end

	if order == "REPAIR" and not character.LockHands then
		Repair(source, character, target, target_type, remaining_orders, first_order)
	elseif order == "GET" and target and not character.LockHands then
		GetItem(source, character, target, target_type, remaining_orders, first_order, current_order)
	elseif order == "FOLLOW" and target then
		Follow(source, character, target, remaining_orders, first_order)
	elseif order == "GOTO" and target then
		if target == "beacon" or target == "beaconstation" or (target == "station" and target_type == "beacon") then
			EnterBeaconStation(source, character, remaining_orders, first_order)
		elseif target == "wreck" or target == "shipwreck" then
			EnterNearestWreck(source, character, remaining_orders, first_order)
		elseif target == "docked" or target == "enemy_submarine" or (target == "submarine" and target_type == "docked") or (target == "submarine" and target_type == "enemy") then
			EnterDockedSubmarine(source, character, remaining_orders, first_order)
		else
			GoTo(source, character, target, target_type, remaining_orders, first_order)
		end
	elseif order == "FIGHT" then
		Fight(source, character, target, target_type, remaining_orders, first_order)
	elseif order == "ARREST" then
		Arrest(source, character, target, target_type, remaining_orders, first_order)
	elseif order == "RELEASE" then
		ReleaseCuffs(source, character, target, target_type, remaining_orders, first_order)
	elseif order == "DROP" and target and not character.LockHands then
		DropItem(source, character, target, target_type, remaining_orders, first_order, current_order)
	elseif order == "GIVE_ME" and target and not character.LockHands then
		GiveItem(source, character, target, target_type, remaining_orders, first_order, current_order)
	elseif order == "TAKE_FROM_ME" and target and not character.LockHands then
		TakeItem(source, character, target, target_type, remaining_orders, first_order, current_order)
	
	
	
	
	elseif order == "CRAFT" and target and not character.LockHands then
		if AI_NPC.Config.GetIngredientsBeforeFabricating then
			FindIngredientsAndFabricate(source, character, target, target_type, remaining_orders, first_order)
		else
			Fabricate(source, character, target, target_type, remaining_orders, first_order)
		end
	elseif order == "WAIT" then
		Wait(source, character, target, remaining_orders, first_order)
	elseif order == "OPERATE" and target and not character.LockHands then
		Operate(source, character, target, target_type, remaining_orders, first_order)
	elseif order == "GO_TO_SUBMARINE" or order == "RETURN" or order == "RETURN_TO_SUBMARINE" then
		ReturnToSubmarine(source, character, target, remaining_orders, first_order)
	elseif order == "DIVE" and not character.LockHands then
		Dive(source, character, target, remaining_orders, first_order)
	elseif order == "ENTER_BEACON" then
		EnterBeaconStation(source, character, remaining_orders, first_order)
	elseif order == "ENTER_WRECK" then
		EnterNearestWreck(source, character, remaining_orders, first_order)
	elseif order == "ENTER_DOCKED" then
		EnterDockedSubmarine(source, character, remaining_orders, first_order)
	elseif order == "STORE" and target and not character.LockHands then
		StoreItem(source, character, target, target_type, remaining_orders, first_order, current_order)
	elseif order == "RESCUE" then
		Rescue(source, character, target, remaining_orders, first_order)
	elseif order == "DECONSTRUCT" and not character.LockHands then
		DeconstructItem(source, character, target, target_type, remaining_orders, first_order, count)
	elseif order == "RECHARGE_BATTERIES" and not character.LockHands then
		RechargeBatteries(source, character, target, target_type, remaining_orders, first_order)
	elseif order == "REPLACE_OXYGEN_TANKS" and not character.LockHands then
		ReplaceOxygenTanks(source, character, target, target_type, remaining_orders, first_order)
	elseif order == "HOW_MANY" then
		HowMany(source, character, target, target_type, scope, remaining_orders, first_order)
	elseif order == "DIVING_SUIT" and not character.LockHands then
		DivingSuit(source, character, target, remaining_orders, first_order)
	elseif order == "EXTINGUISH_FIRE" and not character.LockHands then
		ExtinguishFires(source, character, target, remaining_orders, first_order)
	elseif order == "WATER_PLANTS" and not character.LockHands then
		WaterPlants(source, character, target, remaining_orders, first_order)
	elseif order == "LIE_IN_BED" and not character.LockHands then
		LieInBed(source, character, target, remaining_orders, first_order)
	elseif order == "PLAY_MUSIC" and not character.LockHands then
		PlayMusic(source, character, target, remaining_orders, first_order)
	elseif order == "MAINTAIN_SUBMARINE_POSITION" and not character.LockHands then
		Steer(source, character, "maintainposition", remaining_orders, first_order)
	elseif order == "NAVIGATE_SUBMARINE_BACK" and not character.LockHands then
		Steer(source, character, "navigateback", remaining_orders, first_order)
	elseif order == "NAVIGATE_SUBMARINE_DESTINATION" and not character.LockHands then
		Steer(source, character, "navigatetodestination", remaining_orders, first_order)
	elseif order == "MOVE_SUBMARINE" and not character.LockHands then
		MoveSubmarine(source, character, target, target_type, remaining_orders, first_order)
	elseif order == "MOVE_SUBMARINE_TO_TARGET" and not character.LockHands then
		MoveSubmarineToTarget(source, character, target, target_type, remaining_orders, first_order)
	else
		AI_NPC.Orders.ProcessOrder(source, character, remaining_orders, first_order)
	
	
	
	
	
	
	
	
	









	end
	
	
	return ", it contains a command that you will acknowledge and accept"
end

local function AssignOrder(source, character, msg, chatType, res, callback)
	local OrdersProvider = AI_NPC.AI_Providers.CreateForPurpose("orders")
	local message = OrdersProvider:ParseResponse(res)
	local OrderInfo = ""

	
	
	if not message or type(message) ~= "string" then
		DebugOrdersSpeak(character, "Could not parse order response; check the orders API endpoint/model.")
		PrintOrdersFailInfo("AssignOrder ParseResponse returned nil/non-string. Raw=" .. tostring(res))
		if callback then callback(false, "orders_parse_failed") end
		return ""
	end

	local function ExtractOrderRepeatCount(order, words)
		order = string.upper(order or "")
		if order ~= "GET" and order ~= "GIVE_ME" and order ~= "BRING_ME" and order ~= "DECONSTRUCT" and order ~= "DROP" and order ~= "TAKE_FROM_ME" and order ~= "STORE" then return 1, false end
		if not words or #words < 3 then return 1, false end

		for i = 2, #words do
			local word = string.lower(words[i] or "")
			if word == "all" then
				
				
				
				local cap = (order == "DECONSTRUCT") and 63 or 20
				table.remove(words, i)
				return cap, true
			end

			local count = Utils.WordToNumber(words[i])
			if count and count > 1 then
				
				
				
				
				
				
				
				
				
				local cap = (order == "DECONSTRUCT") and 63 or 20
				count = math.min(cap, math.floor(count))
				table.remove(words, i)
				return count, false
			end
		end

		return 1, false
	end

	local batchSerial = 0
	local function NewRepeatedOrderBatch(order, target, target_type, count)
		batchSerial = batchSerial + 1
		return { id = batchSerial, order = order, target = target, target_type = target_type, total = count, successes = 0 }
	end
	
	if #message > 0 then
		local messages = {}
		
		for line in message:gmatch("[^\r\n]+") do
			table.insert(messages, line)
		end

		
		local orders = {}
		
		
		for _, line in ipairs(messages) do
			local words = {}
			
			line = Utils.RemoveArticles(line):gsub("[%[%]<>]", "")
			
			
			for word in line:gmatch("%S+") do
				table.insert(words, word)
			end

			
			local order = string.upper(words[1] or "")
			local repeatCount = ExtractOrderRepeatCount(order, words)
			local scope = nil
			if order == "HOW_MANY" then
				local candidate = string.upper(words[#words] or "")
				if candidate == "YOU" or candidate == "ME" or candidate == "MY" or candidate == "SELF" or candidate == "INVENTORY" or candidate == "SUB" or candidate == "WE" or candidate == "US" or candidate == "SUBMARINE" or candidate == "STORAGE" or candidate == "THERE" then
					scope = candidate
					table.remove(words, #words)
				else
					scope = "SUB"
				end
			end
			local target = (words[2] and string.lower(words[2]) ~= "unknown") and string.lower(words[2]) or nil
			local target_type = (words[3] and string.lower(words[3]) ~= "unknown") and string.lower(words[3]) or nil

			
			
			
			
			if order == "HOW_MANY" then
				table.insert(orders, {order = order, target = target, target_type = target_type, scope = scope})
			elseif order == "DECONSTRUCT" then
				table.insert(orders, {order = order, target = target, target_type = target_type, count = (repeatCount > 1 and repeatCount or nil)})
			elseif order == "BRING_ME" then
				local getBatch = repeatCount > 1 and NewRepeatedOrderBatch("GET", target, target_type, repeatCount) or nil
				local giveBatch = repeatCount > 1 and NewRepeatedOrderBatch("GIVE_ME", target, target_type, repeatCount) or nil
				if getBatch and giveBatch then
					getBatch.cancel_on_zero_success = { giveBatch }
				end
				for i = 1, repeatCount do
					table.insert(orders, {order = "GET", target = target, target_type = target_type, batch_state = getBatch})
				end
				for i = 1, repeatCount do
					table.insert(orders, {order = "GIVE_ME", target = target, target_type = target_type, batch_state = giveBatch})
				end
			else
				local batch = repeatCount > 1 and NewRepeatedOrderBatch(order, target, target_type, repeatCount) or nil
				for i = 1, repeatCount do
					table.insert(orders, {order = order, target = target, target_type = target_type, batch_state = batch})
				end
			end
		end
		
		
		
		
		
		OrderInfo = AI_NPC.Orders.ProcessOrder(source, character, orders, true)
	end
	
	callback(OrderInfo)
end

function AI_NPC.Orders.DetermineOrder(source, character, msg, chatType, callback)
	if not AI_NPC.Config.EnableAPI or not AI_NPC.Config.EnableOrders then
		callback("") return
	end

	if #AI_NPC.Config.OrdersAPIEndpoint == 0 or not #AI_NPC.Config.OrdersModel == 0  then
		callback("") return
	end

	if not character.IsHuman or not character.IsBot or character.IsDead or character.IsUnconscious then callback("") return end

	
	
	DismissWaitOrderBeforeChatCommand(character)

	local prompt_header = ""
	if #AI_NPC.Config.OrderInstructions > 0 then
		prompt_header = AI_NPC.Config.OrderInstructions
	else
		local defaultConfig, defaultConfigDescription, defaultConfigType = dofile(AI_NPC.Path .. "/Lua/defaultconfig.lua")
		
		prompt_header = defaultConfig[OrderInstructions] or ""
	end
	
	local prompt = prompt_header .. "\"" .. msg .. "\""
	
	local OrdersProvider = AI_NPC.AI_Providers.CreateForPurpose("orders")
	local params = { text = prompt }
	local req, err = OrdersProvider:PrepareRequest(params)

	if not req then
		Utils.PrintErrorText(err or "Unable to prepare order request.")
		return false
	end

	File.Write(AI_NPC.Path .. "/Last_Prompt_Orders.txt", prompt)
	local savePath = AI_NPC.Path .. "/HTTP_Response_Orders.txt" 
	Networking.HttpPost(req.endpoint, function(res) AssignOrder(source, character, msg, chatType, res, callback) end, req.body, req.content_type, req.headers, savePath)
end

local function AssignRoleOrder(source, roleId, msg, chatType, res, callback)
	local OrdersProvider = AI_NPC.AI_Providers.CreateForPurpose("orders")
	local message = OrdersProvider:ParseResponse(res)
	local OrderInfo = ""
	
	if #message > 0 then
		local messages = {}
		
		for line in message:gmatch("[^\r\n]+") do
			table.insert(messages, line)
		end

		
		local orders = {}
		
		
		for _, line in ipairs(messages) do
			local words = {}
			
			line = Utils.RemoveArticles(line):gsub("[%[%]<>]", "")
			
			
			for word in line:gmatch("%S+") do
				table.insert(words, word)
			end

			
			local order = words[1]
			local orderUpper = string.upper(order or "")
			local scope = nil
			if orderUpper == "HOW_MANY" then
				local candidate = string.upper(words[#words] or "")
				if candidate == "YOU" or candidate == "ME" or candidate == "MY" or candidate == "SELF" or candidate == "INVENTORY" or candidate == "SUB" or candidate == "WE" or candidate == "US" or candidate == "SUBMARINE" or candidate == "STORAGE" or candidate == "THERE" then
					scope = candidate
					table.remove(words, #words)
				else
					scope = "SUB"
				end
			end
			local target = (words[2] and string.lower(words[2]) ~= "unknown") and string.lower(words[2]) or nil
			local target_type = (words[3] and string.lower(words[3]) ~= "unknown") and string.lower(words[3]) or nil

			
			table.insert(orders, {order = order, target = target, target_type = target_type, scope = scope})
		end

		local crew, role_counts = Utils.GetCrewByRole(source, roleId)

		
		for member in crew do
			if member.IsHuman and member.IsBot and not member.IsDead and not member.IsUnconscious then
				local crewmember_orders = Utils.DeepCopyTable(orders)
				
				
				
				
				OrderInfo = AI_NPC.Orders.ProcessOrder(source, member, crewmember_orders, true)
			end
		end
	end
	
	callback(OrderInfo)
end

function AI_NPC.Orders.DetermineRoleOrder(source, roleId, msg, chatType, callback)
	if not AI_NPC.Config.EnableAPI or not AI_NPC.Config.EnableOrders then
		callback("") return
	end

	if #AI_NPC.Config.OrdersAPIEndpoint == 0 or not #AI_NPC.Config.OrdersModel == 0  then
		callback("") return
	end

	local crew, role_counts = Utils.GetCrewByRole(source, roleId)
	if (role_counts[string.lower(roleId)] or 0) <= 0 then
		callback("") return
	end

	
	for member in crew do
		if member.IsHuman and member.IsBot and not member.IsDead and not member.IsUnconscious then
			DismissWaitOrderBeforeChatCommand(member)
		end
	end

	local prompt_header = ""
	if #AI_NPC.Config.OrderInstructions > 0 then
		prompt_header = AI_NPC.Config.OrderInstructions
	else
		local defaultConfig, defaultConfigDescription, defaultConfigType = dofile(AI_NPC.Path .. "/Lua/defaultconfig.lua")
		
		prompt_header = defaultConfig[OrderInstructions] or ""
	end
	
	local prompt = prompt_header .. "\"" .. msg .. "\""
	
	local ChatProvider = AI_NPC.AI_Providers.CreateForPurpose("orders")
	local params = { text = prompt }
	local req, err = ChatProvider:PrepareRequest(params)

	if not req then
		Utils.PrintErrorText(err or "Unable to prepare order request.")
		return false
	end

	File.Write(AI_NPC.Path .. "/Last_Prompt_Role_Orders.txt", prompt)
	local savePath = AI_NPC.Path .. "/HTTP_Response_Role_Orders.txt" 
	Networking.HttpPost(req.endpoint, function(res) AssignRoleOrder(source, roleId, msg, chatType, res, callback) end, req.body, req.content_type, req.headers, savePath)
end
