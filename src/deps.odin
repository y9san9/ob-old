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

deps_clone :: proc(ctx: Ctx) {
    exec(ctx, "git")
}

