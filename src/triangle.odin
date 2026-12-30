package main
import "vendor:sdl3"

Point :: struct {
  x: f32,
  y: f32
}

Triangle :: struct {
  points: [3]Point
}

new_triangle :: proc(x1:f32, y1: f32, x2: f32, y2: f32, x3: f32, y3: f32) -> Triangle {
  return Triangle{
    points = [3]Point{
      Point{x1, y1},
      Point{x2, y2},
      Point{x3, y3}
    }
  }
}

draw_triangel :: proc(triangle: ^Triangle, renderer: ^sdl3.Renderer) {
  for point in triangle.points {
    dot := sdl3.FRect{point.x - 2, point.y - 2, 5, 5}
    sdl3.RenderFillRect(renderer, &dot)
  }

  sdl3.RenderLine(renderer, triangle.points[0].x, triangle.points[0].y, triangle.points[1].x, triangle.points[1].y)
  sdl3.RenderLine(renderer, triangle.points[1].x, triangle.points[1].y, triangle.points[2].x, triangle.points[2].y)
  sdl3.RenderLine(renderer, triangle.points[2].x, triangle.points[2].y, triangle.points[0].x, triangle.points[0].y)
} 
