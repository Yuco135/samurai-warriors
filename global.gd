extends Node

var player_body: CharacterBody2D = null
var player_weapon_equip = true

var player_alive = false
var player_damage_zone: Area2D = null
var player_damage_amount: int

var flying_damage_zone: Area2D = null
var flying_damage_amount: int

var demon_boss_damage_zone: Area2D = null
var demon_boss_damage_amount: int
