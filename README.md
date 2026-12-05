# Reduced Animal Meat Yield [B42]

A lightweight Project Zomboid Build 42 balance mod that reduces the meat yield obtained from butchering animal corpses by **50%**.

## How It Works

- Hooks `Events.OnGameBoot` to scale `minNb`, `maxNb`, and `nb` (`> 1`) by `0.5` (rounded to nearest, minimum `1`) for all edible (`ItemType.FOOD`) animal parts in `AnimalPartsDefinitions.animals`, deduplicating shared part tables so multi-breed animals aren't scaled multiple times.
- Non-meat drops (bones, leather, feathers, heads, skulls, sinew) are left untouched.
- For single-item meat drops (`nb == 1`, such as whole chickens or small game), wraps `ButcheringUtil.addAnimalPart` and `ButcheringUtil.modifyMeat` to scale `meatRatio` by `0.5` so their hunger, calories, and nutrition are also halved.

## Configuration

You can adjust the multiplier by editing `MEAT_MULTIPLIER` at the top of `42/media/lua/shared/ReducedAnimalMeatYield.lua` (default: `0.5`).

## Compatibility

- Project Zomboid **Build 42** (`versionMin=42.0`)
- Safe for single-player and multiplayer (runs in `42/media/lua/shared/`).
- Compatible with vanilla and modded animals registered in `AnimalPartsDefinitions.animals`.
