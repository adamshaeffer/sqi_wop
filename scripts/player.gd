extends CharacterBody2D

@onready var ski_right : AnimatedSprite2D = $ski_right
@onready var ski_left  : AnimatedSprite2D = $ski_left
@onready var player_spr: AnimatedSprite2D = $player
@onready var velocity_label: Label = $"../CanvasLayer/Label"

const PIXEL_SCALE := 4.0

# --- Movement ---
var speed := 0.0
var max_speed := 1200.0
var gravity := 1200.0
var friction := 400.0

# --- Ski Control ---
var l_angle := 0.0
var r_angle := 0.0
var turn_speed := 2.8		# radians/sec
var max_angle := 0.6		# ~35 degrees

# --- Alignment tuning ---
var skid_penalty := 900.0
var alignment_boost := 1.15

# --- Terrain ---
var slope := 0.45			# updated externally later

# --- Debug / Feel ---
var downhill_dir := Vector2.DOWN

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	handle_input(delta)
	apply_physics(delta)
	update_visuals()
	velocity.y = 0.0
	move_and_slide()
	
func _physics_process(_delta: float) -> void:
	pass

# Function for other events such as jumping?
func _unhandled_input(_event: InputEvent) -> void:
	pass

func handle_input(delta: float) -> void:
	var left_input  := Input.get_axis("q", "w")
	var right_input := Input.get_axis("o", "p")
	var turn_damp := 1.0 / (1.0 + speed * 0.003)
	
	l_angle += left_input  * turn_speed * turn_damp * delta
	r_angle += right_input * turn_speed * turn_damp * delta
	
	l_angle = clampf(l_angle, -max_angle, max_angle)
	r_angle = clampf(r_angle, -max_angle, max_angle)

func update_visuals() -> void:
	ski_left.rotation = l_angle
	ski_right.rotation = r_angle
	
	rotation = velocity.x * -0.0004
	velocity_label.text = "Speed: " + str(snapped(speed, 0.1)) + "\nVelocity X: " + str(snapped(velocity.x, 0.1)) + "\nSlope: " + str(snapped(slope, 0.01))
	if velocity.x < -30.0:
		player_spr.play("left")
	elif velocity.x > 30.0:
		player_spr.play("right")
	else:
		player_spr.play("default")
	
	get_parent().scroll_speed = speed
	
func apply_physics(delta: float) -> void:
	# Average ski direction
	var avg_angle := (l_angle + r_angle) * 0.5
	var ski_dir := downhill_dir.rotated(avg_angle)
	var misalignment: float = abs(l_angle - r_angle)
	
	speed += gravity * slope * alignment_boost * (1.0 - misalignment) * delta
	# Alignment bonus
	#speed += alignment_boost * (1.0 - misalignment) * delta
	# Skid punishment
	speed -= misalignment * skid_penalty * delta
	# Friction
	speed -= friction * delta
	# Clamp speed
	speed = clamp(speed, 1.0, max_speed)
	# Sideways drift
	velocity.x = ski_dir.x * (speed / PIXEL_SCALE)
	
	# Passive edge stabilization
	var stability: float = clamp(speed / max_speed, 0.0, 1.0)
	l_angle = lerp(l_angle, avg_angle, stability * 0.02)
	r_angle = lerp(r_angle, avg_angle, stability * 0.02)
	
	
