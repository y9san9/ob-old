/*
   Scratch allocator that allows to ditch all defer free/delete by creating a
   heap-backed allocator in place.
*/
package ob

import "base:runtime"

@(private)
Scratch_Allocator :: struct {
    using allocator: runtime.Allocator,
    arena: ^runtime.Arena,
}

@(private)
scratch_begin :: proc() -> (scratch: Scratch_Allocator) {
    scratch.arena = new(runtime.Arena, runtime.heap_allocator())
    scratch.arena.backing_allocator = runtime.heap_allocator()
    scratch.allocator = runtime.arena_allocator(scratch.arena)
    return
}

@(private)
scratch_end :: proc(scratch: Scratch_Allocator) {
    runtime.arena_destroy(scratch.arena)
    free(scratch.arena, runtime.heap_allocator())
}

@(private, deferred_out=scratch_end)
scratch_block :: proc() -> Scratch_Allocator {
    return scratch_begin()
}
