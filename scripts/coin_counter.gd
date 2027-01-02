extends PanelContainer
## Shows how many coins the child has.


func _ready() -> void:
	Game.coins_changed.connect(_show)
	_show(Game.coins)


func _show(coins: int) -> void:
	%Amount.text = str(coins)
