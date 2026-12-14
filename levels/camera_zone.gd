# camera_zone.gd
extends Area2D
class_name CameraZone

@export var transition_time := 0.4

@onready var shape_node: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	add_to_group("camera_zones")
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var cam: GameCamera = get_tree().get_first_node_in_group("game_camera")
		cam.set_zone(get_rect(), transition_time)

func get_rect() -> Rect2:
	var size: Vector2 = (shape_node.shape as RectangleShape2D).size
	return Rect2(shape_node.global_position - size / 2.0, size)
