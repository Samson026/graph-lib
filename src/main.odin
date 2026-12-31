
package main
import "core:fmt"
import mesh "./core"
import sdl "vendor:sdl3"

main :: proc() {
	obj := mesh.read_obj("assets/cube.obj")
	defer mesh.delete_obj(&obj)
	fmt.println("Verts: ", len(obj.verts))
	fmt.println("Faces: ", len(obj.faces))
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

	triangle := new_triangle(10, 10, 100, 10, 50, 100)

	event: sdl.Event
	main_loop: for {
		draw_triangel(&triangle, renderer)
		sdl.RenderPresent(renderer)


		for sdl.PollEvent(&event) {
			if event.type == .QUIT {
				break main_loop
			}
		}

		sdl.Delay(16)
	}
}
