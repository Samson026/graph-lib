
package main
import r "./renderer"
import "core:fmt"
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

	sdl.SetRenderLogicalPresentation(renderer, r.SCREEN_WIDTH, r.SCREEN_HEIGHT, .INTEGER_SCALE)

	scene := scene_init()
	defer scene_delete(&scene)

	positions := [1][3]f32{{0, 0, 3}}
	for position in positions {
		cube := r.read_obj("./assets/cube.obj")
		cube.image = r.load_texture("./assets/grass.jpeg")
		r.move_obj(position, &cube)
		append(&scene.objects, cube)
	}
	defer {
		for &obj in scene.objects {
			r.delete_obj(&obj)
		}
	}


	event: sdl.Event
	main_loop: for {

		scene_render(&scene, renderer)
		sdl.RenderPresent(renderer)

		for sdl.PollEvent(&event) {
			if event.type == .QUIT {
				break main_loop
			}
			if event.type == .KEY_DOWN {
				if event.key.scancode == .S {
					for &cube in scene.objects {
						r.rotate_obj_x(0.01, &cube)
					}
				}
				if event.key.scancode == .W {
					for &cube in scene.objects {
						r.rotate_obj_x(-0.01, &cube)
					}
				}
				if event.key.scancode == .A {
					for &cube in scene.objects {
						r.rotate_obj_y(-0.01, &cube)
					}
				}
				if event.key.scancode == .D {
					for &cube in scene.objects {
						r.rotate_obj_y(0.01, &cube)
					}
				}
			}
		}
	}
}
