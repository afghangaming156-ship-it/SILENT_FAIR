extends Node

var selected_mode := "WAR HOME"
var bot_difficulty := "PRO"
var selected_character := "khan"
var player_level := 1
var player_xp := 0
var fc := 0
var pathan_unlocked := false
var player_team := 0
var round_duration := 300.0
var target_kills := 20
const PROFILE_PATH := "user://silent_fire_profile.cfg"

func _ready() -> void:
    load_profile()

func configure_mode(mode_name: String) -> void:
    selected_mode = mode_name
    round_duration = 300.0 if mode_name == "ROOM" else 0.0
    target_kills = 20

func is_character_unlocked(character_id: String) -> bool:
    if character_id == "khan":
        return true
    if character_id == "sara":
        return player_level >= 15
    if character_id == "pathan":
        return pathan_unlocked
    return false

func unlock_pathan() -> bool:
    if pathan_unlocked:
        return true
    if fc < 1000:
        return false
    fc -= 1000
    pathan_unlocked = true
    save_profile()
    return true

func award_kill_reward() -> void:
    if player_level >= 50:
        fc += 5
        save_profile()
        return
    fc += 5
    player_xp += 25
    while player_level < 50 and player_xp >= player_level * 100:
        player_xp -= player_level * 100
        player_level += 1
    save_profile()

func load_profile() -> void:
    var config := ConfigFile.new()
    if config.load(PROFILE_PATH) != OK:
        return
    player_level = int(config.get_value("profile", "level", 1))
    player_xp = int(config.get_value("profile", "xp", 0))
    fc = int(config.get_value("profile", "fc", 0))
    pathan_unlocked = bool(config.get_value("profile", "pathan_unlocked", false))
    selected_character = str(config.get_value("profile", "character", "khan"))

func save_profile() -> void:
    var config := ConfigFile.new()
    config.set_value("profile", "level", player_level)
    config.set_value("profile", "xp", player_xp)
    config.set_value("profile", "fc", fc)
    config.set_value("profile", "pathan_unlocked", pathan_unlocked)
    config.set_value("profile", "character", selected_character)
    config.save(PROFILE_PATH)
