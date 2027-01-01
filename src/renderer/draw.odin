package renderer
import "core:fmt"
import "core:math"
import "core:math/linalg"
import sdl "vendor:sdl3"

SCREEN_WIDTH :: 320
SCREEN_HEIGHT :: 240

Point :: struct {
	cords: [2]f32,
	depth: f32,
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

	return Point{{screenX, screenY}, vector.z}
}

draw_obj :: proc(obj: ^Obj, renderer: ^sdl.Renderer) {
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
		weights := areas / math.sum(areas[:])
		zs := [3]f32{p1.depth, p2.depth, p3.depth}
		depth := linalg.dot(weights, zs)

		return Point{p, depth}, true
	}

	return {}, false
}

is_inside_obj :: proc(obj: ^Obj, p: [2]f32) -> (Point, bool) {
	for face in obj.faces {
		point, ok := is_inside_triangle(
			cal_projection(obj.verts[face[0]]),
			cal_projection(obj.verts[face[1]]),
			cal_projection(obj.verts[face[2]]),
			p,
		)

		if ok {
			return point, true
		}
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
