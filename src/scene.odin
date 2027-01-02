package main
import r "./renderer/"
import "core:math"
import "core:slice"
import "vendor:sdl3"

Scene :: struct {
	buffer:   []u32,
	z_buffer: []f32,
	objects:  [dynamic]r.Obj,
}

scene_init :: proc() -> Scene {
	buffer := make([]u32, r.SCREEN_WIDTH * r.SCREEN_HEIGHT)
	z_buffer := make([]f32, r.SCREEN_WIDTH * r.SCREEN_HEIGHT)
	objects := make([dynamic]r.Obj)

	return Scene{buffer, z_buffer, objects}
}

scene_delete :: proc(scene: ^Scene) {
	delete(scene.buffer)
	delete(scene.z_buffer)
	delete(scene.objects)
}

scene_render :: proc(scene: ^Scene, renderer: ^sdl3.Renderer) {
	sdl3.SetRenderDrawColor(renderer, 0, 0, 0, 255)
	sdl3.RenderClear(renderer)
	slice.zero(scene.buffer)
	slice.fill(scene.z_buffer, math.INF_F32)

	for &obj in scene.objects {
		r.draw_obj(&obj, &scene.buffer, &scene.z_buffer)
	}

	for i in 0 ..< r.SCREEN_WIDTH {
		for j in 0 ..< r.SCREEN_HEIGHT {
			index := j * r.SCREEN_WIDTH + i

			r.set_render_draw_color_hex(renderer, scene.buffer[index])
			sdl3.RenderPoint(renderer, f32(i), f32(j))
		}
	}
}
