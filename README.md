# Reduced Animal Meat Yield [B42]

A lightweight Project Zomboid Build 42 balance mod that reduces the meat yield obtained from butchering animal corpses.

## How It Works

- Hooks `OnGameBoot`, `OnGameStart`, and `OnServerStarted` to scale `minNb`, `maxNb`, and `nb` (`> 1`) for all edible (`ItemType.FOOD`) animal parts in `AnimalPartsDefinitions.animals`, using `__ramyScaled` guards so shared part tables aren't scaled multiple times:
  - **Small game & standard cuts** (`maxNb < 10`): **0.5x** (50% reduction)
  - **Large livestock stacks** (`maxNb >= 10`, e.g. cattle, pigs): **0.75x** (25% reduction, keeping ground-butchering viable while still rewarding butcher hooks)
- Non-meat drops (bones, leather, feathers, heads, skulls, sinew) are left untouched.
- For single-item meat drops (`nb == 1`, such as whole chickens or small game), wraps `ButcheringUtil.addAnimalPart` and `ButcheringUtil.modifyMeat` to scale `meatRatio` by `0.5` so their hunger, calories, and nutrition are also halved.

## Configuration

You can adjust `SMALL_MULTIPLIER` (default `0.5`) and `LARGE_MULTIPLIER` (default `0.75`) at the top of `42/media/lua/shared/ReducedAnimalMeatYield.lua`.

## Compatibility

- Project Zomboid **Build 42** (`versionMin=42.0`)
- Safe for single-player and dedicated/hosted multiplayer servers (`42/media/lua/shared/`).
- Compatible with vanilla and modded animals registered in `AnimalPartsDefinitions.animals`.
