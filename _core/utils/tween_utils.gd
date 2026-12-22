## Utilidades para tweens y animaciones.
class_name TweenUtils

static func punch_scale(node: Node, strength: float = 1.2, duration: float = 0.15) -> void:
	var tween: Tween = node.create_tween()
	tween.tween_property(node, "scale", Vector3.ONE * strength, duration * 0.3)
	tween.tween_property(node, "scale", Vector3.ONE, duration * 0.7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
