package build

import "core:fmt"
import "core:os"
import "core:slice"
import "base:runtime"
import ob "deps:ob"

add_http :: proc(ctx: ob.Ctx) {
    allocator := runtime.heap_allocator()

    if !os.exists("deps/http") {
        ob.exec(ctx, {"git clone https://github.com/laytan/odin-http deps/http --depth=1"})
    }

    platform_deps := ob.resolve({"deps", ob.platform}, allocator)
    libcrypto := ob.resolve({platform_deps, "libcrypto.3.a"}, allocator)
    libssl := ob.resolve({platform_deps, "libssl.3.a"}, allocator)

    if os.exists(libcrypto) && os.exists(libssl) {
        fmt.println("Already installed!")
        return
    }

    ob.exec(ctx, {"git clone https://github.com/openssl/openssl .ob/openssl --depth=1 -b openssl-3.5"})
    ob.cd(".ob/openssl")
    ob.exec(ctx, {"./configure no-shared no-tests"})
    ob.exec(ctx, {"make -j"})

    ob.exec(ctx, {"mkdir -p"}, platform_deps)
    if !os.exists(libcrypto) {
        ob.exec(ctx, {"cp libcrypto.a"}, libcrypto)
    }
    if !os.exists(libssl) {
        ob.exec(ctx, {"cp libssl.a"}, libssl)
    }
}
