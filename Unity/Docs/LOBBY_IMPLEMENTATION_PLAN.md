# SILENT FIRE — Military Lobby Implementation Plan

## Visual direction
Build a PUBG-inspired, realistic military base / hangar lobby for Android in Landscape orientation. The scene must use the project's real character assets; do not use capsule, cube, or primitive character placeholders.

## Scene layout
- Scene: `Lobby`.
- A spacious military hangar / forward operating base as the background, with dark military-green containers, gray concrete, dirt ground, restrained military props, and soft atmospheric lighting.
- Place the selected character on a clear central display platform with enough space for a full-body view and a slow idle turntable.
- Keep the background visually readable and avoid clutter behind the character.
- Use the existing Khan, Sara, and Pathan character assets when imported and rigged. Khan is the default selected character.

## Landscape UI
- Left side: player profile, level, and cumulative kill count.
- Center: selected character preview.
- Right side: character selection and weapon preview controls.
- Bottom: large PLAY button and mode selection (WAR HOME, GUNS GAME, ROOM).
- Secondary controls: CHARACTER, WEAPON, SETTINGS.
- Use safe-area-aware anchors and scalable Canvas layout for common Android landscape aspect ratios.
- Keep all UI labels readable and support English, Pashto, and Dari localization.

## Character progression
- Khan: unlocked by default.
- Sara: unlock at level 5.
- Pathan: unlock at level 10.
- Level progression is based on kills only. Do not add missions, coins, FC, or currency.

## Interaction requirements
- Selecting an unlocked character updates the lobby preview.
- Locked characters show their unlock level and cannot be selected.
- PLAY opens the selected mode's match flow.
- Character preview supports idle animation and a slow optional turntable rotation.
- Weapon preview uses the user's approved weapon list: UZI, AK-47, M416, SCAR-L, M24, SKS, Sniper, SMG, Shotgun, Pistol.

## Suggested Unity hierarchy
- Lobby
  - Environment
  - CharacterPreview
  - MainCamera
  - Lighting
  - Canvas
    - ProfilePanel
    - CharacterPanel
    - WeaponPanel
    - ModePanel
    - PlayButton
    - SettingsButton

## Implementation sequence
1. Confirm the Unity project and import the real environment and character assets.
2. Create and light the hangar environment.
3. Import Khan and validate its Humanoid Avatar and idle animation.
4. Create the character preview and character unlock UI.
5. Add weapon preview and mode selection.
6. Add responsive landscape UI and localization.
7. Test in Unity Editor, then on an Android device.

## Important asset / project constraints
- Do not substitute missing character assets with primitive characters.
- Do not claim the lobby is playable until the Unity scene, scripts, references, and Android build have been tested.
- The repository currently contains planning work for the Unity migration; this document is the lobby implementation specification, not a completed Unity scene or APK.
