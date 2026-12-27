/*
   Library is designed to be easily inspected starting from this file.
*/
package ob

import "base:runtime"
import "core:os"
import "core:log"

/*
   Odin Build has a bunch of defaults and this Ctx is the way to set up them in
   batch and carry around without having to provide common set values every
   time.

   Zero initialized value will not work properly, use init function to get
   sensible defaults.
*/
Ctx :: struct {
    raw: ^Ctx_Raw,
}

/*
   Touch this structure if you can read code and understand what you are doing
*/
Ctx_Raw :: struct {
    odin_binary: string,
    working_directory: string,
    dot_directory: string,
    deps_directory: string,
    stdin: ^os.File,
    stdout: ^os.File,
    stderr: ^os.File,
    logger: log.Logger,
}

/*
   Sensible defaults for Odin Build. Scope creates a temporary directory `.ob`
   that may be used to put some junk temporarily, which is then deleted once
   scope ends.

   There should be no artifacts that require hidden cache state, everything that
   outlives command should be in VCS or such automations should not be
   implemented in the first place.
*/
begin :: proc(
    allocator: runtime.Allocator,
    odin_binary: string = "odin",
    working_directory: string = ".",
    stdin: ^os.File = os.stdin,
    stdout: ^os.File = os.stdout,
    stderr: ^os.File = os.stderr,
    logger: Maybe(log.Logger) = nil,
    dot_directory: string = ".ob",
    deps_directory: string = "deps",
) -> (Ctx, os.Error) {
    raw, err1 := new(Ctx_Raw, allocator)
    err2 := os.set_working_directory(working_directory)
    if err2 != nil {
        return {}, err2
    }
    working_directory, err3 := os.get_working_directory(allocator)
    if err3 != nil {
        return {}, err3
    }
    _ = os.remove_all(dot_directory)
    err4 := os.make_directory(dot_directory)
    if err4 != nil {
        return {}, err4
    }
    dot_directory_absolute, err5 := os.get_absolute_path(dot_directory, allocator)
    if err5 != nil {
        return {}, err5
    }
    deps_directory_absolute, err6 := os.join_path(
        {working_directory, deps_directory},
        allocator,
    )
    if err6 != nil {
        return {}, err6
    }
    raw.odin_binary = odin_binary
    raw.working_directory = working_directory
    raw.dot_directory = dot_directory_absolute
    raw.deps_directory = deps_directory_absolute
    raw.stdin = stdin
    raw.stdout = stdout
    raw.stderr = stderr
    raw.logger = logger.? or_else log.create_console_logger(
        opt = log.Default_Console_Logger_Opts - {
            .Level,
            .Short_File_Path,
            .Line,
            .Procedure,
        },
        allocator = allocator,
    )
    return {raw}, nil
}

end :: proc(ctx: Ctx) -> os.Error {
    return os.remove_all(".ob")
}

/*
   Useful for multi-threaded applications to create a copy per each thread and
   avoid concurrency problems.
*/
clone :: proc(
    ctx: Ctx,
    allocator: runtime.Allocator,
) -> Ctx {
    return {
        new_clone(ctx.raw^, allocator)
    }
}

// Scope functions

@(deferred_out=_block_end)
block :: proc(
    allocator: runtime.Allocator,
    odin_binary: string = "odin",
    working_directory: string = ".",
    stdin: ^os.File = os.stdin,
    stdout: ^os.File = os.stdout,
    stderr: ^os.File = os.stderr,
    logger: Maybe(log.Logger) = nil,
) -> (Ctx, os.Error) {
    return begin(
        allocator = allocator,
        odin_binary = odin_binary,
        working_directory = working_directory,
        stdin = stdin,
        stdout = stdout,
        stderr = stderr,
        logger = logger,
    )
}

_block_end :: proc(ctx: Ctx, error: os.Error) {
    end(ctx)
}
