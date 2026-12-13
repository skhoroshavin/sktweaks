local wandsState = {}
local fireballAbility = 2

local function wandAbility(slot)
  if not slot or not slot.item or not slot.abilities then return nil end

  local res = string.upper(slot.item.res or "")
  if res ~= "WAND05" and res ~= "_WAND05" then return nil end

  for i, ability in ipairs(slot.abilities) do
    if ability.selected == 1 then return res, i end
  end
  return res, nil
end

local function processSlot(characterId, slotNumber)
  local character = characters[characterId]
  if not character or not character.equipment then return end

  local slotName = "personal" .. slotNumber
  local equipmentSlot = character.equipment[slotName]
  local res, selected = wandAbility(equipmentSlot)
  if not res or selected == fireballAbility then return end

  local ability = equipmentSlot.abilities[fireballAbility]
  if ability then
    Infinity_SelectItemAbility(fireballAbility - 1, ability.itemNum, equipmentSlot.id)
  end
end

function sktweaksWandPulse()
  local shouldPulse = worldMessageBoxClickedOnce == 0
  if type(characters) ~= "table" then return shouldPulse end

  local now = Infinity_GetClockTicks()
  if wandsState.lastPoll and now - wandsState.lastPoll < 5000 then return shouldPulse end
  wandsState.lastPoll = now

  local hour = timer:GetCurrentHour()
  local needRestore = wandsState.lastHour and hour > wandsState.lastHour + 4
  wandsState.lastHour = hour
  if not needRestore then return shouldPulse end

  Infinity_ActivateInventory()
  for characterId in pairs(characters) do
    for slotNumber = 0, 2 do
      processSlot(characterId, slotNumber)
    end
  end

  return shouldPulse
end
