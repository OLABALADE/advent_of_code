package main

import "core:bufio"
import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

Node :: struct {
	name:     string,
	is_dir:   bool,
	children: map[string]^Node,
	size:     int,
}

destroy_tree :: proc(n: ^Node) {
	if n == nil do return
	for _, child in n.children {
		destroy_tree(child)
	}

	delete(n.children)
	delete(n.name)
	free(n)
}

MaxDirSize :: 100_000
MaxStorage :: 70_000_000
UpdateStorage :: 30_000_000
Remaining_Storage_Required: int = 0

new_node :: proc(name: string, is_dir: bool, size := 0) -> ^Node {
	n := new(Node)
	n.name = strings.clone(name)
	n.is_dir = is_dir
	n.size = size
	return n
}

main :: proc() {
	input_path := "input.txt"
	file, err := os.open(input_path)
	if err != nil {
		fmt.eprintln("Failed to open file: ", err)
		return
	}

	defer os.close(file)

	stack: [dynamic]^Node
	defer delete(stack)

	root := new_node("/", true)

	scanner: bufio.Scanner
	bufio.scanner_init(&scanner, os.to_reader(file))
	dir_content := make([dynamic]string, context.temp_allocator)

	for bufio.scanner_scan(&scanner) {
		raw_line := bufio.scanner_text(&scanner)
		line := strings.trim_right(string(raw_line), "\r\n")

		if line[0] == '$' {
			if len(dir_content) > 0 {
				cwd := stack[len(stack) - 1]
				add_children(cwd, &dir_content)
				clear(&dir_content)
			}

			args := strings.fields(line)
			cmd := args[1]

			if cmd == "cd" {
				path := args[2]

				if path == ".." {
					if (len(stack) > 0) {
						pop(&stack)
					}

				} else if path == "/" {
					clear(&stack)
					append(&stack, root)

				} else {
					cwd := stack[len(stack) - 1]
					child, exists := cwd.children[path]

					if !exists {
						child = new_node(path, true)
						cwd.children[child.name] = child
					}
					append(&stack, child)
				}

			} else if cmd == "ls" {
				continue
			}

		} else {
			append(&dir_content, strings.clone(line, context.temp_allocator))
		}
	}

	if scan_err := bufio.scanner_error(&scanner); scan_err != nil {
		fmt.eprintln("Scanner error:", scan_err)
	}

	// Put back the remaining dir content to the cwd
	if len(dir_content) > 0 {
		cwd := stack[len(stack) - 1]
		add_children(cwd, &dir_content)
		clear(&dir_content)
	}

	clear(&stack)
	append(&stack, root)

	total_dir_size: int = 0

	fix_size(root, &total_dir_size)

	Remaining_Storage_Required = UpdateStorage - (MaxStorage - root.size)
	fmt.println("Part 1 -> Total Sum of Dir Size:", total_dir_size)
	fmt.println(
		"Part 2 -> Size of Dir to be Deleted:",
		find_dir_size_to_delete(root, Remaining_Storage_Required),
	)
}

find_dir_size_to_delete :: proc(node: ^Node, remaining_space: int) -> int {
	if node.size == 0 || node.size < remaining_space {
		return MaxStorage
	}

	best := node.size

	for _, child in node.children {
		if child.is_dir {
			dir_size := find_dir_size_to_delete(child, remaining_space)
			best = min(dir_size, best)
		}
	}

	return best
}

fix_size :: proc(node: ^Node, dir_size: ^int) {
	if node.size > 0 {
		return
	}

	for _, child in node.children {
		if child.is_dir {
			fix_size(child, dir_size)
			node.size = node.size + child.size
		} else {
			node.size += child.size
		}
	}

	if (node.size < MaxDirSize) do dir_size^ += node.size
}

add_children :: proc(cwd: ^Node, children: ^[dynamic]string) {
	for child in children {
		data := strings.fields(child)

		if (data[0] == "dir") {
			_, exists := cwd.children[data[1]]

			if !exists {
				c := new_node(data[1], true)
				cwd.children[c.name] = c
			}

		} else {
			size, ok := strconv.parse_int(data[0])
			if !ok {
				fmt.eprintln("Failed to parse.Invaild number: ", data[0])
			}

			_, exists := cwd.children[data[1]]
			if !exists {
				c := new_node(data[1], false)
				c.size = size
				cwd.children[c.name] = c
			}
		}
	}
}
