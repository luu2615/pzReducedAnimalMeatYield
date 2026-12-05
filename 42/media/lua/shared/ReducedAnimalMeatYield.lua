-- Reduces meat yield from butchering animal corpses in B42 (50% multiplier, minimum 1)
require "Definitions/animal/AnimalPartsDefinitions"
require "Definitions/animal/ButcheringUtil"

local MEAT_MULTIPLIER = 0.5
local singleParts = {}

local function isEdiblePart(itemType)
    if not itemType then return false end
    local scriptItem = ScriptManager.instance:getItem(itemType)
    if not scriptItem then return false end
    return scriptItem:isItemType(ItemType.FOOD)
end

local function scaleValue(val)
    return math.max(1, math.floor(val * MEAT_MULTIPLIER + 0.5))
end

local function scaleMeatYield()
    if not AnimalPartsDefinitions or not AnimalPartsDefinitions.animals then return end

    local visited = {}
    local scaledCount = 0
    for _, animalData in pairs(AnimalPartsDefinitions.animals) do
        if animalData.parts then
            for _, part in pairs(animalData.parts) do
                if type(part) == "table" and not visited[part] then
                    visited[part] = true
                    if isEdiblePart(part.item) then
                        if part.nb == 1 then
                            singleParts[part] = true
                        end
                        if part.minNb and part.minNb > 0 then
                            part.minNb = scaleValue(part.minNb)
                        end
                        if part.maxNb and part.maxNb > 0 then
                            part.maxNb = math.max(1, part.minNb or 1, scaleValue(part.maxNb))
                        end
                        if part.nb and part.nb > 1 then
                            part.nb = scaleValue(part.nb)
                        end
                        scaledCount = scaledCount + 1
                    end
                end
            end
        end
    end
    print("[ReducedAnimalMeatYield] Scaled " .. tostring(scaledCount) .. " edible animal part entries.")
end

Events.OnGameBoot.Add(scaleMeatYield)

-- For parts that were originally single-item drops (nb == 1), scale meatRatio by MEAT_MULTIPLIER
local scaleSingleCut = false

if ButcheringUtil and ButcheringUtil.addAnimalPart and ButcheringUtil.modifyMeat then
    local origAddAnimalPart = ButcheringUtil.addAnimalPart
    function ButcheringUtil.addAnimalPart(part, player, carcass, fromGround)
        local prev = scaleSingleCut
        scaleSingleCut = (part ~= nil and singleParts[part] == true)
        local ok, res = pcall(origAddAnimalPart, part, player, carcass, fromGround)
        scaleSingleCut = prev
        if not ok then error(res, 0) end
        return res
    end

    local origModifyMeat = ButcheringUtil.modifyMeat
    function ButcheringUtil.modifyMeat(item, size, meatRatio, hungerBoost, rotten, deathAge)
        if scaleSingleCut and meatRatio then
            meatRatio = meatRatio * MEAT_MULTIPLIER
        end
        return origModifyMeat(item, size, meatRatio, hungerBoost, rotten, deathAge)
    end
end
