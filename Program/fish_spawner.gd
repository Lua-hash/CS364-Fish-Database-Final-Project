extends Node2D

@export var Fish: PackedScene
@export var Camera: Camera2D
@export var FishType = 0


func _on_timer_timeout() -> void:
	createFish()


func createFish():
	var NewFish = Fish.instantiate()
	NewFish.Camera = Camera
	self.add_child(NewFish)
