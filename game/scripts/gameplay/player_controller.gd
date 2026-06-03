extends Character
class_name PlayerController

# Player character driven by the touch input dispatched from main.gd.
# input_dir is set externally each frame (-1..+1 from joystick).
# Owned by gameplay-engineer.

var input_dir: float = 0.0

func _physics_process(delta: float) -> void:
	move_intent = input_dir
	super(delta)
