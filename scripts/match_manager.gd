extends Node

var team_scores := [0, 0]
var remaining_time := 300.0
var match_over := false
var score_label: Label
var status_label: Label

func _ready() -> void:
    add_to_group("match_manager")
    remaining_time = MatchState.round_duration if MatchState.round_duration > 0.0 else 99999.0
    _build_match_hud()

func _process(delta: float) -> void:
    if match_over:
        return
    if remaining_time < 90000.0:
        remaining_time = maxf(0.0, remaining_time - delta)
        if remaining_time <= 0.0:
            _finish_match()
    _refresh_hud()

func register_kill(scoring_team: int, victim: Node) -> void:
    if match_over:
        return
    if scoring_team < 0 or scoring_team > 1:
        return
    team_scores[scoring_team] += 1
    if scoring_team == 0:
        MatchState.award_kill_reward()
    if MatchState.selected_mode == "GUNS GAME" and scoring_team == 0:
        var player := get_tree().get_first_node_in_group("player")
        if player != null and player.has_method("advance_gun_game"):
            player.advance_gun_game()
    if MatchState.selected_mode != "GUNS GAME" and team_scores[scoring_team] >= MatchState.target_kills:
        _finish_match()
    _refresh_hud()

func _finish_match() -> void:
    if match_over:
        return
    match_over = true
    var result := "DRAW"
    if team_scores[0] > team_scores[1]:
        result = "BLUE TEAM WINS"
    elif team_scores[1] > team_scores[0]:
        result = "RED TEAM WINS"
    if status_label != null:
        status_label.text = result + "  |  " + str(team_scores[0]) + " - " + str(team_scores[1])
    if score_label != null:
        score_label.text = "MATCH COMPLETE"
    for bot in get_tree().get_nodes_in_group("combatants"):
        if bot != null and bot.has_method("set_physics_process"):
            bot.set_physics_process(false)

func _build_match_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    score_label = Label.new()
    score_label.position = Vector2(18, 16)
    score_label.add_theme_font_size_override("font_size", 20)
    layer.add_child(score_label)
    status_label = Label.new()
    status_label.position = Vector2(18, 48)
    status_label.add_theme_font_size_override("font_size", 18)
    layer.add_child(status_label)
    var menu := Button.new()
    menu.text = "MENU"
    menu.anchor_left = 0.86
    menu.anchor_right = 0.98
    menu.anchor_top = 0.02
    menu.anchor_bottom = 0.10
    menu.pressed.connect(_return_to_menu)
    layer.add_child(menu)
    _refresh_hud()

func _refresh_hud() -> void:
    if score_label == null:
        return
    var clock := ""
    if remaining_time < 90000.0:
        clock = "  |  %02d:%02d" % [int(remaining_time) / 60, int(remaining_time) % 60]
    score_label.text = "BLUE  %d  -  %d  RED%s" % [team_scores[0], team_scores[1], clock]
    status_label.text = MatchState.selected_mode + "  |  " + MatchState.bot_difficulty

func _return_to_menu() -> void:
    get_tree().paused = false
    get_tree().change_scene_to_file("res://scenes/character_select.tscn")

func finish_gun_game() -> void:
    if match_over:
        return
    team_scores[0] = maxi(team_scores[0], MatchState.target_kills)
    _finish_match()
