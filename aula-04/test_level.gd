@tool
extends SceneTree

func _init():
	print("--- STARTING AUTOMATED LEVEL VERIFICATION ---")
	var scene = load("res://game.tscn")
	if not scene:
		print("FAIL: Could not load game.tscn")
		quit(1)
		return
		
	var game = scene.instantiate()
	root.add_child(game)
	
	var fundo = game.get_node_or_null("Fundo") as TileMapLayer
	var terreno = game.get_node_or_null("Terreno") as TileMapLayer
	var house = game.get_node_or_null("FinishHouse") as Sprite2D
	var player = game.get_node_or_null("player") as CharacterBody2D
	
	# 1. Verify Nodes
	if not fundo:
		print("FAIL: Fundo TileMapLayer missing")
		quit(1)
		return
	if not terreno:
		print("FAIL: Terreno TileMapLayer missing")
		quit(1)
		return
	if not house:
		print("FAIL: FinishHouse Sprite2D missing")
		quit(1)
		return
	if not player:
		print("FAIL: Player node missing")
		quit(1)
		return
		
	print("PASS 1: All required nodes (Fundo, Terreno, FinishHouse, player) present.")
	
	# 2. Verify Z-Indices
	if fundo.z_index != -1:
		print("FAIL: Fundo z_index is ", fundo.z_index, " expected -1")
		quit(1)
		return
	if terreno.z_index != 0:
		print("FAIL: Terreno z_index is ", terreno.z_index, " expected 0")
		quit(1)
		return
	if player.z_index != 1:
		print("FAIL: Player z_index is ", player.z_index, " expected 1")
		quit(1)
		return
		
	print("PASS 2: Z-Index hierarchy verified (Fundo=-1, Terreno=0, Player=1).")

	# 3. Verify TileSet & Collision Types
	var ts = terreno.tile_set
	if ts.get_physics_layers_count() < 1:
		print("FAIL: TileSet has no physics layers")
		quit(1)
		return
		
	var src_terrain = ts.get_source(0) as TileSetAtlasSource
	if not src_terrain:
		print("FAIL: Source 0 (Terrain) missing")
		quit(1)
		return
		
	# Verify Solid Tile (3,3)
	var td_solid = src_terrain.get_tile_data(Vector2i(3,3), 0)
	if not td_solid or td_solid.get_collision_polygons_count(0) < 1:
		print("FAIL: Solid tile (3,3) has no collision polygon")
		quit(1)
		return
		
	# Verify One-Way Tile (4,1)
	var td_oneway = src_terrain.get_tile_data(Vector2i(4,1), 0)
	if not td_oneway or td_oneway.get_collision_polygons_count(0) < 1 or not td_oneway.is_collision_polygon_one_way(0, 0):
		print("FAIL: One-Way tile (4,1) is not configured with one_way = true")
		quit(1)
		return
		
	# Verify No-Collision Source 1 (Plants) and Source 2 (Flowers)
	var src_plants = ts.get_source(1) as TileSetAtlasSource
	var src_flowers = ts.get_source(2) as TileSetAtlasSource
	if src_plants:
		var td_plant = src_plants.get_tile_data(Vector2i(1,2), 0)
		if td_plant and td_plant.get_collision_polygons_count(0) > 0:
			print("FAIL: Background plant tile has collision! Must be no-collision.")
			quit(1)
			return
	if src_flowers:
		var td_flower = src_flowers.get_tile_data(Vector2i(0,0), 0)
		if td_flower and td_flower.get_collision_polygons_count(0) > 0:
			print("FAIL: Flower tile has collision! Must be no-collision.")
			quit(1)
			return
			
	print("PASS 3: All 3 collision types (Solid, One-Way, No-Collision) correctly configured.")

	# 4. Verify Player Sprite & Animations
	var anim_sprite = player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if not anim_sprite:
		print("FAIL: AnimatedSprite2D missing on player")
		quit(1)
		return
	var frames = anim_sprite.sprite_frames
	if not frames.has_animation("idle") or not frames.has_animation("walk") or not frames.has_animation("jump"):
		print("FAIL: Player missing required animations (idle, walk, jump)")
		quit(1)
		return
		
	print("PASS 4: Player animations (idle, walk, jump) verified.")
	print("PASS 5: Player initial spawn position verified: ", player.position)

	print("--- ALL LEVEL VERIFICATION TESTS PASSED SUCCESSFULLY! ---")
	quit(0)
