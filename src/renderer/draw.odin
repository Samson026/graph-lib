package renderer
import mesh "../core"
import "core:math"
import sdl "vendor:sdl3"

@(private = "file")
cal_area :: proc(p1, p2, p3: [2]f32) -> f32 {
	return 0.5 * math.abs(p1.x * (p2.y - p3.y) + p2.x * (p3.y - p1.y) + p3.x * (p1.y - p2.y))
}

@(private = "file")
is_inside_triangle :: proc(p1, p2, p3: [3]f32, p: [2]f32) -> bool {
	area := cal_area(p1, p2, p3)

	area1 := cal_area(p, p2, p3)
	area2 := cal_area(p, p3, p1)
	area3 := cal_area(p, p1, p2)

	return (area1 + area2 + area3) - area < 0.01
}

is_inside_obj :: proc(obj: ^mesh.Obj, p: [2]f32) -> bool {
	for face in obj.faces {
		res := is_inside_triangle(
			cal_projection(obj.verts[face[0]]),
			cal_projection(obj.verts[face[1]]),
			cal_projection(obj.verts[face[2]]),
			p,
		)

		if res {
			return true
		}
	}

	return false
}


set_render_draw_color_hex :: proc(renderer: ^sdl.Renderer, rgba: u32) -> bool {
	r := u8((rgba >> 24) & 0xFF)
	g := u8((rgba >> 16) & 0xFF)
	b := u8((rgba >> 8) & 0xFF)
	a := u8(rgba & 0xFF)
	return sdl.SetRenderDrawColor(renderer, r, g, b, a)
}
