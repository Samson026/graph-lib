package renderer
import "core:fmt"
import "core:image"
import "core:os"
import "core:strconv"
import "core:strings"
import"core:image/png"
import _ "core:image/jpeg"
Face :: struct {
	verts:    [3]int,
	textures: [3]int,
}

Obj :: struct {
	verts:         [dynamic][3]f32,
	faces:         [dynamic]Face,
	texture_cords: [dynamic][2]f32,
	image:         ^image.Image,
}

delete_obj :: proc(obj: ^Obj) {
	delete(obj.verts)
	delete(obj.faces)
	delete(obj.texture_cords)
	image.destroy(obj.image)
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

			append(&obj.verts, [3]f32{x, y, z})

		// texture
		case "vt":
      x, x_ok := strconv.parse_f32(words[1])
      y, y_ok := strconv.parse_f32(words[2])

      if !x_ok || !y_ok {
        continue
      }

      append(&obj.texture_cords, [2]f32{x, y})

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
			t1, t1_ok := strconv.parse_int(numbers_1[1])
			t2, t2_ok := strconv.parse_int(numbers_2[1])
			t3, t3_ok := strconv.parse_int(numbers_3[1])
			if !n1_ok || !n2_ok || !n3_ok || !t1_ok || !t2_ok || !t3_ok {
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

			append(
				&obj.faces,
				Face{[3]int{n1 - 1, n2 - 1, n3 - 1}, [3]int{t1 - 1, t2 - 1, t3 - 1}},
			)
		}

	}
	return obj
}

load_texture :: proc(texture_file: string) -> ^image.Image {
	img, ok := image.load_from_file(texture_file, {})

	if ok != nil {
		fmt.println("Could not load texture")
	}

	return img
}

sample_texture :: proc(img: ^image.Image, points: [2]f32) -> u32 {
  x := points.x * f32(img.width)
  y := (1 - points.y) * f32(img.height)

  px := clamp(int(x), 0, img.width - 1)
  py := clamp(int(y), 0, img.height - 1)
	index := (int(py) * img.width + int(px)) * img.channels

	return(
		u32(img.pixels[index]) << 24 |
		u32(img.pixels[index + 1]) << 16 |
		u32(img.pixels[index + 2]) << 8 |
    u32(255)
	)
}
