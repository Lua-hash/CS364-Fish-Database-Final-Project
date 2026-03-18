extends Node2D

@export var Visual: AnimatedSprite2D
@export var Camera: Camera2D
@export var YSpeed: float
var UpDown: int = 1
var LeftRight = ( (randi_range(0,1) * 2) - 1)
var GoingTime: float = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.global_position = Camera.global_position + Vector2( (600 * LeftRight), randf_range(-300, 300))
	Visual.play()
	if LeftRight < 0:
		Visual.flip_h = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	global_position += Vector2(-LeftRight, 0)
	if GoingTime >= 2.5:
		GoingTime = -0.5
		UpDown = ( (randi_range(0,1) * 2) - 1)
	elif GoingTime >= 2.0:
		global_position.y += YSpeed * UpDown * (2.5 - GoingTime)
		GoingTime += delta
	elif GoingTime < 0.0:
		global_position.y += YSpeed * UpDown * (0.0 + GoingTime)
		GoingTime += delta
	else:
		global_position.y += YSpeed * UpDown
		GoingTime += delta
