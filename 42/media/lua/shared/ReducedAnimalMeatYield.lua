-- Reduces meat yield from butchering animal corpses in B42 (50% multiplier, minimum 1)
local MEAT_MULTIPLIER = 0.5
local singleParts = {}
local scaleSingleCut = false
local isWrapped = false

local warned = false
local function isEdiblePart(itemType)
    if not itemType then return false end
    local scriptItem = ScriptManager.instance:getItem(itemType)
    if not scriptItem then return false end
    local ok, res = pcall(function() return scriptItem:isItemType(ItemType.FOOD) end)
    if not ok then
        if not warned then
            warned = true
            print("[ReducedAnimalMeatYield] isItemType failed: " .. tostring(res))
        end
        return false
    end
    return res == true
end

local function scaleValue(val)
    return math.max(1, math.floor(val * MEAT_MULTIPLIER + 0.5))
end

local function wrapButcheringUtil()
    if isWrapped then return end
    if not ButcheringUtil or not ButcheringUtil.addAnimalPart or not ButcheringUtil.modifyMeat then
        print("[ReducedAnimalMeatYield] WARNING: ButcheringUtil functions not found; single-item meatRatio scaling inactive.")
        return
    end

    for k, v in pairs(ButcheringUtil) do
        print("[RAMY] ButcheringUtil." .. tostring(k) .. " = " .. type(v))
    end

    local origAddAnimalPart = ButcheringUtil.addAnimalPart
    function ButcheringUtil.addAnimalPart(part, player, carcass, fromGround)
        local prev = scaleSingleCut
        scaleSingleCut = (part ~= nil and singleParts[part] == true)
        print("[RAMY] addAnimalPart item=" .. tostring(part and part.item)
            .. " nb=" .. tostring(part and part.nb)
            .. " minNb=" .. tostring(part and part.minNb)
            .. " maxNb=" .. tostring(part and part.maxNb)
            .. " single=" .. tostring(scaleSingleCut))
        local ok, res = pcall(origAddAnimalPart, part, player, carcass, fromGround)
        scaleSingleCut = prev
        if not ok then error(res, 0) end
        return res
    end

    local origModifyMeat = ButcheringUtil.modifyMeat
    function ButcheringUtil.modifyMeat(item, size, meatRatio, hungerBoost, rotten, deathAge)
        print("[RAMY] modifyMeat meatRatio=" .. tostring(meatRatio) .. " scaled=" .. tostring(scaleSingleCut))
        if scaleSingleCut and meatRatio then
            meatRatio = meatRatio * MEAT_MULTIPLIER
        end
        return origModifyMeat(item, size, meatRatio, hungerBoost, rotten, deathAge)
    end

    isWrapped = true
    print("[ReducedAnimalMeatYield] Wrapped ButcheringUtil for single-item meatRatio scaling.")
end

local function scaleMeatYield()
    if not AnimalPartsDefinitions or not AnimalPartsDefinitions.animals then
        print("[ReducedAnimalMeatYield] WARNING: AnimalPartsDefinitions.animals not found.")
        return
    end

    local visited = {}
    local scaledCount = 0

    for _, animalData in pairs(AnimalPartsDefinitions.animals) do
        if animalData.parts then
            for _, part in pairs(animalData.parts) do
                if type(part) == "table" and not visited[part] then
                    visited[part] = true
                    if isEdiblePart(part.item) then
                        if part.nb == 1 or (part.nb == nil and part.minNb == 1 and part.maxNb == 1) then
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
    wrapButcheringUtil()
end

Events.OnGameBoot.Add(scaleMeatYield)
