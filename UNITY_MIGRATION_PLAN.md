# SILENT FIRE — Unity Migration Plan

## Goal
Build SILENT FIRE as an Android 3D third-person shooter with a polished, PUBG-inspired home lobby. This is an original game; do not copy PUBG branding, maps, UI assets, or proprietary content.

## Preserve the existing Godot project
The current Godot project and its working Android debug-export workflow remain on `main`. Unity work is isolated on `unity-migration` so the existing prototype is not lost.

## Target experience
1. **Home Lobby** — landscape orientation; 3D character displayed centrally; scenic military environment; Play/Start button; mode and character panels.
2. **Characters** — Khan (default), Sara (unlock at level 15), Pathan (unlock for 1000 FC); outfit selection and character preview.
3. **Animation** — idle, walk, run, jump, crouch, prone, aim, fire, reload, hit reaction, death, and weapon switching. Use properly rigged humanoid models and an Animator Controller with a clear state machine.
4. **Graphics** — mobile-optimized URP, baked lighting where practical, terrain, sky, shadows, materials, military-green containers, gray concrete walls, dirt ground, and the roofless four-way central room.
5. **Gameplay** — preserve the established modes (WAR HOME, GUNS GAME, ROOM), the agreed weapon roster, player controls, HUD, and bot match as milestones.
6. **Multiplayer** — Wi-Fi/Hotspot multiplayer is a later milestone; do not label the first offline prototype as online multiplayer.

## Character source mapping
- `Shakoor.zip` = Khan
- `Sara.zip` = Sara
- `Me.zip` = Pathan
- `ROOM.glb` = existing room/map source

These source archives must be available and imported before claiming the original characters or map are integrated. Keep their source assets in a clearly named Assets folder.

## Migration milestones
- M0: create Unity project structure and Android build configuration.
- M1: implement a working landscape home lobby with placeholder character and navigation.
- M2: import and validate the three original character models; configure materials, rig, and Animator Controllers.
- M3: implement character/outfit selection and lobby camera/lighting.
- M4: bring in the map and build the mobile-optimized match scene.
- M5: weapons, controls, HUD, bots, and match modes.
- M6: Wi-Fi/Hotspot multiplayer, device testing, performance and release checks.

## Acceptance criteria
- Android build installs and opens in landscape.
- The first screen is the lobby, not the match.
- Lobby buttons and character selection work.
- Character animations transition correctly and do not break the rig.
- Match scene loads from the lobby.
- Test on a real Android device before claiming gameplay/performance success.

## Important constraints
- A Godot project cannot be converted into a finished Unity project automatically. Scenes, scripts, materials, shaders, physics, UI, and animation logic need to be rebuilt or re-imported and adapted.
- Do not claim PUBG-level graphics, completed multiplayer, or production readiness until each milestone is implemented and tested.
