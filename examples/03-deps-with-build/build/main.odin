package build

import "core:fmt"
import "core:os"
import "core:slice"
import ob "deps:ob"

main :: proc() {
    allocator := os.heap_allocator()
    ctx := ob.block(allocator)

    if len(os.args) < 2 {
        usage()
        return
    }

    platform_linker := fmt.aprintf(
        "-extra-linker-flags:\"-Ldeps/{}\"",
        ob.platform,
        allocator = allocator,
    )

    switch subcommand := os.args[1]; subcommand {
    case "run":
        ob.exec(
            ctx, {
                "odin run . -collection:deps=deps -sanitize=address",
                platform_linker,
            },
        )
    case "build":
        ob.exec(
            ctx, {
                "odin build . -collection:deps=deps",
                platform_linker,
            },
        )
    case "check":
        ob.exec(
            ctx, {
                "odin check . -collection:deps=deps",
                platform_linker,
            },
        )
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
    case "add-http":
        add_http(ctx)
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
