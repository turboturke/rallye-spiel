extends SceneTree
## Einmaliger Import des bereitgestellten Meshy-Modells. Das Spiel lädt nur die gepackte Szene.
func _initialize():
	var gltf = GLTFDocument.new()
	var state = GLTFState.new()
	state.handle_binary_image = GLTFState.HANDLE_BINARY_EMBED_AS_UNCOMPRESSED
	var path = ProjectSettings.globalize_path("res://../models/rennfahrer.glb")
	var err = gltf.append_from_file(path,state)
	if err!=OK:
		push_error(error_string(err))
		quit(1)
		return
	var model = gltf.generate_scene(state)
	model.name = "Rennfahrer"
	var mesh = model.find_children("*","MeshInstance3D",true,false)[0]
	var mat = mesh.get_active_material(0)
	mat.albedo_texture = pack_map(mat.albedo_texture,2048)
	mat.normal_texture = pack_map(mat.normal_texture,1024)
	mat.roughness_texture = pack_map(mat.roughness_texture,1024)
	mat.metallic_texture = mat.roughness_texture
	var player = model.get_node("AnimationPlayer")
	player.get_animation("Walking").loop_mode = Animation.LOOP_LINEAR
	var packed = PackedScene.new()
	err = packed.pack(model)
	if err==OK: err = ResourceSaver.save(packed,"res://assets/racing_driver.scn",ResourceSaver.FLAG_COMPRESS)
	model.free()
	if err!=OK: push_error(error_string(err))
	quit(0 if err==OK else 1)

func pack_map(source,side):
	var image = source.get_image()
	image.resize(side,side,Image.INTERPOLATE_LANCZOS)
	image.generate_mipmaps()
	var tex = PortableCompressedTexture2D.new()
	tex.keep_compressed_buffer = true
	tex.create_from_image(image,PortableCompressedTexture2D.COMPRESSION_MODE_LOSSY,false,.91)
	return tex
