# SILENT FIRE — Unity Migration Plan

## Goal
Build SILENT FIRE as an Android 3D third-person shooter with an original, polished, PUBG-inspired home lobby. Do not copy PUBG branding, maps, UI assets, or proprietary content.

## Preserve the existing Godot project
The current Godot project and its Android debug-export workflow remain on `main`. Unity work is isolated on `unity-migration` so the existing prototype is not lost.

## Non-negotiable character rule
- Use only the user's original character models: Khan, Sara, and Pathan.
- **Never create capsule, sphere, primitive, mannequin, or other fake character substitutes** for the player characters.
- If an original model archive is missing or cannot be imported, leave that character slot empty/clearly unavailable and request the original asset. Do not silently substitute a placeholder.
- Do not claim a character is integrated until its actual model, materials, rig, and in-game preview have been checked.

## Lobby and characters
1. **Home Lobby** — landscape orientation; scenic 3D military environment; selected original character displayed centrally; Start button; mode and character panels.
2. **Khan** — free and available from the start.
3. **Sara** — unlocks at Level 5.
4. **Pathan** — unlocks at Level 10.
5. Character outfit selection should use the user's supplied outfit assets where available.

## Progression rules
- Remove all missions and mission-related UI/rewards.
- Remove Coins, FC, currency balances, purchases, and currency-related UI/rewards.
- Player level is earned through kills only; thresholds below are cumulative lifetime kills, not kills-per-level.
- Level thresholds: Level 1 = 2 total kills; Level 2 = 4; Level 3 = 5; Level 4 = 8; Level 5 = 12; Level 6 = 17; Level 7 = 23; Level 8 = 30; Level 9 = 38; Level 10 = 47.
- Sara unlocks when the player reaches Level 5 (12 total kills); Pathan unlocks at Level 10 (47 total kills).
- Do not retain old FC unlock logic or XP-based progression. Save the player's kill total and derive the level from this threshold table.

## Animation
Use the original rigged character models with animation controllers. Target animations: idle, walk, run, jump, crouch, prone, aim, fire, reload, hit reaction, death, and weapon switching. Do not fake character motion with capsule placeholders. Verify that animations are compatible with each character's rig before claiming completion.

## Graphics and map
Use mobile-optimized Unity URP, baked lighting where practical, terrain, sky, shadows, and quality materials. Preserve the approved map palette and layout:
- dark military-green containers
- gray concrete walls
- dirt-colored ground
- central roofless room with four open passages and no doors
- no red target markings or removed target objects

## Gameplay
Preserve the established modes (WAR HOME, GUNS GAME, ROOM), the agreed weapon roster, player controls, HUD, and bot match as milestones. Wi-Fi/Hotspot multiplayer is a later milestone; do not label an offline prototype as online multiplayer.

## Character source mapping
- `Shakoor.zip` = Khan
- `Sara.zip` = Sara
- `Me.zip` = Pathan
- `ROOM.glb` = existing room/map source

These source archives must be available and imported before claiming the original characters or map are integrated. Keep source assets in a clearly named Unity Assets folder.

## Migration milestones
- M0: create Unity project structure and Android build configuration.
- M1: create the landscape lobby structure and navigation; show only successfully imported original character models (no fake substitutes).
- M2: import and validate Khan, Sara, and Pathan models; configure materials, rigs, and animation controllers.
- M3: complete character selection, outfit selection, lobby camera, lighting, and Start flow.
- M4: import the map and build the mobile-optimized match scene.
- M5: weapons, controls, HUD, bots, kill-based levels, and match modes; remove mission and currency systems.
- M6: Wi-Fi/Hotspot multiplayer, real-device testing, performance, and release checks.

## Acceptance criteria
- Android build installs and opens in landscape.
- The first screen is the lobby, not the match.
- Only original supplied character models are used; no capsule/primitive character substitutes.
- Lobby buttons and character selection work.
- Khan is free; Sara unlocks at Level 5; Pathan unlocks at Level 10.
- Levels use the confirmed cumulative kill thresholds (2, 4, 5, 8, 12, 17, 23, 30, 38, 47).
- No missions, Coins, or FC remain in UI, logic, saves, or rewards.
- Character animations transition correctly and do not break the rig.
- Match scene loads from the lobby.
- Test on a real Android device before claiming gameplay/performance success.

## Important constraints
- A Godot project cannot be converted into a finished Unity project automatically. Scenes, scripts, materials, shaders, physics, UI, and animation logic need to be rebuilt or re-imported and adapted.
- Do not claim PUBG-level graphics, completed multiplayer, or production readiness until each milestone is implemented and tested.
