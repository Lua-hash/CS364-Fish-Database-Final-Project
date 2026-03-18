extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	print("SubLocal: " + str(self.position) )
	print("SubGlobal: " + str(self.global_position) )
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		global_position.x += direction
