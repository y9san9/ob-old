package build

import "core:fmt"
import "core:os"
import "core:slice"
import ob "deps:ob"

main :: proc() {
    ctx := ob.block(context.allocator)

    if len(os.args) < 2 {
        usage()
        return
    }

    switch subcommand := os.args[1]; subcommand {
    case "run":
        ob.exec(ctx, {"odin run . -collection:deps=deps -sanitize=address"})
    case "build":
        ob.exec(ctx, {"odin build . -collection:deps=deps"})
    case "check":
        ob.exec(ctx, {"odin check . -collection:deps=deps"})
    case "add":
        if len(os.args) < 3 {
            usage()
            return
        }
        if len(os.args) < 4 {
            ob.exec(ctx, {"git clone"}, os.args[2], "--depth=1")
            return
        }
        ob.exec(ctx, {"git clone"}, os.args[2], os.args[3], "--depth=1")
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
    fmt.println("* add {URL} [destination]: clone dependency into deps folder")
}
