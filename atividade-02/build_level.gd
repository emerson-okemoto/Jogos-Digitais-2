@tool
extends SceneTree

func _init():
	print("Building level game.tscn...")
	var root = Node2D.new()
	root.name = "game"
	
	# Create shared TileSet
	var tile_set = TileSet.new()
	tile_set.tile_size = Vector2i(16, 16)
	tile_set.add_physics_layer()
	tile_set.set_physics_layer_collision_layer(0, 1)
	
	# --- Source 0: Terrain (16 x 16).png ---
	var src_terrain = TileSetAtlasSource.new()
	src_terrain.texture = load("res://sprites/Seasonal Tilesets/1 - Grassland/Terrain (16 x 16).png")
	src_terrain.texture_region_size = Vector2i(16, 16)
	tile_set.add_source(src_terrain, 0)
	
	var full_box = PackedVector2Array([Vector2(-8, -8), Vector2(8, -8), Vector2(8, 8), Vector2(-8, 8)])
	
	for y in range(10):
		for x in range(17):
			src_terrain.create_tile(Vector2i(x, y))
			
	# Solid tiles configuration
	var solid_coords = [
		Vector2i(1,3), Vector2i(2,3), Vector2i(3,3), Vector2i(4,3), Vector2i(5,3), Vector2i(6,3), Vector2i(7,3),
		Vector2i(1,4), Vector2i(2,4), Vector2i(3,4), Vector2i(4,4), Vector2i(5,4), Vector2i(6,4), Vector2i(7,4),
		Vector2i(1,5), Vector2i(2,5), Vector2i(3,5), Vector2i(4,5), Vector2i(5,5), Vector2i(6,5),
		Vector2i(3,6), Vector2i(4,6), Vector2i(5,6), Vector2i(1,2), Vector2i(2,2), Vector2i(6,2)
	]
	for c in solid_coords:
		var td = src_terrain.get_tile_data(c, 0)
		if td:
			td.add_collision_polygon(0)
			td.set_collision_polygon_points(0, 0, full_box)
			
	# One-Way platform tiles configuration
	var oneway_coords = [Vector2i(3,1), Vector2i(4,1), Vector2i(5,1)]
	for c in oneway_coords:
		var td = src_terrain.get_tile_data(c, 0)
		if td:
			td.add_collision_polygon(0)
			td.set_collision_polygon_points(0, 0, full_box)
			td.set_collision_polygon_one_way(0, 0, true)

	# --- Source 1: Extra_plants (16 x 16).png ---
	var src_plants = TileSetAtlasSource.new()
	src_plants.texture = load("res://sprites/Seasonal Tilesets/1 - Grassland/Extra_plants (16 x 16).png")
	src_plants.texture_region_size = Vector2i(16, 16)
	tile_set.add_source(src_plants, 1)
	for y in range(5):
		for x in range(10):
			src_plants.create_tile(Vector2i(x, y))

	# --- Source 2: Flowers (16 x 16).png ---
	var src_flowers = TileSetAtlasSource.new()
	src_flowers.texture = load("res://sprites/Seasonal Tilesets/5 - Misc. universal tiles/Flowers (16 x 16).png")
	src_flowers.texture_region_size = Vector2i(16, 16)
	tile_set.add_source(src_flowers, 2)
	for x in range(4):
		src_flowers.create_tile(Vector2i(x, 0))

	# 1. Create TileMapLayer "Fundo" (z_index = -1)
	var layer_fundo = TileMapLayer.new()
	layer_fundo.name = "Fundo"
	layer_fundo.z_index = -1
	layer_fundo.tile_set = tile_set
	root.add_child(layer_fundo)
	layer_fundo.owner = root

	# 2. Create TileMapLayer "Terreno" (z_index = 0)
	var layer_terreno = TileMapLayer.new()
	layer_terreno.name = "Terreno"
	layer_terreno.z_index = 0
	layer_terreno.tile_set = tile_set
	root.add_child(layer_terreno)
	layer_terreno.owner = root

	# Helper functions for tile placement
	var fill_ground = func(x_start: int, x_end: int, top_y: int, depth: int = 4):
		for x in range(x_start, x_end + 1):
			var top_tile = Vector2i(3, 3)
			if x == x_start and x != 0:
				top_tile = Vector2i(1, 3)
			elif x == x_end:
				top_tile = Vector2i(6, 3)
			layer_terreno.set_cell(Vector2i(x, top_y), 0, top_tile)
			for dy in range(1, depth + 1):
				var dirt_tile = Vector2i(3, 4)
				if x == x_start and x != 0:
					dirt_tile = Vector2i(1, 4)
				elif x == x_end:
					dirt_tile = Vector2i(6, 4)
				layer_terreno.set_cell(Vector2i(x, top_y + dy), 0, dirt_tile)

	var place_platform = func(x_start: int, x_end: int, y: int):
		for x in range(x_start, x_end + 1):
			var tile = Vector2i(3, 3)
			if x == x_start:
				tile = Vector2i(1, 3)
			elif x == x_end:
				tile = Vector2i(6, 3)
			layer_terreno.set_cell(Vector2i(x, y), 0, tile)

	var place_oneway_platform = func(x_start: int, x_end: int, y: int):
		for x in range(x_start, x_end + 1):
			var tile = Vector2i(4, 1)
			if x == x_start:
				tile = Vector2i(3, 1)
			elif x == x_end:
				tile = Vector2i(5, 1)
			layer_terreno.set_cell(Vector2i(x, y), 0, tile)

	var place_wall = func(x: int, y_top: int, y_bottom: int):
		for y in range(y_top, y_bottom + 1):
			layer_terreno.set_cell(Vector2i(x, y), 0, Vector2i(3, 4))

	var decorate = func(x: int, y: int, type: int):
		if type == 0:
			layer_fundo.set_cell(Vector2i(x, y), 2, Vector2i(x % 4, 0)) # Flower
		elif type == 1:
			layer_fundo.set_cell(Vector2i(x, y), 1, Vector2i(1 + (x % 3), 2)) # Bush/Plant

	# --- BUILDING LEVEL LAYOUT ---
	
	# Section 0: Start Zone & Left Wall (X = 0 to 12, Y = 12)
	place_wall.call(0, 0, 16) # Left boundary wall
	fill_ground.call(0, 12, 12, 4)
	decorate.call(2, 11, 0)
	decorate.call(4, 11, 1)
	decorate.call(6, 11, 0)
	decorate.call(8, 11, 1)
	decorate.call(10, 11, 0)

	# Section 1: Gap 1, Step Up, Gap 2 (X = 13 to 27)
	# Jump 1: Gap X=13..15
	place_platform.call(16, 17, 12) # Landing 1
	# Jump 2: Step Up to Y=10
	fill_ground.call(18, 22, 10, 6) # Elevated platform
	decorate.call(19, 9, 0)
	decorate.call(21, 9, 1)
	# Jump 3: Gap X=23..25
	place_platform.call(26, 27, 10) # Landing 2

	# Section 2: First One-Way Height Gain Point (X = 28 to 38)
	fill_ground.call(28, 33, 12, 4) # Lower floor
	place_oneway_platform.call(29, 32, 8) # OneWay platform overhead (Requirement 5 - Point 1)
	fill_ground.call(34, 38, 5, 11) # High ledge reached via OneWay platform (Jumps 4 & 5)
	decorate.call(30, 7, 0) # Flower on OneWay platform
	decorate.call(35, 4, 1)

	# Section 3: Obstacle 1 - Low Ceiling Corridor (X = 39 to 53)
	place_platform.call(39, 53, 7) # Low ceiling overhead
	fill_ground.call(39, 42, 10, 6) # Corridor entrance floor
	# Jump 6: Gap X=43..44 inside corridor
	fill_ground.call(45, 48, 10, 6) # Inner corridor floor
	# Jump 7: Gap X=49..50 exiting corridor
	fill_ground.call(51, 53, 10, 6) # Corridor exit landing
	decorate.call(40, 9, 0)
	decorate.call(46, 9, 1)

	# Section 4: Obstacle 2 - Vertical Wall & 2nd One-Way Height Gain Ladder (X = 54 to 65)
	place_wall.call(54, 3, 16) # Blocking Wall (Obstacle 2)
	fill_ground.call(55, 60, 12, 4) # Floor below wall
	place_oneway_platform.call(56, 58, 9) # OneWay Ladder Step 1 (Requirement 5 - Point 2)
	place_oneway_platform.call(57, 59, 6) # OneWay Ladder Step 2
	fill_ground.call(61, 65, 7, 9) # Landing platform on top/behind wall (Jumps 8, 9, 10)
	decorate.call(57, 8, 0)
	decorate.call(58, 5, 1)

	# Section 5: Obstacle 3 - Wide Abyss with 3 Floating Stepping Islands (X = 66 to 85)
	# Abyss open from X=66 to 82
	place_platform.call(68, 70, 8) # Floating Island 1 (Jump 11)
	place_platform.call(73, 75, 9) # Floating Island 2 (Jump 12)
	place_platform.call(78, 80, 7) # Floating Island 3 (Jump 13)
	fill_ground.call(83, 85, 8, 8) # Abyss Landing ground (Jump 14)
	decorate.call(69, 7, 0)
	decorate.call(74, 8, 1)
	decorate.call(79, 6, 0)

	# Section 6: Secret Area / Alternative Path (X = 86 to 105)
	# Upper Main Path: High floating platforms (Jumps 15 & 16)
	place_platform.call(88, 92, 5)
	place_platform.call(96, 100, 5)
	decorate.call(90, 4, 1)
	decorate.call(98, 4, 0)
	# Secret Lower Cave: Dropping down at X=86 into hidden lower passage Y=12
	fill_ground.call(87, 104, 12, 4) # Secret lower floor
	# Rich secret area decorations on Fundo layer
	for sx in range(88, 104, 2):
		decorate.call(sx, 11, sx % 2)

	# Section 7: Finish Zone & House Marker (X = 106 to 125)
	fill_ground.call(105, 124, 10, 6)
	place_wall.call(125, 0, 16) # Right boundary wall

	# 3. Add Finish House Sprite (z_index = 0)
	var house_sprite = Sprite2D.new()
	house_sprite.name = "FinishHouse"
	house_sprite.texture = load("res://sprites/Seasonal Tilesets/5 - Misc. universal tiles/House (112 x 96).png")
	house_sprite.region_enabled = true
	house_sprite.region_rect = Rect2(0, 0, 112, 96)
	house_sprite.centered = false
	# Position house at X=114 tiles (1824px), grounded on Y=10 tiles (160px - 96px = 64px)
	house_sprite.position = Vector2(1824, 64)
	house_sprite.z_index = 0
	root.add_child(house_sprite)
	house_sprite.owner = root

	# 4. Add Player Instance (z_index = 1)
	var player_scene = load("res://entities/player.tscn")
	var player_inst = player_scene.instantiate()
	player_inst.name = "player"
	player_inst.position = Vector2(64, 160) # X=4 tiles (64px), Y=10 tiles (160px)
	player_inst.z_index = 1
	root.add_child(player_inst)
	player_inst.owner = root

	# Pack and save scene
	var packed_scene = PackedScene.new()
	var pack_res = packed_scene.pack(root)
	if pack_res == OK:
		var save_res = ResourceSaver.save(packed_scene, "res://game.tscn")
		if save_res == OK:
			print("game.tscn saved SUCCESSFULLY!")
		else:
			print("ERROR saving game.tscn: ", save_res)
	else:
		print("ERROR packing scene: ", pack_res)
		
	quit()
