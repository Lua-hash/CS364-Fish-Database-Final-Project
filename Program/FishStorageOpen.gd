extends Control

@export var TweenCurve: Curve
@export var Speed: float
var Tweening: bool = false
var TweenPoint: float = 0
var Displaying = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Tweening:
		TweenPoint += (delta * Speed)
		self.rotation_degrees = TweenCurve.sample(TweenPoint) * 0.2
	if TweenPoint >= 6.0:
		TweenPoint = 0
		Tweening = false


func _on_open_fish_storage_button_pressed() -> void:
	if not Displaying:
		self.visible = true
		Tweening = true
		Displaying = true


func _on_back_button_pressed() -> void:
	self.visible = false
	Displaying = false
