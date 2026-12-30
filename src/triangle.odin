package main
import "core:math/linalg"
import "vendor:sdl3"

Triangle :: struct {
	points: [3]linalg.Vector3f32,
}

new_triangle :: proc(x1: f32, y1: f32, x2: f32, y2: f32, x3: f32, y3: f32) -> Triangle {
	return Triangle{points = [3]linalg.Vector3f32{{x1, y1, 0}, {x2, y2, 0}, {x3, y3, 0}}}
}

draw_triangel :: proc(triangle: ^Triangle, renderer: ^sdl3.Renderer) {
	for point in triangle.points {
		dot := sdl3.FRect{point[0] - 2, point[1] - 2, 5, 5}
		sdl3.RenderFillRect(renderer, &dot)
	}

	sdl3.RenderLine(
		renderer,
		triangle.points[0][0],
		triangle.points[0][1],
		triangle.points[1][0],
		triangle.points[1][1],
	)
	sdl3.RenderLine(
		renderer,
		triangle.points[1][0],
		triangle.points[1][1],
		triangle.points[2][0],
		triangle.points[2][1],
	)
	sdl3.RenderLine(
		renderer,
		triangle.points[2][0],
		triangle.points[2][1],
		triangle.points[0][0],
		triangle.points[0][1],
	)
}
