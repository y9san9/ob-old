/*
   Library is designed to be easily inspected starting from this file.
*/
package ob

import "base:runtime"
import "core:os"
import "core:log"
import "core:fmt"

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
    stdin: ^os.File = os.stdin,
    stdout: ^os.File = os.stdout,
    stderr: ^os.File = os.stderr,
    logger: Maybe(log.Logger) = nil,
) -> Ctx {
    raw, err1 := new(Ctx_Raw, allocator)
    if err1 != nil {
        ob_panic(err1)
    }
    _ = os.remove_all(".ob")
    err2 := os.make_directory(".ob")
    if err2 != nil {
        ob_panic(err2)
    }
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
    return {raw}
}

end :: proc(ctx: Ctx) -> os.Error {
    // return os.remove_all(".ob")
    return nil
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
    stdin: ^os.File = os.stdin,
    stdout: ^os.File = os.stdout,
    stderr: ^os.File = os.stderr,
    logger: Maybe(log.Logger) = nil,
) -> Ctx {
    return begin(
        allocator = allocator,
        stdin = stdin,
        stdout = stdout,
        stderr = stderr,
        logger = logger,
    )
}

_block_end :: proc(ctx: Ctx) {
    end(ctx)
}

ob_panic :: proc(object: any = nil, loc := #caller_location) -> ! {
    msg := "ob is powerful but unsafe build scripting tool. Consider to use `os` if you need more safe APIs. Error: %"
    panic(fmt.aprintfln(msg, object, allocator = runtime.heap_allocator()), loc)
}
