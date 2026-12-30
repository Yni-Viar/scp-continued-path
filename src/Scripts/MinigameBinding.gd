extends InteractableStatic

var active: bool = false:
	set(val):
		if val:
			if get_node_or_null("Camera3D") != null && node_quad != null && \
			   node_viewport != null:
				get_node("Camera3D").rotation_degrees.y = 0.0
				get_node("Camera3D").current = true
				node_quad.show()
				node_viewport.process_mode = Node.PROCESS_MODE_PAUSABLE
				node_viewport.render_target_clear_mode = SubViewport.CLEAR_MODE_ONCE
				node_quad.material_override.albedo_texture = get_node("SubViewport").get_texture()
				if get_tree().root.get_node("Game").protagonist != null:
					get_tree().root.get_node("Game").protagonist.movement_freeze = true
					get_tree().root.get_node("Game/UI").hide()
		active = val

## Used for checking if the mouse is inside the Area3D.
var is_mouse_inside: bool = false

## The last processed input touch/mouse event. Used to calculate relative movement.
var last_event_pos2D: Vector2 = Vector2()

## The time of the last event in seconds since engine start.
var last_event_time: float = -1.0

@onready var node_viewport: SubViewport = $SubViewport
@onready var node_quad: MeshInstance3D = $CSGBakedMeshInstance3D/MeshInstance3D
@onready var node_area: Area3D = $Area3D

var movable_npc_player: Node3D

var health_check_timer: float = 2.0

func interact(player: Node3D):
	if movable_npc_player is MovableNpc:
		for i in range(movable_npc_player.current_health.size()):
			if movable_npc_player.current_health[i] / movable_npc_player.health[i] < 0.375:
				return
	active = true
	movable_npc_player = player

func _unhandled_input(event: InputEvent) -> void:
	if active:
		if event is InputEventMouseMotion:
			get_node("Camera3D").rotate_y(-event.relative.x * 0.05 * 0.05)
			return
		# Check if the event is a non-mouse/non-touch event
		for mouse_event in [InputEventMouseButton, InputEventScreenDrag, InputEventScreenTouch]:
			if is_instance_of(input_event, mouse_event):
				# If the event is a mouse/touch event, then we can ignore it here, because it will be
				# handled via Physics Picking.
				return
		node_viewport.push_input(event)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if active:
		if health_check_timer < 0.0:
			if movable_npc_player is MovableNpc:
				for i in range(movable_npc_player.current_health.size()):
					if movable_npc_player.current_health[i] / movable_npc_player.health[i] < 0.375:
						deactivate()
					health_check_timer = 2.0
		health_check_timer -= delta
		if abs(get_node("Camera3D").rotation_degrees.y) > 85.0:
			deactivate()

func deactivate() -> void:
	active = false
	get_node("Camera3D").current = false
	node_viewport.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	node_viewport.process_mode = Node.PROCESS_MODE_DISABLED
	node_quad.hide()
	if get_tree().root.get_node("Game").protagonist != null:
		get_tree().root.get_node("Game").protagonist.movement_freeze = false
		get_tree().root.get_node("Game/UI").show()

## CODE BELOW USED FROM GODOT DEMO
## https://github.com/godotengine/godot-demo-projects/blob/master/viewport/gui_in_3d/gui_3d.gd

func _on_area_3d_input_event(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
	# Get mesh size to detect edges and make conversions. This code only supports PlaneMesh and QuadMesh.
	var quad_mesh_size: Vector2 = node_quad.mesh.size

	# Event position in Area3D in world coordinate space.
	var event_pos3D := event_position

	# Current time in seconds since engine start.
	var now := Time.get_ticks_msec() / 1000.0

	# Convert position to a coordinate space relative to the Area3D node.
	# NOTE: `affine_inverse()` accounts for the Area3D node's scale, rotation, and position in the scene!
	event_pos3D = node_quad.global_transform.affine_inverse() * event_pos3D

	# TODO: Adapt to bilboard mode or avoid completely.

	var event_pos2D := Vector2()

	if is_mouse_inside:
		# Convert the relative event position from 3D to 2D.
		event_pos2D = Vector2(event_pos3D.x, -event_pos3D.y)

		# Right now the event position's range is the following: (-quad_size/2) -> (quad_size/2)
		# We need to convert it into the following range: -0.5 -> 0.5
		event_pos2D.x = event_pos2D.x / quad_mesh_size.x
		event_pos2D.y = event_pos2D.y / quad_mesh_size.y
		# Then we need to convert it into the following range: 0 -> 1
		event_pos2D.x += 0.5
		event_pos2D.y += 0.5

		# Finally, we convert the position to the following range: 0 -> viewport.size
		event_pos2D.x *= node_viewport.size.x
		event_pos2D.y *= node_viewport.size.y
		# We need to do these conversions so the event's position is in the viewport's coordinate system.

	elif last_event_pos2D != null:
		# Fall back to the last known event position.
		event_pos2D = last_event_pos2D

	# Set the event's position and global position.
	event.position = event_pos2D
	if event is InputEventMouse:
		event.global_position = event_pos2D

	# Calculate the relative event distance.
	if event is InputEventMouseMotion or event is InputEventScreenDrag:
		# If there is not a stored previous position, then we'll assume there is no relative motion.
		if last_event_pos2D == null:
			event.relative = Vector2(0, 0)
		# If there is a stored previous position, then we'll calculate the relative position by subtracting
		# the previous position from the new position. This will give us the distance the event traveled from prev_pos.
		else:
			event.relative = event_pos2D - last_event_pos2D
			event.velocity = event.relative / (now - last_event_time)

	# Update last_event_pos2D with the position we just calculated.
	last_event_pos2D = event_pos2D

	# Update last_event_time to current time.
	last_event_time = now

	# Finally, send the processed input event to the viewport.
	node_viewport.push_input(event)


func _on_area_3d_mouse_entered() -> void:
	is_mouse_inside = true
	# Notify the viewport that the mouse is now hovering it.
	node_viewport.notification(NOTIFICATION_VP_MOUSE_ENTER)


func _on_area_3d_mouse_exited() -> void:
	# Notify the viewport that the mouse is no longer hovering it.
	node_viewport.notification(NOTIFICATION_VP_MOUSE_EXIT)
	is_mouse_inside = false


func _on_settings_completed() -> void:
	var npc: MovableNpc = load("res://PlayerScript/NPCBase.tscn").instantiate()
	npc.puppet_class = load("res://PlayerScript/PlayerClassResources/RRHEasterEgg.tres")
	npc.position = get_parent().get_node("RRH").global_position
	get_tree().root.get_node("Game/NPCs").add_child(npc)
