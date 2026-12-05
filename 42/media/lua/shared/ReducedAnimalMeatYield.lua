-- Reduces meat yield from butchering animal corpses in B42
local SMALL_MULTIPLIER = 0.5
local LARGE_MULTIPLIER = 0.75
local singleParts = {}
local scaleSingleCut = false

local function isEdiblePart(itemType)
    if not itemType then return false end
    local scriptItem = ScriptManager.instance:getItem(itemType)
    if not scriptItem then return false end
    local ok, res = pcall(function() return scriptItem:isItemType(ItemType.FOOD) end)
    return ok and res == true
end

local function scaleCount(val, mult)
    return math.max(1, math.floor(val * mult + 0.5))
end

local function wrapButcheringUtil(tag)
    if not ButcheringUtil or not ButcheringUtil.addAnimalPart or not ButcheringUtil.modifyMeat then
        print("[ReducedAnimalMeatYield] (" .. tag .. ") ButcheringUtil not ready")
        return
    end
    if ButcheringUtil.__ramyWrapped then return end
    ButcheringUtil.__ramyWrapped = true

    local origAdd = ButcheringUtil.addAnimalPart
    function ButcheringUtil.addAnimalPart(part, player, carcass, fromGround)
        local prev = scaleSingleCut
        scaleSingleCut = (part ~= nil and singleParts[part] == true)
        print("[RAMY] addAnimalPart " .. tostring(part and part.item)
            .. " min=" .. tostring(part and part.minNb)
            .. " max=" .. tostring(part and part.maxNb)
            .. " nb=" .. tostring(part and part.nb)
            .. " single=" .. tostring(scaleSingleCut))
        local ok, res = pcall(origAdd, part, player, carcass, fromGround)
        scaleSingleCut = prev
        if not ok then error(res, 0) end
        return res
    end

    local origGive = ButcheringUtil.giveMeatModified
    if origGive then
        function ButcheringUtil.giveMeatModified(meatDef, nb, ...)
            print("[RAMY] giveMeatModified nb=" .. tostring(nb))
            return origGive(meatDef, nb, ...)
        end
    end

    local origModify = ButcheringUtil.modifyMeat
    function ButcheringUtil.modifyMeat(item, size, meatRatio, hungerBoost, rotten, deathAge)
        if scaleSingleCut and type(meatRatio) == "number" then
            meatRatio = meatRatio * SMALL_MULTIPLIER
        end
        return origModify(item, size, meatRatio, hungerBoost, rotten, deathAge)
    end

    print("[ReducedAnimalMeatYield] Wrapped ButcheringUtil (" .. tag .. ")")
end

local function scaleMeatYield(tag)
    if not AnimalPartsDefinitions or not AnimalPartsDefinitions.animals then
        print("[ReducedAnimalMeatYield] (" .. tag .. ") definitions not found")
        return
    end
    local scaled, skipped = 0, 0
    for _, animalData in pairs(AnimalPartsDefinitions.animals) do
        if animalData.parts then
            for _, part in pairs(animalData.parts) do
                if type(part) == "table" and not part.__ramyScaled then
                    part.__ramyScaled = true
                    if isEdiblePart(part.item) then
                        local mult = (part.maxNb and part.maxNb >= 10) and LARGE_MULTIPLIER or SMALL_MULTIPLIER
                        if part.nb == 1 then singleParts[part] = true end
                        if part.minNb and part.minNb > 0 then part.minNb = part.minNb * mult end
                        if part.maxNb and part.maxNb > 0 then part.maxNb = part.maxNb * mult end
                        if part.nb and part.nb > 1 then part.nb = scaleCount(part.nb, mult) end
                        scaled = scaled + 1
                    else
                        skipped = skipped + 1
                    end
                end
            end
        end
    end
    print("[ReducedAnimalMeatYield] (" .. tag .. ") scaled " .. scaled .. " new entries, skipped " .. skipped)
end

local function apply(tag)
    return function()
        scaleMeatYield(tag)
        wrapButcheringUtil(tag)
    end
end

Events.OnGameBoot.Add(apply("OnGameBoot"))
Events.OnGameStart.Add(apply("OnGameStart"))
if Events.OnServerStarted then Events.OnServerStarted.Add(apply("OnServerStarted")) end
