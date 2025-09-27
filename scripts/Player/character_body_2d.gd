extends CharacterBody2D

@onready var anim_sprite = $AnimatedSprite2D 
@onready var sword_sprite = $sword/AnimatedSprite2D

@onready var CombatManager = get_parent().get_parent().get_node("CombatManager")

const SPEED = 100.0
const JUMP_VELOCITY = -200.0

var Status = "None"
var Action = "None"
var IFrame = false

var current_animation = "player-idle"

var Health = 3

var OnFloor = false
var direction = 1

var SlashDebounce = false
var SlashCooldown = 0.15

var JumpDebounce = false
var JumpCooldown = 0.2
var JumpAwait = false

var DashDebounce = false
var DashCooldown = 0.5

var SugaDebounce = false
var SugaCooldown = 1

func _ready():
	# This is where 'print' should go
	anim_sprite.animation_finished.connect(_on_animation_finished)
	sword_sprite.animation_finished.connect(_on_animation_finished)
	print("Game loaded!")

func _getDirection() -> bool:
	return sword_sprite.flip_v

func _on_animation_finished() -> void:
	if current_animation == "player-roll":
		animation_swap("player-idle")
		Status = "None"
		IFrame = false
		sword_sprite.visible = true
		await get_tree().create_timer(DashCooldown).timeout
		DashDebounce = false
	if Action == "Slash":
		Action = "None"
		await get_tree().create_timer(SlashCooldown).timeout
		SlashDebounce = false
	if Status == "Hurt":
		Status = "None"
		sword_sprite.visible = true

func animation_swap(animation_name: String) -> void:
	if Status == "None":
		current_animation = animation_name

func _takeDamage():
	Health-=1
	Status = "Hurt"

func _physics_process(delta: float) -> void:

	animation_swap("player-idle")
	direction = Input.get_axis("ui_left", "ui_right")
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	if Input.is_action_pressed("dash") and Status == "None" and is_on_floor() and not DashDebounce:
		DashDebounce = true
		
		animation_swap("player-roll")
		Status = "Dash"
		IFrame = true
		sword_sprite.visible = false
		await get_tree().create_timer(0.15).timeout
		velocity.x = direction * SPEED * 7.5
	
	if Input.is_action_pressed("slash") and Status == "None" and Action == "None" and not SlashDebounce:
		SlashDebounce = true
		Action = "Slash"
		sword_sprite.play("sword-slash")
	
	if Input.is_action_pressed("suga") and Status == "None" and Action == "None" and not SugaDebounce:
		SugaDebounce = true
		CombatManager._suga(self)
		
		await get_tree().create_timer(SugaCooldown).timeout
		SugaDebounce = false

	# Handle jump.
	if Input.is_action_pressed("ui_accept") and Status == "None" and Action == "None" and is_on_floor() and not JumpDebounce:
		JumpDebounce = true
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.

	if direction and Status == "None":
		animation_swap("player-run")
		if direction>0:
			$sword.position.x = 8.0
			sword_sprite.flip_v = false
			anim_sprite.flip_h = false
		else:
			$sword.position.x = -8.0
			sword_sprite.flip_v = true
			anim_sprite.flip_h = true
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	if Status == "Hurt":
		current_animation = "player-hit"
		sword_sprite.visible = false

	if is_on_floor() and JumpDebounce and not JumpAwait:
			JumpAwait = true
			await get_tree().create_timer(JumpCooldown).timeout
			JumpDebounce = false
			JumpAwait = false

	anim_sprite.play(current_animation)
	move_and_slide()
