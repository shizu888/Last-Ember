class_name GroundFireWave
extends Area2D

var direction: float = 1.0
var speed: float = 190.0
var damage: int = 20
var lifetime: float = 2.4
var min_x: float = 0.0
var max_x: float = 5200.0

var _elapsed: float = 0.0
var _hit_player: bool = false
var _sprite: AnimatedSprite2D = null
var _light: PointLight2D = null


func _ready() -> void:
	add_to_group("hazards")
	collision_layer = 16
	collision_mask = 32
	monitoring = true
	monitorable = false
	z_index = 9

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	# Low height (20px) so player's single jump (~50px peak) clears it cleanly
	rect.size = Vector2(30.0, 20.0)
	shape.shape = rect
	shape.position = Vector2(0.0, -10.0)
	add_child(shape)

	_build_visual()
	area_entered.connect(_on_area_entered)


func _build_visual() -> void:
	var sf := VfxSpawner._get_strip_frames("vfx_fire_wave.png", 8, 16.0, true)
	if sf != null:
		_sprite = AnimatedSprite2D.new()
		_sprite.sprite_frames = sf
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var add_mat := CanvasItemMaterial.new()
		add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_sprite.material = add_mat
		_sprite.scale = Vector2(0.58, 0.52)
		_sprite.flip_h = direction < 0.0
		_sprite.position = Vector2(0.0, -16.0)
		add_child(_sprite)
		_sprite.play(&"play")

	_light = PointLight2D.new()
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(1.0, 0.55, 0.16, 1.0), Color(0.9, 0.22, 0.04, 0.0)])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 64
	tex.height = 64
	_light.texture = tex
	_light.energy = 0.85
	_light.texture_scale = 1.4
	_light.position = Vector2(0.0, -12.0)
	add_child(_light)


func _physics_process(delta: float) -> void:
	_elapsed += delta
	global_position.x += direction * speed * delta
	if _sprite != null:
		_sprite.flip_h = direction < 0.0
	if _light != null:
		_light.energy = 0.78 + 0.18 * sin(_elapsed * 24.0)
	if _elapsed >= lifetime or global_position.x < min_x or global_position.x > max_x:
		queue_free()
		return


func _on_area_entered(area: Area2D) -> void:
	if _hit_player:
		return
	if area is Hurtbox:
		var hurtbox := area as Hurtbox
		if hurtbox.owner_actor != null and hurtbox.owner_actor.is_in_group("player"):
			var data := AttackData.new()
			data.attacker = self
			data.attack_name = "ground_fire_wave"
			data.direction = direction
			data.damage = damage
			data.knockback = Vector2(115.0 * direction, -60.0)
			data.telegraph = AttackData.TelegraphType.NONE
			if hurtbox.receive_hit(data):
				_hit_player = true
				VfxSpawner.spawn_hit_sparks(get_parent(), global_position + Vector2(0.0, -12.0), direction, true, false)
