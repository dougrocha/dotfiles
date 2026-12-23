package main

import "core:os"
import "core:path/filepath"
import "core:testing"

// `opts` and `stats` are globals, so every check shares one test.
@(test)
the_repo_and_real_files_survive :: proc(t: ^testing.T) {
	context.allocator = context.temp_allocator

	{
		box := sandbox(t, "a folder link that becomes one link per child")
		put(t, box, "repo/.config/foo/init.lua", "mine")
		run(t, box, "[all]\n.config/foo\n")
		testing.expect_value(t, link_target(box, "home/.config/foo"), join({box, "repo/.config/foo"}))

		for force in ([]bool{false, true}) {
			run(t, box, "[all]\n.config/foo/*\n", force = force)
			testing.expect_value(t, stats.errors, 1)
			expect_file(t, box, "repo/.config/foo/init.lua", "mine")
		}
		run(t, box, "[all]\n.config/foo\n.config/foo/init.lua\n", force = true)
		testing.expect_value(t, stats.errors, 1)
		expect_file(t, box, "repo/.config/foo/init.lua", "mine")
	}

	{
		box := sandbox(t, "prune")
		put(t, box, "repo/.config/foo/mac", "mine")
		put(t, box, "repo/old", "mine")
		put(t, box, "home/real", "real")
		link(t, join({box, "repo/old"}), join({box, "repo/.config/foo/inside"}))
		link(t, join({box, "repo/old"}), join({box, "home/old"}))
		link(t, join({box, "elsewhere"}), join({box, "home/other"}))
		put(t, box, "repo/new", "mine")

		run(t, box, "[linux]\n.config/foo\nnew\n[darwin]\n.config/foo/mac\n", should_prune = true)
		testing.expect_value(t, stats.pruned, 1)
		testing.expect(t, !path_exists(join({box, "home/old"})))
		testing.expect(t, path_exists(join({box, "home/other"})))
		testing.expect(t, path_exists(join({box, "repo/.config/foo/inside"})))
		expect_file(t, box, "home/real", "real")
	}

	{
		box := sandbox(t, "force keeps every backup")
		put(t, box, "repo/.bashrc", "mine")
		for text in ([]string{"first", "second"}) {
			os.remove(join({box, "home/.bashrc"}))
			put(t, box, "home/.bashrc", text)
			run(t, box, "[all]\n.bashrc\n")
			testing.expect_value(t, stats.skipped, 1)
			expect_file(t, box, "home/.bashrc", text)
			run(t, box, "[all]\n.bashrc\n", force = true)
		}
		expect_file(t, box, "home/.bashrc.bak/.bashrc", "first")
		expect_file(t, box, "home/.bashrc.bak.1/.bashrc", "second")
	}

	{
		box := sandbox(t, "entries that leave the source root")
		for entry in ([]string{".", "..", "../x", "./.bashrc", ".config//b", "a/../b"}) {
			put(t, box, "links", entry)
			_, ok := parse_manifest(join({box, "links"}))
			testing.expectf(t, !ok, "%q was accepted", entry)
		}
	}
}

sandbox :: proc(t: ^testing.T, name: string) -> string {
	dir, err := os.make_directory_temp("", "linker-test-*", context.allocator)
	testing.expectf(t, err == nil, "%s: %v", name, err)
	testing.cleanup(t, proc(dir: rawptr) {
		os.remove_all((^string)(dir)^)
	}, new_clone(dir))
	os.make_directory_all(join({dir, "home"}))
	os.make_directory_all(join({dir, "repo"}))
	return dir
}

run :: proc(t: ^testing.T, box, manifest: string, force := false, should_prune := false) {
	put(t, box, "links", manifest)
	stats = {}
	opts = {
		manifest = join({box, "links"}),
		root     = join({box, "repo"}),
		target   = join({box, "home"}),
		platform = .Linux,
		prune    = should_prune,
		force    = force,
	}
	deploy()
}

put :: proc(t: ^testing.T, box, rel, text: string) {
	path := join({box, rel})
	os.make_directory_all(filepath.dir(path))
	testing.expect_value(t, os.write_entire_file(path, text), nil)
}

link :: proc(t: ^testing.T, to, at: string) {
	testing.expect_value(t, os.symlink(to, at), nil)
}

link_target :: proc(box, rel: string) -> string {
	target, _ := os.read_link(join({box, rel}), context.allocator)
	return target
}

expect_file :: proc(t: ^testing.T, box, rel, text: string, loc := #caller_location) {
	data, err := os.read_entire_file(join({box, rel}), context.allocator)
	testing.expectf(t, err == nil, "%s: %v", rel, err, loc = loc)
	testing.expect_value(t, string(data), text, loc = loc)
}
