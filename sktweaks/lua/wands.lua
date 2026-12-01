local wandsState = { slots = {} }

local function wandAbility(slot)
  if not slot or not slot.item or not slot.abilities then return nil end

  local res = string.upper(slot.item.res or "")
  if res ~= "WAND05" and res ~= "_WAND05" then return nil end

  for i, ability in ipairs(slot.abilities) do
    if ability.selected == 1 then return res, i end
  end
  return res, nil
end

local function processSlot(slot, needRestore)
  local character = characters[slot.characterId]
  if not character or not character.equipment then return nil end

  local equipmentSlot = character.equipment[slot.slotName]

  local res, selected = wandAbility(equipmentSlot)
  local saved = slot.current
  if not res then return nil end

  if needRestore and saved and saved.res == res and saved.ability then
    local ability = equipmentSlot.abilities[saved.ability]
    if ability then
      Infinity_SelectItemAbility(saved.ability - 1, ability.itemNum, equipmentSlot.id)
      selected = saved.ability
    end
  end
  return { res = res, ability = selected }
end

function sktweaksWandPulse()
  local shouldPulse = worldMessageBoxClickedOnce == 0
  if type(characters) ~= "table" then return shouldPulse end

  local now = Infinity_GetClockTicks()
  if wandsState.lastPoll and now - wandsState.lastPoll < 5000 then return shouldPulse end
  wandsState.lastPoll = now

  local hour = timer:GetCurrentHour()
  local needRestore = wandsState.lastHour and hour > wandsState.lastHour + 4
  Infinity_ActivateInventory()

  local activeSlots = {}
  for characterId in pairs(characters) do
    for slotNumber = 0, 2 do
      local slotName = "personal" .. slotNumber
      local key = characterId .. ":" .. slotName
      local slot = wandsState.slots[key] or { characterId = characterId, slotName = slotName }
      slot.current = processSlot(slot, needRestore)
      activeSlots[key] = slot
    end
  end

  wandsState.slots = activeSlots
  wandsState.lastHour = hour
  return shouldPulse
end
