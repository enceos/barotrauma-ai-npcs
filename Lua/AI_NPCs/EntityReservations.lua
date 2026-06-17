--[[
	EntityReservations - System for temporarily reserving specific items for a character,
    to prevent characters from simultaneously targeting the same item.
--]]

AI_NPC.EntityReservations = AI_NPC.EntityReservations or {}
AI_NPC.EntityReservations.Reservations = AI_NPC.EntityReservations.Reservations or {}

local function CleanupReservation(entityId)
    -- If entity no longer exists, wipe all reservations for it.
    local ent = Entity.FindEntityByID(entityId)
    if ent == nil then
        AI_NPC.EntityReservations.Reservations[entityId] = nil
        return true
    end
    return false
end

-- Checks if the item is still reserved.
-- Returns false if the requester is the character that already has the item reserved.
function AI_NPC.EntityReservations.IsReserved(ent, purpose, requester)
    local id = ent.ID

    -- If it has no ID or no longer exists, consider it reserved so that it's skipped.
    if not id then return true end
    if CleanupReservation(id) then return true end

    local map = AI_NPC.EntityReservations.Reservations[id]
    if not map then return false end

    local r = map[purpose]
    if not r then return false end

    if Timer.GetTime() > r.expiresAt then
        map[purpose] = nil
        if next(map) == nil then AI_NPC.EntityReservations.Reservations[id] = nil end
        return false
    end

    -- allow same requester
    if requester and r.ownerId == requester.ID then return false end

    return true
end

-- Reserves the item.
-- Automatically releases after 2 seconds unless ttlMs is provided.
function AI_NPC.EntityReservations.Reserve(ent, purpose, owner, ttlMs)
    local id = ent.ID
    if not id or not owner then return false end
    if CleanupReservation(id) then return false end

    AI_NPC.EntityReservations.Reservations[id] = AI_NPC.EntityReservations.Reservations[id] or {}
    local map = AI_NPC.EntityReservations.Reservations[id]

    map[purpose] = {
        ownerId = owner.ID,
        expiresAt   = Timer.GetTime() + ((ttlMs or 2000) / 1000),
    }

    -- Automatically release after expiration.
    Timer.Wait(function()
        local m = AI_NPC.EntityReservations.Reservations[id]
        if not m then return end
        local r = m[purpose]
        if r and Timer.GetTime() > r.expiresAt then
            m[purpose] = nil
            if next(m) == nil then AI_NPC.EntityReservations.Reservations[id] = nil end
        end
    end, ttlMs or 2000)

    return true
end

-- Removes the item from the reserve system.
function AI_NPC.EntityReservations.Release(ent, purpose, owner)
    local id = ent.ID
    if not id then return end

    local map = AI_NPC.EntityReservations.Reservations[id]
    if not map then return end

    local r = map[purpose]
    if not r then return end

    if not owner or r.ownerId == owner.ID then
        map[purpose] = nil
        if next(map) == nil then AI_NPC.EntityReservations.Reservations[id] = nil end
    end
end