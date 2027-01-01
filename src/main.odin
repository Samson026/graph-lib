
package main
import rend "./renderer"
import "core:fmt"
import "core:math"
import "core:slice"
import sdl "vendor:sdl3"

main :: proc() {
	if !sdl.Init(sdl.INIT_VIDEO) {
		fmt.println(sdl.GetError())
		return
	}
	defer sdl.Quit()

	window := sdl.CreateWindow("window", 640, 480, {})
	if window == nil {
		fmt.println(sdl.GetError())
		return
	}
	defer sdl.DestroyWindow(window)

	renderer := sdl.CreateRenderer(window, nil)
	if renderer == nil {
		fmt.println(sdl.GetError())
		return
	}
	defer sdl.DestroyRenderer(renderer)

	buffer := make([]u32, rend.SCREEN_WIDTH * rend.SCREEN_HEIGHT)
	defer delete(buffer)
	z_buffer := make([]f32, rend.SCREEN_WIDTH * rend.SCREEN_HEIGHT)
	defer delete(z_buffer)
	slice.fill(z_buffer, math.INF_F32)

	objects := make([dynamic]rend.Obj)
	defer delete(objects)

	cube := rend.read_obj("./assets/cube.obj")
	cone := rend.read_obj("./assets/cone.obj")

	defer rend.delete_obj(&cube)
	defer rend.delete_obj(&cone)
	append(&objects, cube)
	append(&objects, cone)

	rend.move_obj({-2.5, 0, 0}, &cube)
	rend.move_obj({2.5, 0, -5}, &cone)

	sdl.SetRenderLogicalPresentation(
		renderer,
		rend.SCREEN_WIDTH,
		rend.SCREEN_HEIGHT,
		.INTEGER_SCALE,
	)

	event: sdl.Event
	main_loop: for {
		sdl.SetRenderDrawColor(renderer, 0, 0, 0, 255)
		sdl.RenderClear(renderer)
		slice.zero(buffer)
		slice.fill(z_buffer, math.INF_F32)

		rend.rotate_obj_x(0.01, &cube)
		rend.rotate_obj_x(0.01, &cone)


		for i in 0 ..< rend.SCREEN_WIDTH {
			for j in 0 ..< rend.SCREEN_HEIGHT {
				index := j * rend.SCREEN_WIDTH + i

				for &obj in objects {
					point, ok := rend.is_inside_obj(&obj, {f32(i), f32(j)})
					if ok {
						if z_buffer[index] > point.depth {
							buffer[index] = 0xFFFFFF
							z_buffer[index] = point.depth
						}
					}
				}
			}
		}

		for i in 0 ..< rend.SCREEN_WIDTH {
			for j in 0 ..< rend.SCREEN_HEIGHT {
				index := j * rend.SCREEN_WIDTH + i

				rend.set_render_draw_color_hex(renderer, buffer[index])
				sdl.RenderPoint(renderer, f32(i), f32(j))
			}
		}

		sdl.RenderPresent(renderer)


		for sdl.PollEvent(&event) {
			if event.type == .QUIT {
				break main_loop
			}
		}

		sdl.Delay(10)
	}
}
