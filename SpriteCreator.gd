extends Node2D

var resolution = Vector2i(854, 480)

var mouseDown = Vector2i.ZERO

var drawnLines: Array[Vector2] = []

var drawnPolygons: Array = []

var currentPoly: PackedVector2Array = []

var oldLines: Array[Vector2] = []

var oldPolygons: Array = []

var timer = 0.2

var tool = 0

var drawnElements = []

func _process(delta):
	queue_redraw()
	timer -= delta
	if Input.is_action_just_pressed("left"):
		for i in drawnLines.size():
			drawnLines[i].x -= 1
		for i in drawnPolygons.size():
			for j in drawnPolygons[i].size():
				drawnPolygons[i][j].x -= 1
	if Input.is_action_just_pressed("backward"):
		for i in drawnLines.size():
			drawnLines[i].y += 1
		for i in drawnPolygons.size():
			for j in drawnPolygons[i].size():
				drawnPolygons[i][j].y += 1
	if Input.is_action_just_pressed("forward"):
		for i in drawnLines.size():
			drawnLines[i].y -= 1
		for i in drawnPolygons.size():
			for j in drawnPolygons[i].size():
				drawnPolygons[i][j].y -= 1
	if Input.is_action_just_pressed("right"):
		for i in drawnLines.size():
			drawnLines[i].x += 1
		for i in drawnPolygons.size():
			for j in drawnPolygons[i].size():
				drawnPolygons[i][j].x += 1
	
	if Input.is_action_just_pressed("clear"):
		#oldLines = drawnLines.duplicate()
		#oldPolygons = drawnPolygons.duplicate()
		var mesh := ArrayWireMesh4D.new()
		var l = 0
		var p = 0
		for i in drawnElements.size():
			if drawnElements[i] == 0:
				mesh.append_vertex(screen_space_to_model_space(Vector4(drawnLines[l].x, drawnLines[l].y, 0.0, 0.0)))
				mesh.append_vertex(screen_space_to_model_space(Vector4(drawnLines[l + 1].x, drawnLines[l + 1].y, 0.0, 0.0)))
				var last_vertex_id = mesh.get_vertices().size() - 1
				mesh.append_edge_indices(last_vertex_id - 1, last_vertex_id)
				l += 2
			else:
				var last = drawnPolygons[p].size() - 1
				var current = 0
				for poly in drawnPolygons[p]:
					mesh.append_vertex(screen_space_to_model_space(Vector4(poly.x, poly.y, 0.0, 0.0)))
					if last != current:
						var last_vertex_id = mesh.get_vertices().size() - 1 # TODO: look into removing the minus one
						mesh.append_edge_indices(last_vertex_id, last_vertex_id + 1)
					current += 1
				p += 1
		Model.save(mesh, str(randi() % 1000))
		if !Input.is_action_pressed("shift"):
			drawnPolygons = []
			drawnLines = []
			currentPoly = []
			drawnElements = []
	if Input.is_action_just_pressed("right click"):
		if tool == 0:
			tool = 1
			$Label.text = "Polygon"
		else:
			tool = 0
			$Label.text = "Line"
	if Input.is_action_just_pressed("undo") and drawnElements.size() > 0:
		if drawnElements[drawnElements.size()-1]==0:
			drawnLines.remove_at(drawnLines.size()-1)
			drawnLines.remove_at(drawnLines.size()-1)
		else:
			drawnPolygons.remove_at(drawnPolygons.size()-1)
		drawnElements.remove_at(drawnElements.size()-1)

func _draw():
	# Background
	#draw_rect(Rect2i(-resolution/2 + Vector2i(62, 62), resolution + Vector2i(62, 62)), Color.BLACK)
	
	ui_rect(Rect2i(Vector2i(0, 0), Vector2i(125, 125)), Color.RED)
	
	pencil()

func ui_rect(rectangle: Rect2i, color = Color.WHITE):
	var modifiedRect = rectangle
#	modifiedRect.position += Vector2i.ONE * 2
#	modifiedRect.size -= Vector2i.ONE * 4
	draw_rect(modifiedRect, color, false, 1)

func polygon(lines: PackedVector2Array, shake = 1.0, backFilled = true, color = Color.WHITE):
	if lines.size() != 0:
		var toDraw: PackedVector2Array = lines
		for i in toDraw.size():
			toDraw[i] += Vector2(randf_range(-shake, shake), randf_range(-shake, shake))
		if backFilled:
			var backPoly = toDraw.duplicate()
			backPoly.remove_at(lines.size() - 1)
			draw_colored_polygon(backPoly, Color.BLACK)
		draw_polyline(toDraw, color, -1)

func line(p1: Vector2, p2: Vector2, shake: float = 1, width: int = -1, color = Color.WHITE):
	draw_line(p1 + Vector2(round(randf_range(-shake, shake)), round(randf_range(-shake, shake))), p2 + Vector2(round(randf_range(-shake, shake)), round(randf_range(-shake, shake))), color, width)

func pencil():
	for i in oldPolygons.size():
		polygon(oldPolygons[i], 0, true, Color.DIM_GRAY)
	
	for i in oldLines.size() / 2:
		line(oldLines[i*2], oldLines[(i*2) + 1], 0, -1, Color.DIM_GRAY)
	
	if Input.is_action_just_pressed("click") and tool == 0:
		mouseDown = get_global_mouse_position()
	if Input.is_action_just_released("click") and tool == 0:
		if mouseDown.distance_to(get_global_mouse_position()) > 0.5:
			drawnElements.append(0)
			drawnLines.append(mouseDown)
			drawnLines.append(get_global_mouse_position())
	
	if Input.is_action_just_pressed("click") and tool == 1:
		currentPoly.append(get_global_mouse_position())
		if get_global_mouse_position().distance_to(currentPoly[0]) < 0.75 and currentPoly.size() != 1:
			drawnPolygons.append(currentPoly)
			var string = "polygon(["
			for poly in currentPoly:
				string += "Vector2" + str(poly) + ","
			string += "]"
			
			drawnElements.append(1)
			currentPoly = []
	for i in drawnPolygons.size():
		polygon(drawnPolygons[i], 0, false)
	
	polygon(currentPoly, 0, false, Color.WHITE)
	
	if currentPoly.size() != 0:
		line(currentPoly[currentPoly.size() - 1], get_global_mouse_position(), 0)
	
	for i in drawnLines.size() / 2:
		line(drawnLines[i*2], drawnLines[(i*2) + 1], 0)
	
	if Input.is_action_pressed("click") and tool == 0:
		line(mouseDown, get_global_mouse_position(), 0)
	
	if Input.is_action_just_pressed("ui_cancel"):
		currentPoly = []

func screen_space_to_model_space(point: Vector4):
	var transformed_point = (point * Vector4(1.0 / 125.0, 1.0 / 125.0, 0.0, 0.0)) - Vector4(0.5, 0.5, 0.0, 0.0)
	transformed_point.y *= -1.0
	#var quantized_point = transformed_point.snappedf(0.125)
	return transformed_point
