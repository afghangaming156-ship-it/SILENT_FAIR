extends Node

var selected_mode := "WAR HOME"
var bot_difficulty := "PRO"
var selected_character := "khan"
var player_level := 1
var fc := 0
var player_team := 0
var round_duration := 300.0
var target_kills := 20

func configure_mode(mode_name: String) -> void:
    selected_mode = mode_name
    round_duration = 300.0 if mode_name == "ROOM" else 0.0
    target_kills = 20
