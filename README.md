# SILENT FIRE

SILENT FIRE is a Godot 4 3D shooter prototype targeting Android.

## Implemented prototype systems
- Character selection for Khan, Sara, and Pathan with outfit previews.
- Mode selection: WAR HOME, GUNS GAME, and ROOM.
- Bot difficulty selection: NOOB, PRO, and HARD.
- 4v4-style local match simulation: player plus three friendly bots against four enemy bots.
- Basic bot targeting, movement, hitscan firing, team damage, scoring, and respawning.
- Match score HUD, 20-kill win condition for WAR HOME, five-minute ROOM timer, and pistol-finish progression for GUNS GAME.
- Player movement, jump, crouch, prone, FPS/TPS camera toggle, weapon switching, reload, ammo, health/armor/helmet HUD, and two throwable grenades.
- Persistent local profile with level/XP/FC progression; Sara unlocks at level 15 and Pathan can be unlocked for 1000 FC.
- Character health values: Khan 70, Sara 80, Pathan 100.
- Ten configured weapons: UZI, AK-47, M416, SCAR-L, M24, SKS, Sniper, SMG, Shotgun, and Pistol.
- Procedural placeholder weapon meshes, muzzle flash, and generated placeholder sound effects.
- Daylight dirt arena with dark military-green containers, gray concrete perimeter walls, and a central roofless four-way room.

## Important limitations
This is still an early prototype. The bots are simple scripted opponents, not advanced squad AI. Character and weapon visuals are procedural placeholders, not final rigged/imported assets. The match currently runs locally against bots; Wi-Fi/Hotspot multiplayer, host migration, online account services, final UI polish, production audio, and Wi-Fi/Hotspot multiplayer are not implemented. An automated Android debug APK build is configured in GitHub Actions; a successful workflow run publishes the APK as a downloadable artifact.

The Godot headless import and startup check has passed in GitHub Actions. This does not replace real-device gameplay testing. The Android APK workflow is configured separately; check its latest run and artifact before treating an APK as available.

## Open in Godot
Open this repository folder in Godot 4.x. Select the project and run the main scene.
