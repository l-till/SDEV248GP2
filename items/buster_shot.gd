# buster_shot.gd
extends Area2D

# variables
var speed = 400
@export var normal_damage = 1
@export var charged_damage = 3
@export var lifetime = 2.0
var direction := 1
var charged = false

# ready
func _ready() -> void:
	if charged:
		$AnimatedSprite2D.play("charged_shot")
	else:
		$AnimatedSprite2D.play("normal_shot")
	add_to_group("player_shots")
	body_entered.connect(_on_hit)
	area_entered.connect(_on_hit)
	$AnimatedSprite2D.flip_h = direction < 0
	await get_tree().create_timer(lifetime).timeout

# physics / direction
func _physics_process(delta: float) -> void:
	position.x += speed * direction * delta

# damage / queue free
func _on_hit(target: Node) -> void:
	if target.has_method("take_damage"):
		if charged == true:
			target.take_damage(charged_damage)
		elif charged == false:
			target.take_damage(normal_damage)
	queue_free()
