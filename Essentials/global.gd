extends Node

signal combo_changed(value: int)
signal combo_lost
var player_combo_num = 0
var combo_token := 0

var player_body: CharacterBody2D = null
var player_weapon_equip = true

var player_alive = true
var player_damage_zone: Area2D = null
var player_damage_amount: int
var player_hitbox_area: Area2D = null
var player_health: int

var flying_damage_zone: Area2D = null
var flying_damage_amount: int

var demon_boss_damage_zone: Area2D = null
var demon_boss_damage_amount: int

var spike_damagge_zone: Area2D = null
var spike_damage_amount: int

@rpc("authority", "call_remote", "reliable")
func add_combo() -> void:
	player_combo_num += 1
	combo_changed.emit(player_combo_num)
	print("Combo", player_combo_num)
	combo_token +=1
	var my_token := combo_token
	await get_tree().create_timer(6.0).timeout
	if my_token == combo_token:
		player_combo_num = 0
		combo_lost.emit()
		print("Lost Combo")
