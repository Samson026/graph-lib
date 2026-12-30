package core
import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

Vert :: struct {
	x: f32,
	y: f32,
	z: f32,
}

Face :: struct {
	verts: [3]int,
}

Obj :: struct {
	verts: [dynamic]Vert,
	faces: [dynamic]Face,
}

delete_obj :: proc(obj: ^Obj) {
	delete(obj.verts)
	delete(obj.faces)
}

read_obj :: proc(obj_file: string) -> Obj {
	data, ok := os.read_entire_file(obj_file, context.allocator)

	if ok != nil {
		fmt.println("Failed to read file")

		return Obj{}
	}
	defer delete(data)

	text := string(data)

	obj := Obj{}

	for line in strings.split_lines_iterator(&text) {
		words := strings.fields(line)
		defer delete(words)

		switch words[0] {
		case "v":
			x, x_ok := strconv.parse_f32(words[1])
			y, y_ok := strconv.parse_f32(words[2])
			z, z_ok := strconv.parse_f32(words[3])
			if !x_ok || !y_ok || !z_ok {
				continue
			}

			vert := Vert {
				x = x,
				y = y,
				z = z,
			}

			append(&obj.verts, vert)

		case "f":
			numbers_1 := strings.split(words[1], "/")
			defer delete(numbers_1)
			numbers_2 := strings.split(words[2], "/")
			defer delete(numbers_2)
			numbers_3 := strings.split(words[3], "/")
			defer delete(numbers_3)

			n1, n1_ok := strconv.parse_int(numbers_1[0])
			n2, n2_ok := strconv.parse_int(numbers_2[0])
			n3, n3_ok := strconv.parse_int(numbers_3[0])
			if !n1_ok || !n2_ok || !n3_ok {
				fmt.println(
					"Failed to parse face indices: ",
					words[1],
					" ",
					words[2],
					" ",
					words[3],
				)
				continue
			}

			face := Face {
				verts = {n1, n2, n3},
			}

			append(&obj.faces, face)
		}

	}
	return obj
}

main :: proc() {
	obj := read_obj("assets/cube.obj")
	defer delete_obj(&obj)
	fmt.println("Verts: ", len(obj.verts))
	fmt.println("Faces: ", len(obj.faces))
}
