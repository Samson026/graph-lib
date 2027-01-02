package renderer
import "core:image"
import "core:math"
import "core:math/linalg"
import sdl "vendor:sdl3"

SCREEN_WIDTH :: 640
SCREEN_HEIGHT :: 480

Point :: struct {
	cords: [2]f32,
	depth: f32,
	hex:   u32,
}

draw_triangle :: proc(p1, p2, p3: Point, buffer: ^[]u32, z_buffer: ^[]f32, obj: ^Obj, face: Face) {
	max_x := int(clamp(max(p1.cords.x, p2.cords.x, p3.cords.x) + 1, 0, SCREEN_WIDTH - 1))
	min_x := int(clamp(min(p1.cords.x, p2.cords.x, p3.cords.x) - 1, 0, SCREEN_WIDTH - 1))
	max_y := int(clamp(max(p1.cords.y, p2.cords.y, p3.cords.y) + 1, 0, SCREEN_HEIGHT - 1))
	min_y := int(clamp(min(p1.cords.y, p2.cords.y, p3.cords.y) - 1, 0, SCREEN_HEIGHT - 1))

	for i := min_x; i < max_x; i += 1 {
		for j := min_y; j < max_y; j += 1 {
			index := j * SCREEN_WIDTH + i
			point, ok, weights := is_inside_triangle(p1, p2, p3, {f32(i), f32(j)})


			if ok && z_buffer[index] > point.depth {
				point.hex = cal_hex(obj, face, point, weights)

				buffer[index] = point.hex
				z_buffer[index] = point.depth
			}
		}
	}
}

cal_projection :: proc(vector: [3]f32) -> Point {
	aspect := f32(SCREEN_WIDTH) / f32(SCREEN_HEIGHT)

	ndcX := (vector.x / vector.z) / f32(aspect)
	ndcY := (vector.y / vector.z) / f32(aspect)

	screenX := (ndcX + 1.0) * 0.5 * f32(SCREEN_WIDTH)
	screenY := (1.0 - ndcY) * 0.5 * f32(SCREEN_HEIGHT)

	return Point{{screenX, screenY}, vector.z, 0}
}

draw_obj :: proc(obj: ^Obj, buffer: ^[]u32, z_buffer: ^[]f32) {
	for face in obj.faces {
		draw_triangle(
			cal_projection(obj.verts[face.verts[0]]),
			cal_projection(obj.verts[face.verts[1]]),
			cal_projection(obj.verts[face.verts[2]]),
			buffer,
			z_buffer,
			obj,
			face,
		)

	}
}

@(private = "file")
cal_area :: proc(p1, p2, p3: [2]f32) -> f32 {
	return 0.5 * math.abs(p1.x * (p2.y - p3.y) + p2.x * (p3.y - p1.y) + p3.x * (p1.y - p2.y))
}

@(private = "file")
edge_function :: proc(va, vb, p: [2]f32) -> f32 {
	return linalg.cross(vb - va, vb - p)
}

@(private = "file")
is_inside_triangle :: proc(p1, p2, p3: Point, p: [2]f32) -> (Point, bool, [3]f32) {
	w1 := edge_function(p2.cords, p3.cords, p)
	w2 := edge_function(p3.cords, p1.cords, p)
	w3 := edge_function(p1.cords, p2.cords, p)

	if (w1 >= 0 && w2 >= 0 && w3 >= 0) | (w1 <= 0 && w2 <= 0 && w3 <= 0) {
		area := edge_function(p1.cords, p2.cords, p3.cords)
		weights := [3]f32{w1 / area, w2 / area, w3 / area}
		zs := [3]f32{p1.depth, p2.depth, p3.depth}
		depth := 1 / linalg.dot(weights, 1 / zs)

		return {{p.x, p.y}, depth, 0}, true, weights
	}

	return {}, false, {}
}

cal_hex :: proc(obj: ^Obj, face: Face, p: Point, weights: [3]f32) -> u32 {
	p1 := obj.texture_cords[face.textures[0]]
	p2 := obj.texture_cords[face.textures[1]]
	p3 := obj.texture_cords[face.textures[2]]

	zs := [3]f32 {
		obj.verts[face.verts[0]].z,
		obj.verts[face.verts[1]].z,
		obj.verts[face.verts[2]].z,
	}
	xs := [3]f32{p1.x, p2.x, p3.x} / zs
	ys := [3]f32{p1.y, p2.y, p3.y} / zs

	x := linalg.dot(weights, xs) * p.depth
	y := linalg.dot(weights, ys) * p.depth

	return sample_texture(obj.image, {x, y})
}


// is_inside_obj :: proc(obj: ^Obj, p: [2]f32) -> (Point, bool) {
// 	min_point := Point{p, math.INF_F32, 0}
// 	min_face := Face{}
// 	for face in obj.faces {
// 		point, ok := is_inside_triangle(
// 			cal_projection(obj.verts[face.verts[0]]),
// 			cal_projection(obj.verts[face.verts[1]]),
// 			cal_projection(obj.verts[face.verts[2]]),
// 			p,
// 		)
//
// 		if ok && point.depth < min_point.depth {
// 			min_point.depth = point.depth
// 			min_face = face
// 		}
// 	}
//
// 	if min_point.depth != math.INF_F32 {
// 		min_point.hex = cal_hex(obj, min_face, p)
// 		return min_point, true
// 	}
//
// 	return {}, false
// }


set_render_draw_color_hex :: proc(renderer: ^sdl.Renderer, rgba: u32) -> bool {
	r := u8((rgba >> 24) & 0xFF)
	g := u8((rgba >> 16) & 0xFF)
	b := u8((rgba >> 8) & 0xFF)
	a := u8(rgba & 0xFF)
	return sdl.SetRenderDrawColor(renderer, r, g, b, a)
}
