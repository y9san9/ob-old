/*
   Compiler bindings for `odin` executable
*/
package ob

import "core:os"
import "core:slice"
import "base:runtime"

/*
   Options that are used by the compiler to build/run/check
*/
Compiler_Options :: struct {
    vet: bool,
    strict_style: bool,
}

Compiler_Build_Options :: struct {
    using compiler_options: Compiler_Options,
    sanitize: Compiler_Sanitize_Mode,
}

Compiler_Sanitize_Mode :: enum { None, Address, Memory, Thread }

/*
   Synchrounous `odin build` wrapper
*/
compiler_build :: proc(
    ctx: Ctx,
    target: string = ".",
    options: Compiler_Build_Options = {},
) {
    scratch := scratch_block()
    command := make([dynamic]string, scratch)
    append(&command, ctx.raw.odin_binary, "build", target)
    append_compiler_build_options(&command, options)
    exec(ctx, ..command[:])
}

Compiler_Run_Options :: struct {
    using compiler_build_options: Compiler_Build_Options,
}

/*
   Synchrounous `odin run` wrapper
*/
compiler_run :: proc(
    ctx: Ctx,
    target: string = ".",
    options: Compiler_Run_Options = {},
) {
    scratch := scratch_block()
    command := make([dynamic]string, scratch)
    append(&command, ctx.raw.odin_binary, "run", target)
    append_compiler_build_options(&command, options)
    exec(ctx, ..command[:])
}


Compiler_Check_Options :: struct {
    using compiler_options: Compiler_Options,
}

/*
   Synchrounous `odin check` wrapper
*/
compiler_check :: proc(
    ctx: Ctx,
    target: string = ".",
    options: Compiler_Check_Options = {},
) {
    scratch := scratch_block()
    command := make([dynamic]string, scratch)
    append(&command, ctx.raw.odin_binary, "check", target)
    append_compiler_options(&command, options)
    exec(ctx, ..command[:])
}

// Less important functions

append_compiler_options :: proc(
    command: ^[dynamic]string,
    options: Compiler_Options,
) {
    if options.vet {
        append(command, "-vet")
    }
    if options.strict_style {
        append(command, "-strict-style")
    }
}

append_compiler_build_options :: proc(
    command: ^[dynamic]string,
    options: Compiler_Build_Options,
) {
    append_compiler_options(command, options)
    switch options.sanitize {
    case .None:
        break
    case .Address:
        append(command, "-sanitize=address")
    case .Memory:
        append(command, "-sanitize=memory")
    case .Thread:
        append(command, "-sanitize=thread")
    }
}

