/*
   Common integrations with core:os
*/
package ob

import "core:os"
import "core:log"
import "core:strings"
import "base:runtime"

/*
   All strings are escaped. You can pass raw strings via []string. For example:

   exec(ctx, {"odin run -sanitize=address -collection:deps=deps"}, target)

   Only `target` is going to be escaped, whilst the command itself is going to
   be split by spaces.
*/
Command_Part :: union { string, []string }

exec :: proc(
    ctx: Ctx,
    command: ..Command_Part,
    loc := #caller_location,
) -> os.Process_State {
    state, err := try_exec(ctx, ..command, loc = loc)
    if err != nil {
        ob_panic(err)
    }
    return state
}

try_exec :: proc(
    ctx: Ctx,
    command: ..Command_Part,
    loc := #caller_location,
) -> (os.Process_State, os.Error) {
    context.logger = ctx.raw.logger
    scratch := scratch_block()
    flat := make([dynamic]string, scratch)
    for part in command {
        switch casted in part {
        case string:
            append(&flat, casted)
        case []string:
            for raw in casted {
                parts := strings.split(raw, sep = " ", allocator = scratch)
                append(&flat, ..parts[:])
            }
        }
    }
    log.info("$", strings.join(flat[:], sep = " ", allocator = scratch))
    process, err1 := os.process_start({
        command = flat[:],
        stdin = ctx.raw.stdin,
        stdout = ctx.raw.stdout,
        stderr = ctx.raw.stderr,
    })
    if err1 != nil {
        return {}, nil
    }
    state, err2 := os.process_wait(process)
    if err2 != nil {
        return {}, nil
    }
    return state, nil
}

Resolve_Path :: union {
    string,
    []string,
}

resolve :: proc(
    path: Resolve_Path,
    allocator: runtime.Allocator,
) -> string {
    joined: string
    switch casted in path {
    case string:
        joined = casted
    case []string:
        joined = os.join_path(casted, allocator) or_else ob_panic()
    }
    if os.is_absolute_path(joined) {
        return joined
    }
    working_directory := working_directory(allocator)
    return os.join_path({working_directory, joined}, allocator) or_else ob_panic()
}

cd :: proc(path: string) {
    err1 := os.set_working_directory(path)
    if err1 != nil {
        ob_panic(err1)
    }
}

working_directory :: proc(allocator: runtime.Allocator) -> string {
    result, err := os.get_working_directory(allocator)
    if err != nil {
        ob_panic(err)
    }
    return result
}

platform :: ODIN_OS_STRING + "-" + ODIN_ARCH_STRING
