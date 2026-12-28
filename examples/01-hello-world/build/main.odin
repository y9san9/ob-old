package build

import "core:fmt"
import "core:os"
import "core:mem"
import "base:runtime"
import ob "ob"

main :: proc() {
    allocator := runtime.heap_allocator()

    ctx := ob.block(allocator)

    if len(os.args) < 2 {
        usage()
        return
    }

    switch subcommand := os.args[1]; subcommand {
    case "run":
        ob.exec(ctx, {"odin run . -sanitize=address"})
    case "build":
        ob.exec(ctx, {"odin build ."}
    case "check":
        ob.exec(ctx, {"odin check ."})
    case:
        usage()
    }
}

usage :: proc() {
    fmt.println("Usage: ./ob [subcommand]")
    fmt.println("Available subcommands:")
    fmt.println("* run: run project in debug mode")
    fmt.println("* build: build project")
    fmt.println("* check: check project")
}
