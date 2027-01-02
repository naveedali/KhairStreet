extends CanvasLayer
## Sky behind the street. Clouds drift slowly whatever the hero is doing.

const DRIFT := 5.0


func _process(delta: float) -> void:
	var width := get_viewport().get_visible_rect().size.x
	for cloud: Node2D in $Clouds.get_children():
		cloud.position.x += DRIFT * delta
		if cloud.position.x > width + 80.0:
			cloud.position.x = -80.0
