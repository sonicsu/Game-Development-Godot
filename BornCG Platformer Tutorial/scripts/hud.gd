extends CanvasLayer

@onready var coins_label: Label = $CoinsLabel

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	update_score(0)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func update_score(value: int) -> void:
	coins_label.text = str(value)
