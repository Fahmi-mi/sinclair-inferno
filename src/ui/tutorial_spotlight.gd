@tool
class_name TutorialSpotlight
extends ColorRect

const SPOTLIGHT_SHADER: Shader = preload("res://assets/shaders/tutorial_spotlight.gdshader")

static var _claimed_materials: Dictionary = {}

## Drag a Marker2D, Node2D, or Control here to position the spotlight hole visually in the editor.
@export var target_node: CanvasItem:
	set(value):
		target_node = value
		_update_shader()

## Optional pixel offset from the target node's position.
@export var offset: Vector2 = Vector2.ZERO:
	set(value):
		offset = value
		_update_shader()

@export_enum("Circle", "Rounded Rect") var shape: int = 0:
	set(value):
		shape = value
		_update_shader()

@export_range(0.0, 2000.0, 1.0) var hole_radius: float = 120.0:
	set(value):
		hole_radius = value
		_update_shader()

@export var hole_size: Vector2 = Vector2(260.0, 180.0):
	set(value):
		hole_size = value
		_update_shader()

@export_range(0.0, 500.0, 1.0) var corner_radius: float = 24.0:
	set(value):
		corner_radius = value
		_update_shader()

@export_range(0.0, 300.0, 1.0) var feather: float = 32.0:
	set(value):
		feather = value
		_update_shader()

## When true and target_node is a Control in Rounded Rect mode, automatically matches its size.
@export var match_control_size: bool = false:
	set(value):
		match_control_size = value
		_update_shader()

@export var size_padding: Vector2 = Vector2(24.0, 24.0):
	set(value):
		size_padding = value
		_update_shader()


func _enter_tree() -> void:
	_ensure_unique_material()


func _exit_tree() -> void:
	if material is ShaderMaterial:
		var mat_id := material.get_instance_id()
		if _claimed_materials.get(mat_id, 0) == get_instance_id():
			_claimed_materials.erase(mat_id)


func _ready() -> void:
	_ensure_unique_material()
	_update_shader()


func _process(_delta: float) -> void:
	_update_shader()


func _ensure_unique_material() -> void:
	if not (material is ShaderMaterial):
		var new_mat := ShaderMaterial.new()
		new_mat.shader = SPOTLIGHT_SHADER
		material = new_mat
	else:
		var mat_id := material.get_instance_id()
		var owner_id: int = _claimed_materials.get(mat_id, 0)
		if owner_id != 0 and owner_id != get_instance_id():
			var owner_obj := instance_from_id(owner_id)
			if is_instance_valid(owner_obj) and owner_obj is TutorialSpotlight and owner_obj.material == material:
				material = material.duplicate()
		if (material as ShaderMaterial).shader == null:
			(material as ShaderMaterial).shader = SPOTLIGHT_SHADER

	_claimed_materials[material.get_instance_id()] = get_instance_id()


func _update_shader() -> void:
	if not is_inside_tree():
		return
	if not (material is ShaderMaterial) or _claimed_materials.get(material.get_instance_id(), 0) != get_instance_id():
		_ensure_unique_material()

	var sm := material as ShaderMaterial
	var center := _get_target_local_center()
	var effective_size := hole_size

	if match_control_size and is_instance_valid(target_node) and target_node is Control:
		effective_size = (target_node as Control).size + size_padding

	sm.set_shader_parameter("rect_size", size)
	sm.set_shader_parameter("hole_center", center)
	sm.set_shader_parameter("shape", shape)
	sm.set_shader_parameter("hole_radius", hole_radius)
	sm.set_shader_parameter("hole_size", effective_size)
	sm.set_shader_parameter("corner_radius", corner_radius)
	sm.set_shader_parameter("feather", feather)


func _get_target_local_center() -> Vector2:
	if not is_instance_valid(target_node) or not target_node.is_inside_tree():
		return size * 0.5 + offset

	var target_canvas_pos: Vector2
	if target_node is Control:
		var ctrl := target_node as Control
		target_canvas_pos = ctrl.get_global_transform_with_canvas() * (ctrl.size * 0.5)
	else:
		target_canvas_pos = target_node.get_global_transform_with_canvas().origin

	var local_pos: Vector2 = get_global_transform_with_canvas().affine_inverse() * target_canvas_pos
	return local_pos + offset
