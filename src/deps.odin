/*
   Odin doesn't provide a package manager for a good reason.

   "Not everything needs to be automated, especially hell" - Ginger Bill

   Whilst not all dependency management should be automated, I believe that some
   parts of it can and have to be automated in order to provide good user
   experience for users.

   For example, Odin libraries that wrap other C libraries with cumbersome build
   process and no prebuilt artifacts (looking at you, libpq) are basically
   impossible to update, because it requires building underlying artifacts
   manually each time for each platform.

   Still, this package is not a framework. It is a library. Even with some
   automations in place, these constraints still hold:

   * YOU VENDOR THE SOURCES

     Dependencies are still getting checked into VCS, deps.odin only provides
     some tools to make vendoring simpler

  * YOU DON'T FIGHT THE COMPILER

    deps.odin doesn't interfere with the compiler, it doesn't require any
    additional setup or wrapping

  * NO HIDDEN RESOLVING

    Version conflicts, transitive dependencies and other package manager goodies
    are not automated. The hell part stays manual.
*/
package ob

import "base:runtime"
import "core:os"
import "core:strings"

deps_clone :: proc(
    ctx: Ctx,
    url: string,
    destination: string = "",
    // todo:
    // tag: string = "",
    // reinstall: bool = false,
) -> os.Error {
    scratch := scratch_begin()
    destination_or_default: string
    if len(destination) > 0 {
        destination_or_default = destination
    } else {
        parts := strings.split(url, sep = "/", allocator = scratch)
        destination_or_default = parts[len(parts) - 1]
    }
    absolute_destination := os.join_path(
        {ctx.raw.deps_directory, destination_or_default},
        scratch,
    ) or_return
    _ = exec(
        ctx, "git", "clone", url, absolute_destination, "--depth=1"
    ) or_return
    dot_git := os.join_path({absolute_destination, ".git"}, scratch) or_return
    os.remove_all(dot_git) or_return
    return nil
}
