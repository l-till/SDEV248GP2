# player.gd
extends CharacterBody2D
class_name Player


# enums
enum PlayerState {IDLE, RUN, JUMP, DASH, ATTACK, DEAD}


# constants
const HITBOX_POSITIONS := {
	"right": {"pos": Vector2(13, -11),   "rot": 90},
	"down":  {"pos": Vector2(0, 2),   "rot": 0},
	"left":  {"pos": Vector2(-13, -11),  "rot": 90},
	"up":    {"pos": Vector2(0, -22),  "rot": 0},
}


# debug system variables
@export var enable_debug_cheats: bool = true
@export var debug_fly_speed: float = 300.0
var debug_invincible: bool = false
var debug_fly: bool = false


# variables
@export var gravity: float = 750.0
@export var run_speed: float = 150
@export var jump_velocity: float = -300
@export var max_jumps: int = 2
@export var double_jump_factor: float = 1.5
@export var wall_jump_speed_x: float = 250.0
@export var wall_jump_speed_y: float = -300.0
@export var wall_coyote_time: float = 0.15
@export var pogo_bounce_velocity := 350.0
@export var knockback_strength := 120.0
@export var knockback_decay := 500.0
@export var attack_duration: float = 0.25

var moveable = true
var last_direction: int = 1
var player_state = PlayerState.IDLE
var jump_count: int = 0
var invincible: bool = false
var wall_coyote_timer: float = 0.0
var last_wall_direction: int = 0
var knockback := Vector2.ZERO
var is_attacking = false
var attack_direction := "right"
var hit_this_swing: Array = []
var enemy_attack_cooldown = true

@onready var hit_pivot: Node2D = $HitPivot
@onready var sword_hitbox: Area2D = $HitPivot/SwordHitbox


##############################################
# debug system
##############################################

func _unhandled_input(event):
	if not enable_debug_cheats:
		return
	# toggle invincibility
	if event.is_action_pressed("debug_toggle_invincible") and not event.is_echo():
		debug_invincible = !debug_invincible
		print("Debug Invincibility: ", debug_invincible)
	# toggle fly / noclip
	if event.is_action_pressed("debug_toggle_fly") and not event.is_echo():
		debug_fly = !debug_fly
		# disable or restore player collision
		$CollisionShape2D.set_deferred("disabled", debug_fly)
		velocity = Vector2.ZERO
		print("Debug Fly: ", debug_fly)
		# restore a normal movement state
		if not debug_fly and player_state != PlayerState.DEAD:
			if is_on_floor():
				change_state(PlayerState.IDLE)
			else:
				change_state(PlayerState.JUMP)


##############################################
# ready, health, spawn
##############################################

func _ready():
	GameState.on_trigger_player_spawn.connect(_on_spawn)
	change_state(PlayerState.IDLE)
	sword_hitbox.monitoring = false


# gets the players lives
func get_lives() -> int:
	return GameState.lives


#
func set_lives():
	if GameState.live <= 0:
		change_state(PlayerState.DEAD)


func _on_spawn(position: Vector2, direction: String):
	global_position = position
	last_direction = -1 if direction == "left" else 1
	$AnimatedSprite2D.play("idle_left" if last_direction < 0 else "idle_right")
	$AnimatedSprite2D.stop()


##############################################
# player state and physics
##############################################

# handles character state
func change_state(new_state):
	player_state = new_state
	
	match player_state:
		PlayerState.IDLE:
			if not is_attacking:
				$AnimatedSprite2D.play("idle_left" if last_direction < 0 else "idle_right")
		PlayerState.RUN:
			if not is_attacking:
				$AnimatedSprite2D.play("run_left" if last_direction < 0 else "run_right")
		PlayerState.JUMP:
			if not is_attacking:
				$AnimatedSprite2D.play("jump_up")
			jump_count += 1
		PlayerState.DASH:
			pass
		PlayerState.DEAD:
			velocity = Vector2.ZERO
			is_attacking = false
			sword_hitbox.set_deferred("monitoring", false)


func _physics_process(delta):
	if player_state == PlayerState.DEAD:
		return
	
	# DEBUG FLY / NOCLIP
	if debug_fly:
		var fly_input = Input.get_vector("left", "right", "up", "down")
		velocity = fly_input * debug_fly_speed
		move_and_slide()
		return
	
	velocity.y += gravity * delta
	update_wall_state(delta)
	get_input()
	move_and_slide()
	
	# collision with danger layer
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		if collision.get_collider().is_in_group("danger"):
			die()
			return
	
	# landing
	if player_state == PlayerState.JUMP and is_on_floor():
		if velocity.x != 0:
			change_state(PlayerState.RUN)
		else:
			change_state(PlayerState.IDLE)
		$Dust.emitting = true
		jump_count = 0
	
	# falling animation
	if player_state == PlayerState.JUMP and velocity.y > 0 and not is_attacking:
		if $AnimatedSprite2D.animation != "jump_down":
			$AnimatedSprite2D.play("jump_down")

	# update animations
	play_anim()


#
func get_input():
	if player_state == PlayerState.DEAD:
		return
	
	var right = Input.is_action_pressed("right")
	var left = Input.is_action_pressed("left")
	var jump = Input.is_action_just_pressed("jump")
	
	velocity.x = 0
	
	if moveable:
		if right:
			velocity.x += run_speed
			$AnimatedSprite2D.flip_h = false
			$Sprite2D.position.x = 20
			$Dust.position = Vector2(-8, -10)
		if left:
			velocity.x -= run_speed
			$AnimatedSprite2D.flip_h = true
			$Sprite2D.position.x = -20
			$Dust.position = Vector2(8, -10)
	
	if jump and moveable:
		if wall_jump():
			pass
		
		elif is_on_floor():
			change_state(PlayerState.JUMP)
			$JumpSound.play()
			velocity.y = jump_velocity
		
		elif player_state == PlayerState.JUMP and jump_count < max_jumps and jump_count > 0:
			if not is_attacking:
				$AnimatedSprite2D.play("jump_up")
			$Dust.emitting = true
			velocity.y = jump_velocity / double_jump_factor
			jump_count += 1
	
	# IDLE transitions to RUN when moving
	if player_state == PlayerState.IDLE and velocity.x != 0:
		change_state(PlayerState.RUN)
	
	# RUN transitions to IDLE when standing still
	if player_state == PlayerState.RUN and velocity.x == 0:
		change_state(PlayerState.IDLE)
	
	# transition to JUMP when in the air
	if player_state in [PlayerState.IDLE, PlayerState.RUN] and !is_on_floor():
		change_state(PlayerState.JUMP)

# attack
	if Input.is_action_just_pressed("attack") and not is_attacking:
		attack()


##############################################
# directional attacks and pogo
##############################################

# determines attack direction
func get_attack_direction() -> String:
	if Input.is_action_pressed("up"):
		return "up"
	
	if Input.is_action_pressed("down"):
		if not is_on_floor():
			return "down"
		else:
			return ""
	
	return "left" if last_direction < 0 else "right"


# performs attack
func attack():
	if is_attacking:
		return
	
	attack_direction = get_attack_direction()
	if attack_direction == "":
		return
	
	is_attacking = true
	hit_this_swing.clear()
	var box = HITBOX_POSITIONS[attack_direction]
	sword_hitbox.position = box["pos"]
	sword_hitbox.rotation_degrees = box["rot"]
	sword_hitbox.set_deferred("monitoring", true)
	
	$AnimatedSprite2D.play("attack_" + attack_direction)
	await get_tree().create_timer(attack_duration).timeout
	if not is_attacking:
		return
	sword_hitbox.set_deferred("monitoring", false)
	is_attacking = false


# detects enemies hit by sword
func _on_sword_hit(body):
	if body == self or body in hit_this_swing:
		return
	
	if body.has_method("take_damage"):
		hit_this_swing.append(body)
		body.take_damage(1, global_position)
	
		# downward attack pogo
		if attack_direction == "down":
			velocity.y = -pogo_bounce_velocity


# controls player animations
func play_anim():
	# attack animation takes priority
	if is_attacking:
		return
	
	# airborne
	if player_state == PlayerState.JUMP:
		if velocity.y < 0:
			if $AnimatedSprite2D.animation != "jump_up":
				$AnimatedSprite2D.play("jump_up")
		else:
			if $AnimatedSprite2D.animation != "jump_down":
				$AnimatedSprite2D.play("jump_down")
	
	# running
	elif player_state == PlayerState.RUN:
		if last_direction < 0:
			if $AnimatedSprite2D.animation != "run_left":
				$AnimatedSprite2D.play("run_left")
		else:
			if $AnimatedSprite2D.animation != "run_right":
				$AnimatedSprite2D.play("run_right")
	
	# idle
	elif player_state == PlayerState.IDLE:
		if last_direction < 0:
			if $AnimatedSprite2D.animation != "idle_left":
				$AnimatedSprite2D.play("idle_left")
		else:
			if $AnimatedSprite2D.animation != "idle_right":
				$AnimatedSprite2D.play("idle_right")


##############################################
# wall jump
##############################################

func wall_jump() -> bool:
	# touching a wall
	if is_on_wall():
		last_wall_direction = sign(get_wall_normal().x)
		velocity.x = wall_jump_speed_x * last_wall_direction
		velocity.y = wall_jump_speed_y
		wall_coyote_timer = 0.0
		change_state(PlayerState.JUMP)
		$JumpSound.play()
		return true
	
	# just left wall
	if wall_coyote_timer > 0.0 and last_wall_direction != 0 and not is_on_floor():
		velocity.x = wall_jump_speed_x * last_wall_direction
		velocity.y = wall_jump_speed_y
		wall_coyote_timer = 0.0
		change_state(PlayerState.JUMP)
		$JumpSound.play()
		return true
	return false


# tracks wall contact and coyote time
func update_wall_state(delta):
	if is_on_wall():
		last_wall_direction = sign(get_wall_normal().x)
		wall_coyote_timer = wall_coyote_time
	else:
		wall_coyote_timer -= delta
		wall_coyote_timer = max(wall_coyote_timer, 0.0)


##############################################
# reset
##############################################

func reset(pos):
	position = pos
	velocity = Vector2.ZERO
	jump_count = 0
	wall_coyote_timer = 0.0
	last_wall_direction = 0
	invincible = false
	is_attacking = false
	hit_this_swing.clear()
	debug_fly = false
	$CollisionShape2D.set_deferred("disabled", false)
	sword_hitbox.set_deferred("monitoring", false)
	$AnimatedSprite2D.show()
	$AnimatedSprite2D.flip_h = false
	show()
	change_state(PlayerState.IDLE)


##############################################
# player hurt and die
##############################################

# player hurt
func hurt(hurt_amount: int):
	if invincible or debug_invincible or player_state == PlayerState.DEAD:
		return
	
	invincible = true
	GameState.health -= hurt_amount
	is_attacking = false
	sword_hitbox.set_deferred("monitoring", false)
	if GameState.health <= 0:
		die()
		return
	
	# knockback
	var knockback_direction = -1 if not $AnimatedSprite2D.flip_h else 1
	velocity.x = 100 * knockback_direction
	velocity.y = -200
	await get_tree().create_timer(0.5).timeout
	
	if player_state != PlayerState.DEAD:
		velocity.x = 0
		if is_on_floor():
			change_state(PlayerState.IDLE)
		else:
			change_state(PlayerState.JUMP)
	
	# remaining invincibility time
	await get_tree().create_timer(0.5).timeout
	if player_state != PlayerState.DEAD:
		invincible = false


# player dies
func die():
	if player_state == PlayerState.DEAD:
		return
	change_state(PlayerState.DEAD)
