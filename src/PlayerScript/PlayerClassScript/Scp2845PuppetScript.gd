extends SkinnablePuppetScript
## SCP-2845 puppet script
## Created by Yni, licensed under dual license: for SCP content - GPL 3, for non-SCP - MIT License
class_name Scp2845PuppetScript

enum Scp2845State {DORMANT, ACTIVATED, SCP2845J}

enum Scp2845Outfit {SCP2845, ELK, DOE}

@export_file("*.tscn") var scp_2845_j_model: String = ""

@export_file("*.tscn") var scp_2845_j_doe_model: String = ""

@export var always_spawn_seeds: Dictionary[String, Scp2845Outfit] = {}

var deer_god_state: Scp2845State = Scp2845State.DORMANT

var counter: float = 72.0
var custom_deer: bool = false

# Called when the node enters the scene tree for the first time.
func on_spawned() -> void:
	if always_spawn_seeds.has(get_tree().root.get_node("Game").player_name):
		custom_deer = true
		match always_spawn_seeds[get_tree().root.get_node("Game").player_name]:
			Scp2845Outfit.SCP2845:
				if get_tree().get_node_count_in_group("Scp2845JSpawn") > 0:
					get_parent().get_parent().global_position = get_tree().get_nodes_in_group("Scp2845JSpawn")[rng.randi_range(0, get_tree().get_node_count_in_group("Scp2845JSpawn") - 1)].global_position
					get_parent().get_parent().wandering_system = MovableNpc.WanderingSystem.GENERIC_WANDER
				get_tree().root.get_node("Game/StaticPlayer").apply_overlay("FeyWorld", 1.0)
			Scp2845Outfit.ELK:
				spawn_scp_2845_j()
			Scp2845Outfit.DOE:
				spawn_scp_2845_j(true)
		Console.print_info("The "+ get_tree().root.get_node("Game").player_name + "'s deer have entered the facility!", true)
		return
	elif !get_tree().root.get_node("Game").map_seed_name.containsn("deergod"):
		var fate: int = rng.randi_range(0, 31)
		if fate > 24:
			spawn_scp_2845_j()
		elif fate > 2:
			get_parent().get_parent().queue_free()
			return
	if deer_god_state != Scp2845State.SCP2845J:
		get_tree().root.get_node("Game/StaticPlayer").apply_overlay("FeyWorld", 1.0)
		Console.print_info("THE DEER GOD CAME TO THIS FACILITY!", true)
	else:
		Console.print_info("THE DEER GOD CAME TO THIS FACILITY?", true)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	match state:
		States.IDLE:
			set_state("Idle")
		States.WALKING, States.RUNNING:
			set_state("Walk")
	
	if deer_god_state == Scp2845State.ACTIVATED && is_equal_approx($Timer.time_left - 18.0, counter):
		var players = get_tree().get_nodes_in_group("Players")
		var random_human: Node3D = players[rng.randi_range(0, players.size() - 1)] if rng.randi_range(0, 1) == 1 else get_tree().root.get_node("Game").protagonist
		get_parent().get_parent().global_position = random_human.global_position + random_human.global_transform.basis.z * 2
		get_parent().get_parent().follow_target = random_human.get_path()
		counter -= 18.0

func set_state(anim: String):
	if puppet_node.get_node("AnimationPlayer").current_animation != anim:
		puppet_node.get_node("AnimationPlayer").play(anim)

## Spawns SCP-2845-J instance
func spawn_scp_2845_j(doe: bool = false):
	deer_god_state = Scp2845State.SCP2845J
	puppet_node.queue_free()
	var prefab: Node3D
	if doe:
		prefab = load(scp_2845_j_doe_model).instantiate()
	else:
		prefab = load(scp_2845_j_model).instantiate()
	prefab.scale = Vector3(1.5, 1.5, 1.5)
	add_child(prefab)
	puppet_node = prefab
	if get_tree().get_node_count_in_group("Scp2845JSpawn") > 0:
		get_parent().get_parent().global_position = get_tree().get_nodes_in_group("Scp2845JSpawn")[rng.randi_range(0, get_tree().get_node_count_in_group("Scp2845JSpawn") - 1)].global_position
		get_parent().get_parent().follow_target = get_tree().root.get_node("Game").protagonist.get_path()

func special_action():
	if custom_deer && deer_god_state == Scp2845State.DORMANT:
		activate()

func activate():
	$Timer.start()
	deer_god_state = Scp2845State.ACTIVATED
	get_parent().get_parent().wandering_system = MovableNpc.WanderingSystem.NONE


func _on_timer_timeout() -> void:
	get_tree().root.get_node("Game").finish_game(true, "GAME_END_XK_SCP_2845")
