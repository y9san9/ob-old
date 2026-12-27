package build

import "core:fmt"
import "core:os"
import "core:os/mem"
import "base:runtime"
import ob "ob"

main :: proc() {
    allocator := runtime.heap_allocator()

    ctx := ob.block(allocator) or_else unreachable()

    if len(os.args) < 2 {
        usage()
        return
    }

    compiler_options: ob.Compiler_Options = {
        vet = true,
        strict_style = true,
    }

    switch subcommand := os.args[1]; subcommand {
    case "run":
        ob.compiler_run(ctx, options = {
            compiler_options = compiler_options,
            sanitize = .Address
        })
    case "build":
        ob.compiler_build(ctx, options = {
            compiler_options = compiler_options,
        })
    case "check":
        ob.compiler_check(ctx, options = {
            compiler_options = compiler_options,
        })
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
