package renderer
import "core:image"
import "core:math"
import "core:math/linalg"
import sdl "vendor:sdl3"

SCREEN_WIDTH :: 320
SCREEN_HEIGHT :: 240

Point :: struct {
	cords: [2]f32,
	depth: f32,
	hex:   u32,
}

draw_triangle :: proc(p1, p2, p3: Point, renderer: ^sdl.Renderer) {
	sdl.RenderLine(renderer, p1.cords[0], p1.cords[1], p2.cords[0], p2.cords[1])
	sdl.RenderLine(renderer, p2.cords[0], p2.cords[1], p3.cords[0], p3.cords[1])
	sdl.RenderLine(renderer, p3.cords[0], p3.cords[1], p1.cords[0], p1.cords[1])
}

cal_projection :: proc(vector: [3]f32) -> Point {
	aspect := f32(SCREEN_WIDTH) / f32(SCREEN_HEIGHT)

	ndcX := (vector.x / vector.z) / f32(aspect)
	ndcY := (vector.y / vector.z) / f32(aspect)

	screenX := (ndcX + 1.0) * 0.5 * f32(SCREEN_WIDTH)
	screenY := (1.0 - ndcY) * 0.5 * f32(SCREEN_HEIGHT)

	return Point{{screenX, screenY}, vector.z, 0}
}

draw_obj :: proc(obj: ^Obj, renderer: ^sdl.Renderer) {
	for face in obj.faces {
		draw_triangle(
			cal_projection(obj.verts[face.verts[0]]),
			cal_projection(obj.verts[face.verts[1]]),
			cal_projection(obj.verts[face.verts[2]]),
			renderer,
		)
	}
}

@(private = "file")
cal_area :: proc(p1, p2, p3: [2]f32) -> f32 {
	return 0.5 * math.abs(p1.x * (p2.y - p3.y) + p2.x * (p3.y - p1.y) + p3.x * (p1.y - p2.y))
}

@(private = "file")
is_inside_triangle :: proc(p1, p2, p3: Point, p: [2]f32) -> (Point, bool) {
	area := cal_area(p1.cords, p2.cords, p3.cords)

	areas := [3]f32 {
		cal_area(p, p2.cords, p3.cords),
		cal_area(p, p3.cords, p1.cords),
		cal_area(p, p1.cords, p2.cords),
	}

	if math.sum(areas[:]) - area < 0.01 {
		// cal depth
		weights := areas / math.sum(areas[:])
		zs := [3]f32{p1.depth, p2.depth, p3.depth}
		depth := linalg.dot(weights, zs)

		return Point{p, depth, 0}, true
	}
	return {}, false
}

cal_hex :: proc(obj: ^Obj, face: Face, p: [2]f32) -> u32 {
	v1 := cal_projection(obj.verts[face.verts[0]])
	v2 := cal_projection(obj.verts[face.verts[1]])
	v3 := cal_projection(obj.verts[face.verts[2]])

	area := cal_area(v1.cords, v2.cords, v3.cords)

	areas := [3]f32 {
		cal_area(p, v2.cords, v3.cords),
		cal_area(p, v3.cords, v1.cords),
		cal_area(p, v1.cords, v2.cords),
	}

	weights := areas / math.sum(areas[:])

	xs := [3]f32 {
		obj.texture_cords[face.textures[0]].x,
		obj.texture_cords[face.textures[1]].x,
		obj.texture_cords[face.textures[2]].x,
	}
	ys := [3]f32 {
		obj.texture_cords[face.textures[0]].y,
		obj.texture_cords[face.textures[1]].y,
		obj.texture_cords[face.textures[2]].y,
	}

	x := linalg.dot(weights, xs)
	y := linalg.dot(weights, ys)

	return sample_texture(obj.image, {x, y})
}


is_inside_obj :: proc(obj: ^Obj, p: [2]f32) -> (Point, bool) {
	min_point := Point{p, math.INF_F32, 0}
	min_face := Face{}
	for face in obj.faces {
		point, ok := is_inside_triangle(
			cal_projection(obj.verts[face.verts[0]]),
			cal_projection(obj.verts[face.verts[1]]),
			cal_projection(obj.verts[face.verts[2]]),
			p,
		)

		if ok && point.depth < min_point.depth {
			min_point.depth = point.depth
			min_face = face
		}
	}

	if min_point.depth != math.INF_F32 {
		min_point.hex = cal_hex(obj, min_face, p)
		return min_point, true
	}

	return {}, false
}


set_render_draw_color_hex :: proc(renderer: ^sdl.Renderer, rgba: u32) -> bool {
	r := u8((rgba >> 24) & 0xFF)
	g := u8((rgba >> 16) & 0xFF)
	b := u8((rgba >> 8) & 0xFF)
	a := u8(rgba & 0xFF)
	return sdl.SetRenderDrawColor(renderer, r, g, b, a)
}
