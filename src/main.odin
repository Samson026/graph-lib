
package main
import mesh "./core"
import "core:fmt"
import sdl "vendor:sdl3"

main :: proc() {
	obj := mesh.read_obj("assets/cube.obj")
	defer mesh.delete_obj(&obj)

	obj2 := mesh.read_obj("assets/cone.obj")
	defer mesh.delete_obj(&obj)

	move_obj({-2.5, 0, 0}, &obj)
	move_obj({2.5, 0, -5}, &obj2)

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

	sdl.SetRenderLogicalPresentation(renderer, 320, 240, .INTEGER_SCALE)

	sdl.SetRenderDrawColor(renderer, 255, 0, 0, 255)


	event: sdl.Event
	main_loop: for {
		sdl.SetRenderDrawColor(renderer, 0, 0, 0, 255)
		sdl.RenderClear(renderer)

		sdl.SetRenderDrawColor(renderer, 255, 255, 255, 255)
		draw_obj(&obj, renderer)
		draw_obj(&obj2, renderer)
		sdl.RenderPresent(renderer)

		rotate_obj_y(0.01, &obj)
		rotate_obj_y(0.01, &obj2)


		for sdl.PollEvent(&event) {
			if event.type == .QUIT {
				break main_loop
			}
		}

		sdl.Delay(10)
	}
}
