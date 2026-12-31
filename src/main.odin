
package main
import mesh "./core"
import rend "./renderer"
import "core:fmt"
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

	buffer := make([]f32, 320 * 240)
	defer delete(buffer)

	objects := make([dynamic]mesh.Obj)
	defer delete(objects)

	cube := mesh.read_obj("./assets/cube.obj")
	cone := mesh.read_obj("./assets/cone.obj")

	defer mesh.delete_obj(&cube)
	defer mesh.delete_obj(&cone)
	append(&objects, cube)
	append(&objects, cone)

	rend.move_obj({-2.5, 0, 0}, &cube)
	rend.move_obj({2.5, 0, -5}, &cone)

	sdl.SetRenderLogicalPresentation(renderer, 320, 240, .INTEGER_SCALE)

	event: sdl.Event
	main_loop: for {
		sdl.SetRenderDrawColor(renderer, 0, 0, 0, 255)
		sdl.RenderClear(renderer)
		slice.zero(buffer)

		rend.rotate_obj_x(0.01, &cube)
		rend.rotate_obj_x(0.01, &cone)


		for i in 0 ..< 320 {
			for j in 0 ..< 240 {
				index := j * 320 + i

				for &obj in objects {
					if rend.is_inside_obj(&obj, {f32(i), f32(j)}) {
						buffer[index] = 255
					}
				}

			}
		}

		for i in 0 ..< 320 {
			for j in 0 ..< 240 {
				index := j * 320 + i

				sdl.SetRenderDrawColor(
					renderer,
					u8(buffer[index]),
					u8(buffer[index]),
					u8(buffer[index]),
					255,
				)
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
