package main
import mesh "./core"
import "core:math"
import "core:math/linalg"
import "vendor:sdl3"


SCREEN_HEIGHT := 240.0
SCREEN_WIDTH := 320.0

draw_triangle :: proc(p1, p2, p3: linalg.Vector2f32, renderer: ^sdl3.Renderer) {
	dot1 := sdl3.FRect {
		x = p1.x - 2,
		y = p1.y - 2,
		w = 5,
		h = 5,
	}
	sdl3.RenderFillRect(renderer, &dot1)

	dot2 := sdl3.FRect {
		x = p2.x - 2,
		y = p2.y - 2,
		w = 5,
		h = 5,
	}
	sdl3.RenderFillRect(renderer, &dot2)

	dot3 := sdl3.FRect {
		x = p3.x - 2,
		y = p3.y - 2,
		w = 5,
		h = 5,
	}
	sdl3.RenderFillRect(renderer, &dot3)

	sdl3.RenderLine(renderer, p1[0], p1[1], p2[0], p2[1])
	sdl3.RenderLine(renderer, p2[0], p2[1], p3[0], p3[1])
	sdl3.RenderLine(renderer, p3[0], p3[1], p1[0], p1[1])
}

cal_projection :: proc(vector: linalg.Vector3f32) -> linalg.Vector2f32 {
	aspect := SCREEN_WIDTH / SCREEN_HEIGHT

	ndcX := (vector.x / vector.z) / f32(aspect)
	ndcY := (vector.y / vector.z) / f32(aspect)

	screenX := (ndcX + 1.0) * 0.5 * f32(SCREEN_WIDTH)
	screenY := (1.0 - ndcY) * 0.5 * f32(SCREEN_HEIGHT)

	return linalg.Vector2f32{screenX, screenY}
}

draw_obj :: proc(obj: ^mesh.Obj, renderer: ^sdl3.Renderer) {
	for face in obj.faces {
		draw_triangle(
			cal_projection(obj.verts[face[0]]),
			cal_projection(obj.verts[face[1]]),
			cal_projection(obj.verts[face[2]]),
			renderer,
		)
	}
}

@(private = "file")
get_obj_center :: proc(obj: ^mesh.Obj) -> [3]f32 {
	max_x := obj.verts[0].x
	max_y := obj.verts[0].y
	max_z := obj.verts[0].z

	min_x := obj.verts[0].x
	min_y := obj.verts[0].y
	min_z := obj.verts[0].z

	for x in obj.verts[0:] {
		max_x = max(x.x, max_x)
	}
	for x in obj.verts[0:] {
		min_x = min(x.x, min_x)
	}

	for y in obj.verts[1:] {
		max_y = max(y.y, max_y)
	}
	for y in obj.verts[1:] {
		min_y = min(y.y, min_y)
	}

	for z in obj.verts[2:] {
		max_z = max(z.z, max_z)
	}
	for z in obj.verts[2:] {
		min_z = min(z.z, min_z)
	}

	return [3]f32{(min_x + max_x) / 2, (min_y + max_y) / 2, (min_z + max_z) / 2}
}


rotate_obj_x :: proc(angle: f32, obj: ^mesh.Obj) {
	r := matrix[3, 3]f32{
		1, 0, 0,
		0, math.cos(angle), -math.sin(angle),
		0, math.sin(angle), math.cos(angle),
	}

	c := get_obj_center(obj)

	for &vert in obj.verts {
		vert = vert - c
		vert = vert * r
		vert = vert + c
	}
}

rotate_obj_y :: proc(angle: f32, obj: ^mesh.Obj) {
	r := matrix[3, 3]f32{
		math.cos(angle), 0, math.sin(angle),
		0, 1, 0,
		-math.sin(angle), 0, math.cos(angle),
	}

	c := get_obj_center(obj)

	for &vert in obj.verts {
		vert = vert - c
		vert = vert * r
		vert = vert + c
	}
}

move_obj :: proc(move: [3]f32, obj: ^mesh.Obj) {
	for &vert in obj.verts {
		vert = vert + move
	}
}
