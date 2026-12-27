/*
   Common integrations with core:os
*/
package ob

import "core:os"
import "core:log"
import "core:strings"
import "base:runtime"

exec :: proc(
    ctx: Ctx,
    command: ..string,
) -> (os.Process_State, os.Error) {
    context.logger = ctx.raw.logger
    log.info("$", strings.join(command, sep = " "))

    process, err := os.process_start({
        command = command,
        stdin = ctx.raw.stdin,
        stdout = ctx.raw.stdout,
        stderr = ctx.raw.stderr,
    })
    if err != nil {
        return {}, err
    }
    return os.process_wait(process)
}

cd :: proc(
    ctx: Ctx,
    path: string,
    allocator: runtime.Allocator,
) -> os.Error {
    os.set_working_directory(path) or_return
    ctx.raw.working_directory = os.get_working_directory(allocator) or_return
    return nil
}
