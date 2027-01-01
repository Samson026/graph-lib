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

draw_triangle :: proc(p1, p2, p3: Point, buffer: ^[]u32, z_buffer: ^[]f32, obj: ^Obj, face: Face) {
  max_x := int(clamp(max(p1.cords.x, p2.cords.x, p3.cords.x), 0, SCREEN_WIDTH-1))
  min_x := int(clamp(min(p1.cords.x, p2.cords.x, p3.cords.x), 0, SCREEN_WIDTH-1))
  max_y := int(clamp(max(p1.cords.y, p2.cords.y, p3.cords.y), 0, SCREEN_HEIGHT-1))
  min_y := int(clamp(min(p1.cords.y, p2.cords.y, p3.cords.y), 0, SCREEN_HEIGHT-1))

  for i := min_x; i < max_x; i+=1 {
    for j := min_y; j < max_y; j+=1 {
      index := j * SCREEN_WIDTH + i
      point, ok, weights := is_inside_triangle(p1, p2, p3, {f32(i), f32(j)})


      
      if ok && z_buffer[index] > point.depth {
        point.hex = cal_hex(obj, face, point.cords, weights)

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
      face
      )

  }
}

@(private = "file")
cal_area :: proc(p1, p2, p3: [2]f32) -> f32 {
	return 0.5 * math.abs(p1.x * (p2.y - p3.y) + p2.x * (p3.y - p1.y) + p3.x * (p1.y - p2.y))
}

@(private = "file")
is_inside_triangle :: proc(p1, p2, p3: Point, p: [2]f32) -> (Point, bool, [3]f32) {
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

		return Point{p, depth, 0}, true, weights
	}
	return {}, false, {}
}

cal_hex :: proc(obj: ^Obj, face: Face, p: [2]f32, weights: [3]f32) -> u32 {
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
