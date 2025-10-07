package osignals

Signal :: struct($T: typeid) {
    callbacks: [dynamic]proc(T)
}

signal_init :: proc(s: ^Signal($T), allocator := context.allocator) {
    s.callbacks = make([dynamic]proc(T), allocator)
}

signal_destroy :: proc(s: ^Signal($T)) {
    delete(s.callbacks)
}

signal_connect :: proc(s: ^Signal($T), callback: proc(T)) {
    for cb in s.callbacks {
        if cb == callback do return
    }

    append(&s.callbacks, callback)
}

signal_disconnect :: proc(s: ^Signal($T), callback: proc(T)) {
    for cb, i in s.callbacks {
        if cb == callback {
            unordered_remove(&s.callbacks, i)
            return
        }
    }
}

signal_emit :: proc(s: ^Signal($T), data: T) {
    for callback in s.callbacks {
        callback(data)
    }
}