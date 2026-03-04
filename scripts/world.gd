extends Node2D

@export var scroll_speed := 0.0

@export var tree_scene: PackedScene = preload("res://scenes/tree.tscn")
@export var spawn_ahead := 600.0
@export var despawn_behind := 200.0

@export var spawn_width := 400.0
@export var tree_spacing := 40.0

var next_spawn_y := 0.0

func _process(delta: float) -> void:
	position.y += scroll_speed * delta
	
	while next_spawn_y > -spawn_ahead:
		spawn_tree_row(next_spawn_y)
		next_spawn_y -= tree_spacing
	
	for tree in $tree_container.get_children():
		if tree.global_position.y > despawn_behind:
			tree.queue_free()

func spawn_tree_row(y_pos: float) -> void:
	if randf() < 0.6:
		return # empty row
	
	var tree_count = randi_range(1, 3)
	for i in tree_count:
		var tree = tree_scene.instantiate()
		var x = randf_range(-spawn_width, spawn_width)
		tree.position = Vector2(x, y_pos)

		var tree_sprite = tree.get_child(1)
		var sprite_type = randi_range(0, 4)
		tree_sprite.set_frame(sprite_type)
		
		$tree_container.add_child(tree)
